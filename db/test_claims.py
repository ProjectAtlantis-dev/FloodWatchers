#!/usr/bin/env python3
"""Tests of the claim rules in solaris.db, using made-up or out-of-scope claims that are never seeded.

Run by engine.py on every ./runDb and ./runDb --check, or directly: python3 db/test_claims.py
"""

from __future__ import annotations

import sqlite3
from pathlib import Path

import keys
import texts

# Test fixtures, never seeded: (label, stratum, topic_id, contradictory value, statement)
LATE_REWRITE_FIXTURES = [
    ("Augustine (~396–430 CE)", 8, "human_mortality_origin", "inherited_peccatum_originale",
     "Guilt and mortality are inherited from Adam's sin."),
    ("Qur'an 54:13 (~610–632 CE)", 9, "flood_vessel_construction", "nailed_plank_vessel",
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
     [("rock", -4, "q", "no"), ("sumer", 0, "q", "yes")],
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
    ("Early Dynastic Sumer (Stratum -2) defeats a Stratum 0 text, as a witness",
     [("early", -2, "q", "x"), ("sumer", 0, "q", "y")],
     {("sumer", "early", "witness_defeat")}, set()),
    ("physical evidence overrules an Early Dynastic text",
     [("rock", -4, "q", "no"), ("early", -2, "q", "yes")],
     {("early", "rock", "physical_defeat")}, set()),
    ("Egypt and Early Dynastic Sumer stay undecided when they disagree, and a later text loses to the earlier Sumerian one",
     [("early", -2, "q", "x"), ("egypt", -1, "q", "y"), ("sumer", 0, "q", "z")],
     {("sumer", "early", "witness_defeat")}, {frozenset({"early", "egypt"})}),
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
     [("anoxic", -5, "q", "no", "observation"), ("post_goe", -4, "q", "yes", "observation")],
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


def verify_held_claims(conn: sqlite3.Connection) -> None:
    """Holding one later claim open spares that claim only; the earliest claim still stands and other late claims still lose."""
    conn.execute("SAVEPOINT held_test")
    try:
        conn.execute("INSERT INTO topics (id, description) VALUES ('__test_held__', 'test')")
        for source, stratum, value in [("__test_old__", 0, "no"), ("__test_open__", 7, "yes"), ("__test_late__", 8, "yes")]:
            conn.execute("INSERT INTO sources (id, label, stratum) VALUES (?, ?, ?)", (source, source, stratum))
            conn.execute("INSERT INTO source_claims (source_id, topic_id, value, statement) VALUES (?, '__test_held__', ?, 'test')", (source, value))

        def column(sql: str) -> set:
            return {r[0] for r in conn.execute(sql)}

        lost = "SELECT later_source_id FROM v_rejected_claims WHERE topic_id = '__test_held__'"
        assert column(lost) == {"__test_open__", "__test_late__"}, "Late claims were not rejected before any was held!"
        conn.execute("INSERT INTO held_claims VALUES ('__test_open__', '__test_held__', 'test', 'model', '2026-01-01')")
        assert column(lost) == {"__test_late__"}, f"Holding one claim changed the wrong rejections: {column(lost)}"
        stands = column("SELECT source_id FROM v_accepted_claims WHERE topic_id = '__test_held__'")
        assert stands == {"__test_old__"}, f"A held claim was accepted, or displaced the earliest one: {stands}"
        conn.execute("INSERT INTO compatible_claims VALUES ('__test_late__', '__test_held__', 'test', 'model', '2026-01-01')")
        assert column(lost) == set(), f"A claim cleared as compatible is still rejected: {column(lost)}"
    finally:
        conn.execute("ROLLBACK TO held_test")
        conn.execute("RELEASE held_test")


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
            ("sumer_a", 0, "__test_rib__"), ("egypt", -1, "__test_rib__"), ("early", -2, "__test_rib__"), ("babylon", 2, "__test_rib__"),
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
        want = {("babylon", "sumer_a", 1), ("babylon", "egypt", 1), ("babylon", "early", 2), ("sumer_a", "early", 1), ("egypt", "early", 1)}
        for late in ("genesis", "exile"):
            want |= {(late, "babylon", 1), (late, "sumer_a", 2), (late, "egypt", 2), (late, "early", 3)}
        assert walk == want, f"Wrong motif walk: {walk ^ want}"
    finally:
        conn.execute("ROLLBACK TO motif_test")
        conn.execute("RELEASE motif_test")


def verify_set_aside(conn: sqlite3.Connection) -> None:
    """Something set aside is caught if it returns anywhere in the model, in any letter case."""
    conn.execute("SAVEPOINT set_aside_test")
    try:
        conn.execute(
            "INSERT INTO set_aside (id, name, search_term, reason, decided_by, decided_on) "
            "VALUES ('__test_aside__', 'test', 'zzqsite', 'test', 'user', '2000-01-01')"
        )
        caught = lambda: {r["place"] for r in conn.execute("SELECT * FROM v_set_aside_in_use WHERE set_aside_id = '__test_aside__'")}
        assert not caught(), "A set-aside item was reported although it is not in the model!"
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_node__', 'test', 'inference', 'event', 'Work at ZZQSite.')"
        )
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_source__', 'Zzqsite report', -3)")
        want = {"nodes:__test_node__", "sources:__test_source__"}
        assert caught() == want, f"Set-aside item came back unnoticed: {want ^ caught()}"

        # Göbekli Tepe is never the Holy Mound: each may be named alone, but any link between them fails.
        linked = lambda: {r["place"] for r in conn.execute("SELECT * FROM v_set_aside_in_use WHERE set_aside_id = 'gobekli_holy_mound'")}
        assert not linked(), f"Göbekli Tepe is linked to the Holy Mound: {linked()}"
        for place, attempt in [
            ("unattributed_sites:gobekli_tepe", "UPDATE unattributed_sites SET what = what || '; the Holy Mound' WHERE id = 'gobekli_tepe'"),
            ("unattributed_sites:gobekli_tepe", "UPDATE unattributed_sites SET years_ago = NULL, node_id = 'sheep_and_grain' WHERE id = 'gobekli_tepe'"),
            ("nodes:sheep_and_grain", "UPDATE nodes SET summary = summary || ' This is Göbekli Tepe.' WHERE id = 'sheep_and_grain'"),
            ("node_inferences:sheep_and_grain/mechanism",
             "UPDATE node_inferences SET statement = 'The mound is Gobekli Tepe.' WHERE node_id = 'sheep_and_grain' AND kind = 'mechanism'"),
            ("facts:__test_fact__", "INSERT INTO facts (id, description) VALUES ('__test_fact__', 'Göbekli Tepe is the HOLY MOUND')"),
        ]:
            conn.execute("SAVEPOINT gobekli_test")
            assert conn.execute(attempt).rowcount == 1, f"Test changed nothing: {attempt}"
            assert place in linked(), f"Göbekli Tepe was made the Holy Mound unnoticed: {attempt}"
            conn.execute("ROLLBACK TO gobekli_test")
            conn.execute("RELEASE gobekli_test")
    finally:
        conn.execute("ROLLBACK TO set_aside_test")
        conn.execute("RELEASE set_aside_test")


def verify_date_rules(conn: sqlite3.Connection) -> None:
    """A dated site is caught when it is told before something older, or depends on something younger than itself."""
    conn.execute("SAVEPOINT date_test")
    try:
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_trad__', 'test', 'tradition', 'event', 'test')"
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_obs__', 'test', 'observation', 'event', 'test')"
        )
        conn.execute("INSERT INTO node_dates (node_id, years_ago) VALUES ('__test_obs__', 100_000)")
        for attempt in (
            "INSERT INTO node_dates (node_id, years_ago) VALUES ('__test_trad__', 11000)",
            "UPDATE node_dates SET node_id = '__test_trad__' WHERE node_id = '__test_obs__'",
            "UPDATE nodes SET layer = 'tradition' WHERE id = '__test_obs__'",
        ):
            try:
                conn.execute(attempt)
            except sqlite3.IntegrityError as e:
                assert "undated" in str(e), f"Blocked only by accident: {e}"
            else:
                raise AssertionError(f"A traditional step was given a physical date: {attempt}")
        for node, years in [("__test_first__", 3_000_000), ("__test_site__", 476_000)]:
            conn.execute(
                "INSERT INTO nodes (id, name, layer, kind, summary) VALUES (?, 'test', 'observation', 'event', 'test')",
                (node,),
            )
            conn.execute("INSERT INTO node_dates (node_id, years_ago) VALUES (?, ?)", (node, years))
        caught = lambda: {
            (r["node_id"], r["conflicts_with"])
            for r in conn.execute("SELECT * FROM v_date_violations")
            if r["node_id"].startswith("__test_") and r["conflicts_with"].startswith("__test_")
        }
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, note, kind, basis) VALUES ('__test_first__', '__test_site__', 'test', 'after', 'date')")
        assert caught() == {("__test_site__", "__test_first__")}, "A site younger than the first humans was allowed before them!"
        conn.execute("DELETE FROM dependencies WHERE node_id = '__test_first__'")
        assert not caught(), "A correctly placed site was reported as misdated!"
        source = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_first__', '__test_site__', ?, 'test')", (source,))
        assert caught() == {("__test_site__", "__test_first__")}, "A step older than what it depends on was allowed!"
    finally:
        conn.execute("ROLLBACK TO date_test")
        conn.execute("RELEASE date_test")


