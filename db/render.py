#!/usr/bin/env python3
"""Render origins.md and origins_plain.md directly from solaris.db (`nodes` + `dependencies`)."""

from __future__ import annotations

import re
import sqlite3
from collections import defaultdict
from typing import Dict, List, Set, Tuple


def compute_walked_tree(conn: sqlite3.Connection) -> dict:
    nodes_map = {r["id"]: r for r in conn.execute(
        "SELECT n.*, s.phase FROM nodes n JOIN v_story s ON s.node_id = n.id "
        "WHERE n.id NOT IN (SELECT node_id FROM v_fallen_steps) ORDER BY s.place")}
    node_ids: Set[str] = set(nodes_map.keys())

    closure: Set[Tuple[str, str]] = {
        (r["node_id"], r["depends_on_id"]) for r in conn.execute("SELECT node_id, depends_on_id FROM v_depends_on") if r["node_id"] in node_ids
    }
    cycles = [u for (u, v) in closure if u == v]
    assert not cycles, f"Cycle detected: {cycles}"

    # Pure SQL Hasse transitive reduction read directly from v_hasse_edges
    hasse_edges: List[Tuple[str, str]] = [
        (r["parent_id"], r["child_id"])
        for r in conn.execute("SELECT parent_id, child_id FROM v_hasse_edges") if r["child_id"] in node_ids
    ]
    parents: Dict[str, List[str]] = {n: [] for n in node_ids}
    for p, c in hasse_edges:
        parents[c].append(p)

    order_idx = {nid: i for i, nid in enumerate(nodes_map.keys())}

    topo_order: List[str] = list(nodes_map)  # v_story gives the order; nothing is sorted here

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
        lines.append(f"{pref}{branch}O{n['num']} [{n['layer']}] {n['name']} (`{nid}`)")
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
    human_set &= set(tree["nodes"])
    human_ids = [nid for nid in tree["topo_order"] if nid in human_set]
    non_human_ids = [nid for nid in tree["topo_order"] if nid not in human_set]
    human_line = (
        "- **Human classification (`v_is_human`):** "
        f"`TRUE`: {', '.join(f'`{h}`' for h in human_ids)} | "
        f"`FALSE`: {', '.join(f'`{n}`' for n in non_human_ids)}"
    )

    lines = [
        "# The Origin (SQLite Dependency Tree)",
        "",
        f"Walked directly from [solaris.db](solaris.db) (`{len(tree['nodes'])}` nodes, `{n_deps}` direct FK dependencies, `{len(tree['closure'])}` transitive links, `{len(tree['hasse_edges'])}` Hasse edges).",
        "",
        "```sh",
        "./runDb        # verify FK constraints/views & rebuild origins.md / origins_plain.md",
        "./viewDb tree  # print walked dependency tree & audit",
        "./askDb ...    # query `depends_on`, `is_human`, `root`, `active`",
        "```",
        "",
        "```text",
        *format_walked_tree_lines(tree),
        "```",
        "",
        "- **Roots:** " + ", ".join(f"`{r}`" for r in tree["roots"]),
        f"- **Cycles:** `{len(tree['cycles'])}`",
        human_line,
    ]
    return "\n".join(lines) + "\n"


