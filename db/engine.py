#!/usr/bin/env python3
"""SolarIs SQLite FK/Invariant Verifier & Markdown Builder (Strata -4..-2)."""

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
    strata = [r[0] for r in conn.execute("SELECT DISTINCT stratum FROM nodes ORDER BY stratum")]
    assert strata == [-4, -3, -2], f"Expected Strata [-4, -3, -2], got {strata}"

    # Verify default -4 root rule, stratum monotonicity, and acyclicity
    roots = [(r["node_id"], r["stratum"]) for r in conn.execute("SELECT node_id, stratum FROM v_roots")]
    assert roots == [("nammu", -4)], f"Unexpected/unanchored roots: {roots}"

    bad_stratum = conn.execute(
        """SELECT d.node_id, d.depends_on_id
           FROM dependencies d
           JOIN nodes n ON n.id = d.node_id
           JOIN nodes p ON p.id = d.depends_on_id
           WHERE p.stratum > n.stratum"""
    ).fetchall()
    assert not bad_stratum, f"Backward stratum dependency: {[tuple(r) for r in bad_stratum]}"

    # Negative FK / CHECK / reversed-edge tests (rolled back cleanly)
    conn.execute("SAVEPOINT sql_tests")
    try:
        try:
            conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('ghost', 'nammu', 'enkiAndNinmah', 'bad')")
            raise AssertionError("FK failed to reject unknown node_id!")
        except sqlite3.IntegrityError:
            pass
        try:
            conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('nammu', 'nammu', 'enkiAndNinmah', 'self')")
            raise AssertionError("CHECK failed to reject self-dependency!")
        except sqlite3.IntegrityError:
            pass
        try:
            conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('nammu', 'enki', 'enkiAndNinmah', 'reverse')")
            raise AssertionError("Sorted-pair unique index failed to reject reversed edge!")
        except sqlite3.IntegrityError:
            pass

        # Enki & Ninhursag (c.1.1.1) Stratum 0 literary embellishment rejection traps:
        # 1) Gardener cucumbers/apples/grapes before `the_planting` -> cycle + backward stratum (-3 -> -4)
        conn.execute(
            "INSERT INTO nodes VALUES ('uttus_fruit', 'Gardener Fruit Gift to Uttu', -4, 'tradition', 'Cucumbers, apples, and grapes before planting.')"
        )
        conn.executemany(
            "INSERT INTO dependencies VALUES (?, ?, 'enkiAndNinhursag', 'anachronism probe')",
            [
                ("uttus_fruit", "plants_cyanobacteria"),
                ("uttus_fruit", "great_oxidation"),
                ("the_planting", "uttus_fruit"),
            ],
        )
        anach_back = conn.execute(
            """SELECT d.node_id, d.depends_on_id FROM dependencies d
               JOIN nodes n ON n.id = d.node_id JOIN nodes p ON p.id = d.depends_on_id
               WHERE p.stratum > n.stratum"""
        ).fetchall()
        assert [(r[0], r[1]) for r in anach_back] == [("uttus_fruit", "great_oxidation")]
        anach_cycles = {r[0] for r in conn.execute("SELECT DISTINCT node_id FROM v_depends_on WHERE node_id = depends_on_id")}
        assert {"uttus_fruit", "the_planting", "plants_cyanobacteria", "great_oxidation"}.issubset(anach_cycles)

        # 2) Fox & Enlil's city birch trees in Stratum -3 -> unanchored root violation
        conn.execute(
            "INSERT INTO nodes VALUES ('fox_and_enlil', 'Fox & Enlil Urban Birch Trees', -3, 'tradition', 'Fox bargains for birch trees in Enlil city.')"
        )
        unanchored = {r[0] for r in conn.execute("SELECT node_id FROM v_roots")}
        assert "fox_and_enlil" in unanchored

        # 3) Curse <-> sickness bidirectional loop -> rejected by idx_dependencies_no_reverse
        conn.execute(
            "INSERT INTO nodes VALUES ('ninhursag_curse', 'Ninhursag Curse', -3, 'tradition', 'Death curse on Enki.')"
        )
        conn.execute(
            "INSERT INTO dependencies VALUES ('enki_sickness', 'ninhursag_curse', 'enkiAndNinhursag', 'curse loop probe')"
        )
        try:
            conn.execute(
                "INSERT INTO dependencies VALUES ('ninhursag_curse', 'enki_sickness', 'enkiAndNinhursag', 'curse loop reverse')"
            )
            raise AssertionError("Sorted-pair unique index failed to reject curse/sickness loop!")
        except sqlite3.IntegrityError:
            pass
    finally:
        conn.execute("ROLLBACK TO sql_tests")
        conn.execute("RELEASE sql_tests")

    tree = render.compute_walked_tree(conn)
    c = tree["closure"]

    # Stratum -4 & Planting -> GOE -> Enki Sickness -> Eight Deities -> Breaking Point invariants
    assert ("plants_cyanobacteria", "the_planting") in c
    assert ("great_oxidation", "the_planting") in c
    assert ("great_oxidation", "plants_cyanobacteria") in c
    assert ("enki_sickness", "great_oxidation") in c
    assert ("eight_deities", "enki_sickness") in c
    assert ("labor_breaking_point", "eight_deities") in c
    assert ("labor_breaking_point", "great_oxidation") in c
    assert ("labor_breaking_point", "watchers") in c
    assert ("kalambo_falls", "watchers") in c
    assert ("kalambo_falls", "great_oxidation") in c
    assert ("kalambo_falls", "labor_breaking_point") not in c
    assert ("kalambo_falls", "humans") not in c
    assert ("humans", "kalambo_falls") not in c
    assert ("labor_breaking_point", "kalambo_falls") not in c
    assert ("humans", "labor_breaking_point") in c
    assert ("humans", "great_oxidation") in c
    assert ("humans", "ninhursag") in c

    pos = {nid: i for i, nid in enumerate(tree["topo_order"])}
    assert pos["the_planting"] < pos["plants_cyanobacteria"] < pos["great_oxidation"]
    assert pos["watchers"] < pos["kalambo_falls"]
    assert pos["great_oxidation"] < pos["kalambo_falls"]
    assert pos["watchers"] < pos["great_oxidation"]
    assert pos["great_oxidation"] < pos["enki_sickness"] < pos["eight_deities"] < pos["labor_breaking_point"] < pos["humans"]

    # Pure dependency-derived human classification checks
    human_ids = [r[0] for r in conn.execute("SELECT node_id FROM v_is_human ORDER BY node_id")]
    assert human_ids == ["humans"], f"Expected only ['humans'], got {human_ids}"

    return {
        "nodes": len(tree["nodes"]),
        "deps": conn.execute("SELECT COUNT(*) FROM dependencies").fetchone()[0],
        "closure": len(c),
        "hasse": len(tree["hasse_edges"]),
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
        print(f"Verified solaris.db ({stats['nodes']} nodes, {stats['deps']} FK deps, {stats['closure']} transitive, {stats['hasse']} Hasse): PASSED")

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