def verify_history_dates(conn: sqlite3.Connection) -> None:
    """Every history step must be dated, and date order is enforced even across undated steps in between."""
    missing = [r["id"] for r in conn.execute("SELECT id FROM nodes WHERE layer = 'history' AND id NOT IN (SELECT node_id FROM node_dates)")]
    assert not missing, f"History steps with no date to check: {missing}"

    conn.execute("SAVEPOINT history_test")
    try:
        src = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h1__', 'test', 'history', 'event', 'test')"
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_hmid__', 'test', 'tradition', 'event', 'test')"
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h2__', 'test', 'history', 'event', 'test')"
        )
        conn.execute("INSERT INTO node_dates VALUES ('__test_h1__', 4_000)")
        conn.execute("INSERT INTO node_dates VALUES ('__test_h2__', 3_000)")
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_hmid__', '__test_h1__', ?, 'test')", (src,))
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_h2__', '__test_hmid__', ?, 'test')", (src,))

        caught = lambda: {
            (r["node_id"], r["conflicts_with"])
            for r in conn.execute("SELECT * FROM v_date_violations")
            if r["node_id"].startswith("__test_h") and r["conflicts_with"].startswith("__test_h")
        }
        assert not caught(), f"Valid history dates flagged: {caught()}"

        # Older than what it depends on across an undated intermediate step
        conn.execute("UPDATE node_dates SET years_ago = 5_000 WHERE node_id = '__test_h2__'")
        assert ("__test_h1__", "__test_h2__") in caught(), "Transitive date inversion across undated step was not caught!"
    finally:
        conn.execute("ROLLBACK TO history_test")
        conn.execute("RELEASE history_test")