def name_changes_by_phase(conn: sqlite3.Connection) -> Dict[str, List[Tuple[str, str, str]]]:
    """New names for already-known figures, keyed by the heading over the first step that rests on the name's source.

    Rows are (earliest name, new names, how they match). The story is told in the names of the earliest texts
    (Stratum <= 0), so those are keyed under "". A source no step rests on must add no new name."""
    starts = {r["source_id"]: r["phase"] for r in conn.execute(
        """SELECT d.source_id, s.phase, MIN(s.place) FROM dependencies d JOIN v_story s ON s.node_id = d.node_id
           WHERE d.kind = 'needs' GROUP BY d.source_id""")}
    match = {"same_role": "same role", "inference": "suspected match"}
    changes: Dict[str, List[Tuple[str, str, str]]] = defaultdict(list)
    for fig in conn.execute("SELECT id FROM figures ORDER BY rowid").fetchall():
        main, seen = None, set()
        new: Dict[Tuple[str, str], List[str]] = defaultdict(list)
        for r in conn.execute(
            """SELECT n.name, n.link, n.source_id, s.stratum FROM figure_names n JOIN sources s ON s.id = n.source_id
               LEFT JOIN (SELECT d.source_id, MIN(v.place) AS place FROM dependencies d JOIN v_story v ON v.node_id = d.node_id
                          WHERE d.kind = 'needs' GROUP BY d.source_id) f ON f.source_id = n.source_id
               WHERE n.figure_id = ? ORDER BY MAX(s.stratum, 0) > 0, CASE WHEN s.stratum <= 0 THEN s.stratum END,
                        CASE WHEN s.stratum > 0 THEN IFNULL(f.place, 1e9) END, n.link <> 'primary', n.rowid""",
            (fig["id"],),
        ):
            if r["name"].lower() in seen:
                continue
            seen.add(r["name"].lower())
            if main is None:
                main = r["name"]
            else:
                new[("" if r["stratum"] <= 0 else starts[r["source_id"]], match.get(r["link"], "same figure"))].append(r["name"])
        for (phase, how), names in new.items():
            changes[phase].append((f"[{main}](figures.md#{fig['id']})", ", ".join(names), how))
    return changes


def name_table(rows: List[Tuple[str, str, str]], new_heading: str) -> List[str]:
    return [f"| Earliest name | {new_heading} | Match |", "|---|---|---|", *(f"| {' | '.join(row)} |" for row in rows)]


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


def undecided_by_phase(conn: sqlite3.Connection) -> Dict[str, List[str]]:
    """One line per question on which equally early texts disagree, keyed by the heading over the step it concerns."""
    questions: Dict[Tuple[str, str, str], Dict[str, str]] = {}
    for r in conn.execute(
        """SELECT p.*, t.description AS question, n.phase
           FROM v_peer_conflicts p JOIN topics t ON t.id = p.topic_id JOIN v_story n ON n.node_id = p.node_a
           ORDER BY t.rowid, p.source_a, p.source_b"""
    ):
        answers = questions.setdefault((r["phase"], r["topic_id"], r["question"]), {})
        for side in ("a", "b"):
            answers[r[f"source_{side}"]] = f"{r[f'statement_{side}'].rstrip('.')} ({short_source(r[f'label_{side}'])})"
    lines: Dict[str, List[str]] = defaultdict(list)
    for (phase, topic, question), answers in questions.items():
        lines[phase].append(f"- [{question}](rejected.md#{topic}) {'; or '.join(answers.values())}.")
    return lines


