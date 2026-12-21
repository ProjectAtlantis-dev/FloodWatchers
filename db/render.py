#!/usr/bin/env python3
"""Render origins.md and origins_plain.md directly from solaris.db (`nodes` + `dependencies`)."""

from __future__ import annotations

import re
import sqlite3
from collections import defaultdict
from typing import Any, Dict, List, Optional, Set, Tuple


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
        "./runDb        # verify FK constraints/views & rebuild origins.md, origins_plain.md and origins_detailed.md",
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


def name_changes_by_phase(conn: sqlite3.Connection) -> Dict[str, List[Tuple[str, str]]]:
    """Aliases for figures and nouns per stratum, keyed by the heading over the first step that rests on the alias's source.

    Rows are (prior name, aliases). The prior name is always the earliest stratum's primary name.
    Stratum <= 0 aliases are keyed under ""."""
    starts = {r["source_id"]: r["phase"] for r in conn.execute(
        """SELECT d.source_id, s.phase, MIN(s.place) FROM dependencies d JOIN v_story s ON s.node_id = d.node_id
           WHERE d.kind = 'needs' AND d.node_id NOT IN (SELECT node_id FROM v_fallen_steps) GROUP BY d.source_id""")}
    changes: Dict[str, List[Tuple[str, str]]] = defaultdict(list)
    for table, name_table_sql, fk, page in (
        ("figures", "figure_names", "figure_id", "figures.md"),
        ("nouns", "noun_names", "noun_id", "nouns.md"),
    ):
        for item in conn.execute(f"SELECT id FROM {table} ORDER BY rowid").fetchall():
            main, seen = None, set()
            new: Dict[str, List[str]] = defaultdict(list)
            for r in conn.execute(
                f"""SELECT n.name, n.link, n.source_id, s.stratum FROM {name_table_sql} n JOIN sources s ON s.id = n.source_id
                   WHERE n.{fk} = ? ORDER BY s.stratum, n.link <> 'primary', n.rowid""",
                (item["id"],),
            ):
                if r["stratum"] > 0 and r["source_id"] not in starts:
                    continue
                if r["name"].lower() in seen:
                    continue
                seen.add(r["name"].lower())
                if main is None:
                    main = r["name"]
                else:
                    new["" if r["stratum"] <= 0 else starts[r["source_id"]]].append(r["name"])
            for phase, names in new.items():
                changes[phase].append((f"[{main}]({page}#{item['id']})", ", ".join(names)))
    return changes


def name_table(rows: List[Tuple[str, str]]) -> List[str]:
    return ["| Prior name | Alias |", "|---|---|", *(f"| {' | '.join(row)} |" for row in rows)]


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


def _term_pattern(term: str, allow_plural: bool) -> re.Pattern:
    """Whole-word regex; 1–2 letter terms (An, El, Ea) match case-sensitively to avoid English 'an'."""
    suffix = "(?:es|s)?" if allow_plural else ""
    flags = 0 if len(term) <= 2 else re.IGNORECASE
    return re.compile(rf"(?<![\w-])({re.escape(term)}{suffix})(?![\w-])", flags)  # not inside hyphenated names like Shu-Sin


