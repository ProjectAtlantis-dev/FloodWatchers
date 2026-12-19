#!/usr/bin/env python3
"""Tests of the claim rules in solaris.db, using made-up or out-of-scope claims that are never seeded.

Run by engine.py on every ./runDb and ./runDb --check, or directly: python3 db/test_claims.py
"""

from __future__ import annotations

import sqlite3
from pathlib import Path

import texts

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
        conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_source__', 'Zzqsite report', -2)")
        want = {"nodes:__test_node__", "sources:__test_source__"}
        assert caught() == want, f"Set-aside item came back unnoticed: {want ^ caught()}"
    finally:
        conn.execute("ROLLBACK TO set_aside_test")
        conn.execute("RELEASE set_aside_test")


def verify_date_rules(conn: sqlite3.Connection) -> None:
    """A dated site is caught when it sits in too early a stratum, or depends on something younger than itself."""
    conn.execute("SAVEPOINT date_test")
    try:
        for attempt in (
            "INSERT INTO node_dates (node_id, years_ago) VALUES ('sheep_and_grain', 11000)",
            "UPDATE node_dates SET node_id = 'sheep_and_grain' WHERE node_id = 'homo_record'",
            "UPDATE nodes SET layer = 'tradition' WHERE id = 'homo_record'",
        ):
            try:
                conn.execute(attempt)
            except sqlite3.IntegrityError as e:
                assert "undated" in str(e), f"Blocked only by accident: {e}"
            else:
                raise AssertionError(f"A traditional step was given a physical date: {attempt}")
        for node, stratum, years in [("__test_first__", -2, 3_000_000), ("__test_site__", -3, 476_000)]:
            conn.execute(
                "INSERT INTO nodes (id, name, stratum, layer, kind, summary) VALUES (?, 'test', ?, 'observation', 'event', 'test')",
                (node, stratum),
            )
            conn.execute("INSERT INTO node_dates (node_id, years_ago) VALUES (?, ?)", (node, years))
        caught = lambda: {
            (r["node_id"], r["conflicts_with"])
            for r in conn.execute("SELECT * FROM v_date_violations")
            if r["node_id"].startswith("__test_") and r["conflicts_with"].startswith("__test_")
        }
        assert caught() == {("__test_site__", "__test_first__")}, "A site younger than the first humans was allowed before them!"
        conn.execute("UPDATE nodes SET stratum = -2 WHERE id = '__test_site__'")
        assert not caught(), "A correctly placed site was reported as misdated!"
        source = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        conn.execute("INSERT INTO dependencies VALUES ('__test_first__', '__test_site__', ?, 'test')", (source,))
        assert caught() == {("__test_first__", "__test_site__")}, "A step older than what it depends on was allowed!"
    finally:
        conn.execute("ROLLBACK TO date_test")
        conn.execute("RELEASE date_test")


def verify_history_dates(conn: sqlite3.Connection) -> None:
    """Written history is checked too, even when undated steps lie between two dated ones."""
    caught = lambda: {(r["node_id"], r["conflicts_with"]) for r in conn.execute("SELECT * FROM v_date_violations")}
    missing = [r["id"] for r in conn.execute("SELECT id FROM nodes WHERE layer = 'history' AND id NOT IN (SELECT node_id FROM node_dates)")]
    assert not missing, f"History steps with no date to check: {missing}"
    for node, years, other in [
        ("merneptah_israel", 4_000, ("merneptah_israel", "hammurabi_delegation")),  # direct dependency
        ("hammurabi_delegation", 3_000_000, ("hammurabi_delegation", "homo_record")),  # only undated steps in between
        ("hammurabi_delegation", 2_000, ("hammurabi_delegation", "merneptah_israel")),  # too young for its stratum
    ]:
        conn.execute("SAVEPOINT history_test")
        try:
            conn.execute("UPDATE node_dates SET years_ago = ? WHERE node_id = ?", (years, node))
            assert other in caught(), f"{node} at {years} years ago was not caught against {other[1]}!"
        finally:
            conn.execute("ROLLBACK TO history_test")
            conn.execute("RELEASE history_test")