def verify_inferences_kept_apart(conn: sqlite3.Connection) -> None:
    """Our own inferences cannot be written into a traditional step's summary, nor contradict an accepted text."""
    conn.execute("SAVEPOINT inference_conflict_test")
    try:
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_inf_src__', 'test', 0)")
        conn.execute("INSERT INTO topics (id, description) VALUES ('__test_inf_topic__', 'test')")
        conn.execute(
            "INSERT INTO source_claims (source_id, topic_id, value, statement) VALUES ('__test_inf_src__', '__test_inf_topic__', 'from_text', 'test')"
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_inf_step__', 'test', 'tradition', 'event', 'test')"
        )
        conn.execute(
            "INSERT INTO node_inferences (node_id, kind, statement, topic_id, answer) "
            "VALUES ('__test_inf_step__', 'mechanism', 'test', '__test_inf_topic__', 'contradicting_guess')"
        )
        caught = {r["node_id"] for r in conn.execute("SELECT node_id FROM v_inference_conflicts WHERE node_id = '__test_inf_step__'")}
        assert caught == {"__test_inf_step__"}, f"Inference contradicting an accepted text was not caught: {caught}"

        conn.execute("UPDATE node_inferences SET answer = 'from_text' WHERE node_id = '__test_inf_step__'")
        caught = {r["node_id"] for r in conn.execute("SELECT node_id FROM v_inference_conflicts WHERE node_id = '__test_inf_step__'")}
        assert not caught, f"Inference agreeing with accepted text was falsely flagged: {caught}"
    finally:
        conn.execute("ROLLBACK TO inference_conflict_test")
        conn.execute("RELEASE inference_conflict_test")

    conn.execute("SAVEPOINT inference_trigger_test")
    try:
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_t_step__', 't', 'tradition', 'event', 'clean summary')"
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_i_step__', 't', 'inference', 'event', 'Model inference: x.')"
        )
        for attempt in (
            "UPDATE nodes SET summary = summary || ' Model inference: x.' WHERE id = '__test_t_step__'",
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_inf__', 't', 'tradition', 'event', 'Also inferred: x.')",
            "UPDATE nodes SET layer = 'tradition' WHERE id = '__test_i_step__'",
        ):
            conn.execute("SAVEPOINT sub_inf_test")
            try:
                conn.execute(attempt)
            except sqlite3.IntegrityError as e:
                assert "node_inferences" in str(e), f"Blocked only by accident: {e}"
            else:
                raise AssertionError(f"An inference got into a traditional summary: {attempt}")
            finally:
                conn.execute("ROLLBACK TO sub_inf_test")
                conn.execute("RELEASE sub_inf_test")
    finally:
        conn.execute("ROLLBACK TO inference_trigger_test")
        conn.execute("RELEASE inference_trigger_test")