def _build_ref_registry(
    conn: sqlite3.Connection,
    topo_order: List[str],
    raw_bodies: Dict[str, str],
) -> Tuple[Dict[str, Tuple[str, Optional[str], Optional[str]]], List[Tuple[str, str, str, Optional[str]]]]:
    """Build (alias_map, auto_terms) from ALL figures/figure_names + nouns/noun_terms/noun_names.

    - alias_map[lower_name_or_id] = (target_url, introduced_by_node_id, canonical_term_or_None)
    - auto_terms = [(term, ref_key, target_url, introduced_by_node_id)] sorted longest-first
      for automatic soft-linking on subsequent steps.
    """
    alias_map: Dict[str, Tuple[str, Optional[str], Optional[str]]] = {}
    auto: List[Tuple[str, str, str, Optional[str]]] = []
    seen_auto: Set[Tuple[str, str]] = set()

    fig_names: Dict[str, List[str]] = defaultdict(list)
    fig_nodes: Dict[str, Optional[str]] = {}
    for r in conn.execute(
        """SELECT f.id, f.node_id, fn.name FROM figures f
           JOIN figure_names fn ON fn.figure_id = f.id JOIN sources s ON s.id = fn.source_id
           ORDER BY f.rowid, s.stratum, fn.link <> 'primary', fn.rowid"""
    ):
        fig_nodes[r["id"]] = r["node_id"]
        if r["name"] not in fig_names[r["id"]]:
            fig_names[r["id"]].append(r["name"])

    for fid, names in fig_names.items():
        intro = fig_nodes[fid]
        if intro is None:
            for nid in topo_order:
                body = raw_bodies[nid]
                if any(_term_pattern(nm, False).search(body) for nm in names):
                    intro = nid
                    break
        url = f"figures.md#{fid}"
        alias_map.setdefault(fid.lower(), (url, intro, None))
        if fig_nodes[fid]:
            alias_map.setdefault(fig_nodes[fid].lower(), (url, intro, None))
        for nm in names:
            alias_map.setdefault(nm.lower(), (url, intro, nm))
            if (nm.lower(), f"fig:{fid}") not in seen_auto:
                seen_auto.add((nm.lower(), f"fig:{fid}"))
                auto.append((nm, f"fig:{fid}", url, intro))

    for r in conn.execute("SELECT id, introduced_by FROM nouns WHERE introduced_by NOT IN (SELECT node_id FROM v_fallen_steps) ORDER BY rowid"):
        alias_map.setdefault(r["id"].lower(), (f"nouns.md#{r['id']}", r["introduced_by"], None))
    for r in conn.execute(
        """SELECT term, noun_id, introduced_by FROM (
             SELECT nt.term AS term, nt.noun_id, nn.introduced_by, 0 AS prio, nt.rowid AS ord
             FROM noun_terms nt JOIN nouns nn ON nn.id = nt.noun_id
             WHERE nn.introduced_by NOT IN (SELECT node_id FROM v_fallen_steps)
             UNION ALL
             SELECT nm.name AS term, nm.noun_id, nn.introduced_by, 1 AS prio, nm.rowid AS ord
             FROM noun_names nm JOIN nouns nn ON nn.id = nm.noun_id
             WHERE nn.introduced_by NOT IN (SELECT node_id FROM v_fallen_steps)
           ) ORDER BY length(term) DESC, prio, ord"""
    ):
        url = f"nouns.md#{r['noun_id']}"
        alias_map.setdefault(r["term"].lower(), (url, r["introduced_by"], r["term"]))
        ref_key = f"noun:{r['noun_id']}"
        if (r["term"].lower(), ref_key) not in seen_auto:
            seen_auto.add((r["term"].lower(), ref_key))
            auto.append((r["term"], ref_key, url, r["introduced_by"]))

    auto.sort(key=lambda x: -len(x[0]))
    return alias_map, auto


def k_plural(key: str) -> bool:
    """Nouns may be plural; figure names may not."""
    return key.startswith("noun:")


def _mark_first_noun_uses(body: str, nid: str, auto: List[Tuple[str, str, str, Optional[str]]]) -> str:
    """In the step that introduces a noun or figure, template its bare mentions too, so they render colored like the rest."""
    terms = [(t, k) for t, k, _u, intro in auto if intro == nid]
    spans = []  # (start, end) of bare mentions, in the untemplated parts of the body
    at = 0
    for part in re.split(r"(\{[^{}]+\})", body):
        if not part.startswith("{"):
            for t, k in terms:
                for x in _term_pattern(t, k_plural(k)).finditer(part):
                    if t == "An" and re.match(r"\s+[a-z]", part[x.end():]):
                        continue  # the article 'An'
                    spans.append((at + x.start(), at + x.end()))
        at += len(part)
    kept: List[Tuple[int, int]] = []
    for a, b in sorted(spans, key=lambda s: (s[0], -s[1])):
        if not kept or a >= kept[-1][1]:
            kept.append((a, b))
    for a, b in reversed(kept):
        body = body[:a] + "{" + body[a:b] + "}" + body[b:]
    return body


