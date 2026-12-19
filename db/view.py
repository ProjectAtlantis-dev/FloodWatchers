#!/usr/bin/env python3
"""Human-readable CLI viewer for solaris.db."""

from __future__ import annotations

import argparse
import sqlite3
from pathlib import Path
from typing import Sequence

import render
import seed

ROOT_DIR = Path(__file__).resolve().parent.parent
DB_PATH = ROOT_DIR / "solaris.db"


def print_table(title: str, headers: Sequence[str], rows: Sequence[Sequence[object]]) -> None:
    print(f"\n=== {title} ({len(rows)}) ===")
    if not rows:
        print("  (empty)")
        return
    str_rows = [["" if v is None else str(v) for v in r] for r in rows]
    widths = [len(h) for h in headers]
    for r in str_rows:
        for i, val in enumerate(r):
            widths[i] = max(widths[i], len(val))
    fmt = "  ".join(f"{{:<{w}}}" for w in widths)
    print(fmt.format(*headers))
    print(fmt.format(*("-" * w for w in widths)))
    for r in str_rows:
        print(fmt.format(*r))


def show_deps(conn: sqlite3.Connection) -> None:
    rows = conn.execute(
        """SELECT d.node_id, d.kind, COALESCE(d.depends_on_id, 'C' || d.claim_num), d.basis, s.label, d.note
           FROM dependencies d LEFT JOIN sources s ON s.id = d.source_id
           ORDER BY d.rowid"""
    ).fetchall()
    print_table("Dependencies (dependencies)", ["Node", "Kind", "Depends On", "Basis", "Source", "Note"], rows)


def show_closure(conn: sqlite3.Connection) -> None:
    rows = conn.execute("SELECT node_id, depends_on_id FROM v_depends_on ORDER BY node_id, depends_on_id").fetchall()
    print_table("Transitive Closure (v_depends_on)", ["Node", "Depends On"], rows)


def show_nodes(conn: sqlite3.Connection) -> None:
    rows = conn.execute(
        "SELECT 'O' || n.num, n.id, s.phase, n.layer, n.name FROM nodes n JOIN v_story s ON s.node_id = n.id ORDER BY s.place").fetchall()
    print_table("Nodes (nodes)", ["No.", "ID", "Heading", "Layer", "Name"], rows)


def show_sources(conn: sqlite3.Connection) -> None:
    rows = conn.execute("SELECT 'S' || num, id, stratum, label FROM sources ORDER BY stratum, id").fetchall()
    print_table("Sources (sources)", ["No.", "ID", "Stratum", "Label"], rows)


def show_tree(conn: sqlite3.Connection) -> None:
    tree = render.compute_walked_tree(conn)
    print("\n=== Walked Hasse Tree ===")
    for line in render.format_walked_tree_lines(tree):
        print(line)
    roots_str = ", ".join(tree["roots"])
    print(f"\nRoots (v_roots): {roots_str} | Hasse edges: {len(tree['hasse_edges'])} | Cycles: {len(tree['cycles'])}")


def main() -> int:
    parser = argparse.ArgumentParser(description="Inspect solaris.db.")
    parser.add_argument(
        "section",
        nargs="?",
        default="summary",
        choices=["summary", "tree", "deps", "facts", "closure", "nodes", "entities", "sources", "all"],
    )
    args = parser.parse_args()

    seed.ensure_fresh_db(DB_PATH)
    conn = sqlite3.connect(DB_PATH)
    conn.row_factory = sqlite3.Row
    conn.execute("PRAGMA foreign_keys = ON;")
    try:
        sec = args.section
        if sec == "summary":
            show_nodes(conn)
            show_deps(conn)
            show_tree(conn)
        elif sec == "tree":
            show_tree(conn)
        elif sec in ("deps", "facts"):
            show_deps(conn)
        elif sec == "closure":
            show_closure(conn)
        elif sec in ("nodes", "entities"):
            show_nodes(conn)
        elif sec == "sources":
            show_sources(conn)
        elif sec == "all":
            show_sources(conn)
            show_nodes(conn)
            show_deps(conn)
            show_closure(conn)
            show_tree(conn)
    finally:
        conn.close()
    print()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
