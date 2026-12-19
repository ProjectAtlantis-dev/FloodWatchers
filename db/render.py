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


def name_changes_by_stratum(conn: sqlite3.Connection) -> Dict[int, List[str]]:
    """New names for already-known figures, keyed by the stratum where each name first appears.

    Baseline names (Stratum <= 0) are keyed under 0 as 'Enki = Nudimmud'; later ones read 'Enki → Ea'."""
    suffix = {"same_role": " (same role)", "inference": " (suspected match)"}
    changes: Dict[int, List[str]] = defaultdict(list)
    for fig in conn.execute("SELECT id FROM figures ORDER BY rowid").fetchall():
        main, seen = None, set()
        new: Dict[int, List[str]] = defaultdict(list)
        for r in conn.execute(
            """SELECT n.name, n.link, s.stratum FROM figure_names n JOIN sources s ON s.id = n.source_id
               WHERE n.figure_id = ? ORDER BY s.stratum, n.link <> 'primary', n.rowid""",
            (fig["id"],),
        ):
            if r["name"].lower() in seen:
                continue
            seen.add(r["name"].lower())
            if main is None:
                main = r["name"]
            else:
                new[max(r["stratum"], 0)].append(r["name"] + suffix.get(r["link"], ""))
        for stratum, names in new.items():
            if stratum > 0:
                changes[stratum].append(f"{main} → {', '.join(names)}")
                continue
            sure = [n for n in names if not n.endswith(suffix["inference"])]
            maybe = [n for n in names if n.endswith(suffix["inference"])]
            changes[0].append(" = ".join([main, *sure]) + (f", possibly also {', '.join(maybe)}" if maybe else ""))
    return changes


def claim_changes_by_stratum(conn: sqlite3.Connection) -> Dict[int, List[str]]:
    """One line per later text that changes an earlier answer, keyed by the stratum where the change appears.

    Read from v_rejected_claims, so it always matches rejected.md. Physical defeats are not rewrites and are left out."""
    rows: Dict[Tuple[int, str, str], dict] = {}
    for r in conn.execute(
        """SELECT r.*, t.description AS question
           FROM v_rejected_claims r JOIN topics t ON t.id = r.topic_id
           WHERE r.resolution_type = 'witness_defeat'
           ORDER BY r.later_stratum, t.rowid, r.later_source_id, r.earlier_source_id"""
    ):
        row = rows.setdefault((r["later_stratum"], r["topic_id"], r["later_source_id"]), {"later": r, "earlier": []})
        row["earlier"].append(f"{r['earlier_statement'].rstrip('.')} ({short_source(r['earlier_label'])})")
    changes: Dict[int, List[str]] = defaultdict(list)
    for (stratum, topic, _), row in rows.items():
        r = row["later"]
        changes[stratum].append(
            f"- [{r['question']}](rejected.md#{topic}) **{short_source(r['later_label'])}:** {r['later_statement']} "
            f"*Earlier: {'; or '.join(row['earlier'])}.*"
        )
    return changes


def motif_trace(conn: sqlite3.Connection, source_id: str) -> Tuple[List[dict], List[Tuple[str, int]]]:
    """Walk one source's motifs back through the strata: (chains, how many motifs each earlier source shares)."""
    chains: Dict[str, dict] = {}
    shared: Dict[str, int] = defaultdict(int)
    for r in conn.execute(
        """SELECT w.motif_id, w.depth, m.description, own.detail AS own_detail, e.detail, s.label, s.stratum
           FROM v_motif_trace w JOIN motifs m ON m.id = w.motif_id JOIN sources s ON s.id = w.source_id
           JOIN source_motifs own ON own.source_id = w.start_source_id AND own.motif_id = w.motif_id
           JOIN source_motifs e ON e.source_id = w.source_id AND e.motif_id = w.motif_id
           WHERE w.start_source_id = ? ORDER BY m.rowid, w.depth, s.rowid""",
        (source_id,),
    ):
        chain = chains.setdefault(r["motif_id"], {"motif": r["description"], "detail": r["own_detail"], "steps": {}})
        chain["steps"].setdefault(r["depth"], []).append((short_source(r["label"]), r["stratum"], r["detail"]))
        shared[short_source(r["label"])] += 1
    return list(chains.values()), sorted(shared.items(), key=lambda kv: -kv[1])


def parallels_by_stratum(conn: sqlite3.Connection) -> Dict[int, List[str]]:
    """Every later source's motifs walked back to their earliest holders, keyed by the later source's stratum."""
    lines: Dict[int, List[str]] = defaultdict(list)
    for s in conn.execute(
        """SELECT * FROM sources WHERE id IN (SELECT start_source_id FROM v_motif_trace) ORDER BY stratum, rowid"""
    ).fetchall():
        for chain in motif_trace(conn, s["id"])[0]:
            walk = " ← ".join(
                "; and ".join(f"{name}: {detail}" for name, _, detail in step) for step in chain["steps"].values()
            )
            lines[s["stratum"]].append(f"- {chain['motif']}. **{short_source(s['label'])}:** {chain['detail']} ← {walk}.")
    return lines