def verify_inferences_kept_apart(conn: sqlite3.Connection) -> None:
    """Our own inferences cannot be written into a traditional step's summary, nor contradict an accepted text."""
    conn.execute("SAVEPOINT labor_test")
    try:  # "Organized human labor begins here" once stood at Sheep and Grain, long after humans were made to work.
        conn.execute("UPDATE node_inferences SET answer = 'with_sheep_and_grain' WHERE topic_id = 'human_labor_start'")
        caught = {r["node_id"] for r in conn.execute("SELECT node_id FROM v_inference_conflicts")}
        assert caught == {"sheep_and_grain"}, f"Labor starting after humans were made to work was not caught: {caught}"
    finally:
        conn.execute("ROLLBACK TO labor_test")
        conn.execute("RELEASE labor_test")
    for attempt in (
        "UPDATE nodes SET summary = summary || ' Model inference: x.' WHERE id = 'humans'",
        "INSERT INTO nodes (id, name, layer, kind, summary) VALUES ('__test_inf__', 't', 'tradition', 'event', 'Also inferred: x.')",
        "UPDATE nodes SET layer = 'tradition' WHERE id = 'terraforming_pause'",
    ):
        conn.execute("SAVEPOINT inference_test")
        try:
            conn.execute(attempt)
        except sqlite3.IntegrityError as e:
            assert "node_inferences" in str(e), f"Blocked only by accident: {e}"
        else:
            raise AssertionError(f"An inference got into a traditional summary: {attempt}")
        finally:
            conn.execute("ROLLBACK TO inference_test")
            conn.execute("RELEASE inference_test")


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
    """Kalambo Falls is open to Watchers and humans alike; a site from before the first humans is open to Watchers only."""
    def builders(site: str) -> set:
        return {r["builder_id"] for r in conn.execute("SELECT builder_id FROM v_possible_builders WHERE site_id = ?", (site,))}

    def date_of(node: str) -> int:
        return conn.execute("SELECT years_ago FROM node_dates WHERE node_id = ?", (node,)).fetchone()["years_ago"]

    assert builders("kalambo_falls") == {"watchers", "humans"}, f"Builders of Kalambo Falls: {builders('kalambo_falls')}"
    first_humans, oxygen = date_of("homo_record"), date_of("great_oxidation")
    conn.execute("SAVEPOINT builder_test")
    try:
        for site, years, era, want in [
            ("__test_recent__", 5_000, -2, {"watchers", "humans"}),
            ("__test_first_day__", first_humans, -2, {"watchers", "humans"}),
            ("__test_pre_human__", first_humans + 1, -3, {"watchers"}),
            ("__test_anoxic__", oxygen + 1, -4, set()),
        ]:
            conn.execute(
                "INSERT INTO unattributed_sites (id, name, place, what, years_ago) VALUES (?, 'test', 'test', 'test', ?)", (site, years)
            )
            got = conn.execute("SELECT stratum FROM v_site_eras WHERE id = ?", (site,)).fetchone()["stratum"]
            assert got == era, f"{site} put in stratum {got}, expected {era}"
            assert builders(site) == want, f"Wrong possible builders for {site}: {builders(site)}, expected {want}"
    finally:
        conn.execute("ROLLBACK TO builder_test")
        conn.execute("RELEASE builder_test")


def verify_pre_human_food_origins(conn: sqlite3.Connection) -> None:
    """Who created bread, beer, and farming/weaving resolves to watchers; claims that humans invented them resolve false."""
    for thing, topic, statement in [
        ("bread", "bread_origin", "Humans invented bread."),
        ("beer", "beer_origin", "Humans invented beer."),
        ("farming_and_weaving", "farming_and_weaving_origin", "Humans invented farming and weaving."),
    ]:
        creators = {r["creator"] for r in conn.execute("SELECT creator FROM v_created_by WHERE thing = ?", (thing,))}
        assert creators == {"watchers"}, f"Expected created_by(?Who, {thing}) == {{'watchers'}}, got {creators}"
        assert not conn.execute(
            "SELECT 1 FROM v_created_by WHERE creator = 'humans' AND thing = ?", (thing,)
        ).fetchall(), f"created_by(humans, {thing}) must resolve false!"
        conn.execute("SAVEPOINT food_origin_test")
        try:
            conn.execute("INSERT INTO sources (id, label, stratum) VALUES ('__test_food__', 'test', 1)")
            conn.execute(
                "INSERT INTO source_claims (source_id, topic_id, value, statement) VALUES ('__test_food__', ?, 'humans', ?)",
                (topic, statement),
            )
            defeated = conn.execute(
                "SELECT 1 FROM v_rejected_claims WHERE topic_id = ? AND later_source_id = '__test_food__'",
                (topic,),
            ).fetchall()
            assert defeated, f"Claim that humans created {thing} was not rejected!"
            assert not conn.execute(
                "SELECT 1 FROM v_created_by WHERE creator = 'humans' AND thing = ?", (thing,)
            ).fetchall(), f"Rejected human claim leaked into v_created_by for {thing}!"
        finally:
            conn.execute("ROLLBACK TO food_origin_test")
            conn.execute("RELEASE food_origin_test")


