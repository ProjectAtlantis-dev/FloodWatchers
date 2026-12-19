#!/usr/bin/env python3
"""Generic SolarIs SQLite FK/Invariant Verifier & Markdown Builder."""

from __future__ import annotations

import argparse
import sqlite3
from pathlib import Path

import render
import seed
import test_claims
import texts

ROOT_DIR = Path(__file__).resolve().parent.parent
DB_PATH = ROOT_DIR / "solaris.db"


def verify_sqlite(conn: sqlite3.Connection) -> dict:
    assert not conn.execute("PRAGMA foreign_key_check").fetchall(), "Foreign key check failed!"

    # Every root (zero incoming dependencies) defaults to Stratum -4; later strata must have prerequisites.
    unanchored = conn.execute("SELECT node_id, stratum FROM v_roots WHERE stratum <> -4").fetchall()
    assert not unanchored, f"Unanchored non-(-4) roots: {[tuple(r) for r in unanchored]}"

    bad_stratum = conn.execute(
        """SELECT d.node_id, d.depends_on_id
           FROM dependencies d
           JOIN nodes n ON n.id = d.node_id
           JOIN nodes p ON p.id = d.depends_on_id
           WHERE p.stratum > n.stratum"""
    ).fetchall()
    assert not bad_stratum, f"Backward stratum dependency: {[tuple(r) for r in bad_stratum]}"

    unsatisfied = conn.execute("SELECT node_id, fact_id FROM v_unsatisfied_requirements").fetchall()
    assert not unsatisfied, f"Unsatisfied causal requirements: {[tuple(r) for r in unsatisfied]}"

    bad_fact_strata = conn.execute(
        "SELECT node_id, fact_id, node_stratum, min_stratum, max_stratum FROM v_fact_stratum_violations"
    ).fetchall()
    assert not bad_fact_strata, f"Fact stratum boundary violations: {[tuple(r) for r in bad_fact_strata]}"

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

    uncited = [(r["kind"], r["ref"]) for r in conn.execute(
        "SELECT kind, ref FROM v_statements WHERE loaded AND passages = 0 AND gap IS NULL")]
    assert not uncited, f"Statements from texts we hold, with neither a passage nor a recorded gap: {uncited}"
    hand_marked = [r["ref"] for r in conn.execute(
        """SELECT s.ref FROM v_statements s JOIN source_motifs m ON s.ref = m.source_id || '/' || m.motif_id
           WHERE s.kind = 'motif' AND s.loaded AND m.checked <> (s.passages > 0)""")]
    assert not hand_marked, f"Motifs whose checked mark disagrees with their passages: {hand_marked}"
    misquoted = texts.misquoted_passages(conn) + texts.unbacked_quotes(conn)
    assert not misquoted, f"Quotes that do not match the text: {misquoted}"

    # Generic constraint checks (using existing rows dynamically, rolled back cleanly)
    sample_dep = conn.execute("SELECT node_id, depends_on_id, source_id FROM dependencies LIMIT 1").fetchone()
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

            # 2. Updating a node's stratum below its dependency's stratum must abort via trg_node_stratum_guards
            cross_dep = conn.execute(
                """SELECT d.node_id, p.stratum AS parent_stratum
                   FROM dependencies d
                   JOIN nodes n ON n.id = d.node_id
                   JOIN nodes p ON p.id = d.depends_on_id
                   WHERE p.stratum > -4
                   LIMIT 1"""
            ).fetchone()
            if cross_dep:
                try:
                    conn.execute(
                        "UPDATE nodes SET stratum = ? WHERE id = ?",
                        (cross_dep["parent_stratum"] - 1, cross_dep["node_id"]),
                    )
                    raise AssertionError("trg_node_stratum_guards failed to block backward node stratum update!")
                except sqlite3.IntegrityError:
                    pass

            # 3. Narrowing a fact's min_stratum past an existing provider must abort via trg_fact_window_guards
            prov_fact = conn.execute(
                """SELECT p.fact_id, n.stratum
                   FROM node_provides p
                   JOIN nodes n ON n.id = p.node_id
                   WHERE n.stratum < 8
                   LIMIT 1"""
            ).fetchone()
            if prov_fact:
                try:
                    conn.execute(
                        "UPDATE facts SET min_stratum = ? WHERE id = ?",
                        (prov_fact["stratum"] + 1, prov_fact["fact_id"]),
                    )
                    raise AssertionError("trg_fact_window_guards failed to block fact window narrowing!")
                except sqlite3.IntegrityError:
                    pass

            # 4. Deleting a load-bearing provided fact must abort via trg_provides_no_orphan_delete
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

    tree = render.compute_walked_tree(conn)
    pos = {nid: i for i, nid in enumerate(tree["topo_order"])}
    for row in conn.execute("SELECT node_id, depends_on_id FROM dependencies"):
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
        "deps": conn.execute("SELECT COUNT(*) FROM dependencies").fetchone()[0],
        "closure": len(tree["closure"]),
        "hasse": len(tree["hasse_edges"]),
        "facts": conn.execute("SELECT COUNT(*) FROM facts").fetchone()[0],
        "requires": conn.execute("SELECT COUNT(*) FROM node_requires").fetchone()[0],
        "claims": conn.execute("SELECT COUNT(*) FROM source_claims").fetchone()[0],
        "rejected": conn.execute("SELECT COUNT(*) FROM v_rejected_claims").fetchone()[0],
        "peers": conn.execute("SELECT COUNT(*) FROM v_peer_conflicts").fetchone()[0],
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
            f"{stats['claims']} claims -> {stats['rejected']} defeats, {stats['peers']} peer conflicts): PASSED"
        )

        origins_text = render.render_origins_md(conn)
        plain_text = render.render_origins_plain_md(conn)
        leaked = [r[0] for r in conn.execute("SELECT DISTINCT later_statement FROM v_rejected_claims") if r[0].rstrip(".") in plain_text]
        assert not leaked, f"Rejected claims belong in rejected.md, not in the story: {leaked}"
        catalog = (ROOT_DIR / "sources.md").read_text(encoding="utf-8").lower()
        stale = [r["name"] for r in conn.execute("SELECT name, search_term FROM set_aside WHERE search_term IS NOT NULL") if r["search_term"].lower() in catalog]
        assert not stale, f"Set aside on purpose, but still listed in sources.md: {stale}"
        rejected_text = render.render_rejected_md(conn)
        origins_path = ROOT_DIR / "origins.md"
        plain_path = ROOT_DIR / "origins_plain.md"
        rejected_path = ROOT_DIR / "rejected.md"
        figures_text = render.render_figures_md(conn)
        figures_path = ROOT_DIR / "figures.md"

        if args.check:
            mismatches = [
                p.name for p, txt in [
                    (origins_path, origins_text),
                    (plain_path, plain_text),
                    (rejected_path, rejected_text),
                    (figures_path, figures_text),
                ]
                if not p.exists() or p.read_text(encoding="utf-8") != txt
            ]
            if mismatches:
                raise SystemExit(f"Out of sync with solaris.db: {', '.join(mismatches)}. Run ./runDb first.")
            print("  origins.md, origins_plain.md, rejected.md & figures.md: IN SYNC")
        elif args.write_origins:
            origins_path.write_text(origins_text, encoding="utf-8")
            plain_path.write_text(plain_text, encoding="utf-8")
            rejected_path.write_text(rejected_text, encoding="utf-8")
            figures_path.write_text(figures_text, encoding="utf-8")
            print("  Rebuilt origins.md, origins_plain.md, rejected.md, and figures.md.")
    finally:
        conn.close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