def undecided_by_stratum(conn: sqlite3.Connection) -> Dict[int, List[str]]:
    """One line per question on which equally early texts disagree, keyed by the stratum of the step it concerns."""
    questions: Dict[Tuple[int, str, str], Dict[str, str]] = {}
    for r in conn.execute(
        """SELECT p.*, t.description AS question, n.stratum AS step_stratum
           FROM v_peer_conflicts p JOIN topics t ON t.id = p.topic_id JOIN nodes n ON n.id = p.node_a
           ORDER BY t.rowid, p.source_a, p.source_b"""
    ):
        answers = questions.setdefault((r["step_stratum"], r["topic_id"], r["question"]), {})
        for side in ("a", "b"):
            answers[r[f"source_{side}"]] = f"{r[f'statement_{side}'].rstrip('.')} ({short_source(r[f'label_{side}'])})"
    lines: Dict[int, List[str]] = defaultdict(list)
    for (stratum, topic, question), answers in questions.items():
        lines[stratum].append(f"- [{question}](rejected.md#{topic}) {'; or '.join(answers.values())}.")
    return lines


def render_origins_plain_md(conn: sqlite3.Connection) -> str:
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    phase_labels = {r["stratum"]: r["label"] for r in conn.execute("SELECT stratum, label FROM phases")}
    changes = name_changes_by_stratum(conn)
    rewrites = claim_changes_by_stratum(conn)
    undecided = undecided_by_stratum(conn)
    parallels = parallels_by_stratum(conn)
    lines = ["# The Origin"]
    if changes[0]:
        # The story is told with Stratum 0 (Sumerian) names from its first phase, so these come before any phase.
        lines.extend(["", f"*Same figure, different Sumerian names: {'; '.join(changes[0])}. "
                          "Later name changes are listed where they begin; see [figures.md](figures.md).*"])
    current_stratum = None
    for idx, nid in enumerate(tree["topo_order"], start=1):
        n = nodes_map[nid]
        if n["stratum"] != current_stratum:
            current_stratum = n["stratum"]
            heading = phase_labels.get(current_stratum, f"Phase {current_stratum}")
            lines.extend(["", f"## {heading}", ""])
            if current_stratum > 0 and changes[current_stratum]:
                lines.extend([f"*Names that change here: {'; '.join(changes[current_stratum])}.*", ""])
            if rewrites[current_stratum]:
                lines.extend(["Claims that change here (all rejected):", "", *rewrites[current_stratum], ""])
            if undecided[current_stratum]:
                lines.extend(["Undecided here (equally early texts disagree):", "", *undecided[current_stratum], ""])
            if parallels[current_stratum]:
                lines.extend(["Older parallels (shared motifs walked back through the strata; borrowing is our inference):", "",
                              *parallels[current_stratum], ""])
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
    inferred = {
        (r["topic_id"], r["later_source_id"]): r
        for r in conn.execute("SELECT topic_id, later_source_id, figure_id, name FROM v_rejections_on_inferred_match")
    }
    undecided = {r["topic_id"] for r in conn.execute("SELECT topic_id FROM v_peer_conflicts")}

    def step(topic: str) -> int:
        return min((pos[k["node_id"]] for k in kept[topic] if k["node_id"]), default=0)

    order = sorted(set(rejected) | undecided, key=lambda x: (step(x), x))
    n_claims = sum(len(v) for v in rejected.values())
    lines = [
        "# Rejected Claims",
        "",
        f"{n_claims} rejected claims and {len(undecided)} undecided question{'' if len(undecided) == 1 else 's'}, in the order they come up in "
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
            match = inferred.get((t, r["later_source_id"]))
            if match:
                lines.append(
                    f"  - *Rests on an inferred match:* only holds if \"{match['name']}\" here are the same figures as "
                    f"[{match['figure_id']}](figures.md#{match['figure_id']})."
                )
    return "\n".join(lines) + "\n"


LINK_WORDS = {
    "primary": "earliest name",
    "translation": "same figure, another language",
    "other_name": "another name for the same figure",
    "same_role": "same role in a retold story",
    "inference": "**suspected match only, not stated by any source**",
}


def render_figures_md(conn: sqlite3.Connection) -> str:
    """Who's who: every figure by stable key, with the names it goes by in each source."""
    rows = conn.execute(
        """SELECT f.id, f.role, n.name, n.link, n.checked, s.label, s.stratum
           FROM figures f JOIN figure_names n ON n.figure_id = f.id JOIN sources s ON s.id = n.source_id
           ORDER BY f.rowid, s.stratum, n.rowid"""
    ).fetchall()
    figures: Dict[str, dict] = {}
    for r in rows:
        fig = figures.setdefault(r["id"], {"role": r["role"], "names": {}})
        entry = fig["names"].setdefault((r["name"], r["link"]), [])
        entry.append(f"{short_source(r['label'])} ({r['stratum']}){'' if r['checked'] else '*'}".replace("*", "\\*"))
    lines = [
        "# Who's Who",
        "",
        "Names shift over time, so each figure has a fixed key based on its role. The key never changes; the names are "
        "listed under it with the sources that use them. A change of name alone is never treated as a contradiction.",
        "",
        "To search: `./askDb who Ea`. Numbers in brackets are strata. \\* = not yet checked against that source's translation.",
        "",
        "| Key | Role | Names, earliest first |",
        "|---|---|---|",
    ]
    for fid, fig in figures.items():
        names = " → ".join(dict.fromkeys(name for name, _ in fig["names"]))
        lines.append(f"| [{fid}](#{fid}) | {fig['role']} | {names} |")
    for fid, fig in figures.items():
        lines.extend(["", f'<a id="{fid}"></a>', "", f"## {fid}", "", f"{fig['role']}.", ""])
        for (name, link), e in fig["names"].items():
            lines.append(f"- **{name}**: {LINK_WORDS[link]}. {', '.join(e)}")
    return "\n".join(lines) + "\n"