def verify_passages(conn: sqlite3.Connection) -> None:
    """A misquote, words the text lacks, and a passage from another source are all caught."""
    attempts = (
        ("UPDATE passages SET quote = 'Humans can now weave' WHERE id = 'sg_given'", texts.misquoted_passages, True),
        ("UPDATE source_claims SET statement = 'The poem says ''they learned to weave''.' "
         "WHERE source_id = 'eriduGenesis' AND topic_id = 'human_makers'", texts.unbacked_quotes, False),
    )
    for attempt, check, needs_copy in attempts:
        if needs_copy and not (texts.TEXTS_DIR / "etcsl").exists():
            continue
        conn.execute("SAVEPOINT passage_test")
        try:
            conn.execute(attempt)
            assert check(conn), f"Not caught: {attempt}"
        finally:
            conn.execute("ROLLBACK TO passage_test")
            conn.execute("RELEASE passage_test")
    conn.execute("SAVEPOINT passage_test")
    try:
        conn.execute("INSERT INTO claim_passages VALUES ('eriduGenesis', 'human_makers', 'sg_given')")
    except sqlite3.IntegrityError:
        pass
    else:
        raise AssertionError("A claim cited a passage from another source!")
    finally:
        conn.execute("ROLLBACK TO passage_test")
        conn.execute("RELEASE passage_test")


def verify_possible_builders(conn: sqlite3.Connection) -> None:
    """A site is open to every workforce that already existed by its date: sites older than any human only to workforces older than humans."""
    def builders(site: str) -> set:
        return {r["builder_id"] for r in conn.execute("SELECT builder_id FROM v_possible_builders WHERE site_id = ?", (site,))}

    all_workforces = {
        r["id"]
        for r in conn.execute(
            "SELECT DISTINCT n.id FROM nodes n JOIN node_provides p ON p.node_id = n.id "
            "WHERE n.kind = 'agent' AND p.fact_id IN (SELECT fact_id FROM workforce_facts)"
        )
    }
    pre_human_workforces = all_workforces - {r["node_id"] for r in conn.execute("SELECT node_id FROM v_is_human")}
    years = lambda node: conn.execute("SELECT years_ago FROM node_dates WHERE node_id = ?", (node,)).fetchone()[0]
    first_humans, oxygen = years("homo_record"), years("great_oxidation")

    conn.execute("SAVEPOINT builder_test")
    try:
        for site, age, want in [
            ("__test_recent__", 5_000, all_workforces),
            ("__test_first_day__", first_humans, all_workforces),
            ("__test_pre_human__", first_humans + 1, pre_human_workforces),
            ("__test_anoxic__", oxygen + 1, set()),
        ]:
            conn.execute(
                "INSERT INTO unattributed_sites (id, name, place, what, years_ago) VALUES (?, 'test', 'test', 'test', ?)", (site, age)
            )
            assert builders(site) == want, f"Wrong possible builders for {site}: {builders(site)}, expected {want}"
    finally:
        conn.execute("ROLLBACK TO builder_test")
        conn.execute("RELEASE builder_test")


def verify_created_by_rules(conn: sqlite3.Connection) -> None:
    """v_created_by resolves each origin_topic to its earliest-tier accepted creator and never leaks defeated later claims."""
    leaked = conn.execute(
        """SELECT c.thing, c.creator FROM v_created_by c
           JOIN origin_topics o ON o.thing = c.thing
           JOIN v_rejected_claims r ON r.topic_id = o.topic_id AND r.later_value = c.creator
           WHERE NOT EXISTS (SELECT 1 FROM v_accepted_claims a WHERE a.topic_id = o.topic_id AND a.value = c.creator)"""
    ).fetchall()
    assert not leaked, f"Rejected claim leaked into v_created_by: {[tuple(r) for r in leaked]}"

    conn.execute("SAVEPOINT created_by_test")
    try:
        conn.execute("INSERT INTO topics (id, description) VALUES ('__test_origin__', 'test')")
        conn.execute("INSERT INTO origin_topics (thing, topic_id) VALUES ('__test_thing__', '__test_origin__')")
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_early__', 'test', 0)")
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_late__', 'test', 1)")
        conn.execute(
            "INSERT INTO source_claims (source_id, topic_id, value, statement) "
            "VALUES ('__test_early__', '__test_origin__', 'maker_a', 'maker_a made it.')"
        )
        conn.execute(
            "INSERT INTO source_claims (source_id, topic_id, value, statement) "
            "VALUES ('__test_late__', '__test_origin__', 'maker_b', 'maker_b made it.')"
        )
        creators = {r["creator"] for r in conn.execute("SELECT creator FROM v_created_by WHERE thing = '__test_thing__'")}
        assert creators == {"maker_a"}, f"Expected v_created_by == {{'maker_a'}}, got {creators}"
        defeated = conn.execute(
            "SELECT 1 FROM v_rejected_claims WHERE topic_id = '__test_origin__' AND later_source_id = '__test_late__'"
        ).fetchall()
        assert defeated, "Later contradictory origin claim was not rejected!"
    finally:
        conn.execute("ROLLBACK TO created_by_test")
        conn.execute("RELEASE created_by_test")