def _render_step_refs(
    body: str,
    nid: str,
    alias_map: Dict[str, Tuple[str, Optional[str], Optional[str]]],
    introduced: Optional[Set[Tuple[str, str]]] = None,
) -> str:
    """Resolve explicit {Alias} template variables against figure/noun aliases into soft links.

    Only explicit {Alias} markers are converted to links, preventing false positives like 'An eagle'.
    Missing templates on subsequent usages are caught by find_untemplated_refs().
    """
    if introduced is None:
        introduced = set()  # names already shown; pass one set for the whole story so later aliases go green once

    def repl(m: re.Match) -> str:
        raw = m.group(1)
        key = raw.lower()
        hit = alias_map.get(key) or (alias_map.get(key[:-1]) if key.endswith("s") else None) or (alias_map.get(key[:-2]) if key.endswith("es") else None)
        if not hit:
            raise ValueError(f"Unknown template alias '{{{raw}}}' in step '{nid}'")
        url, _intro, canonical = hit
        if canonical and canonical[0].isupper() and not raw[0].isupper():
            raise ValueError(f"Proper noun/figure alias '{{{raw}}}' in step '{nid}' must be capitalized ('{canonical}')")
        # Colored where the viewer allows inline styles (VS Code preview); GitHub drops the style.
        # Green at the first use of each name (an alias too, such as Anuna), amber everywhere after.
        name = (url, (canonical or raw).lower())
        color = "#22c55e" if name not in introduced else "#f59e0b"
        introduced.add(name)
        return f'[<span style="color:{color}">{raw}</span>]({url})'

    return re.sub(r"\{([^{}]+)\}", repl, body)


def find_untemplated_refs(conn: sqlite3.Connection) -> List[Tuple[str, str, str]]:
    """Return [(node_id, term, ref_key)] for EVERY bare (untemplated) use of a registered noun/figure
    after its introducing step. Ignores English 'An <lowercase>' (e.g., 'An eagle') and single-quoted citations."""
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    causes = {r["node_id"]: " " + r["statement"] for r in conn.execute(
        "SELECT node_id, statement FROM node_inferences WHERE kind = 'mechanism'")}
    raw_bodies = {nid: f'{nodes_map[nid]["summary"].removeprefix("Model inference: ")}{causes.get(nid, "")}' for nid in tree["topo_order"]}
    _alias_map, auto = _build_ref_registry(conn, tree["topo_order"], raw_bodies)

    missing: List[Tuple[str, str, str]] = []
    for nid in tree["topo_order"]:
        body = raw_bodies[nid]
        stripped = re.sub(r"\{[^{}]+\}", " ", body)
        # Disambiguate English indefinite article 'An <lowercase>' (e.g., 'An eagle') from the sky god An.
        stripped = re.sub(r"\bAn(?=\s+[a-z])", " ", stripped)
        seen_in_step: Set[str] = set()
        for term, ref_key, _url, intro in auto:
            if intro == nid or ref_key in seen_in_step:
                continue
            if _term_pattern(term, allow_plural=ref_key.startswith("noun:")).search(stripped):
                missing.append((nid, term, ref_key))
                seen_in_step.add(ref_key)
    return missing


def step_sources(conn: sqlite3.Connection, node: sqlite3.Row) -> Dict[str, List[str]]:
    """{source: the places in it this step quotes}, for exactly the sources the step came from.

    Those are the texts it quotes, the texts its links and claims rest on, and for a physical or historical step with
    neither, the record it is filed under. A source with no places is one we cite without a quote. A step of our own has none."""
    out: Dict[str, List[str]] = {}
    for r in conn.execute(
        """SELECT p.source_id, p.segment, p.lines FROM node_passages l JOIN passages p ON p.id = l.passage_id
           WHERE l.node_id = ? ORDER BY p.rowid""", (node["id"],)
    ):
        lines = f"lines {r['lines']}" if r["lines"][:1].isdigit() else r["lines"]
        place = ", ".join(x for x in (r["segment"], lines) if x)
        places = out.setdefault(r["source_id"], [])
        if place and place not in places:
            places.append(place)
    for r in conn.execute(
        """SELECT d.source_id FROM dependencies d WHERE d.node_id = ?1 AND d.kind = 'needs' AND d.basis = 'source' AND d.source_id IS NOT NULL
           UNION SELECT c.source_id FROM dependencies d JOIN source_claims c ON c.num = d.claim_num WHERE d.node_id = ?1 ORDER BY 1""",
        (node["id"],),
    ):
        out.setdefault(r["source_id"], [])
    if not out and node["layer"] in ("observation", "history"):
        for r in conn.execute(
            """SELECT DISTINCT d.source_id FROM dependencies d JOIN sources s ON s.id = d.source_id
               WHERE d.node_id = ? AND d.kind = 'needs' AND (? = 'history' OR s.stratum <= -3) ORDER BY 1""", (node["id"], node["layer"])
        ):
            out[r["source_id"]] = []
    return out


