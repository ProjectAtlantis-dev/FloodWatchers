#!/usr/bin/env python3
"""Render origins.md and origins_plain.md directly from solaris.db (`nodes` + `dependencies`)."""

from __future__ import annotations

import heapq
import re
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


def short_source(label: str) -> str:
    """'Genesis, Exilic / Persian Synthesis (Stratum 4, ...)' -> 'Genesis'"""
    return re.split(r", | \(", label, maxsplit=1)[0]


def source_date(label: str, stratum: int) -> str:
    """Stratum plus the date range when the label carries one."""
    m = re.search(r"~[^()]*", label)
    return f"Stratum {stratum}, {m.group(0)}" if m else f"Stratum {stratum}"


def render_rejected_md(conn: sqlite3.Connection) -> str:
    """One section per question, in narrative order: what is kept, then every claim it defeats."""
    pos = {nid: i for i, nid in enumerate(compute_walked_tree(conn)["topo_order"], start=1)}
    topics = {r["id"]: r["description"] for r in conn.execute("SELECT id, description FROM topics")}
    kept: Dict[str, list] = defaultdict(list)
    for r in conn.execute(
        """SELECT a.topic_id, a.stratum, a.value, a.node_id, a.statement, s.label
           FROM v_accepted_claims a JOIN sources s ON s.id = a.source_id ORDER BY a.topic_id, a.source_id"""
    ):
        kept[r["topic_id"]].append(r)
    # A claim can lose to several equally early sources; list it once.
    rejected: Dict[str, list] = defaultdict(list)
    for r in conn.execute(
        """SELECT DISTINCT topic_id, later_source_id, later_label, later_stratum, later_statement, resolution_type
           FROM v_rejected_claims ORDER BY topic_id, later_stratum, later_source_id"""
    ):
        rejected[r["topic_id"]].append(r)
    undecided = {r["topic_id"] for r in conn.execute("SELECT topic_id FROM v_peer_conflicts")}

    def step(topic: str) -> int:
        return min((pos[k["node_id"]] for k in kept[topic] if k["node_id"]), default=0)

    order = sorted(set(rejected) | undecided, key=lambda x: (step(x), x))
    n_claims = sum(len(v) for v in rejected.values())
    lines = [
        "# Rejected Claims",
        "",
        f"{n_claims} rejected claims and {len(undecided)} undecided questions, in the order they come up in "
        "[origins_plain.md](origins_plain.md).",
        "",
        "When two sources answer the same question differently, the earlier one is kept and the later one is rejected. "
        "Physical evidence also overrules a text. Equally old texts that disagree stay undecided, and so do Egypt "
        "(Stratum -1) and Sumer (Stratum 0). A model inference never defeats a text.",
        "",
        "To search: `./askDb rejected flood` (any word, source or question).",
        "",
        "## Find by question",
        "",
        "| Question | Step | Kept from | Rejected from |",
        "|---|---|---|---|",
    ]
    for t in order:
        keep = " / ".join(short_source(k["label"]) for k in kept[t]) + (" (undecided)" if t in undecided else "")
        lose = ", ".join(short_source(r["later_label"]) for r in rejected[t]) or "—"
        lines.append(f"| [{topics[t]}](#{t}) | {step(t) or '—'} | {keep} | {lose} |")

    by_source: Dict[Tuple[int, str], List[str]] = defaultdict(list)
    for t in order:
        for r in rejected[t]:
            by_source[(r["later_stratum"], r["later_label"])].append(t)
    lines.extend(["", "## Find by rejected source", "", "| Source | Date | Rejected on |", "|---|---|---|"])
    for (stratum, label), ts in sorted(by_source.items()):
        links = "<br>".join(f"[{topics[t]}](#{t})" for t in ts)
        lines.append(f"| {short_source(label)} | {source_date(label, stratum)} | {links} |")

    lines.extend(["", "## Details"])
    for t in order:
        lines.extend(["", f'<a id="{t}"></a>', "", f"### {topics[t]}", ""])
        for k in kept[t]:
            word = "Undecided" if t in undecided else "Kept"
            where = f", step {pos[k['node_id']]}" if k["node_id"] else ""
            lines.append(f"- **{word}: {short_source(k['label'])}** (Stratum {k['stratum']}{where}). {k['statement']}")
        for r in rejected[t]:
            why = "physical evidence" if r["resolution_type"] == "physical_defeat" else "later source"
            lines.append(
                f"- **Rejected: {short_source(r['later_label'])}** "
                f"({source_date(r['later_label'], r['later_stratum'])}; {why}). {r['later_statement']}"
            )
    return "\n".join(lines) + "\n"
