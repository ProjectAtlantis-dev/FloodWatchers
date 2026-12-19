"""Reads the local, git-ignored copies of the source texts and checks our stored quotes and statements against them.

The copies live in texts/<folder>/ and are optional: without them the stored quotes are still checked against the
statements that cite them, but not against the full text.
"""

from __future__ import annotations

import html
import re
import sqlite3
from pathlib import Path

TEXTS_DIR = Path(__file__).resolve().parent.parent / "texts"
ELISION = "[...]"  # our own cut; the translators' "......" marks a gap in the tablet
QUOTED_WORDS = re.compile(r"(?<!\w)'([^']+)'(?!\w)|\"([^\"]+)\"|“([^”]+)”")


def squash(text: str) -> str:
    """Ignore spacing and case: the downloaded pages lost spaces at line breaks ("cloth towear")."""
    return re.sub(r"\s+", "", text).lower()


def _clean(fragment: str) -> str:
    return re.sub(r"\s+", " ", html.unescape(re.sub(r"<[^>]+>", "", fragment.replace("<br>", " ")))).strip()


def read_etcsl(path: Path) -> list[tuple[str, str, str]]:
    """[(segment, lines, text)] for one ETCSL translation page."""
    body = path.read_text(encoding="utf-8", errors="replace").split("<hr>", 1)[1]
    version, segment, rows = "", "", []
    for m in re.finditer(r"<h1>.*?</h1>|<h[2-4]>(.*?)</h[2-4]>|<p>(.*?)</p>", body, re.S):
        if m.group(1) is not None:
            heading = _clean(m.group(1))
            if heading.startswith("Revision"):
                break
            seg = re.fullmatch(r"SEGMENT\s*(\w+)", heading)
            if seg:
                segment = f"Segment {seg.group(1)}"
            else:
                version, segment = heading, ""
        elif m.group(2) is not None:
            lines = re.search(r"<sup>(.*?)</sup>", m.group(2), re.S)
            if lines:
                place = ", ".join(p for p in (version, segment) if p)
                rows.append((place, _clean(lines.group(1)), _clean(m.group(2).replace(lines.group(0), "", 1))))
    return rows


def local_copy(source_text: sqlite3.Row) -> list[tuple[str, str, str]] | None:
    path = TEXTS_DIR / source_text["local_file"]
    if not path.exists():
        return None
    if path.suffix == ".htm":
        return read_etcsl(path)
    return [("", "", path.read_text(encoding="utf-8", errors="replace"))]  # plain text: no line numbers to look up


def missing_copies(conn: sqlite3.Connection) -> list[tuple[str, str, int]]:
    """[(source, local file, stored quotes)] for texts not on disk, whose quotes therefore go unchecked."""
    return [(r["source_id"], r["local_file"], r["quotes"]) for r in conn.execute(
        """SELECT t.source_id, t.local_file, COUNT(p.id) AS quotes
           FROM source_texts t JOIN passages p ON p.source_id = t.source_id
           GROUP BY t.source_id, t.local_file ORDER BY t.source_id""")
        if not (TEXTS_DIR / r["local_file"]).exists()]


def quote_is_in(quote: str, text: str) -> bool:
    """Every part of the quote appears in the text, in order."""
    hay, at = squash(text), 0
    for part in quote.split(ELISION):
        found = hay.find(squash(part), at)
        if found < 0:
            return False
        at = found + len(squash(part))
    return True


def misquoted_passages(conn: sqlite3.Connection) -> list[str]:
    """Stored quotes that are not in the local full text at the place they cite."""
    problems = []
    for src in conn.execute("SELECT * FROM source_texts").fetchall():
        rows = local_copy(src)
        if rows is None:
            continue
        for p in conn.execute("SELECT * FROM passages WHERE source_id = ?", (src["source_id"],)):
            by_place = src["local_file"].endswith(".htm")
            text = rows[0][2] if not by_place else " ".join(t for seg, lines, t in rows if seg == p["segment"] and lines == p["lines"])
            if not text:
                problems.append(f"{p['id']}: no {p['segment']} lines {p['lines']} in {src['local_file']}")
            elif not quote_is_in(p["quote"], text):
                problems.append(f"{p['id']}: quote is not at {p['segment']} lines {p['lines']}")
    return problems


def unbacked_quotes(conn: sqlite3.Connection) -> list[str]:
    """Words our statements put in quotation marks that none of their linked passages contain, unless a gap is recorded."""
    problems = []
    for row in conn.execute("SELECT * FROM v_statements WHERE passages > 0 AND gap IS NULL").fetchall():
        quotes = [
            r["quote"] for r in conn.execute(
                "SELECT quote FROM v_statement_passages WHERE kind = ? AND ref = ?", (row["kind"], row["ref"]))
        ]
        for m in QUOTED_WORDS.finditer(row["statement"]):
            words = next(g for g in m.groups() if g)
            if not any(squash(words) in squash(q) for q in quotes):
                problems.append(f"{row['kind']} {row['ref']}: '{words}' is in no linked passage")
    return problems
