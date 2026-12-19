#!/usr/bin/env python3
"""Render origins.md and origins_plain.md directly from solaris.db (`nodes` + `dependencies`)."""

from __future__ import annotations

import heapq
import sqlite3
from collections import defaultdict
from typing import Dict, List, Set, Tuple


def compute_walked_tree(conn: sqlite3.Connection) -> dict:
    nodes_map = {r["id"]: r for r in conn.execute("SELECT * FROM nodes ORDER BY stratum, rowid")}
    node_ids: Set[str] = set(nodes_map.keys())

    closure: Set[Tuple[str, str]] = {
        (r["node_id"], r["depends_on_id"]) for r in conn.execute("SELECT node_id, depends_on_id FROM v_depends_on")
    }
    cycles = [u for (u, v) in closure if u == v]
    assert not cycles, f"Cycle detected: {cycles}"

    # Pure SQL Hasse transitive reduction read directly from v_hasse_edges
    hasse_edges: List[Tuple[str, str]] = [
        (r["parent_id"], r["child_id"])
        for r in conn.execute("SELECT parent_id, child_id FROM v_hasse_edges")
    ]
    parents: Dict[str, List[str]] = {n: [] for n in node_ids}
    for p, c in hasse_edges:
        parents[c].append(p)

    order_idx = {nid: i for i, nid in enumerate(nodes_map.keys())}

    # Topological sort (Kahn)
    in_deg = {n: len(parents[n]) for n in node_ids}
    out_adj: Dict[str, List[str]] = defaultdict(list)
    for p, c in hasse_edges:
        out_adj[p].append(c)
    heap = [(order_idx[n], n) for n in node_ids if in_deg[n] == 0]
    heapq.heapify(heap)
    topo_order: List[str] = []
    while heap:
        _, u = heapq.heappop(heap)
        topo_order.append(u)
        for v in out_adj[u]:
            in_deg[v] -= 1
            if in_deg[v] == 0:
                heapq.heappush(heap, (order_idx[v], v))
    assert len(topo_order) == len(node_ids)

    topo_depth: Dict[str, int] = {}

    def depth(n: str) -> int:
        if n not in topo_depth:
            ps = parents[n]
            topo_depth[n] = 0 if not ps else 1 + max(depth(p) for p in ps)
        return topo_depth[n]

    for n in node_ids:
        depth(n)

    primary_parent: Dict[str, str] = {}
    extra_parents: Dict[str, List[str]] = {}
    for n in node_ids:
        ps = sorted(parents[n], key=lambda p: (depth(p), order_idx[p]))
        primary_parent[n] = ps[-1] if ps else ""
        extra_parents[n] = ps[:-1] if ps else []

    roots = sorted([r["node_id"] for r in conn.execute("SELECT node_id FROM v_roots")], key=lambda n: order_idx[n])
    children: Dict[str, List[str]] = {
        u: sorted([v for v in node_ids if primary_parent.get(v) == u], key=lambda n: (depth(n), order_idx[n]))
        for u in node_ids
    }

    return {
        "nodes": nodes_map,
        "roots": roots,
        "parents": parents,
        "children": children,
        "extra_parents": extra_parents,
        "hasse_edges": hasse_edges,
        "topo_order": topo_order,
        "closure": closure,
        "cycles": cycles,
    }


def format_walked_tree_lines(tree: dict) -> List[str]:
    nodes_map = tree["nodes"]
    lines: List[str] = []

    def walk(nid: str, pref: str, is_last: bool) -> None:
        branch = "└─ " if is_last else "├─ "
        n = nodes_map[nid]
        lines.append(f"{pref}{branch}[{n['layer']}] {n['name']} (`{nid}`)")
        cont = "   " if is_last else "│  "
        extras = tree["extra_parents"][nid]
        if extras:
            lines.append(f"{pref}{cont}   ↳ [also requires: {', '.join(nodes_map[x]['name'] for x in extras)}]")
        kids = tree["children"][nid]
        for i, k in enumerate(kids):
            walk(k, pref + cont, i == len(kids) - 1)

    for i, r in enumerate(tree["roots"]):
        walk(r, "", i == len(tree["roots"]) - 1)
    return lines


