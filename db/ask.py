#!/usr/bin/env python3
"""Query solaris.db (`depends_on`, `root`, `active`, `is_human`, `is_hybrid`, `provides`, `requires`) directly from SQLite."""

from __future__ import annotations

import re
import sqlite3
import sys
from pathlib import Path
from typing import List, Tuple

import render
import seed
import texts

ROOT_DIR = Path(__file__).resolve().parent.parent
DB_PATH = ROOT_DIR / "solaris.db"


def parse_query(argv: List[str]) -> Tuple[str, Tuple[str, ...]]:
    if not argv:
        raise SystemExit(
            'Usage:\n'
            '  ./askDb "depends_on(enki, ?What)"\n'
            '  ./askDb "root(?X)"\n'
            '  ./askDb "before(?Earlier, humans)"  # what comes before a step, and how we know\n'
            '  ./askDb "active(great_oxidation)"\n'
            '  ./askDb "is_human(enki)"\n'
            '  ./askDb "is_hybrid(gilgamesh)"\n'
            '  ./askDb "is_earth_native(watchers)"\n'
            '  ./askDb "is_flood_lethal(watchers)"\n'
            '  ./askDb "oxidizes_on_earth(watchers)"\n'
            '  ./askDb "carries_water_world(humans)"\n'
            '  ./askDb who Ea                    # find a figure by any of its names\n'
            '  ./askDb trace genesis             # walk a text\'s motifs back to their earliest sources\n'
            '  ./askDb rejected flood            # search rejected claims for any word\n'
            '  ./askDb "could_have_built(?Who, kalambo_falls)"\n'
            '  ./askDb "created_by(?Who, beer)"\n'
            '  ./askDb inferences                # what the model adds beyond the texts, and which steps need it\n'
            '  ./askDb cleared                   # what looked like a contradiction but is not, and why\n'
            '  ./askDb undecided                 # later claims held open instead of rejected, and why\n'
            '  ./askDb dropped                   # what was set aside on purpose, and why\n'
            '  ./askDb text sheep_and_grain      # a step, or a source such as sheepAndGrain, beside the lines it rests on\n'
            '  ./askDb unsupported               # what our statements say that their texts do not\n'
            '  ./askDb needs O35                 # everything a step rests on, with the quote that shows it\n'
            '  ./askDb section 7                 # the steps under one numbered heading of the story\n'
            '  ./askDb fallen                    # steps left out because a claim they need was rejected\n'
            '  ./askDb "rejected(?Topic, ?LaterSource)"\n'
            '  ./askDb "claims(?Topic, ?Source)"\n'
            '  ./askDb "provides(?Node, atmospheric_o2)"\n'
            '  ./askDb "requires(humans, ?Fact)"'
        )
    joined = " ".join(argv).strip()
    m = re.fullmatch(r"([A-Za-z_][A-Za-z0-9_]*)\s*\((.*)\)\s*\.?", joined)
    if m:
        pred = m.group(1)
        raw_args = [a.strip().strip("'\"") for a in m.group(2).split(",") if a.strip()]
        return pred, tuple(raw_args)
    return argv[0], tuple(argv[1:])


def is_var(term: str) -> bool:
    return term.startswith("?") or term == "_"


def number_to_id(conn: sqlite3.Connection, term: str) -> str:
    """O31 -> that step's id, S12 -> that source's id; anything else unchanged."""
    m = re.fullmatch(r"([OS])(\d+)", term)
    row = m and conn.execute(f"SELECT id FROM {'nodes' if m[1] == 'O' else 'sources'} WHERE num = ?", (m[2],)).fetchone()
    return row["id"] if row else term


