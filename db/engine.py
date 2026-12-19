#!/usr/bin/env python3
"""Generic SolarIs SQLite FK/Invariant Verifier & Markdown Builder."""

from __future__ import annotations

import argparse
import sqlite3
from pathlib import Path

import render
import seed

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

            # Negative precondition tests: scrubbing oxidation or dry_land MUST fail v_unsatisfied_requirements
            conn.execute("SAVEPOINT fact_tests")
            try:
                conn.execute("DELETE FROM node_provides WHERE fact_id = 'atmospheric_o2'")
                missing_o2 = conn.execute("SELECT node_id FROM v_unsatisfied_requirements WHERE fact_id = 'atmospheric_o2'").fetchall()
                assert missing_o2, "Precondition check failed to catch scrubbed atmospheric_o2!"
            finally:
                conn.execute("ROLLBACK TO fact_tests")
                conn.execute("RELEASE fact_tests")

            conn.execute("SAVEPOINT land_tests")
            try:
                conn.execute("DELETE FROM node_provides WHERE fact_id = 'dry_land'")
                missing_land = conn.execute("SELECT node_id FROM v_unsatisfied_requirements WHERE fact_id = 'dry_land'").fetchall()
                assert missing_land, "Precondition check failed to catch scrubbed dry_land!"
            finally:
                conn.execute("ROLLBACK TO land_tests")
                conn.execute("RELEASE land_tests")

            conn.execute("SAVEPOINT stratum_fact_tests")
            try:
                anoxic_node = conn.execute("SELECT id FROM nodes WHERE stratum = -4 LIMIT 1").fetchone()
                if anoxic_node:
                    conn.execute(
                        "INSERT OR IGNORE INTO node_provides (node_id, fact_id) VALUES (?, 'atmospheric_o2')",
                        (anoxic_node["id"],),
                    )
                    bad = conn.execute("SELECT node_id, fact_id FROM v_fact_stratum_violations").fetchall()
                    assert bad, "Fact stratum guard failed to reject atmospheric_o2 in Stratum -4!"
            finally:
                conn.execute("ROLLBACK TO stratum_fact_tests")
                conn.execute("RELEASE stratum_fact_tests")
        finally:
            conn.execute("ROLLBACK TO sql_tests")
            conn.execute("RELEASE sql_tests")

    tree = render.compute_walked_tree(conn)
    pos = {nid: i for i, nid in enumerate(tree["topo_order"])}
    for row in conn.execute("SELECT node_id, depends_on_id FROM dependencies"):
        assert pos[row["depends_on_id"]] < pos[row["node_id"]], (
            f"Topological order violated: {row['depends_on_id']} -> {row['node_id']}"
        )

    conn.execute("SELECT node_id FROM v_is_human").fetchall()

    return {
        "nodes": len(tree["nodes"]),
        "deps": conn.execute("SELECT COUNT(*) FROM dependencies").fetchone()[0],
        "closure": len(tree["closure"]),
        "hasse": len(tree["hasse_edges"]),
        "facts": conn.execute("SELECT COUNT(*) FROM facts").fetchone()[0],
        "requires": conn.execute("SELECT COUNT(*) FROM node_requires").fetchone()[0],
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
            f"{stats['facts']} facts, {stats['requires']} requirements): PASSED"
        )

        origins_text = render.render_origins_md(conn)
        plain_text = render.render_origins_plain_md(conn)
        origins_path = ROOT_DIR / "origins.md"
        plain_path = ROOT_DIR / "origins_plain.md"

        if args.check:
            mismatches = [
                p.name for p, txt in [(origins_path, origins_text), (plain_path, plain_text)]
                if not p.exists() or p.read_text(encoding="utf-8") != txt
            ]
            if mismatches:
                raise SystemExit(f"Out of sync with solaris.db: {', '.join(mismatches)}. Run ./runDb first.")
            print("  origins.md & origins_plain.md: IN SYNC")
        elif args.write_origins:
            origins_path.write_text(origins_text, encoding="utf-8")
            plain_path.write_text(plain_text, encoding="utf-8")
            print("  Rebuilt origins.md and origins_plain.md.")
    finally:
        conn.close()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
