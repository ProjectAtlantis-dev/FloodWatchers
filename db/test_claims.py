#!/usr/bin/env python3
"""Tests of the claim rules in solaris.db, using made-up or out-of-scope claims that are never seeded.

Run by engine.py on every ./runDb and ./runDb --check, or directly: python3 db/test_claims.py
"""

from __future__ import annotations

import sqlite3
from pathlib import Path

# Test fixtures, never seeded: (label, stratum, topic_id, contradictory value, statement)
LATE_REWRITE_FIXTURES = [
    ("Augustine (~396–430 CE)", 7, "human_mortality_origin", "inherited_peccatum_originale",
     "Guilt and mortality are inherited from Adam's sin."),
    ("Qur'an 54:13 (~610–632 CE)", 8, "flood_vessel_construction", "nailed_plank_vessel",
     "The Flood vessel is built of planks and nails."),
]


def verify_late_rewrites_are_defeated(conn: sqlite3.Connection) -> None:
    """Each late contradictory claim must lose to an earlier witness through v_rejected_claims alone,
    and the same late source must not be rejected when it agrees."""
    test_id = "__late_rewrite_test__"

    for label, stratum, topic, value, statement in LATE_REWRITE_FIXTURES:
        accepted = conn.execute("SELECT value FROM v_accepted_claims WHERE topic_id = ?", (topic,)).fetchone()
        assert accepted, f"No accepted claim on {topic} to test {label} against!"

        def defeats() -> list:
            return conn.execute(
                "SELECT earlier_stratum, later_stratum FROM v_rejected_claims "
                "WHERE topic_id = ? AND later_source_id = ?",
                (topic, test_id),
            ).fetchall()

        conn.execute("SAVEPOINT late_rewrite_test")
        try:
            conn.execute("INSERT INTO sources (id, label, stratum) VALUES (?, ?, ?)", (test_id, label, stratum))
            conn.execute(
                "INSERT INTO source_claims (source_id, topic_id, value, statement) VALUES (?, ?, ?, ?)",
                (test_id, topic, value, statement),
            )
            found = defeats()
            assert found, f"Late contradictory claim was not defeated: {label}"
            assert all(r["earlier_stratum"] < r["later_stratum"] for r in found), f"{label} defeated by a later witness!"

            conn.execute("UPDATE source_claims SET value = ? WHERE source_id = ?", (accepted["value"], test_id))
            assert not defeats(), f"{label} was defeated even though it agrees with the earliest witness!"
        finally:
            conn.execute("ROLLBACK TO late_rewrite_test")
            conn.execute("RELEASE late_rewrite_test")


