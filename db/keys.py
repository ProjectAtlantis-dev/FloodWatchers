"""Permanent numbers for steps (O), claims (C) and sources (S), kept in db/keys.tsv and loaded into solaris.db as `num`.

The file only grows. A new row gets the next free number; a number is never changed, moved to another row or used again,
even after its row is gone. To rename a row in db/seed.py, change its name on its line in keys.tsv as well.
"""

from __future__ import annotations

from pathlib import Path

KEYS_PATH = Path(__file__).resolve().parent / "keys.tsv"
HEADER = "# Permanent numbers: O = step, C = claim (source/question), S = source. Never renumber or reuse. Added to by ./runDb.\n"


def read_keys(path: Path = KEYS_PATH) -> dict[tuple[str, str], int]:
    """{(kind, row name): number}"""
    keys: dict[tuple[str, str], int] = {}
    used: set[tuple[str, int]] = set()
    if path.exists():
        for line in path.read_text(encoding="utf-8").splitlines():
            if not line or line.startswith("#"):
                continue
            code, name = line.split("\t")
            kind, num = code[0], int(code[1:])
            assert kind in "OCS" and (kind, name) not in keys and (kind, num) not in used, f"keys.tsv: {line!r} repeats a row or number"
            keys[(kind, name)] = num
            used.add((kind, num))
    return keys


def with_new(keys: dict[tuple[str, str], int], rows: list[tuple[str, str]]) -> dict[tuple[str, str], int]:
    """The same keys, plus the next free number for each row that has none."""
    out = dict(keys)
    top = {k: max((n for (kind, _), n in keys.items() if kind == k), default=0) for k in "OCS"}
    for kind, name in rows:
        if (kind, name) not in out:
            top[kind] += 1
            out[(kind, name)] = top[kind]
    return out


def append_new(all_keys: dict[tuple[str, str], int], path: Path = KEYS_PATH) -> list[str]:
    """Add lines for keys the file lacks. Existing lines are left as they are."""
    saved = read_keys(path)
    lines = [f"{kind}{num}\t{name}" for (kind, name), num in all_keys.items() if (kind, name) not in saved]
    if lines:
        old = path.read_text(encoding="utf-8") if path.exists() else HEADER
        path.write_text(old + "\n".join(lines) + "\n", encoding="utf-8")
    return lines