def source_link(conn: sqlite3.Connection, source_id: str) -> str:
    """The text itself where it is online, otherwise its entry in sources.md."""
    r = conn.execute("SELECT s.label, t.url FROM sources s LEFT JOIN source_texts t ON t.source_id = s.id WHERE s.id = ?", (source_id,)).fetchone()
    web = re.match(r"https?://[^\s;]+", r["url"] or "")
    url = web.group(0).replace("(", "%28").replace(")", "%29") if web else "sources.md"
    return f"[{short_source(r['label'])}]({url})"


def render_origins_plain_md(conn: sqlite3.Connection) -> str:
    """The story as bare text: no links and no anchors."""
    return _render_story(conn, detailed=False)


def render_origins_detailed_md(conn: sqlite3.Connection) -> str:
    """The same story with every back reference: names, sources and quoted places, and the earlier steps each step needs."""
    return _render_story(conn, detailed=True)


def _render_story(conn: sqlite3.Connection, detailed: bool) -> str:
    """The story only. Rejected claims belong in rejected.md; which parts are our own is listed by `./askDb inferences`."""
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    changes = name_changes_by_phase(conn)
    undecided = undecided_by_phase(conn)

    # Causes we infer are told as part of the story, unlabelled; notes on order and on joining texts are not.
    causes = {r["node_id"]: " " + r["statement"] for r in conn.execute(
        "SELECT node_id, statement FROM node_inferences WHERE kind = 'mechanism'")}
    raw_bodies = {nid: f'{nodes_map[nid]["summary"].removeprefix("Model inference: ")}{causes.get(nid, "")}' for nid in tree["topo_order"]}
    tpl, auto = _build_ref_registry(conn, tree["topo_order"], raw_bodies)
    if not detailed:
        # The plain version lists only aliases its own text uses.
        used = re.sub(r"[{}]", "", " ".join(raw_bodies.values()))
        kept: Dict[str, List[Tuple[str, str]]] = defaultdict(list)
        for phase, rows in changes.items():
            for main, aliases in rows:
                names = [a for a in aliases.split(", ") if re.search(rf"\b{re.escape(a)}\b", used)]
                if names:
                    kept[phase].append((main, ", ".join(names)))
        changes = kept

    lines = [
        "# The Origin",
        "",
        ("See also: [Plain Version](origins_plain.md) · " if detailed else "See also: [Detailed Version](origins_detailed.md) · ") +
        "[Dependency Tree](origins.md) · [Who's Who](figures.md) · [Nouns](nouns.md) · [Human Breeding Results](breeding.md) · [Rejected Claims](rejected.md) · [Primary Sources](sources.md)",
        "",
        "This is the story of the origin as Sumer recorded it. Sumer and Egypt were the first to write such accounts down, each on its own. That does not mean the events happened there: both were passing on older stories, and the places named may be where the recorders set them. Only Sumer tells of the Flood, so we take it as local, not worldwide.",
        "",
        "Each step keeps its O number for good. Those numbers are names, not positions: read from top to bottom. The section numbers only count the sections in order, so they can change.",
    ]
    if changes[""]:
        lines.extend(["", *name_table(changes[""]), "",
                      "Later aliases are listed where they begin" + ("; see [figures.md](figures.md) and [nouns.md](nouns.md)." if detailed else ".")])
    sources = {nid: step_sources(conn, n) for nid, n in nodes_map.items()}
    place = {nid: i for i, nid in enumerate(tree["topo_order"])}
    section = {r["label"]: r["section"] for r in conn.execute("SELECT label, section FROM phases")}
    # The plain version closes the section holding the last breeding step with the breeding table.
    bred = {r[0] for r in conn.execute("SELECT node_id FROM breeding")}
    breeding_phase = None if detailed else next(
        (nodes_map[x]["phase"] for x in reversed(tree["topo_order"]) if x in bred), None)
    breeding_block = ["", "**Human Breeding Results**", "", *breeding_table(conn, nodes_map)]
    current = None
    shown: Set[Tuple[str, str]] = set()
    for nid in tree["topo_order"]:
        n = nodes_map[nid]
        if n["phase"] != current:
            if current is not None and current == breeding_phase:
                lines.extend(breeding_block)
            current = n["phase"]
            lines.extend(["", f"## {section[current]}. {current}", ""])
            if detailed:
                came_from = dict.fromkeys(s for x in tree["topo_order"] if nodes_map[x]["phase"] == current for s in sources[x])
                lines.extend(["**Sources:** " + (" · ".join(source_link(conn, s) for s in came_from) or "our own reading"), ""])
            if changes[current]:
                lines.extend([*name_table(changes[current]), ""])
            if undecided[current]:
                lines.extend(["Undecided here (equally early texts disagree):", "", *undecided[current], ""])
        body = f'{n["summary"].removeprefix("Model inference: ")}{causes.get(nid, "")}'
        body = _render_step_refs(_mark_first_noun_uses(body, nid, auto), nid, tpl, shown)
        lines.append(f'- **O{n["num"]}** <a id="{nid}"></a>{body}')
        if detailed:
            cited = [source_link(conn, s) + (f" {'; '.join(places)}" if places else " (no quote)") for s, places in sources[nid].items()]
            lines.append("  - *From:* " + (" · ".join(cited) or "our own reading"))
            needs = sorted({r[0] for r in conn.execute(
                "SELECT depends_on_id FROM dependencies WHERE node_id = ? AND kind = 'needs' AND depends_on_id IS NOT NULL", (nid,))} & set(place),
                key=place.get)
            if needs:
                lines.append("  - *Rests on:* " + ", ".join(f"[O{nodes_map[x]['num']}](#{x})" for x in needs))
    if current is not None and current == breeding_phase:
        lines.extend(breeding_block)
    text = "\n".join(lines) + "\n"
    if not detailed:
        head, see_also, story = text.partition("\n\nThis is the story")
        story = re.sub(r'<a id="[^"]*"></a>', "", re.sub(r"\[([^\]]+)\]\([^)\s]+\)", r"\1", story))
        text = head + see_also + story
    return text