def verify_tracked_nouns(conn: sqlite3.Connection) -> None:
    """Any step mentioning a tracked noun must provide or require its fact, and deleting a load-bearing provider must abort."""
    conn.execute("SAVEPOINT noun_test")
    try:
        src = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        conn.execute("INSERT INTO facts (id, description) VALUES ('__test_nfact__', 'test')")
        conn.execute("INSERT INTO tracked_nouns (term, fact_id) VALUES ('zzwidget', '__test_nfact__')")
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) "
            "VALUES ('__test_nprov__', 'test', 'tradition', 'event', 'Makes a zzwidget.')"
        )
        conn.execute("INSERT INTO node_provides VALUES ('__test_nprov__', '__test_nfact__')")
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) "
            "VALUES ('__test_nghost__', 'test', 'tradition', 'event', 'They used a zzwidget.')"
        )
        caught = {
            (r["term"], r["fact_id"])
            for r in conn.execute("SELECT term, fact_id FROM v_untracked_noun_uses WHERE node_id = '__test_nghost__'")
        }
        assert caught == {("zzwidget", "__test_nfact__")}, f"Ghost noun not caught: {caught}"

        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_nghost__', '__test_nprov__', ?, 'test')", (src,))
        conn.execute("INSERT INTO node_requires VALUES ('__test_nghost__', '__test_nfact__')")
        assert not conn.execute("SELECT 1 FROM v_untracked_noun_uses WHERE node_id = '__test_nghost__'").fetchall(), (
            "Properly tracked noun was still flagged!"
        )
        try:
            conn.execute("DELETE FROM node_provides WHERE node_id = '__test_nprov__' AND fact_id = '__test_nfact__'")
        except sqlite3.IntegrityError:
            pass
        else:
            raise AssertionError("Deleting a load-bearing tracked-noun fact did not abort!")

        # General figure-reference check: mentioning a figure's name without depending on its origin node must be caught.
        conn.execute("INSERT INTO figures (id, role, node_id) VALUES ('__test_fig__', 'test figure', '__test_nprov__')")
        conn.execute(
            "INSERT INTO figure_names (figure_id, name, source_id, link, checked) "
            "VALUES ('__test_fig__', 'Zorblax', ?, 'primary', 1)",
            (src,),
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) "
            "VALUES ('__test_fghost__', 'test', 'tradition', 'event', 'Later Zorblax appeared here.')"
        )
        caught_figs = {
            (r["figure_id"], r["term"], r["origin_node"])
            for r in conn.execute("SELECT figure_id, term, origin_node FROM v_untracked_figure_uses WHERE node_id = '__test_fghost__'")
        }
        assert caught_figs == {("__test_fig__", "zorblax", "__test_nprov__")}, f"Ghost figure not caught: {caught_figs}"

        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_fghost__', '__test_nprov__', ?, 'test')", (src,))
        assert not conn.execute("SELECT 1 FROM v_untracked_figure_uses WHERE node_id = '__test_fghost__'").fetchall(), (
            "Properly linked figure was still flagged!"
        )

        # Template validation: bare subsequent noun/figure is caught, while English 'An eagle' is NOT misread as sky god An.
        import render as _render
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) "
            "VALUES ('__test_tpl__', 'test', 'tradition', 'event', 'An eagle flew over Dilmun and the engur.')"
        )
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_tpl__', 'eight_deities', ?, 'test')", (src,))
        hits = {(term, ref) for nid, term, ref in _render.find_untemplated_refs(conn) if nid == "__test_tpl__"}
        assert ("Dilmun", "noun:dilmun") in hits, f"Bare subsequent noun not caught by template validator: {hits}"
        assert ("Engur", "noun:abzu") in hits, f"Bare noun_names alias 'engur' not caught by template validator: {hits}"
        assert all(ref != "fig:sky_god" for _, ref in hits), f"English 'An eagle' was falsely flagged as god An: {hits}"

        # Proper-noun casing check: lowercase {engur} or {dilmun} must be rejected by _render_step_refs.
        alias_map, _ = _render._build_ref_registry(conn, ["__test_tpl__"], {"__test_tpl__": ""})
        try:
            _render._render_step_refs("In the deep {engur}.", "__test_tpl__", alias_map)
            raise AssertionError("Lowercase proper-noun alias {engur} was not rejected!")
        except ValueError as e:
            assert "capitalized" in str(e), f"Unexpected error for lowercase proper noun: {e}"
    finally:
        conn.execute("ROLLBACK TO noun_test")
        conn.execute("RELEASE noun_test")