def main() -> int:
    seed.ensure_fresh_db(DB_PATH)
    pred, args = parse_query(sys.argv[1:])

    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    args = tuple(number_to_id(conn, a) for a in args)
    try:
        if pred == "depends_on" and len(args) == 2:
            clauses, params = [], []
            if not is_var(args[0]):
                clauses.append("v.node_id = ?")
                params.append(args[0])
            if not is_var(args[1]):
                clauses.append("v.depends_on_id = ?")
                params.append(args[1])
            where = f"WHERE {' AND '.join(clauses)}" if clauses else ""
            rows = conn.execute(
                f"""SELECT v.node_id, v.depends_on_id,
                           CASE WHEN d.node_id IS NOT NULL THEN 'direct FK row' ELSE 'transitive (v_depends_on)' END AS via
                    FROM v_depends_on v
                    LEFT JOIN dependencies d ON d.node_id = v.node_id AND d.depends_on_id = v.depends_on_id
                    {where}
                    ORDER BY v.node_id, v.depends_on_id""",
                params,
            ).fetchall()
            if not rows:
                print(f"FALSE: depends_on({', '.join(args)})")
                return 0
            print(f"TRUE ({len(rows)} match(es)) for depends_on({', '.join(args)}):")
            for r in rows:
                print(f"  • depends_on({r['node_id']}, {r['depends_on_id']})  [{r['via']}]")
            return 0

        if pred == "needs" and len(args) == 1:
            rows = conn.execute(
                """SELECT COALESCE('O' || n.num, 'C' || c.num) AS no, COALESCE(n.name, c.statement) AS what, d.basis, d.note, p.quote, s.label,
                          d.claim_num, d.source_id IN (SELECT source_id FROM source_texts) AS held
                   FROM dependencies d LEFT JOIN nodes n ON n.id = d.depends_on_id LEFT JOIN source_claims c ON c.num = d.claim_num
                   LEFT JOIN passages p ON p.id = d.passage_id LEFT JOIN sources s ON s.id = COALESCE(d.source_id, c.source_id)
                   WHERE d.node_id = ? AND d.kind = 'needs' ORDER BY c.num IS NOT NULL, n.num, c.num""", (args[0],)).fetchall()
            for r in rows:
                print(f"{r['no']} {r['what']}  [{r['label']}]")
                if not r["claim_num"]:
                    print(f"  WHY: {r['note']}")
                    print(f"  QUOTE: {r['quote']}" if r["quote"] else "  OUR INFERENCE" if r["basis"] == "inference" else "  NOT CHECKED: we do not hold this text")
            print(f"{len(rows)} thing(s) needed by {args[0]}.")
            return 0

        if pred == "fallen":
            for num, name, why in render.fallen_steps(conn):
                print(f"O{num} {name}\n  needs " + "\n  needs ".join(why))
            return 0

        if pred == "root" and len(args) == 1:
            rows = [r["node_id"] for r in conn.execute("SELECT node_id FROM v_roots") if is_var(args[0]) or r["node_id"] == args[0]]
            print(f"TRUE ({len(rows)} match(es)) for root({args[0]}):" if rows else f"FALSE: root({args[0]})")
            for r in rows:
                print(f"  • root({r})  [rests on nothing earlier]")
            return 0

        if pred == "before" and len(args) == 2:
            rows = [r for r in conn.execute(
                """SELECT b.earlier_id, b.later_id, d.kind, d.basis, d.note FROM v_before b
                   JOIN v_story e ON e.node_id = b.earlier_id JOIN v_story l ON l.node_id = b.later_id
                   LEFT JOIN dependencies d ON d.depends_on_id = b.earlier_id AND d.node_id = b.later_id
                   ORDER BY l.place, e.place""")
                if all(is_var(a) or a == v for a, v in zip(args, (r["earlier_id"], r["later_id"])))]
            print(f"TRUE ({len(rows)} match(es)) for before({', '.join(args)}):" if rows else f"FALSE: before({', '.join(args)})")
            for r in rows:
                how = f"{r['kind']}, by {r['basis']}: {r['note']}" if r["kind"] else "through steps in between"
                print(f"  • before({r['earlier_id']}, {r['later_id']})  [{how}]")
            return 0

        if pred == "active" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute("SELECT node_id AS id, phase FROM v_story ORDER BY place").fetchall()
                print(f"TRUE ({len(rows)} match(es)) for active({args[0]}):")
                for r in rows:
                    print(f"  • active({r['id']})  [{r['phase']}]")
                return 0
            row = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (args[0],)).fetchone()
            if row:
                print(f"TRUE: active({row['id']})  [{row['phase']}]")
            else:
                print(f"FALSE: active({args[0]})")
            return 0

        if pred == "is_human" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute("SELECT node_id FROM v_is_human ORDER BY node_id").fetchall()
                if not rows:
                    print(f"FALSE: is_human({args[0]})")
                    return 0
                print(f"TRUE ({len(rows)} match(es)) for is_human({args[0]}):")
                for r in rows:
                    print(f"  • is_human({r['node_id']})  [provides/inherits o2_adapted_humans]")
                return 0
            target = args[0]
            node = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (target,)).fetchone()
            if not node:
                print(f"FALSE: is_human({target})  [no such step]")
                return 0
            match = conn.execute("SELECT 1 FROM v_is_human WHERE node_id = ?", (target,)).fetchone()
            if match:
                print(f"TRUE: is_human({target})  [{node['phase']}; provides/inherits o2_adapted_humans]")
            else:
                print(f"FALSE: is_human({target})  [{node['phase']}; lacks o2_adapted_humans lineage]")
            return 0

        if pred == "is_hybrid" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute(
                    "SELECT v.node_id, s.phase FROM v_is_hybrid v JOIN v_story s ON s.node_id = v.node_id ORDER BY s.place"
                ).fetchall()
                if not rows:
                    print(f"FALSE: is_hybrid({args[0]})")
                    return 0
                print(f"TRUE ({len(rows)} match(es)) for is_hybrid({args[0]}):")
                for r in rows:
                    print(f"  • is_hybrid({r['node_id']})  [{r['phase']}; divine-human hybrid descending from divine_human_offspring and o2_adapted_humans]")
                return 0
            target = args[0]
            node = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (target,)).fetchone()
            if not node:
                print(f"FALSE: is_hybrid({target})  [no such step]")
                return 0
            match = conn.execute("SELECT 1 FROM v_is_hybrid WHERE node_id = ?", (target,)).fetchone()
            if match:
                print(f"TRUE: is_hybrid({target})  [{node['phase']}; divine-human hybrid descending from divine_human_offspring and o2_adapted_humans]")
            else:
                print(f"FALSE: is_hybrid({target})  [{node['phase']}; lacks divine_human_offspring lineage]")
            return 0

        if pred == "is_earth_native" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute(
                    "SELECT e.node_id, e.origin_regime FROM v_is_earth_native e JOIN v_story s ON s.node_id = e.node_id ORDER BY s.place"
                ).fetchall()
                if not rows:
                    print(f"FALSE: is_earth_native({args[0]})")
                    return 0
                print(f"TRUE ({len(rows)} match(es)) for is_earth_native({args[0]}):")
                for r in rows:
                    print(f"  • is_earth_native({r['node_id']})  [{r['origin_regime']}]")
                return 0
            target = args[0]
            node = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (target,)).fetchone()
            if not node:
                print(f"FALSE: is_earth_native({target})  [no such step]")
                return 0
            match = conn.execute(
                "SELECT origin_regime FROM v_is_earth_native WHERE node_id = ?", (target,)
            ).fetchone()
            if match:
                print(
                    f"TRUE: is_earth_native({target})  "
                    f"[{match['origin_regime']}; descends exclusively from primeval_ocean root]"
                )
            else:
                print(f"FALSE: is_earth_native({target})  [{node['phase']}; has non-Earth root or lacks primeval_ocean ancestry]")
            return 0

        if pred == "oxidizes_on_earth" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute("SELECT node_id, lineage FROM v_oxidizes_on_earth ORDER BY node_id").fetchall()
                if not rows:
                    print(f"FALSE: oxidizes_on_earth({args[0]})")
                    return 0
                print(f"TRUE ({len(rows)} match(es)) for oxidizes_on_earth({args[0]}):")
                for r in rows:
                    print(f"  • oxidizes_on_earth({r['node_id']})  [{r['lineage']}; oxidizes on post-GOE Earth outside sealed Dilmun]")
                return 0
            target = args[0]
            node = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (target,)).fetchone()
            if not node:
                print(f"FALSE: oxidizes_on_earth({target})  [no such step]")
                return 0
            match = conn.execute("SELECT lineage FROM v_oxidizes_on_earth WHERE node_id = ?", (target,)).fetchone()
            if match:
                print(
                    f"TRUE: oxidizes_on_earth({target})  "
                    f"[{node['phase']}; {match['lineage']}; can walk Earth, oxidizes outside sealed Dilmun]"
                )
            else:
                print(f"FALSE: oxidizes_on_earth({target})  [{node['phase']}; not a surface-oxidizing agent]")
            return 0

        if pred == "is_flood_lethal" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute("SELECT node_id FROM v_is_flood_lethal ORDER BY node_id").fetchall()
                if not rows:
                    print(f"FALSE: is_flood_lethal({args[0]})")
                    return 0
                print(f"TRUE ({len(rows)} match(es)) for is_flood_lethal({args[0]}):")
                for r in rows:
                    print(f"  • is_flood_lethal({r['node_id']})  [mortal O2-adapted terrestrial human lineage]")
                return 0
            target = args[0]
            node = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (target,)).fetchone()
            if not node:
                print(f"FALSE: is_flood_lethal({target})  [no such step]")
                return 0
            match = conn.execute("SELECT 1 FROM v_is_flood_lethal WHERE node_id = ?", (target,)).fetchone()
            if match:
                print(f"TRUE: is_flood_lethal({target})  [{node['phase']}; mortal O2-adapted terrestrial human lineage]")
            else:
                print(f"FALSE: is_flood_lethal({target})  [{node['phase']}; non-human / pre-GOE divine or Watcher lineage, not killed by the Flood]")
            return 0

        if pred == "carries_water_world" and len(args) == 1:
            if is_var(args[0]):
                rows = conn.execute("SELECT node_id FROM v_carries_water_world ORDER BY node_id").fetchall()
                if not rows:
                    print(f"FALSE: carries_water_world({args[0]})")
                    return 0
                print(f"TRUE ({len(rows)} match(es)) for carries_water_world({args[0]}):")
                for r in rows:
                    print(f"  • carries_water_world({r['node_id']})  [post-GOE O2-breathing agent built on aquatic substrate from primeval_ocean]")
                return 0
            target = args[0]
            node = conn.execute("SELECT node_id AS id, phase FROM v_story WHERE node_id = ?", (target,)).fetchone()
            if not node:
                print(f"FALSE: carries_water_world({target})  [no such step]")
                return 0
            match = conn.execute("SELECT 1 FROM v_carries_water_world WHERE node_id = ?", (target,)).fetchone()
            if match:
                print(f"TRUE: carries_water_world({target})  [{node['phase']}; post-GOE O2-breathing agent built on aquatic substrate from primeval_ocean]")
            else:
                print(f"FALSE: carries_water_world({target})  [{node['phase']}; not a post-GOE O2-breathing agent built on aquatic substrate]")
            return 0

        if pred == "trace" and args:
            wanted = " ".join(args)
            found = conn.execute(
                "SELECT id, label FROM sources WHERE id = ?1 COLLATE NOCASE OR label LIKE '%' || ?1 || '%' ORDER BY stratum, rowid",
                (wanted,),
            ).fetchall()
            traced = False
            for s in found:
                chains, shared = render.motif_trace(conn, s["id"])
                if not chains:
                    continue
                traced = True
                print(s["label"])
                for chain in chains:
                    print(f"\n  {chain['motif']}\n    {chain['detail']}")
                    for depth, step in chain["steps"].items():
                        for name, stratum, detail in step:
                            print(f"    {'   ' * (depth - 1)}<- {name} (Stratum {stratum}): {detail}")
                print("\n  Motifs shared with each earlier source:")
                for name, count in shared:
                    print(f"    {count}  {name}")
            if not traced:
                print(f"Nothing to trace for '{wanted}'.")
            return 0

        if pred == "who" and args:
            wanted = " ".join(args)
            figs = conn.execute(
                """SELECT id, role FROM figures f
                   WHERE id = ?1 COLLATE NOCASE
                      OR EXISTS (SELECT 1 FROM figure_names n WHERE n.figure_id = f.id AND (n.name = ?1 OR n.name LIKE ?1 || ' (%'))""",
                (wanted,),
            ).fetchall()
            if not figs:
                print(f"No figure is called '{wanted}'.")
                return 0
            for fig in figs:
                print(f"{fig['id']}: {fig['role']}")
                for r in conn.execute(
                    """SELECT n.name, n.link, n.checked, s.label FROM figure_names n JOIN sources s ON s.id = n.source_id
                       WHERE n.figure_id = ? ORDER BY s.stratum, n.rowid""",
                    (fig["id"],),
                ):
                    print(f"  {r['name']:<28} {r['link']:<12} {r['label']}{'' if r['checked'] else '  [unchecked]'}")
            return 0

        # `rejected flood` / `rejected book of giants`: plain-word search (the two-argument form needs parentheses).
        if pred == "created_by" and len(args) == 2:
            clauses, params = [], []
            if not is_var(args[0]):
                clauses.append("creator = ?")
                params.append(args[0])
            if not is_var(args[1]):
                clauses.append("thing = ?")
                params.append(args[1])
            where = f"WHERE {' AND '.join(clauses)}" if clauses else ""
            rows = conn.execute(
                f"SELECT DISTINCT creator, thing FROM v_created_by {where} ORDER BY thing, creator",
                params,
            ).fetchall()
            if not rows:
                print(f"FALSE: created_by({', '.join(args)})")
                return 0
            print(f"TRUE ({len(rows)} match(es)) for created_by({', '.join(args)}):")
            for r in rows:
                print(f"  • created_by({r['creator']}, {r['thing']})")
            return 0

        if pred == "could_have_built" and len(args) == 2:
            rows = [
                r for r in conn.execute("SELECT builder_id, site_id FROM v_possible_builders ORDER BY site_id, builder_id")
                if all(is_var(a) or a == v for a, v in zip(args, (r["builder_id"], r["site_id"])))
            ]
            if not rows:
                print(f"FALSE: could_have_built({', '.join(args)})")
                return 0
            print(f"TRUE ({len(rows)} match(es)) for could_have_built({', '.join(args)}):")
            for r in rows:
                print(f"  • could_have_built({r['builder_id']}, {r['site_id']})")
            return 0

        if pred == "text" and len(args) == 1:
            rows = conn.execute(
                "SELECT * FROM v_statements WHERE ref = ?1 OR source_id = ?1 ORDER BY kind, ref", (args[0],)).fetchall()
            rows = [r for r in rows if r["loaded"]]
            if not rows:
                print(f"No passages are stored for '{args[0]}'.")
                return 0
            for r in rows:
                print(f"{r['kind']} {r['ref']}\n  WE SAY: {r['statement']}")
                for p in conn.execute(
                    """SELECT p.*, s.label, t.url FROM v_statement_passages p JOIN sources s ON s.id = p.source_id
                       JOIN source_texts t ON t.source_id = p.source_id WHERE p.kind = ? AND p.ref = ?""",
                    (r["kind"], r["ref"]),
                ):
                    src = conn.execute("SELECT * FROM source_texts WHERE source_id = ?", (p["source_id"],)).fetchone()
                    full = [t for seg, lines, t in texts.local_copy(src) or [] if (seg, lines) == (p["segment"], p["lines"])]
                    place = ", ".join(x for x in (p["label"], p["segment"], p["lines"] if p["lines"].startswith("p.") else f"lines {p['lines']}") if x)
                    print(f"  TEXT ({place}; {p['url']}):\n    {' '.join(full) or p['quote']}")
                if r["gap"]:
                    print(f"  NOT IN THE TEXT: {r['gap']}")
                print()
            return 0

        if pred == "section":
            found = conn.execute("SELECT section, label FROM phases WHERE section = ?", (args[0] if args else None,)).fetchone()
            if not found:
                for r in conn.execute("SELECT section, label FROM phases WHERE section IS NOT NULL ORDER BY section"):
                    print(f"{r['section']}. {r['label']}")
                return 0 if not args else 1
            print(f"{found['section']}. {found['label']}")
            for r in conn.execute(
                """SELECT n.num, n.id, n.name FROM nodes n JOIN v_story s ON s.node_id = n.id
                   WHERE s.phase = ? AND n.id NOT IN (SELECT node_id FROM v_fallen_steps) ORDER BY s.place""", (found["label"],)):
                print(f"  O{r['num']} {r['id']}  {r['name']}")
            return 0

        if pred == "unsupported":
            for r in conn.execute("SELECT * FROM v_unsupported"):
                print(f"{r['kind']} {r['ref']}\n  We say: {r['statement']}\n  But:    {r['reason']}")
            waiting = conn.execute(
                "SELECT COUNT(*) FROM v_statements WHERE kind <> 'step' AND NOT loaded").fetchone()[0]
            print(f"\n{waiting} more claims and motifs rest on sources whose passages are not stored yet.")
            return 0

        if pred == "inferences":
            for r in conn.execute("SELECT * FROM node_inferences ORDER BY rowid"):
                print(f"{r['node_id']}  [{r['kind']}]\n  {r['statement']}")
            print("\nSteps that need an inferred fact:")
            for r in conn.execute("SELECT * FROM v_rests_on_inference ORDER BY fact_id, node_id"):
                print(f"  • {r['node_id']} needs {r['fact_id']}  [inferred at {r['inferred_at']}]")
            return 0

        if pred == "cleared":
            for r in conn.execute("SELECT * FROM cleared_conflicts ORDER BY decided_on, id"):
                print(f"{r['evidence']}  vs  {r['node_id']}  [decided by {r['decided_by']}, {r['decided_on']}]\n  {r['reason']}")
            for r in conn.execute(
                """SELECT k.*, c.num, c.statement, s.label FROM compatible_claims k JOIN source_claims c USING (source_id, topic_id)
                   JOIN sources s ON s.id = k.source_id ORDER BY c.num"""):
                print(f"C{r['num']} {r['label']}  [{r['topic_id']}; decided by {r['decided_by']}, {r['decided_on']}]\n  {r['statement']}\n  {r['reason']}")
            return 0

        if pred == "undecided":
            rows = conn.execute(
                """SELECT h.*, c.num, c.statement, t.description AS question, s.label, d.earlier_label, d.earlier_statement
                   FROM held_claims h JOIN source_claims c USING (source_id, topic_id) JOIN topics t ON t.id = h.topic_id
                   JOIN sources s ON s.id = h.source_id
                   JOIN v_defeats d ON d.later_source_id = h.source_id AND d.topic_id = h.topic_id ORDER BY c.num""").fetchall()
            for r in rows:
                print(f"{r['question']}  [{r['topic_id']}; decided by {r['decided_by']}, {r['decided_on']}]")
                print(f"  UNDECIDED  C{r['num']} {r['label']}\n             {r['statement']}\n             {r['reason']}")
                print(f"  STANDS     {r['earlier_label']}\n             {r['earlier_statement']}")
            peers = conn.execute("SELECT * FROM v_peer_conflicts").fetchall()
            for r in peers:
                print(f"{r['topic_id']}: equally early texts disagree\n  {r['label_a']}: {r['statement_a']}\n  {r['label_b']}: {r['statement_b']}")
            if not rows and not peers:
                print("Nothing is undecided.")
            return 0

        if pred == "dropped":
            words = " ".join(args).lower().split()
            rows = [
                r for r in conn.execute("SELECT * FROM set_aside ORDER BY decided_on, id")
                if all(w in f"{r['id']} {r['name']} {r['search_term']} {r['reason']}".lower() for w in words)
            ]
            if not rows:
                print("Nothing set aside matches.")
            for r in rows:
                print(f"{r['name']}  [{r['id']}; decided by {r['decided_by']}, {r['decided_on']}]\n  {r['reason']}")
                for num, text in render.set_aside_steps(conn, r["id"]):
                    print(f"  O{num} (kept): {text}")
            return 0

        if pred == "rejected" and args and (len(args) == 1 or "(" not in " ".join(sys.argv[1:])):
            words = " ".join(args).lower().split()
            rows = [
                r for r in conn.execute(
                    """SELECT r.*, t.description AS question
                       FROM v_rejected_claims r JOIN topics t ON t.id = r.topic_id
                       ORDER BY r.later_stratum, r.topic_id, r.later_source_id, r.earlier_source_id"""
                )
                if all(
                    w in " ".join(str(r[k]) for k in (
                        "question", "topic_id", "later_source_id", "later_label", "later_statement",
                        "earlier_source_id", "earlier_label", "earlier_statement",
                    )).lower()
                    for w in words
                )
            ]
            if not rows:
                print(f"No rejected claims match '{' '.join(words)}'.")
                return 0
            last = None
            for r in rows:
                if (r["topic_id"], r["later_source_id"]) != last:
                    last = (r["topic_id"], r["later_source_id"])
                    print(f"\n{r['question']}  [{r['topic_id']}]")
                    print(f"  REJECTED  {r['later_label']}\n            {r['later_statement']}")
                print(f"  KEPT      {r['earlier_label']}\n            {r['earlier_statement']}")
            return 0

        if pred == "rejected" and len(args) == 2:
            clauses, params = [], []
            if not is_var(args[0]):
                clauses.append("r.topic_id = ?")
                params.append(args[0])
            if not is_var(args[1]):
                clauses.append("r.later_source_id = ?")
                params.append(args[1])
            where = f"WHERE {' AND '.join(clauses)}" if clauses else ""
            rows = conn.execute(
                f"""SELECT r.topic_id, r.resolution_type, r.later_source_id, r.later_value,
                           r.earlier_source_id, r.earlier_value, r.defeated_by_node
                    FROM v_rejected_claims r
                    {where}
                    ORDER BY r.later_stratum, r.topic_id, r.later_source_id""",
                params,
            ).fetchall()
            if not rows:
                print(f"FALSE: rejected({', '.join(args)})")
                return 0
            print(f"TRUE ({len(rows)} match(es)) for rejected({', '.join(args)}):")
            for r in rows:
                print(
                    f"  • rejected({r['topic_id']}, {r['later_source_id']})  "
                    f"[{r['resolution_type']}: '{r['later_value']}' defeated by {r['earlier_source_id']} '{r['earlier_value']}']"
                )
            return 0

        if pred == "claims" and len(args) == 2:
            clauses, params = [], []
            if not is_var(args[0]):
                clauses.append("c.topic_id = ?")
                params.append(args[0])
            if not is_var(args[1]):
                clauses.append("c.source_id = ?")
                params.append(args[1])
            where = f"WHERE {' AND '.join(clauses)}" if clauses else ""
            rows = conn.execute(
                f"""SELECT c.topic_id, c.source_id, s.stratum, c.value, c.epistemic_status
                    FROM source_claims c
                    JOIN sources s ON s.id = c.source_id
                    {where}
                    ORDER BY c.topic_id, s.stratum, c.source_id""",
                params,
            ).fetchall()
            if not rows:
                print(f"FALSE: claims({', '.join(args)})")
                return 0
            print(f"TRUE ({len(rows)} match(es)) for claims({', '.join(args)}):")
            for r in rows:
                print(
                    f"  • claims({r['topic_id']}, {r['source_id']})  "
                    f"[stratum {r['stratum']}; {r['epistemic_status']}; value='{r['value']}']"
                )
            return 0

        if pred in ("provides", "requires") and len(args) == 2:
            table = "node_provides" if pred == "provides" else "node_requires"
            clauses, params = [], []
            if not is_var(args[0]):
                clauses.append("t.node_id = ?")
                params.append(args[0])
            if not is_var(args[1]):
                clauses.append("t.fact_id = ?")
                params.append(args[1])
            where = f"WHERE {' AND '.join(clauses)}" if clauses else ""
            rows = conn.execute(
                f"""SELECT t.node_id, t.fact_id, f.description
                    FROM {table} t
                    JOIN facts f ON f.id = t.fact_id
                    {where}
                    ORDER BY t.node_id, t.fact_id""",
                params,
            ).fetchall()
            if not rows:
                print(f"FALSE: {pred}({', '.join(args)})")
                return 0
            print(f"TRUE ({len(rows)} match(es)) for {pred}({', '.join(args)}):")
            for r in rows:
                print(f"  • {pred}({r['node_id']}, {r['fact_id']})  [{r['description']}]")
            return 0

        print(
            f"UNDEFINED: query '{pred}' is not defined yet "
            f"(currently populated strata: {populated_strata})."
        )
        return 0
    finally:
        conn.close()


if __name__ == "__main__":
    raise SystemExit(main())