def set_aside_steps(conn: sqlite3.Connection, set_aside_id: str) -> List[Tuple[int, str]]:
    """(number, text) of the steps kept in the database under one set-aside decision."""
    return [(r["num"], re.sub(r"[{}]", "", r["summary"])) for r in conn.execute(
        """SELECT n.num, n.summary FROM set_aside_steps k JOIN nodes n ON n.id = k.node_id
           JOIN v_story s ON s.node_id = n.id WHERE k.set_aside_id = ? ORDER BY s.place""", (set_aside_id,))]


def fallen_steps(conn: sqlite3.Connection) -> List[Tuple[int, str, List[str]]]:
    """(number, name, the rejected claims and fallen steps it needs)"""
    out = []
    aside = {r[0] for r in conn.execute("SELECT node_id FROM set_aside_steps")}
    for n in conn.execute("SELECT n.* FROM nodes n JOIN v_fallen_steps f ON f.node_id = n.id ORDER BY n.num").fetchall():
        if n["id"] in aside:
            continue
        why = [f"O{r['num']} ({'set aside' if r['id'] in aside else 'fell'})" for r in conn.execute(
            """SELECT p.num, p.id FROM dependencies d JOIN v_fallen_steps f ON f.node_id = d.depends_on_id JOIN nodes p ON p.id = f.node_id
               WHERE d.node_id = ? AND d.kind = 'needs' ORDER BY p.num""", (n["id"],))]
        why += [f"C{r['num']} (rejected: {r['statement'].rstrip('.')})" for r in conn.execute(
            """SELECT DISTINCT c.num, c.statement FROM dependencies d JOIN source_claims c ON c.num = d.claim_num
               JOIN v_rejected_claims r ON r.later_source_id = c.source_id AND r.topic_id = c.topic_id
               WHERE d.node_id = ? ORDER BY c.num""", (n["id"],))]
        out.append((n["num"], n["name"], why))
    return out