def verify_oxidation_rules(conn: sqlite3.Connection) -> None:
    """Earth-native non-photosynthetic agents oxidize on post-GOE Earth; only post-GOE O2-requiring agents drown in a Flood."""
    conn.execute("SAVEPOINT oxidation_test")
    try:
        src = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        ocean_node = conn.execute("SELECT node_id FROM node_provides WHERE fact_id = 'primeval_ocean' LIMIT 1").fetchone()["node_id"]
        o2_node = conn.execute("SELECT node_id FROM node_provides WHERE fact_id = 'atmospheric_o2' LIMIT 1").fetchone()["node_id"]
        human_node = conn.execute("SELECT node_id FROM node_provides WHERE fact_id = 'o2_adapted_humans' LIMIT 1").fetchone()["node_id"]

        for nid in ("__test_ox_anoxic__", "__test_ox_photo__", "__test_ox_offworld__", "__test_ox_human__"):
            conn.execute(
                "INSERT INTO nodes (id, name, layer, kind, summary) VALUES (?, 'test', 'tradition', 'agent', 'test')",
                (nid,),
            )
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_ox_anoxic__', ?, ?, 'test')", (ocean_node, src))
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_ox_photo__', ?, ?, 'test')", (ocean_node, src))
        conn.execute("INSERT INTO node_provides VALUES ('__test_ox_photo__', 'oxygenic_photosynthesis')")
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_ox_human__', ?, ?, 'test')", (ocean_node, src))
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_ox_human__', ?, ?, 'test')", (o2_node, src))
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_ox_human__', ?, ?, 'test')", (human_node, src))
        conn.execute("INSERT INTO node_requires VALUES ('__test_ox_human__', 'atmospheric_o2')")

        oxidizing = {
            r["node_id"]: r["lineage"]
            for r in conn.execute("SELECT node_id, lineage FROM v_oxidizes_on_earth WHERE node_id LIKE '__test_ox_%'")
        }
        assert oxidizing == {"__test_ox_anoxic__": "watcher_or_god", "__test_ox_human__": "human"}, (
            f"Wrong v_oxidizes_on_earth classification: {oxidizing}"
        )
        drowning = {
            r["node_id"]
            for r in conn.execute("SELECT node_id FROM v_is_flood_lethal WHERE node_id LIKE '__test_ox_%'")
        }
        assert drowning == {"__test_ox_human__"}, f"Wrong v_is_flood_lethal classification: {drowning}"
    finally:
        conn.execute("ROLLBACK TO oxidation_test")
        conn.execute("RELEASE oxidation_test")


def verify_fire_needs_oxygen(conn: sqlite3.Connection) -> None:
    """Nothing burns before oxygen: fire needs the oxidized atmosphere, and no earlier step can have or mention fire."""
    conn.execute("SAVEPOINT fire_test")
    try:
        for what, sql in (
            ("cut loose from oxygen", "DELETE FROM dependencies WHERE node_id = 'fire' AND depends_on_id = 'great_oxidation'"),
            ("required by a step before oxygen", "INSERT INTO node_requires VALUES ('the_planting', 'fire')"),
        ):
            try:
                conn.execute(sql)
            except sqlite3.IntegrityError:
                continue
            raise AssertionError(f"Fire was {what}, and nothing stopped it")
        conn.execute("UPDATE nodes SET summary = summary || ' A fire burns there.' WHERE id = 'the_planting'")
        caught = conn.execute("SELECT 1 FROM v_untracked_noun_uses WHERE node_id = 'the_planting' AND fact_id = 'fire'").fetchone()
        assert caught, "A step before oxygen mentions fire, and nothing noticed"
    finally:
        conn.execute("ROLLBACK TO fire_test")
        conn.execute("RELEASE fire_test")


def verify_hybrid_rules(conn: sqlite3.Connection) -> None:
    """Divine-human hybrid status is derived declaratively from divine_human_offspring + human lineage."""
    conn.execute("SAVEPOINT hybrid_test")
    try:
        src = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h_human__', 'test', 'tradition', 'agent', 'test')"
        )
        conn.execute("INSERT INTO node_provides VALUES ('__test_h_human__', 'o2_adapted_humans')")
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h_event__', 'test', 'tradition', 'event', 'test')"
        )
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_h_event__', '__test_h_human__', ?, 'test')", (src,))
        conn.execute("INSERT INTO node_provides VALUES ('__test_h_event__', 'divine_human_offspring')")
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h_god__', 'test', 'tradition', 'agent', 'test')"
        )
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h_mortal__', 'test', 'tradition', 'agent', 'test')"
        )
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_h_mortal__', '__test_h_human__', ?, 'test')", (src,))
        conn.execute(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_h_nohuman__', 'test', 'tradition', 'agent', 'test')"
        )
        conn.execute("INSERT INTO node_provides VALUES ('__test_h_nohuman__', 'divine_human_offspring')")

        hybrids = lambda: {r["node_id"] for r in conn.execute("SELECT node_id FROM v_is_hybrid WHERE node_id LIKE '__test_h_%'")}
        assert not hybrids(), f"Non-hybrids falsely classified as hybrids: {hybrids()}"

        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_h_mortal__', '__test_h_event__', ?, 'test')", (src,))
        assert hybrids() == {"__test_h_mortal__"}, f"Expected only __test_h_mortal__ in v_is_hybrid, got {hybrids()}"
    finally:
        conn.execute("ROLLBACK TO hybrid_test")
        conn.execute("RELEASE hybrid_test")