def render_origins_plain_md(conn: sqlite3.Connection) -> str:
    """The story only. Rejected claims belong in rejected.md; which parts are our own is listed by `./askDb inferences`."""
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    starts: Dict[str, str] = {}
    for nid, n in nodes_map.items():
        starts.setdefault(n["phase"], nid)
    contested = {r[0] for r in conn.execute("SELECT topic_id FROM v_rejected_claims UNION SELECT topic_id FROM v_peer_conflicts")}
    needs: Dict[str, List[str]] = defaultdict(list)
    for r in conn.execute(
        """SELECT d.node_id, n.num AS step, n.id AS step_id, c.num AS claim, c.topic_id
           FROM dependencies d LEFT JOIN nodes n ON n.id = d.depends_on_id LEFT JOIN source_claims c ON c.num = d.claim_num
           WHERE d.kind = 'needs' ORDER BY c.num IS NOT NULL, n.num, c.num"""
    ):
        if r["step"]:
            needs[r["node_id"]].append(f"[O{r['step']}](#{r['step_id']})")
        else:
            needs[r["node_id"]].append(f"[C{r['claim']}](rejected.md#{r['topic_id']})" if r["topic_id"] in contested else f"C{r['claim']}")
    changes = name_changes_by_phase(conn)
    undecided = undecided_by_phase(conn)

    # Causes we infer are told as part of the story, unlabelled; notes on order and on joining texts are not.
    causes = {r["node_id"]: " " + r["statement"] for r in conn.execute(
        "SELECT node_id, statement FROM node_inferences WHERE kind = 'mechanism'")}

    headings = list(dict.fromkeys(n["phase"] for n in nodes_map.values()))
    toc = " · ".join(f"[{h}](#from-{starts[h]})" for h in headings)
    lines = [
        "# The Origin",
        "",
        "See also: [Dependency Tree](origins.md) · [Who's Who](figures.md) · [Rejected Claims](rejected.md) · [Primary Sources](sources.md)",
        "",
        "Each step keeps its O number for good. The numbers are names, not positions: read from top to bottom. *Needs* lists the steps (O) and "
        "claims (C) it rests on; `./askDb needs O35` shows the quotes.",
        "",
        f"Jump to: {toc}",
    ]
    if changes[""]:
        lines.extend(["", *name_table(changes[""], "Also called"), "",
                      "Later name changes are listed where they begin; see [figures.md](figures.md)."])
    current = None
    for nid in tree["topo_order"]:
        n = nodes_map[nid]
        if n["phase"] != current:
            current = n["phase"]
            lines.extend(["", f'<a id="from-{nid}"></a>', "", f"## {current}", ""])
            if changes[current]:
                lines.extend([*name_table(changes[current], "New name here"), ""])
            if undecided[current]:
                lines.extend(["Undecided here (equally early texts disagree):", "", *undecided[current], ""])
        lines.append(f'- **O{n["num"]}** <a id="{nid}"></a>{n["summary"].removeprefix("Model inference: ")}{causes.get(nid, "")}'
                     + (f"<br>*Needs {', '.join(needs[nid])}*" if needs[nid] else ""))
    return "\n".join(lines) + "\n"