# Rule tests on made-up questions: (rule, claims, expected defeats, expected undecided pairs)
#   claims:  (source, stratum, question, answer[, epistemic_status]), status defaults to 'text'
#   defeats: (loser, winner, resolution_type)
RULE_CASES = [
    ("physical evidence overrules a Stratum 0 text",
     [("rock", -3, "q", "no"), ("sumer", 0, "q", "yes")],
     {("sumer", "rock", "physical_defeat")}, set()),
    ("two Stratum 0 texts that disagree stay undecided",
     [("sumer_a", 0, "q", "clay"), ("sumer_b", 0, "q", "sprout")],
     set(), {frozenset({"sumer_a", "sumer_b"})}),
    ("two Stratum 0 texts that agree are not a conflict",
     [("sumer_a", 0, "q", "clay"), ("sumer_b", 0, "q", "clay")],
     set(), set()),
    ("a later text loses to both sides of an undecided question",
     [("sumer_a", 0, "q", "clay"), ("sumer_b", 0, "q", "sprout"), ("babylon", 1, "q", "blood")],
     {("babylon", "sumer_a", "witness_defeat"), ("babylon", "sumer_b", "witness_defeat")},
     {frozenset({"sumer_a", "sumer_b"})}),
    ("only the earliest source decides; a middle one that disagrees loses too",
     [("sumer", 0, "q", "x"), ("babylon", 1, "q", "y"), ("genesis", 4, "q", "z")],
     {("babylon", "sumer", "witness_defeat"), ("genesis", "sumer", "witness_defeat")}, set()),
    ("a late text that returns to the earliest answer is kept",
     [("sumer", 0, "q", "x"), ("babylon", 1, "q", "y"), ("genesis", 4, "q", "x")],
     {("babylon", "sumer", "witness_defeat")}, set()),
    ("with no Stratum 0 text, the earliest later text wins",
     [("babylon", 1, "q", "round"), ("genesis", 4, "q", "box")],
     {("genesis", "babylon", "witness_defeat")}, set()),
    ("an inference never defeats a text",
     [("guess", 0, "q", "x", "inference"), ("genesis", 4, "q", "y")],
     set(), set()),
    ("an earlier inference does not stop the earliest text from winning",
     [("guess", 0, "q", "x", "inference"), ("adapa", 2, "q", "y"), ("genesis", 4, "q", "z")],
     {("genesis", "adapa", "witness_defeat")}, set()),
    ("an inference beside a text neither makes the question undecided nor shares the win",
     [("guess", 0, "q", "x", "inference"), ("sumer", 0, "q", "y"), ("theory", 0, "q", "w", "inference"),
      ("genesis", 4, "q", "z")],
     {("genesis", "sumer", "witness_defeat")}, set()),
    ("equally old texts after Stratum 0 stay undecided when nothing earlier settles it",
     [("genesis", 4, "q", "x"), ("numbers", 4, "q", "y")],
     set(), {frozenset({"genesis", "numbers"})}),
    ("equally old later texts both lose, and are not undecided, when an earlier text settles it",
     [("sumer", 0, "q", "x"), ("genesis", 4, "q", "y"), ("numbers", 4, "q", "z")],
     {("genesis", "sumer", "witness_defeat"), ("numbers", "sumer", "witness_defeat")}, set()),
    ("Egypt (Stratum -1) and Sumer (Stratum 0) stay undecided when they disagree",
     [("egypt", -1, "q", "x"), ("sumer", 0, "q", "y")],
     set(), {frozenset({"egypt", "sumer"})}),
    ("Egypt defeats a later text as an earlier witness, not as physical evidence",
     [("egypt", -1, "q", "x"), ("genesis", 4, "q", "y")],
     {("genesis", "egypt", "witness_defeat")}, set()),
    ("different questions never contradict each other",
     [("sumer", 0, "q1", "x"), ("genesis", 4, "q2", "y")],
     set(), set()),
    ("two physical observations from different geologic strata do not defeat each other",
     [("anoxic", -4, "q", "no", "observation"), ("post_goe", -3, "q", "yes", "observation")],
     set(), set()),
]


def verify_claim_rules(conn: sqlite3.Connection) -> None:
    """Load each case into the real tables, read the real views, compare exactly, and roll back."""
    for rule, claims, want_defeats, want_undecided in RULE_CASES:
        conn.execute("SAVEPOINT claim_rule_test")
        try:
            for topic in {c[2] for c in claims}:
                conn.execute("INSERT INTO topics (id, description) VALUES (?, ?)", (f"__test_{topic}__", "test"))
            for source, stratum, topic, answer, *status in claims:
                conn.execute(
                    "INSERT INTO sources (id, label, stratum) VALUES (?, ?, ?)", (f"__test_{source}__", source, stratum)
                )
                conn.execute(
                    "INSERT INTO source_claims (source_id, topic_id, value, statement, epistemic_status) "
                    "VALUES (?, ?, ?, ?, ?)",
                    (f"__test_{source}__", f"__test_{topic}__", answer, "test", status[0] if status else "text"),
                )
            defeats = {
                (r["later_label"], r["earlier_label"], r["resolution_type"])
                for r in conn.execute("SELECT * FROM v_rejected_claims WHERE substr(topic_id, 1, 7) = '__test_'")
            }
            undecided = {
                frozenset({r["label_a"], r["label_b"]})
                for r in conn.execute("SELECT * FROM v_peer_conflicts WHERE substr(topic_id, 1, 7) = '__test_'")
            }
            assert defeats == want_defeats, f"Rule broken: {rule}. Expected {want_defeats}, got {defeats}"
            assert undecided == want_undecided, f"Rule broken: {rule}. Expected {want_undecided}, got {undecided}"
        finally:
            conn.execute("ROLLBACK TO claim_rule_test")
            conn.execute("RELEASE claim_rule_test")