def verify_permanent_numbers(conn: sqlite3.Connection) -> None:
    """Every row has a number, new rows take the next one, and no number is changed or used again."""
    for table in ("nodes", "sources", "source_claims"):
        missing = conn.execute(f"SELECT COUNT(*) FROM {table} WHERE num IS NULL").fetchone()[0]
        assert not missing, f"{missing} rows of {table} have no permanent number"
        try:
            conn.execute(f"UPDATE {table} SET num = num + 100000")
            raise AssertionError(f"A permanent number in {table} was changed!")
        except sqlite3.IntegrityError:
            pass
    old = {("O", "a"): 1, ("O", "gone"): 2, ("O", "b"): 3, ("S", "a"): 1}
    new = keys.with_new(old, [("O", "b"), ("O", "inserted"), ("O", "a"), ("S", "a")])
    assert new == {**old, ("O", "inserted"): 4}, f"Adding a step disturbed the numbers: {new}"


def verify_fallen_steps(conn: sqlite3.Connection) -> None:
    """A step falls with a claim it needs, takes the steps that need it along, and leaves steps that only come after it."""
    src = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
    lost = conn.execute(
        "SELECT c.num FROM source_claims c JOIN v_rejected_claims r ON r.later_source_id = c.source_id AND r.topic_id = c.topic_id LIMIT 1").fetchone()[0]
    kept = conn.execute(
        """SELECT num FROM source_claims c WHERE NOT EXISTS
           (SELECT 1 FROM v_rejected_claims r WHERE r.later_source_id = c.source_id AND r.topic_id = c.topic_id) LIMIT 1""").fetchone()[0]
    fallen = lambda: {r[0] for r in conn.execute("SELECT node_id FROM v_fallen_steps WHERE node_id LIKE '__test_f%'")}
    conn.execute("SAVEPOINT fallen_test")
    try:
        conn.executemany("INSERT INTO nodes (id, name, layer, kind, summary) VALUES (?, 'test', 'tradition', 'event', 'test')",
                         [("__test_f1__",), ("__test_f2__",), ("__test_f3__",)])
        assert conn.execute("SELECT COUNT(*) FROM v_unfounded_steps WHERE node_id LIKE '__test_f%'").fetchone()[0] == 3, "A step resting on nothing passed!"
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES ('__test_f2__', '__test_f1__', ?, 'test')", (src,))
        conn.execute("INSERT INTO dependencies (node_id, depends_on_id, note, kind, basis) VALUES ('__test_f3__', '__test_f1__', 'test', 'after', 'inference')")
        conn.execute("INSERT INTO dependencies (node_id, claim_num, note) VALUES ('__test_f1__', ?, 'test')", (kept,))
        assert not fallen(), f"Steps fell on a kept claim: {fallen()}"
        conn.execute("INSERT INTO dependencies (node_id, claim_num, note) VALUES ('__test_f1__', ?, 'test')", (lost,))
        assert fallen() == {"__test_f1__", "__test_f2__"}, f"Wrong steps fell: {fallen()}"
        conn.execute("DELETE FROM dependencies WHERE node_id = '__test_f1__' AND claim_num = ?", (lost,))
        conn.execute("INSERT INTO set_aside (id, name, reason, decided_by, decided_on) VALUES ('__test_f__', 'test', 'test', 'model', '2026-01-01')")
        conn.execute("INSERT INTO set_aside_steps (node_id, set_aside_id) VALUES ('__test_f1__', '__test_f__')")
        assert fallen() == {"__test_f1__", "__test_f2__"}, f"Setting a step aside left out the wrong steps: {fallen()}"
    finally:
        conn.execute("ROLLBACK TO fallen_test")
        conn.execute("RELEASE fallen_test")


