#!/usr/bin/env python3
"""Incremental SQLite seeder: Stratum -4 (Pre-Oxidation + Planting), Stratum -3 (GOE -> Watcher Infra / Breaking Point), Stratum -2 (Phase 1 Humans)."""

from __future__ import annotations

import sqlite3
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
SCHEMA_PATH = Path(__file__).resolve().parent / "schema.sql"
DB_PATH = ROOT_DIR / "solaris.db"

SOURCES = [
    ("enkiAndNinmah", "Enki & Ninmah (Stratum 0)", 0),
    ("enkiAndNinhursag", "Enki & Ninhursag (Stratum 0)", 0),
    ("geologicPreOxidation", "Pre-Oxidation Anoxic Geologic Record (Obs -4)", -4),
    ("geologicPreHuman", "Post-Oxidation Pre-Human Geologic Era (Obs -3)", -3),
]

NODES = [
    # --- Stratum -4: Pre-Oxidation World (before atmospheric O2) ---
    ("nammu", "Nammu (Primeval Liquid Ocean under Oxygen-Free Air)", -4, "tradition",
     "Nammu, the primeval liquid ocean, exists under an oxygen-free atmosphere."),
    ("abzu", "Abzu / Engur (Freshwater Submerged Deep)", -4, "tradition",
     "Submerged anoxic freshwater deep Abzu sits inside Nammu's non-oxidizing waters."),
    ("enki", "Enki (Son of Nammu in Submerged Anoxic Abzu)", -4, "tradition",
     "Nammu gives birth to Enki, skilled in generative wisdom, who dwells submerged inside anoxic Abzu."),
    ("ninhursag", "Ninhursag & Senior Anuna Gods", -4, "tradition",
     "Nammu gives birth to the senior Anuna gods and goddesses, including Ninhursag and the birth-goddesses skilled in womb-gestation and midwifery."),
    ("watchers", "Junior Gods / dingir tur-tur (later Watchers)", -4, "tradition",
     "The senior gods and goddesses born of Nammu marry and give birth to a younger generation of junior deities (Sumerian dingir tur-tur, later called Watchers), who handle tasks and service under senior oversight."),
    ("dilmun", "Dilmun (Pre-GOE Watered Realm)", -4, "tradition",
     "Enki supplies fresh water to Dilmun while the entire planet still lacks atmospheric oxygen, so no aging split exists between Dilmun and the wider world yet."),
    ("the_planting", "The Planting in Watered Dilmun Soil", -4, "tradition",
     "Ninhursag casts Enki's seed into watered Dilmun soil, sprouting eight unfamiliar species."),
    ("plants_cyanobacteria", "Sprouted Flora / Aquatic Cyanobacteria Producing O2", -4, "observation",
     "The eight sprouted plants—analogous to aquatic cyanobacteria—begin generating oxygen inside water."),

    # --- Stratum -3: Great Oxidation Event -> Enki's Sickness -> Eight Healing Deities -> Breaking Point ---
    ("great_oxidation", "Great Oxidation Event (Oxygen Sky Separates from Dilmun)", -3, "observation",
     "Free oxygen escapes marine sinks into an oxidizing sky, spoiling Dilmun's calm for Enki and separating Earth's oxidizing surface from non-oxidizing Dilmun."),
    ("enki_sickness", "Enki Poisoned by Unfamiliar Flora / Oxidation", -3, "tradition",
     "Enki eats the eight unordained plants and suffers eight acute ailments as the new oxidizing gas harms the old anaerobic world."),
    ("eight_deities", "Eight Healing Deities Born (Abu through Ensag)", -3, "tradition",
     "Ninhursag cures Enki by birthing eight new deities (Abu, Ninsikila, Ninkiriutu, Ninkasi, Nazi, Azimua, Ninti, Ensag); moving the plants (under Abu) and outward offices outside restores Dilmun as a sheltered non-oxidizing sanctuary under Ensag."),
    ("kalambo_falls", "Post-GOE Watcher Infrastructure (e.g. Kalambo Falls, ~476 ka)", -3, "observation",
     "Toil in Earth's oxidizing atmosphere is hard on the junior Watchers, yet some surface infrastructure projects go through anyway—such as Kalambo Falls (~476 ka interlocking structural timber and tools), preserved from post-GOE decay by waterlogged anaerobic sediment."),
    ("labor_breaking_point", "Oxidative Labor Breaking Point & Appeal via Nammu", -3, "tradition",
     "Even after the eight new deities exist, heavy desert canal digging in dry oxidizing air pushes the junior gods (Watchers) past their oxidative breaking point, and they appeal peacefully through Nammu to Enki for substitute workers."),

    # --- Stratum -2: Phase 1 Human Creation (Oxygen-Adapted Substitute Workers) ---
    ("humans", "Phase 1 Humans (Oxygen-Adapted Womb-Gestated Workers)", -2, "tradition",
     "Drawing on Enki's wisdom and the birth-goddesses' established womb-craft, Enki, Nammu, Ninhursag, and seven of the birth-goddesses shape clay from above Abzu into womb-gestated humans suited to Earth's oxidizing air so they bear Earth labor while Watchers withdraw to Dilmun; excluded from Dilmun refuge, humans roll out naked, helpless, feral, fertile from Day 1, and subject to Earth aging and death."),
]

