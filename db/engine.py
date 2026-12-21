#!/usr/bin/env python3
"""Generic SolarIs SQLite FK/Invariant Verifier & Markdown Builder."""

from __future__ import annotations

import argparse
import re
import sqlite3
from pathlib import Path

import keys
import render
import seed
import test_claims
import texts

ROOT_DIR = Path(__file__).resolve().parent.parent
DB_PATH = ROOT_DIR / "solaris.db"


def number_sources_md(conn: sqlite3.Connection, text: str) -> str:
    """sources.md is written by hand; only the permanent number in front of each entry's id is filled in here."""
    nums = {r["id"]: r["num"] for r in conn.execute("SELECT id, num FROM sources")}
    return re.sub(r"(?m)^(- \*\*.*?— )(?:`S\d+` )?`(\w+)`",
                  lambda m: f"{m[1]}`S{nums[m[2]]}` `{m[2]}`" if m[2] in nums else m[0], text)


def verify_sqlite(conn: sqlite3.Connection) -> dict:
    assert not conn.execute("PRAGMA foreign_key_check").fetchall(), "Foreign key check failed!"

    # Order comes only from links between steps: no loops, and no two steps that could be swapped.
    loops = [r["earlier_id"] for r in conn.execute("SELECT earlier_id FROM v_before WHERE earlier_id = later_id")]
    assert not loops, f"Steps told before themselves: {loops}"
    unlinked = [tuple(r) for r in conn.execute(
        """SELECT a.node_id, b.node_id FROM v_story a JOIN v_story b ON a.place = b.place AND a.node_id < b.node_id""")]
    assert not unlinked, f"Nothing says which of these steps comes first (add a dependency): {unlinked}"
    roots = [r["node_id"] for r in conn.execute("SELECT node_id FROM v_roots")]
    first = conn.execute("SELECT node_id FROM v_story WHERE place = 1").fetchone()["node_id"]
    assert roots == [first], f"Only the first step may rest on nothing: {roots}"
    unheaded = [r["node_id"] for r in conn.execute("SELECT node_id FROM v_story WHERE phase IS NULL")]
    assert not unheaded, f"Steps before the first heading: {unheaded}"
    undated = [tuple(r) for r in conn.execute(
        """SELECT node_id, depends_on_id FROM dependencies WHERE basis = 'date'
           AND (node_id NOT IN (SELECT node_id FROM node_dates) OR depends_on_id NOT IN (SELECT node_id FROM node_dates))""")]
    assert not undated, f"Ordered by date, but a date is missing: {undated}"

    unsatisfied = conn.execute("SELECT node_id, fact_id FROM v_unsatisfied_requirements").fetchall()
    assert not unsatisfied, f"Unsatisfied causal requirements: {[tuple(r) for r in unsatisfied]}"

    idle = [tuple(r) for r in conn.execute(
        """SELECT source_id, topic_id FROM held_claims h WHERE NOT EXISTS
           (SELECT 1 FROM v_defeats d WHERE d.later_source_id = h.source_id AND d.topic_id = h.topic_id)""")]
    assert not idle, f"Held undecided, but no earlier claim defeats it: {idle}"

    idle = [tuple(r) for r in conn.execute(
        """SELECT source_id, topic_id FROM compatible_claims k WHERE NOT EXISTS
           (SELECT 1 FROM v_defeats d WHERE d.later_source_id = k.source_id AND d.topic_id = k.topic_id)
           OR EXISTS (SELECT 1 FROM held_claims h WHERE h.source_id = k.source_id AND h.topic_id = k.topic_id)""")]
    assert not idle, f"Cleared as compatible, but not defeated, or also held undecided: {idle}"

    misdated = conn.execute("SELECT node_id, conflicts_with, problem FROM v_date_violations").fetchall()
    assert not misdated, f"Dates contradict the order: {[tuple(r) for r in misdated]}"

    overruled = conn.execute("SELECT node_id, topic_id, inferred, accepted, source_id FROM v_inference_conflicts").fetchall()
    assert not overruled, f"Inference contradicts an accepted text: {[tuple(r) for r in overruled]}"

    untested = [r["source_id"] for r in conn.execute("SELECT source_id FROM v_untested_sources")]
    assert not untested, f"Sources with no claim, motif or dated step: {untested}"

    returned = conn.execute("SELECT set_aside_id, place FROM v_set_aside_in_use").fetchall()
    assert not returned, f"Set aside on purpose, but back in the model: {[tuple(r) for r in returned]}"

    ghost_nouns = conn.execute("SELECT node_id, term, fact_id FROM v_untracked_noun_uses").fetchall()
    assert not ghost_nouns, f"Nodes mention tracked nouns without providing or requiring them: {[tuple(r) for r in ghost_nouns]}"

    early_nouns = conn.execute("SELECT node_id, term, noun_id, introduced_by FROM v_early_noun_uses").fetchall()
    assert not early_nouns, f"Nodes mention registered nouns before they are introduced: {[tuple(r) for r in early_nouns]}"

    ghost_figures = conn.execute("SELECT node_id, figure_id, term, origin_node FROM v_untracked_figure_uses").fetchall()
    assert not ghost_figures, f"Nodes mention figures without depending on their origin node: {[tuple(r) for r in ghost_figures]}"

    bad_parent_order = conn.execute("SELECT child_id, child_node, parent_id, parent_node, source_id FROM v_parent_order_violations").fetchall()
    assert not bad_parent_order, f"Child figure introduced before parent figure: {[tuple(r) for r in bad_parent_order]}"

    bad_siblings = conn.execute("SELECT figure_a, figure_b, source_id, note FROM v_sibling_parent_conflicts").fetchall()
    assert not bad_siblings, f"Recorded siblings have disjoint parents: {[tuple(r) for r in bad_siblings]}"

    defeated_parents = conn.execute("SELECT child_id, parent_id, source_id, topic_id, earlier_source_id FROM v_defeated_figure_parents").fetchall()
    assert not defeated_parents, f"figure_parents row rests on a defeated parentage claim: {[tuple(r) for r in defeated_parents]}"

    untemplated = render.find_untemplated_refs(conn)
    assert not untemplated, f"Subsequent noun/figure uses missing {{Alias}} template: {untemplated}"

    uncited = [(r["kind"], r["ref"]) for r in conn.execute(
        "SELECT kind, ref FROM v_statements WHERE loaded AND passages = 0 AND gap IS NULL")]
    assert not uncited, f"Statements from texts we hold, with neither a passage nor a recorded gap: {uncited}"
    hand_marked = [r["ref"] for r in conn.execute(
        """SELECT s.ref FROM v_statements s JOIN source_motifs m ON s.ref = m.source_id || '/' || m.motif_id
           WHERE s.kind = 'motif' AND s.loaded AND m.checked <> (s.passages > 0)""")]
    assert not hand_marked, f"Motifs whose checked mark disagrees with their passages: {hand_marked}"
    unfounded = [r["node_id"] for r in conn.execute("SELECT node_id FROM v_unfounded_steps")]
    assert not unfounded, f"Steps with no claim, no quote and no recorded gap: {unfounded}"
    unquoted = [tuple(r) for r in conn.execute("SELECT * FROM v_unquoted_links")]
    assert not unquoted, f"Links said to come from a text we hold, without a quote from it: {unquoted}"
    misquoted = texts.misquoted_passages(conn) + texts.unbacked_quotes(conn)
    assert not misquoted, f"Quotes that do not match the text: {misquoted}"

    # Generic constraint checks (using existing rows dynamically, rolled back cleanly)
    sample_dep = conn.execute("SELECT node_id, depends_on_id, source_id FROM dependencies WHERE depends_on_id IS NOT NULL LIMIT 1").fetchone()
    if sample_dep:
        node_a, node_b, src_id = sample_dep["node_id"], sample_dep["depends_on_id"], sample_dep["source_id"]
        conn.execute("SAVEPOINT sql_tests")
        try:
            try:
                conn.execute(
                    "INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES (?, ?, ?, ?)",
                    ("__missing_node__", node_b, src_id, "fk_test"),
                )
                raise AssertionError("FK failed to reject unknown node_id!")
            except sqlite3.IntegrityError:
                pass
            try:
                conn.execute(
                    "INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES (?, ?, ?, ?)",
                    (node_a, node_a, src_id, "self_test"),
                )
                raise AssertionError("CHECK failed to reject self-dependency!")
            except sqlite3.IntegrityError:
                pass
            try:
                conn.execute(
                    "INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES (?, ?, ?, ?)",
                    (node_b, node_a, src_id, "reverse_test"),
                )
                raise AssertionError("Sorted-pair unique index failed to reject reversed edge!")
            except sqlite3.IntegrityError:
                pass

            # Adversarial trigger-bypass tests (generic over live rows, rolled back cleanly)
            # 1. Deleting a load-bearing dependency must abort via trg_dep_no_orphan_delete
            load_dep = conn.execute(
                """SELECT d.node_id, d.depends_on_id
                   FROM dependencies d
                   JOIN v_hasse_edges h ON h.parent_id = d.depends_on_id AND h.child_id = d.node_id
                   JOIN node_provides p ON p.node_id = d.depends_on_id
                   JOIN node_requires r ON r.node_id = d.node_id AND r.fact_id = p.fact_id
                   WHERE NOT EXISTS (
                     SELECT 1 FROM v_depends_on v
                     JOIN node_provides p2 ON p2.node_id = v.depends_on_id
                     WHERE v.node_id = d.node_id AND p2.fact_id = r.fact_id AND p2.node_id <> d.depends_on_id
                   )
                   LIMIT 1"""
            ).fetchone()
            if load_dep:
                try:
                    conn.execute(
                        "DELETE FROM dependencies WHERE node_id = ? AND depends_on_id = ?",
                        (load_dep["node_id"], load_dep["depends_on_id"]),
                    )
                    raise AssertionError("trg_dep_no_orphan_delete failed to block dependency delete!")
                except sqlite3.IntegrityError:
                    pass

            # 2. Deleting a load-bearing provided fact must abort via trg_provides_no_orphan_delete
            load_prov = conn.execute(
                """SELECT p.node_id, p.fact_id
                   FROM node_provides p
                   WHERE EXISTS (
                     SELECT 1 FROM node_requires r
                     JOIN v_depends_on d ON d.node_id = r.node_id AND d.depends_on_id = p.node_id
                     WHERE r.fact_id = p.fact_id
                   )
                   LIMIT 1"""
            ).fetchone()
            if load_prov:
                try:
                    conn.execute(
                        "DELETE FROM node_provides WHERE node_id = ? AND fact_id = ?",
                        (load_prov["node_id"], load_prov["fact_id"]),
                    )
                    raise AssertionError("trg_provides_no_orphan_delete failed to block provided-fact delete!")
                except sqlite3.IntegrityError:
                    pass
        finally:
            conn.execute("ROLLBACK TO sql_tests")
            conn.execute("RELEASE sql_tests")

    test_claims.verify_all(conn)

    # The pages must still render when a step falls out of the middle of the story.
    conn.execute("SAVEPOINT fall_render")
    try:
        conn.execute("""INSERT INTO dependencies (node_id, claim_num, note)
            SELECT (SELECT d.depends_on_id FROM dependencies d WHERE d.kind = 'after' ORDER BY d.rowid DESC LIMIT 1), c.num, 'test'
            FROM source_claims c JOIN v_rejected_claims r ON r.later_source_id = c.source_id AND r.topic_id = c.topic_id LIMIT 1""")
        for page in (render.render_origins_md, render.render_origins_plain_md, render.render_origins_detailed_md, render.render_rejected_md):
            page(conn)
    finally:
        conn.execute("ROLLBACK TO fall_render")
        conn.execute("RELEASE fall_render")

    tree = render.compute_walked_tree(conn)
    pos = {nid: i for i, nid in enumerate(tree["topo_order"])}
    for row in conn.execute("SELECT node_id, depends_on_id FROM dependencies WHERE depends_on_id IS NOT NULL"):
        if row["node_id"] not in pos or row["depends_on_id"] not in pos:
            continue  # one of them fell
        assert pos[row["depends_on_id"]] < pos[row["node_id"]], (
            f"Topological order violated: {row['depends_on_id']} -> {row['node_id']}"
        )

    conn.execute("SELECT node_id FROM v_is_human").fetchall()
    conn.execute("SELECT node_id FROM v_is_hybrid").fetchall()
    conn.execute("SELECT node_id FROM v_is_earth_native").fetchall()
    conn.execute("SELECT node_id FROM v_is_flood_lethal").fetchall()
    conn.execute("SELECT node_id FROM v_carries_water_world").fetchall()

    return {
        "nodes": len(tree["nodes"]),
        "fallen": [r[0] for r in conn.execute("SELECT 'O' || num FROM v_fallen_steps JOIN nodes ON id = node_id WHERE id NOT IN (SELECT node_id FROM set_aside_steps) ORDER BY num")],
        "aside": [r[0] for r in conn.execute("SELECT 'O' || num FROM set_aside_steps JOIN nodes ON id = node_id ORDER BY num")],
        "deps": conn.execute("SELECT COUNT(*) FROM dependencies").fetchone()[0],
        "closure": len(tree["closure"]),
        "hasse": len(tree["hasse_edges"]),
        "facts": conn.execute("SELECT COUNT(*) FROM facts").fetchone()[0],
        "requires": conn.execute("SELECT COUNT(*) FROM node_requires").fetchone()[0],
        "claims": conn.execute("SELECT COUNT(*) FROM source_claims").fetchone()[0],
        "rejected": conn.execute("SELECT COUNT(*) FROM v_rejected_claims").fetchone()[0],
        "peers": conn.execute("SELECT COUNT(*) FROM v_peer_conflicts").fetchone()[0],
        "held": conn.execute("SELECT COUNT(*) FROM held_claims").fetchone()[0],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Verify solaris.db and build markdown docs.")
    parser.add_argument("--rebuild-db", action="store_true")
    parser.add_argument("--write-origins", action="store_true")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()

    if args.rebuild_db or not DB_PATH.exists():
        seed.seed_db(DB_PATH)

    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    try:
        stats = verify_sqlite(conn)
        print(
            f"Verified solaris.db ({stats['nodes']} nodes, {stats['deps']} FK deps, "
            f"{stats['closure']} transitive, {stats['hasse']} Hasse, "
            f"{stats['facts']} facts, {stats['requires']} requirements, "
            f"{stats['claims']} claims -> {stats['rejected']} defeats, {stats['peers']} peer conflicts, {stats['held']} held undecided): PASSED"
        )

        if stats["fallen"]:
            print(f"  Out of the story, because a claim they need is rejected: {', '.join(stats['fallen'])} (./askDb fallen)")

        if stats["aside"]:
            print(f"  Set aside by decision, kept in the database: {', '.join(stats['aside'])} (./askDb dropped)")

        missing = texts.missing_copies(conn)
        if missing:
            total = conn.execute("SELECT COUNT(*) FROM passages").fetchone()[0]
            print(f"  NOT CHECKED: {sum(n for _, _, n in missing)} of {total} quotes, because these texts are not in texts/:")
            for source_id, local_file, n in missing:
                print(f"    {source_id} ({n}): {local_file}")

        origins_text = render.render_origins_md(conn)
        plain_text = render.render_origins_plain_md(conn)
        detailed_text = render.render_origins_detailed_md(conn)
        story = plain_text.partition("\n\nThis is the story")[2]
        numbers = [int(x) for x in re.findall(r"(?m)^## (\d+)\. ", plain_text)]
        assert numbers == list(range(1, plain_text.count("\n## ") + 1)), f"Section numbers are not 1, 2, 3 in page order: {numbers}"
        assert story and "](" not in story and "<a " not in story, "The plain story still has links in it"
        leaked = [r[0] for r in conn.execute("SELECT DISTINCT later_statement FROM v_rejected_claims") if r[0].rstrip(".") in plain_text or r[0].rstrip(".") in detailed_text]
        assert not leaked, f"Rejected claims belong in rejected.md, not in the story: {leaked}"
        catalog = (ROOT_DIR / "sources.md").read_text(encoding="utf-8").lower()
        stale = [r["name"] for r in conn.execute("SELECT name, search_term, together_with FROM set_aside WHERE search_term IS NOT NULL")
                 if any(r["search_term"].lower() in line and (r["together_with"] or "").lower() in line for line in catalog.splitlines())]
        assert not stale, f"Set aside on purpose, but still listed in sources.md: {stale}"
        uncatalogued = [r["id"] for r in conn.execute("SELECT id FROM sources ORDER BY num") if f"`{r['id'].lower()}`" not in catalog]
        assert not uncatalogued, f"Sources with no entry in sources.md: {uncatalogued}"
        rejected_text = render.render_rejected_md(conn)
        origins_path = ROOT_DIR / "origins.md"
        plain_path = ROOT_DIR / "origins_plain.md"
        detailed_path = ROOT_DIR / "origins_detailed.md"
        rejected_path = ROOT_DIR / "rejected.md"
        figures_text = render.render_figures_md(conn)
        figures_path = ROOT_DIR / "figures.md"
        nouns_text = render.render_nouns_md(conn)
        nouns_path = ROOT_DIR / "nouns.md"
        breeding_text = render.render_breeding_md(conn)
        breeding_path = ROOT_DIR / "breeding.md"

        sources_path = ROOT_DIR / "sources.md"
        sources_text = number_sources_md(conn, sources_path.read_text(encoding="utf-8"))
        anchors = set(re.findall(r'<a id="([^"]+)"></a>', detailed_text))
        pages = {"origins_detailed.md": detailed_text, "rejected.md": rejected_text, "nouns.md": nouns_text, "breeding.md": breeding_text, "sources.md": sources_text}
        dead = {(page, a) for page, text in pages.items() for a in re.findall(r"\(origins_detailed\.md#([^)]+)\)", text) if a not in anchors}
        dead |= {("origins_detailed.md", a) for a in re.findall(r"\(#([^)]+)\)", detailed_text) if a not in anchors}
        assert not dead, f"Links to steps that are not in origins_detailed.md: {sorted(dead)}"
        all_keys = keys.with_new(keys.read_keys(), seed.key_rows())

        if args.check:
            unsaved = set(all_keys) - set(keys.read_keys())
            if unsaved:
                raise SystemExit(f"No permanent number saved yet for {sorted(unsaved)}. Run ./runDb first.")
            mismatches = [
                p.name for p, txt in [
                    (origins_path, origins_text),
                    (plain_path, plain_text),
                    (detailed_path, detailed_text),
                    (rejected_path, rejected_text),
                    (figures_path, figures_text),
                    (nouns_path, nouns_text),
                    (breeding_path, breeding_text),
                    (sources_path, sources_text),
                ]
                if not p.exists() or p.read_text(encoding="utf-8") != txt
            ]
            if mismatches:
                raise SystemExit(f"Out of sync with solaris.db: {', '.join(mismatches)}. Run ./runDb first.")
            print("  origins.md, origins_plain.md, origins_detailed.md, rejected.md, figures.md, nouns.md, breeding.md & sources.md: IN SYNC")
        elif args.write_origins:
            origins_path.write_text(origins_text, encoding="utf-8")
            plain_path.write_text(plain_text, encoding="utf-8")
            detailed_path.write_text(detailed_text, encoding="utf-8")
            rejected_path.write_text(rejected_text, encoding="utf-8")
            figures_path.write_text(figures_text, encoding="utf-8")
            nouns_path.write_text(nouns_text, encoding="utf-8")
            breeding_path.write_text(breeding_text, encoding="utf-8")
            if sources_path.read_text(encoding="utf-8") != sources_text:
                sources_path.write_text(sources_text, encoding="utf-8")
            added = keys.append_new(all_keys)
            if added:
                print("  New permanent numbers: " + ", ".join(line.replace("\t", " ") for line in added))
            print("  Rebuilt origins.md, origins_plain.md, origins_detailed.md, rejected.md, figures.md, nouns.md, and breeding.md.")
    finally:
        conn.close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