def render_origins_md(conn: sqlite3.Connection) -> str:
    tree = compute_walked_tree(conn)
    n_deps = conn.execute("SELECT COUNT(*) FROM dependencies").fetchone()[0]
    human_set = {r[0] for r in conn.execute("SELECT node_id FROM v_is_human")}
    human_ids = [nid for nid in tree["topo_order"] if nid in human_set]
    non_human_ids = [nid for nid in tree["topo_order"] if nid not in human_set]
    human_line = (
        "- **Human classification (`v_is_human`):** "
        f"`TRUE`: {', '.join(f'`{h}`' for h in human_ids)} | "
        f"`FALSE`: {', '.join(f'`{n}`' for n in non_human_ids)}"
        if conn.execute("SELECT COUNT(*) FROM nodes WHERE stratum >= -2").fetchone()[0] > 0
        else "- **UNDEFINED:** `is_human` (human strata not yet populated)"
    )

    lines = [
        "# The Origin (SQLite Dependency Tree)",
        "",
        f"Walked directly from [solaris.db](solaris.db) (`{len(tree['nodes'])}` nodes, `{n_deps}` direct FK dependencies, `{len(tree['closure'])}` transitive links, `{len(tree['hasse_edges'])}` Hasse edges).",
        "",
        "```sh",
        "./runDb        # verify FK constraints/views & rebuild origins.md / origins_plain.md",
        "./viewDb tree  # print walked dependency tree & audit",
        "./askDb ...    # query `depends_on`, `is_human`, `assumed_start_stratum`, `active`",
        "```",
        "",
        "```text",
        *format_walked_tree_lines(tree),
        "```",
        "",
        "- **Roots (default `-4`):** " + ", ".join(f"`{r}`" for r in tree["roots"]),
        f"- **Cycles:** `{len(tree['cycles'])}`",
        human_line,
    ]
    return "\n".join(lines) + "\n"


def render_origins_plain_md(conn: sqlite3.Connection) -> str:
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    phase_labels = {r["stratum"]: r["label"] for r in conn.execute("SELECT stratum, label FROM phases")}
    lines = ["# The Origin"]
    current_stratum = None
    for idx, nid in enumerate(tree["topo_order"], start=1):
        n = nodes_map[nid]
        if n["stratum"] != current_stratum:
            current_stratum = n["stratum"]
            heading = phase_labels.get(current_stratum, f"Phase {current_stratum}")
            lines.extend(["", f"## {heading}", ""])
        lines.append(f"{idx}. {n['summary']}")
    return "\n".join(lines) + "\n"


def render_rejected_md(conn: sqlite3.Connection) -> str:
    rows = conn.execute(
        """SELECT topic_id, resolution_type, later_source_id, later_label, later_stratum,
                  later_value, later_statement, earlier_source_id, earlier_label,
                  earlier_stratum, earlier_value, defeated_by_node, earlier_statement
           FROM v_rejected_claims
           ORDER BY later_stratum, topic_id, later_source_id"""
    ).fetchall()
    peers = conn.execute(
        """SELECT topic_id, source_a, label_a, value_a, statement_a,
                  source_b, label_b, value_b, statement_b
           FROM v_peer_conflicts
           ORDER BY topic_id, source_a"""
    ).fetchall()
    lines = [
        "# Rejected Claims (SQL-Discovered Contradictions)",
        "",
        f"Discovered declaratively from `source_claims` in [solaris.db](solaris.db) (`{len(rows)}` defeats in `v_rejected_claims`, `{len(peers)}` Stratum 0 peer conflicts in `v_peer_conflicts`).",
        "Zero hand-authored rejections: SQLite flags a defeat iff an earlier-stratum claim and a later-stratum claim assert **different values on the same typed topic**.",
    ]
    current_stratum = None
    for idx, r in enumerate(rows, start=1):
        if r["later_stratum"] != current_stratum:
            current_stratum = r["later_stratum"]
            lines.extend(["", f"## Stratum {current_stratum}"])
        lines.extend([
            "",
            f"### {idx}. `{r['topic_id']}` — `{r['later_source_id']}` (`{r['resolution_type']}`)",
            f"- **Rejected ({r['later_label']} → `{r['later_value']}`):** {r['later_statement']}",
            f"- **Defeated by ({r['earlier_label']} → `{r['earlier_value']}` / `{r['defeated_by_node']}`):** {r['earlier_statement']}",
        ])
    if peers:
        lines.extend(["", "## Stratum 0 Peer Conflicts (`v_peer_conflicts`)"])
        for idx, p in enumerate(peers, start=1):
            lines.extend([
                "",
                f"### P{idx}. `{p['topic_id']}`",
                f"- **{p['label_a']} (`{p['value_a']}`):** {p['statement_a']}",
                f"- **{p['label_b']} (`{p['value_b']}`):** {p['statement_b']}",
            ])
    return "\n".join(lines) + "\n"