def verify_tracked_nouns(conn: sqlite3.Connection) -> None:
    """Any step mentioning a tracked noun must provide or require it, and removing pre-human bread/beer must abort."""
    conn.execute("SAVEPOINT noun_test")
    try:
        conn.execute(
            "INSERT INTO nodes (id, name, stratum, layer, kind, summary) "
            "VALUES ('__test_ghost__', 'test', 0, 'tradition', 'event', 'They drank beer and ate bread.')"
        )
        caught = {
            (r["term"], r["fact_id"])
            for r in conn.execute("SELECT term, fact_id FROM v_untracked_noun_uses WHERE node_id = '__test_ghost__'")
        }
        assert caught == {("beer", "beer"), ("bread", "bread")}, f"Ghost nouns not caught: {caught}"

        for fact in ("bread", "beer"):
            try:
                conn.execute("DELETE FROM node_provides WHERE node_id = 'terraforming_infra' AND fact_id = ?", (fact,))
            except sqlite3.IntegrityError:
                pass
            else:
                raise AssertionError(f"Deleting pre-human {fact} did not abort even though impaired_prototypes requires it!")
    finally:
        conn.execute("ROLLBACK TO noun_test")
        conn.execute("RELEASE noun_test")


def verify_oxidation_rules(conn: sqlite3.Connection) -> None:
    """Watchers and humans both oxidize on post-GOE Earth outside Dilmun, while only O2-breathing humans drown in a Flood."""
    oxidizing = {r["node_id"] for r in conn.execute("SELECT node_id FROM v_oxidizes_on_earth")}
    assert {"watchers", "humans", "homo_record"}.issubset(oxidizing), f"Expected watchers and humans to oxidize on Earth, got {oxidizing}"
    assert "plants_cyanobacteria" not in oxidizing, "Photosynthetic O2 producers should not be listed as oxidizing agents!"
    drowning = {r["node_id"] for r in conn.execute("SELECT node_id FROM v_is_flood_lethal")}
    assert "humans" in drowning and "watchers" not in drowning, f"Wrong flood lethality: {drowning}"


def verify_hybrid_rules(conn: sqlite3.Connection) -> None:
    """Divine-human hybrid status is derived declaratively from divine_human_offspring + human lineage."""
    hybrids = {r["node_id"] for r in conn.execute("SELECT node_id FROM v_is_hybrid")}
    assert "gilgamesh" in hybrids, f"Expected gilgamesh in v_is_hybrid, got {hybrids}"
    for non_hybrid in ("humans", "homo_record", "enki", "ninhursag", "watchers", "eight_deities"):
        assert non_hybrid not in hybrids, f"{non_hybrid} should not be classified as a hybrid!"

    conn.execute("SAVEPOINT hybrid_test")
    try:
        src = conn.execute("SELECT id FROM sources LIMIT 1").fetchone()["id"]
        conn.execute(
            "INSERT INTO nodes (id, name, stratum, layer, kind, summary) "
            "VALUES ('__test_mortal__', 'test', 1, 'tradition', 'agent', 'test')"
        )
        conn.execute("INSERT INTO dependencies VALUES ('__test_mortal__', 'humans', ?, 'test')", (src,))
        assert not conn.execute("SELECT 1 FROM v_is_hybrid WHERE node_id = '__test_mortal__'").fetchall(), (
            "Plain human descendant was falsely classified as a hybrid!"
        )
        conn.execute("INSERT INTO dependencies VALUES ('__test_mortal__', 'divine_human_hybrids', ?, 'test')", (src,))
        assert conn.execute("SELECT 1 FROM v_is_hybrid WHERE node_id = '__test_mortal__'").fetchall(), (
            "Agent descending from divine_human_hybrids was not classified as a hybrid!"
        )
    finally:
        conn.execute("ROLLBACK TO hybrid_test")
        conn.execute("RELEASE hybrid_test")


def verify_all(conn: sqlite3.Connection) -> None:
    verify_late_rewrites_are_defeated(conn)
    verify_claim_rules(conn)
    verify_figure_rules(conn)
    verify_motif_trace(conn)
    verify_set_aside(conn)
    verify_date_rules(conn)
    verify_history_dates(conn)
    verify_inferences_kept_apart(conn)
    verify_passages(conn)
    verify_possible_builders(conn)
    verify_pre_human_food_origins(conn)
    verify_tracked_nouns(conn)
    verify_oxidation_rules(conn)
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