DEPENDENCIES = [
    # Stratum -4
    ("abzu", "nammu", "enkiAndNinmah", "Submerged anoxic Abzu sits inside Nammu's primeval waters."),
    ("enki", "nammu", "enkiAndNinmah", "Enki & Ninmah line 17: Nammu gives birth to her son Enki."),
    ("enki", "abzu", "enkiAndNinmah", "Enki dwells submerged inside anoxic Abzu."),
    ("ninhursag", "nammu", "enkiAndNinmah", "Nammu gives birth to the senior gods including Ninhursag."),
    ("dilmun", "enki", "enkiAndNinhursag", "Enki commands fresh water to fill Dilmun."),
    ("dilmun", "abzu", "enkiAndNinhursag", "Dilmun's fresh water draws from the non-oxidizing subterranean deep."),
    ("the_planting", "enki", "enkiAndNinhursag", "Enki's seed provides the biological source for the planting."),
    ("the_planting", "ninhursag", "enkiAndNinhursag", "Ninhursag plants Enki's seed into watered soil."),
    ("the_planting", "dilmun", "enkiAndNinhursag", "The planting sprouts inside watered Dilmun terrain."),
    ("plants_cyanobacteria", "the_planting", "enkiAndNinhursag", "Cyanobacteria / eight plants cannot appear prior to the planting."),
    ("plants_cyanobacteria", "nammu", "geologicPreOxidation", "Oxygenic photosynthesis begins inside anoxic aquatic waters."),
    ("watchers", "nammu", "enkiAndNinmah", "Junior gods descend from the early divine generation born of Nammu."),
    ("watchers", "enki", "enkiAndNinmah", "Junior gods arise within the senior divine household including Enki."),
    ("watchers", "ninhursag", "enkiAndNinmah", "Enki & Ninmah lines 5–9: senior gods and goddesses marry, become pregnant, and give birth to the junior gods who bear assigned service tasks."),

    # Stratum -4 -> -3 Great Oxidation, Enki Healing & Watchers' Breaking Point
    ("great_oxidation", "plants_cyanobacteria", "geologicPreHuman", "Oxygen generated by aquatic cyanobacteria / plants accumulates in the atmosphere."),
    ("enki_sickness", "great_oxidation", "geologicPreHuman", "New oxidizing atmospheric gas poisons the old pre-oxidation world."),
    ("enki_sickness", "enki", "enkiAndNinhursag", "Enki consumes the unfamiliar plants and falls mortally ill in eight organs."),
    ("enki_sickness", "plants_cyanobacteria", "enkiAndNinhursag", "Enki's eight ailments come directly from ingesting the eight sprouted plants."),
    ("eight_deities", "enki_sickness", "enkiAndNinhursag", "Ninhursag births eight deities specifically to heal Enki's eight sicknesses."),
    ("eight_deities", "ninhursag", "enkiAndNinhursag", "Ninhursag is the healer/mother who births all eight new deities."),
    ("eight_deities", "dilmun", "enkiAndNinhursag", "Healing births take place inside Dilmun, where Ensag remains lord."),
    ("kalambo_falls", "watchers", "geologicPreHuman", "Unattributed pre-human structural infrastructure defaults to active junior Watchers."),
    ("kalambo_falls", "great_oxidation", "geologicPreHuman", "Post-GOE oxidizing surface atmosphere and terrestrial wood occur strictly after the Great Oxidation Event."),
    ("kalambo_falls", "abzu", "geologicPreHuman", "Structural timber survived ~476 ka only through waterlogged anaerobic freshwater burial preventing oxidative decay."),
    ("labor_breaking_point", "watchers", "enkiAndNinmah", "Watchers bearing desert canal digging endure heavy toil once the air oxidizes."),
    ("labor_breaking_point", "great_oxidation", "geologicPreHuman", "Oxidative stress during dry desert canal digging occurs strictly after the Great Oxidation Event."),
    ("labor_breaking_point", "eight_deities", "enkiAndNinmah", "Eight healing deities are born BEFORE the Watchers' labor complaint begins."),

    # Stratum -3 -> -2 Human Creation
    ("humans", "labor_breaking_point", "enkiAndNinmah", "Watchers' oxidative breaking point and peaceful Nammu plea directly prompt human creation."),
    ("humans", "great_oxidation", "enkiAndNinmah", "Humans are specifically built to run on Earth's oxidizing atmosphere and take over surface work."),
    ("humans", "enki", "enkiAndNinmah", "Enki applies his pre-existing generative wisdom to design the human substitute."),
    ("humans", "abzu", "enkiAndNinmah", "Enki & Ninmah: Nammu kneads clay from above Abzu while the birth-goddesses pinch it off."),
    ("humans", "nammu", "enkiAndNinmah", "Nammu participates with Enki and the birth-goddesses in forming humanity."),
    ("humans", "ninhursag", "enkiAndNinmah", "Ninhursag (Ninmah) and seven of the senior birth-goddesses gestate Day-1 fertile humans."),
]


def seed_db(db_path: Path = DB_PATH) -> None:
    if db_path.exists():
        db_path.unlink()

    conn = sqlite3.connect(db_path)
    try:
        conn.execute("PRAGMA foreign_keys = ON;")
        conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
        conn.execute("PRAGMA foreign_keys = ON;")
        with conn:
            conn.executemany("INSERT INTO sources (id, label, stratum) VALUES (?, ?, ?)", SOURCES)
            conn.executemany("INSERT INTO nodes (id, name, stratum, layer, summary) VALUES (?, ?, ?, ?, ?)", NODES)
            conn.executemany("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES (?, ?, ?, ?)", DEPENDENCIES)
    finally:
        conn.close()


def ensure_fresh_db(db_path: Path = DB_PATH) -> None:
    if not db_path.exists():
        seed_db(db_path)
        return
    db_mtime = db_path.stat().st_mtime
    if SCHEMA_PATH.stat().st_mtime > db_mtime or Path(__file__).stat().st_mtime > db_mtime:
        seed_db(db_path)


if __name__ == "__main__":
    seed_db()
    print(f"Seeded {DB_PATH} (Strata -4..-3).")