def short_source(label: str) -> str:
    """'Genesis, Exilic / Persian Synthesis (Stratum 4, ...)' -> 'Genesis'"""
    return re.split(r", (?!Enkidu)| \(", label, maxsplit=1)[0]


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
    held: Dict[str, list] = defaultdict(list)
    for r in conn.execute(
        """SELECT h.*, c.statement, s.label, s.stratum FROM held_claims h JOIN source_claims c USING (source_id, topic_id)
           JOIN sources s ON s.id = h.source_id ORDER BY h.topic_id, s.stratum, h.source_id"""
    ):
        held[r["topic_id"]].append(r)
    n_open = len(undecided | set(held))

    def step_node(topic: str) -> Tuple[int, str]:
        nodes = [(pos[k["node_id"]], k["node_id"]) for k in kept[topic] if k["node_id"] in pos]
        return min(nodes) if nodes else (0, "")

    order = sorted(set(rejected) | undecided | set(held), key=lambda x: (step_node(x)[0], x))
    n_claims = sum(len(v) for v in rejected.values())
    lines = [
        "# Rejected Claims",
        "",
        f"{n_claims} rejected claims and {n_open} undecided question{'' if n_open == 1 else 's'}, in the order they come up in "
        "[origins_plain.md](origins_plain.md).",
        "",
        "When two sources answer the same question differently, the earlier one is kept and the later one is rejected. "
        "Physical evidence also overrules a text. Early Dynastic Sumerian texts (Stratum -2) are older than the Stratum 0 ones and overrule them. "
        "Equally old texts that disagree stay undecided, and so do Egypt and Sumer, which grew up side by side. "
        "Omission is not a conflict: leaving something out never gets another text's claim rejected. A model inference never defeats a text. A claim that goes beyond the texts is allowed the first time something is mentioned, as long as nothing said up to that point conflicts with it. A later claim can also be held undecided by decision: "
        "the earlier one still stands in the story, but the later one is not counted as rejected.",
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
        lose = ", ".join([short_source(r["later_label"]) for r in rejected[t]]
                         + [f"{short_source(h['label'])} (undecided, not rejected)" for h in held[t]]) or "—"
        st, snid = step_node(t)
        step_cell = f"[O{step_num[snid]}](origins_detailed.md#{snid})" if st else "—"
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
            where = f", [step O{step_num[k['node_id']]}](origins_detailed.md#{k['node_id']})" if k["node_id"] in pos else ""
            lines.append(f"- **C{claim_num[k['source_id'], t]} {word}: {short_source(k['label'])}** (Stratum {k['stratum']}{where}). {k['statement']}")
        for h in held[t]:
            lines.append(
                f"- **C{claim_num[h['source_id'], t]} Undecided: {short_source(h['label'])}** "
                f"({source_date(h['label'], h['stratum'])}; held open by {'project owner' if h['decided_by'] == 'user' else 'Claude'}, "
                f"{h['decided_on']}). {h['statement']} *Why it is open:* {h['reason']}"
            )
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
        for r in aside:
            lines.append(f"- **{r['name']}** ({who[r['decided_by']]}, {r['decided_on']}). {r['reason']}")
            lines.extend(f"  - **O{num}** {text}" for num, text in set_aside_steps(conn, r["id"]))
    cleared = conn.execute("SELECT * FROM cleared_conflicts ORDER BY decided_on, id").fetchall()
    compatible = conn.execute(
        """SELECT k.*, c.num, c.statement, s.label FROM compatible_claims k JOIN source_claims c USING (source_id, topic_id)
           JOIN sources s ON s.id = k.source_id ORDER BY c.num""").fetchall()
    if cleared or compatible:
        lines.extend(["", "## Not contradictions", "", "Evidence that seemed to contradict the story, but does not.", ""])
        lines.extend(
            f'- <a id="{r["id"]}"></a>**{r["evidence"]}** ([step O{step_num[r["node_id"]]}]({"origins_detailed.md#" + r["node_id"] if r["node_id"] in pos else "#fallen"}), {r["decided_on"]}). {r["reason"]}'
            for r in cleared
        )
        lines.extend(f'- **C{r["num"]} {short_source(r["label"])}** ({r["decided_on"]}). {r["statement"]} {r["reason"]}' for r in compatible)
    return "\n".join(lines) + "\n"


LINK_WORDS = {
    "primary": "earliest name",
    "translation": "same figure, another language",
    "other_name": "another name for the same figure",
    "same_role": "same role in a retold story",
    "inference": "**suspected match only, not stated by any source**",
}


def render_figures_md(conn: sqlite3.Connection) -> str:
    """Who's who: every figure by stable key, with its lineage and the names it goes by in each source."""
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
    primary_name = {fid: next(iter(fig["names"]))[0] for fid, fig in figures.items()}
    parents_of: Dict[str, List[Tuple[str, str, str]]] = defaultdict(list)
    children_of: Dict[str, List[Tuple[str, str]]] = defaultdict(list)
    siblings_of: Dict[str, List[Tuple[str, str]]] = defaultdict(list)
    for r in conn.execute(
        """SELECT p.child_id, p.parent_id, p.note, s.label, s.stratum
           FROM figure_parents p JOIN sources s ON s.id = p.source_id
           ORDER BY p.rowid"""
    ):
        src = f"{short_source(r['label'])} ({r['stratum']})"
        parents_of[r["child_id"]].append((r["parent_id"], src, r["note"]))
        children_of[r["parent_id"]].append((r["child_id"], src))
    for r in conn.execute(
        """SELECT sb.figure_a, sb.figure_b, s.label, s.stratum
           FROM figure_siblings sb JOIN sources s ON s.id = sb.source_id
           ORDER BY sb.rowid"""
    ):
        src = f"{short_source(r['label'])} ({r['stratum']})"
        siblings_of[r["figure_a"]].append((r["figure_b"], src))
        siblings_of[r["figure_b"]].append((r["figure_a"], src))
    lines = [
        "# Who's Who",
        "",
        "Names shift over time, so each figure has a fixed key based on its role. The key never changes; the names are "
        "listed under it with the sources that use them. A change of name alone is never treated as a contradiction.",
        "",
        "To search: `./askDb who Ea`. Numbers in brackets are strata. \\* = not yet checked against that source's translation.",
        "",
        "| Key | Role | Parents | Names, earliest first |",
        "|---|---|---|---|",
    ]
    for fid, fig in figures.items():
        names = " → ".join(dict.fromkeys(name for name, _ in fig["names"]))
        p_ids = list(dict.fromkeys(pid for pid, _, _ in parents_of[fid]))
        p_str = ", ".join(f"[{primary_name[pid]}](#{pid})" for pid in p_ids) if p_ids else "—"
        lines.append(f"| [{fid}](#{fid}) | {fig['role']} | {p_str} | {names} |")
    for fid, fig in figures.items():
        lines.extend(["", f'<a id="{fid}"></a>', "", f"## {fid}", "", f"{fig['role']}.", ""])
        if parents_of[fid]:
            p_links = ", ".join(
                f"[{primary_name[pid]}](#{pid}) ({src})" for pid, src, _ in parents_of[fid]
            )
            lines.append(f"- **Parents:** {p_links}")
        if children_of[fid]:
            c_ids = list(dict.fromkeys(cid for cid, _ in children_of[fid]))
            c_links = ", ".join(f"[{primary_name[cid]}](#{cid})" for cid in c_ids)
            lines.append(f"- **Children:** {c_links}")
        if siblings_of[fid]:
            s_links = ", ".join(
                f"[{primary_name[sid]}](#{sid}) ({src})" for sid, src in siblings_of[fid]
            )
            lines.append(f"- **Siblings:** {s_links}")
        for (name, link), e in fig["names"].items():
            lines.append(f"- **{name}**: {LINK_WORDS[link]}. {', '.join(e)}")
    return "\n".join(lines) + "\n"


def render_breeding_md(conn: sqlite3.Connection) -> str:
    """The breeder's table: how each kind of human came about, and what came out."""
    nodes_map = compute_walked_tree(conn)["nodes"]
    lines = [
        "# Human Breeding Results",
        "",
        "See also: [Plain Version](origins_plain.md) · [Detailed Version](origins_detailed.md) · [Nouns](nouns.md) · [Primary Sources](sources.md)",
        "",
        *breeding_table(conn, nodes_map),
    ]
    return "\n".join(lines) + "\n"


def breeding_table(conn: sqlite3.Connection, nodes_map: Dict[str, Any]) -> List[str]:
    """The breeding rows as a markdown table, each linked to its step in the detailed version."""
    return [
        "| # | Seed | Womb | Offspring | Fertile | Offspring Status | Step |",
        "|---|---|---|---|---|---|---|",
        *[f"| B{r['num']} | {r['seed']} | {r['womb']} | {r['offspring']} | {r['fertile']} | {r['condition']} | [O{nodes_map[r['node_id']]['num']}](origins_detailed.md#{r['node_id']}) |"
          for r in conn.execute("SELECT * FROM breeding ORDER BY num")],
    ]


def render_nouns_md(conn: sqlite3.Connection) -> str:
    """Registry of story nouns (places, creatures, things, institutions, events), ordered by first appearance."""
    tree = compute_walked_tree(conn)
    nodes_map = tree["nodes"]
    causes = {r["node_id"]: " " + r["statement"] for r in conn.execute(
        "SELECT node_id, statement FROM node_inferences WHERE kind = 'mechanism'")}

    noun_rows = conn.execute(
        """SELECT nn.id, nn.label, nn.kind, nn.introduced_by, nn.fact_id, nn.description, n.num AS intro_num, s.place
           FROM nouns nn JOIN nodes n ON n.id = nn.introduced_by JOIN v_story s ON s.node_id = nn.introduced_by
           ORDER BY s.place, nn.rowid"""
    ).fetchall()
    noun_rows = [nn for nn in noun_rows if nn["introduced_by"] in nodes_map]  # its step may have left the story
    terms_by_noun: Dict[str, List[str]] = defaultdict(list)
    for r in conn.execute("SELECT noun_id, term FROM noun_terms ORDER BY rowid"):
        terms_by_noun[r["noun_id"]].append(r["term"])

    # Find every subsequent active step using each noun.
    uses_by_noun: Dict[str, List[Tuple[int, str]]] = defaultdict(list)
    for nid in tree["topo_order"]:
        n = nodes_map[nid]
        body = f'{n["summary"].removeprefix("Model inference: ")}{causes.get(nid, "")}'
        for nn in noun_rows:
            if nid == nn["introduced_by"]:
                continue
            if any(re.search(rf"(?i)\b{re.escape(t)}(?:es|s)?\b", body) for t in terms_by_noun[nn["id"]]):
                uses_by_noun[nn["id"]].append((n["num"], nid))

    lines = [
        "# Story Nouns",
        "",
        "Registry of recurring places, creatures, things, and institutions in [origins_plain.md](origins_plain.md). "
        "Each noun is introduced once and linked back here on subsequent usages; `v_early_noun_uses` prevents any step "
        "from using a registered noun before its introducing step.",
        "",
        "| Key | Kind | Terms | Introduced at | Subsequent uses |",
        "|---|---|---|---|---|",
    ]
    for nn in noun_rows:
        nid = nn["id"]
        terms = ", ".join(terms_by_noun[nid])
        intro = f"[O{nn['intro_num']}](origins_detailed.md#{nn['introduced_by']})"
        uses = ", ".join(f"[O{num}](origins_detailed.md#{uid})" for num, uid in uses_by_noun[nid]) or "—"
        lines.append(f"| [{nid}](#{nid}) | {nn['kind']} | {terms} | {intro} | {uses} |")

    for nn in noun_rows:
        nid = nn["id"]
        intro_node = nodes_map[nn["introduced_by"]]
        lines.extend([
            "", f'<a id="{nid}"></a>', "", f"## {nn['label']} (`{nid}`)", "",
            nn["description"], "",
            f"- **Kind:** {nn['kind']}",
            f"- **Terms:** {', '.join(terms_by_noun[nid])}",
            f"- **Introduced at:** [O{nn['intro_num']}](origins_detailed.md#{nn['introduced_by']}) — {intro_node['name']}",
        ])
        if nn["fact_id"]:
            lines.append(f"- **Tracked fact:** `{nn['fact_id']}`")
        if uses_by_noun[nid]:
            used = ", ".join(f"[O{num}](origins_detailed.md#{uid})" for num, uid in uses_by_noun[nid])
            lines.append(f"- **Subsequent uses:** {used}")
    return "\n".join(lines) + "\n"
