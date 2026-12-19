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

    direct = [
        (r["depends_on_id"], r["node_id"])
        for r in conn.execute("SELECT node_id, depends_on_id FROM dependencies ORDER BY rowid")
    ]
    reach: Dict[str, Set[str]] = defaultdict(set)
    for child, anc in closure:
        reach[anc].add(child)

    # Hasse transitive reduction: keep (parent, child) iff no intermediate m lies between them
    hasse_edges: List[Tuple[str, str]] = []
    parents: Dict[str, List[str]] = {n: [] for n in node_ids}
    for p, c in direct:
        if not any(m != p and m != c and m in reach[p] and c in reach[m] for m in node_ids):
            hasse_edges.append((p, c))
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


EPOCH_LABELS = {
    -4: "Phase -4: Pre-Oxidation Anoxic World",
    -3: "Phase -3: Post-Oxidation, Pre-Human Era",
    -2: "Phase -2: Human Creation & Pre-Literate Era",
    -1: "Phase -1: Old Kingdom Egypt Horizon",
    0: "Phase 0: Antediluvian Civilization & The Flood",
    1: "Phase 1: Post-Flood & Old Babylonian Era",
    2: "Phase 2: Late Bronze Age",
    3: "Phase 3: Early 1st Millennium BCE",
    4: "Phase 4: Exilic / Persian Era",
    5: "Phase 5: Hellenistic / Qumran Era",
}


def render_origins_plain_md(conn: sqlite3.Connection) -> str:
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    lines = ["# The Origin"]
    current_stratum = None
    for idx, nid in enumerate(tree["topo_order"], start=1):
        n = nodes_map[nid]
        if n["stratum"] != current_stratum:
            current_stratum = n["stratum"]
            heading = EPOCH_LABELS.get(current_stratum, f"Phase {current_stratum}")
            lines.extend(["", f"## {heading}", ""])
        lines.append(f"{idx}. {n['summary']}")
    return "\n".join(lines) + "\n"


def render_rejected_md(conn: sqlite3.Connection) -> str:
    rows = conn.execute(
        """SELECT r.id, r.resolution_type, r.claim, r.reason, r.defeated_by_node,
                  ls.label AS later_label, ls.stratum AS later_stratum,
                  es.label AS earlier_label, es.stratum AS earlier_stratum
           FROM rejected_claims r
           JOIN sources ls ON ls.id = r.later_source_id
           JOIN sources es ON es.id = r.earlier_source_id
           ORDER BY ls.stratum, r.resolution_type, r.rowid"""
    ).fetchall()
    lines = [
        "# Rejected Claims (SQLite Witness-Defeat & Physical-Floor Registry)",
        "",
        f"Rendered directly from [solaris.db](solaris.db) (`{len(rows)}` rejected claims; verified by `v_invalid_rejections`).",
        "Rule: **earliest uncontradicted witness wins** (`witness_defeat`: `earlier_stratum < later_stratum`, `later_stratum >= 1`), physical/geologic records defeat impossible textual details (`physical_defeat`: `earlier_stratum < 0`), and Stratum `0` peer conflicts record the retained baseline (`stratum0_peer_conflict`).",
    ]
    current_stratum = None
    for idx, r in enumerate(rows, start=1):
        if r["later_stratum"] != current_stratum:
            current_stratum = r["later_stratum"]
            lines.extend(["", f"## Stratum {current_stratum}"])
        lines.extend([
            "",
            f"### {idx}. `{r['id']}` (`{r['resolution_type']}`)",
            f"- **Rejected ({r['later_label']}):** {r['claim']}",
            f"- **Defeated by ({r['earlier_label']} / `{r['defeated_by_node']}`):** {r['reason']}",
        ])
    return "\n".join(lines) + "\n"