def verify_figure_rules(conn: sqlite3.Connection) -> None:
    """A name change alone is no contradiction, an inferred match is not merged but is flagged, and keys are fixed."""
    conn.execute("SAVEPOINT figure_test")
    try:
        conn.execute("INSERT INTO figures (id, role) VALUES ('__test_figure__', 'test')")
        conn.execute("INSERT INTO topics (id, description, figure_id) VALUES ('__test_who__', 'test', '__test_figure__')")
        for source, stratum, name, link in [
            ("__test_old__", 0, "Oldname", "primary"),
            ("__test_new__", 2, "Newname", "translation"),
            ("__test_guess__", 5, "Guessname", "inference"),
        ]:
            conn.execute("INSERT INTO sources (id, label, stratum) VALUES (?, ?, ?)", (source, source, stratum))
            conn.execute(
                "INSERT INTO figure_names (figure_id, name, source_id, link) VALUES ('__test_figure__', ?, ?, ?)",
                (name, source, link),
            )
            conn.execute(
                "INSERT INTO source_claims (source_id, topic_id, value, statement) VALUES (?, '__test_who__', ?, 'test')",
                (source, name.lower()),
            )
        conn.execute("INSERT INTO figures (id, role) VALUES ('__test_other__', 'test')")
        add_name = "INSERT INTO figure_names (figure_id, name, source_id, link) VALUES ('__test_other__', 'Oldname', '__test_old__', ?)"
        try:
            conn.execute(add_name, ("primary",))
        except sqlite3.IntegrityError:
            pass
        else:
            raise AssertionError("One name was given to two figures in the same source!")
        conn.execute(add_name, ("inference",))  # a suspected match may reuse the name, and must change nothing below
        lost = {
            r["later_source_id"]
            for r in conn.execute("SELECT later_source_id FROM v_rejected_claims WHERE topic_id = '__test_who__'")
        }
        assert "__test_new__" not in lost, "A change of name alone was treated as a contradiction!"
        assert "__test_guess__" in lost, "An inferred match was silently merged with the original figure!"
        flagged = {
            r["later_source_id"]
            for r in conn.execute(
                "SELECT later_source_id FROM v_rejections_on_inferred_match WHERE topic_id = '__test_who__'"
            )
        }
        assert flagged == {"__test_guess__"}, f"Wrong rejections flagged as resting on an inferred match: {flagged}"
        try:
            conn.execute("UPDATE figures SET id = '__test_renamed__' WHERE id = '__test_figure__'")
        except sqlite3.IntegrityError as e:
            assert "stable key" in str(e), f"Figure key protected only by accident: {e}"
        else:
            raise AssertionError("A figure's stable key could be changed!")
    finally:
        conn.execute("ROLLBACK TO figure_test")
        conn.execute("RELEASE figure_test")


def verify_motif_trace(conn: sqlite3.Connection) -> None:
    """The walk goes back one tier at a time to the earliest holders, never sideways, forwards, or across motifs."""
    conn.execute("SAVEPOINT motif_test")
    try:
        for motif in ("__test_rib__", "__test_lone__"):
            conn.execute("INSERT INTO motifs (id, description) VALUES (?, 'test')", (motif,))
        for source, stratum, motif in [
            ("sumer_a", 0, "__test_rib__"), ("egypt", -1, "__test_rib__"), ("babylon", 2, "__test_rib__"),
            ("genesis", 4, "__test_rib__"), ("exile", 4, "__test_rib__"), ("enoch", 5, "__test_lone__"),
        ]:
            conn.execute("INSERT INTO sources (id, label, stratum) VALUES (?, 'test', ?)", (f"__test_{source}__", stratum))
            conn.execute(
                "INSERT INTO source_motifs (source_id, motif_id, detail) VALUES (?, ?, 'test')", (f"__test_{source}__", motif)
            )
        walk = {
            (r["start_source_id"].strip("_")[5:], r["source_id"].strip("_")[5:], r["depth"])
            for r in conn.execute("SELECT * FROM v_motif_trace WHERE substr(motif_id, 1, 7) = '__test_'")
        }
        want = {("babylon", "sumer_a", 1), ("babylon", "egypt", 1)}
        for late in ("genesis", "exile"):
            want |= {(late, "babylon", 1), (late, "sumer_a", 2), (late, "egypt", 2)}
        assert walk == want, f"Wrong motif walk: {walk ^ want}"
    finally:
        conn.execute("ROLLBACK TO motif_test")
        conn.execute("RELEASE motif_test")


def verify_all(conn: sqlite3.Connection) -> None:
    verify_late_rewrites_are_defeated(conn)
    verify_claim_rules(conn)
    verify_figure_rules(conn)
    verify_motif_trace(conn)


if __name__ == "__main__":
    db = sqlite3.connect(Path(__file__).resolve().parent.parent / "solaris.db")
    db.row_factory = sqlite3.Row
    try:
        verify_all(db)
    finally:
        db.close()
    print(f"{len(LATE_REWRITE_FIXTURES)} late-rewrite fixtures and {len(RULE_CASES)} rule cases, plus figure and motif rules: PASSED")