def fallen_steps(conn: sqlite3.Connection) -> List[Tuple[int, str, List[str]]]:
    """(number, name, the rejected claims and fallen steps it needs)"""
    out = []
    for n in conn.execute("SELECT n.* FROM nodes n JOIN v_fallen_steps f ON f.node_id = n.id ORDER BY n.num").fetchall():
        why = [f"O{r[0]} (fell)" for r in conn.execute(
            """SELECT p.num FROM dependencies d JOIN v_fallen_steps f ON f.node_id = d.depends_on_id JOIN nodes p ON p.id = f.node_id
               WHERE d.node_id = ? AND d.kind = 'needs' ORDER BY p.num""", (n["id"],))]
        why += [f"C{r['num']} (rejected: {r['statement'].rstrip('.')})" for r in conn.execute(
            """SELECT DISTINCT c.num, c.statement FROM dependencies d JOIN source_claims c ON c.num = d.claim_num
               JOIN v_rejected_claims r ON r.later_source_id = c.source_id AND r.topic_id = c.topic_id
               WHERE d.node_id = ? ORDER BY c.num""", (n["id"],))]
        out.append((n["num"], n["name"], why))
    return out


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
    step_num = {r["id"]: r["num"] for r in conn.execute("SELECT id, num FROM nodes")}
    source_num = {r["id"]: r["num"] for r in conn.execute("SELECT id, num FROM sources")}
    claim_num = {(r["source_id"], r["topic_id"]): r["num"] for r in conn.execute("SELECT source_id, topic_id, num FROM source_claims")}
    topics = {r["id"]: r["description"] for r in conn.execute("SELECT id, description FROM topics")}
    readings = {r["id"]: r["reading"] for r in conn.execute("SELECT id, reading FROM topics WHERE reading IS NOT NULL")}
    kept: Dict[str, list] = defaultdict(list)
    for r in conn.execute(
        """SELECT a.topic_id, a.source_id, a.stratum, a.value, a.node_id, a.statement, s.label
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

    def step_node(topic: str) -> Tuple[int, str]:
        nodes = [(pos[k["node_id"]], k["node_id"]) for k in kept[topic] if k["node_id"] in pos]
        return min(nodes) if nodes else (0, "")

    order = sorted(set(rejected) | undecided, key=lambda x: (step_node(x)[0], x))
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
        "O numbers are steps, C numbers are claims and S numbers are sources. They are permanent: a claim keeps its number even if it "
        "stops being kept or rejected.",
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
        st, snid = step_node(t)
        step_cell = f"[O{step_num[snid]}](origins_plain.md#{snid})" if st else "—"
        lines.append(f"| [{topics[t]}](#{t}) | {step_cell} | {keep} | {lose} |")

    by_source: Dict[Tuple[int, str, str], List[str]] = defaultdict(list)
    for t in order:
        for r in rejected[t]:
            by_source[(r["later_stratum"], r["later_label"], r["later_source_id"])].append(t)
    lines.extend(["", "## Find by rejected source", "", "| No. | Source | Date | Rejected on |", "|---|---|---|---|"])
    for (stratum, label, sid), ts in sorted(by_source.items()):
        links = "<br>".join(f"[{topics[t]}](#{t})" for t in ts)
        lines.append(f"| S{source_num[sid]} | {short_source(label)} | {source_date(label, stratum)} | {links} |")

    lines.extend(["", "## Details"])
    for t in order:
        lines.extend(["", f'<a id="{t}"></a>', "", f"### {topics[t]}", ""])
        if t in readings and t not in undecided:
            lines.extend([f"{readings[t]}. *(Our reading of the kept texts together.)*", ""])
        for k in kept[t]:
            word = "Undecided" if t in undecided else "Kept"
            where = f", [step O{step_num[k['node_id']]}](origins_plain.md#{k['node_id']})" if k["node_id"] in pos else ""
            lines.append(f"- **C{claim_num[k['source_id'], t]} {word}: {short_source(k['label'])}** (Stratum {k['stratum']}{where}). {k['statement']}")
        for r in rejected[t]:
            why = "physical evidence" if r["resolution_type"] == "physical_defeat" else "later source"
            lines.append(
                f"- **C{claim_num[r['later_source_id'], t]} Rejected: {short_source(r['later_label'])}** "
                f"({source_date(r['later_label'], r['later_stratum'])}; {why}). {r['later_statement']}"
            )
            match = inferred.get((t, r["later_source_id"]))
            if match:
                lines.append(
                    f"  - *Rests on an inferred match:* only holds if \"{match['name']}\" here are the same figures as "
                    f"[{match['figure_id']}](figures.md#{match['figure_id']})."
                )
    fallen = fallen_steps(conn)
    if fallen:
        lines.extend(["", '<a id="fallen"></a>', "", "## Steps that fell", "",
                      "Left out of the story because they need a claim that was rejected, or need a step that fell.", ""])
        lines.extend(f"- **O{num}** {name}. Needs {', '.join(why)}." for num, name, why in fallen)
    aside = conn.execute("SELECT * FROM set_aside ORDER BY decided_on, id").fetchall()
    if aside:
        lines.extend(["", "## Set aside", "", "Left out by decision, not defeated by an earlier source.", ""])
        who = {"user": "project owner", "model": "Claude"}
        lines.extend(f"- **{r['name']}** ({who[r['decided_by']]}, {r['decided_on']}). {r['reason']}" for r in aside)
    cleared = conn.execute("SELECT * FROM cleared_conflicts ORDER BY decided_on, id").fetchall()
    if cleared:
        lines.extend(["", "## Not contradictions", "", "Evidence that seemed to contradict the story, but does not.", ""])
        lines.extend(
            f'- <a id="{r["id"]}"></a>**{r["evidence"]}** ([step O{step_num[r["node_id"]]}]({"origins_plain.md#" + r["node_id"] if r["node_id"] in pos else "#fallen"}), {r["decided_on"]}). {r["reason"]}'
            for r in cleared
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