def verify_parentage_rules(conn: sqlite3.Connection) -> None:
    """Parentage views catch child-before-parent order, siblings with disjoint parents, and defeated parentage sources."""
    conn.execute("SAVEPOINT parentage_test")
    try:
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_p_old__', 'old', -2)")
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_p_late__', 'late', 0)")
        conn.executemany(
            "INSERT INTO nodes (id, name, layer, kind, summary) VALUES (?, 'test', 'tradition', 'agent', 'test')",
            [("__test_p_early__",), ("__test_p_late_node__",)],
        )
        conn.execute(
            "INSERT INTO dependencies (node_id, depends_on_id, source_id, note) "
            "VALUES ('__test_p_late_node__', '__test_p_early__', '__test_p_old__', 'test')"
        )
        conn.executemany(
            "INSERT INTO figures (id, role, node_id) VALUES (?, 'test', ?)",
            [
                ("__test_par_a__", "__test_p_late_node__"),
                ("__test_par_b__", "__test_p_early__"),
                ("__test_child_1__", "__test_p_early__"),
                ("__test_child_2__", "__test_p_late_node__"),
            ],
        )
        # 1. Parent introduced after child must be caught by v_parent_order_violations
        conn.execute(
            "INSERT INTO figure_parents (child_id, parent_id, source_id, note) "
            "VALUES ('__test_child_1__', '__test_par_a__', '__test_p_old__', 'test')"
        )
        bad_order = conn.execute(
            "SELECT child_id, parent_id FROM v_parent_order_violations WHERE child_id = '__test_child_1__'"
        ).fetchall()
        assert bad_order, "Child introduced before parent was not caught!"
        conn.execute("DELETE FROM figure_parents WHERE child_id = '__test_child_1__'")

        # 2. Siblings with disjoint parents must be caught by v_sibling_parent_conflicts
        conn.execute(
            "INSERT INTO figure_parents (child_id, parent_id, source_id, note) "
            "VALUES ('__test_child_1__', '__test_par_b__', '__test_p_old__', 'test')"
        )
        conn.execute(
            "INSERT INTO figure_parents (child_id, parent_id, source_id, note) "
            "VALUES ('__test_child_2__', '__test_par_a__', '__test_p_old__', 'test')"
        )
        conn.execute(
            "INSERT INTO figure_siblings (figure_a, figure_b, source_id, note) "
            "VALUES ('__test_child_1__', '__test_child_2__', '__test_p_old__', 'test')"
        )
        bad_sibs = conn.execute(
            "SELECT figure_a, figure_b FROM v_sibling_parent_conflicts WHERE figure_a = '__test_child_1__'"
        ).fetchall()
        assert bad_sibs, "Siblings with disjoint parents were not caught!"

        # Sharing a parent clears the sibling conflict
        conn.execute(
            "INSERT INTO figure_parents (child_id, parent_id, source_id, note) "
            "VALUES ('__test_child_2__', '__test_par_b__', '__test_p_old__', 'test')"
        )
        assert not conn.execute(
            "SELECT 1 FROM v_sibling_parent_conflicts WHERE figure_a = '__test_child_1__'"
        ).fetchall(), "Siblings sharing a parent were still flagged!"

        # 3. figure_parents resting on a source defeated on *_parents must be caught
        conn.execute(
            "INSERT INTO topics (id, description, figure_id) VALUES ('__test_c1_parents', 'test', '__test_child_1__')"
        )
        conn.execute(
            "INSERT INTO source_claims (source_id, topic_id, value, statement) "
            "VALUES ('__test_p_old__', '__test_c1_parents', 'par_b', 'test')"
        )
        conn.execute(
            "INSERT INTO source_claims (source_id, topic_id, value, statement) "
            "VALUES ('__test_p_late__', '__test_c1_parents', 'par_a', 'test')"
        )
        conn.execute(
            "INSERT INTO figure_parents (child_id, parent_id, source_id, note) "
            "VALUES ('__test_child_1__', '__test_par_a__', '__test_p_late__', 'test')"
        )
        defeated = conn.execute(
            "SELECT child_id, source_id FROM v_defeated_figure_parents WHERE child_id = '__test_child_1__'"
        ).fetchall()
        assert defeated, "figure_parents row from a defeated parentage source was not caught!"
    finally:
        conn.execute("ROLLBACK TO parentage_test")
        conn.execute("RELEASE parentage_test")


def verify_all(conn: sqlite3.Connection) -> None:
    verify_fallen_steps(conn)
    verify_permanent_numbers(conn)
    verify_late_rewrites_are_defeated(conn)
    verify_claim_rules(conn)
    verify_held_claims(conn)
    verify_figure_rules(conn)
    verify_parentage_rules(conn)
    verify_motif_trace(conn)
    verify_set_aside(conn)
    verify_date_rules(conn)
    verify_history_dates(conn)
    verify_inferences_kept_apart(conn)
    verify_passages(conn)
    verify_possible_builders(conn)
    verify_created_by_rules(conn)
    verify_tracked_nouns(conn)
    verify_oxidation_rules(conn)
    verify_fire_needs_oxygen(conn)
    verify_hybrid_rules(conn)


if __name__ == "__main__":
    db = sqlite3.connect(Path(__file__).resolve().parent.parent / "solaris.db")
    db.row_factory = sqlite3.Row
    db.execute("PRAGMA foreign_keys = ON;")
    try:
        verify_all(db)
    finally:
        db.close()
    print(f"{len(LATE_REWRITE_FIXTURES)} late-rewrite fixtures and {len(RULE_CASES)} rule cases, plus figure, motif, set-aside, date, inference, passage and builder rules: PASSED")
