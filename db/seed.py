#!/usr/bin/env python3
"""Incremental SQLite seeder: Pre-Oxidation (Stratum -4) -> GOE & Watcher Canal Labor (Stratum -3) -> Humans & Homo Record (Stratum -2) -> Sumerian Phase 2 Civilization, Antediluvian Cities & Flood (Stratum 0)."""

from __future__ import annotations

import sqlite3
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
SCHEMA_PATH = Path(__file__).resolve().parent / "schema.sql"
DB_PATH = ROOT_DIR / "solaris.db"

SOURCES = [
    ("enkiAndNinmah", "Enki & Ninmah (Stratum 0)", 0),
    ("enkiAndNinhursag", "Enki & Ninhursag (Stratum 0)", 0),
    ("songOfTheHoe", "The Song of the Hoe (Stratum 0)", 0),
    ("sheepAndGrain", "Debate Between Sheep and Grain (Stratum 0)", 0),
    ("eriduGenesis", "Eridu Genesis / Sumerian Flood Story (Stratum 0)", 0),
    ("sumerianKingList", "Sumerian King List (Stratum 0)", 0),
    ("inannaAndEnki", "Inanna and Enki (Stratum 0)", 0),
    ("geologicPreOxidation", "Pre-Oxidation Anoxic Geologic Record (Obs -4)", -4),
    ("geologicPreHuman", "Post-Oxidation Pre-Human Geologic & Paleolithic Record (Obs -3)", -3),
    ("geologicHumanEra", "Paleolithic & Human Fossil Record (Obs -2)", -2),
]

NODES = [
    # --- Stratum -4: Pre-Oxidation Anoxic World, Terraforming Crew & Biosphere Seeding ---
    ("nammu", "Nammu (Primeval Liquid Ocean under Oxygen-Free Air)", -4, "tradition",
     "Primeval liquid ocean (Nammu) covers the world under an oxygen-free (anoxic) atmosphere before dry surface terraforming begins."),
    ("ki", "Ki (Dry Anoxic Earth Separated from Sky An)", -4, "tradition",
     "Heaven (An) and Earth (Ki) are separated (Song of the Hoe; Enki & Ninmah), establishing dry, barren, unwatered surface land under an oxygen-free sky."),
    ("abzu", "Abzu / Engur (Anoxic Freshwater Subterranean Deep)", -4, "tradition",
     "Subterranean anoxic freshwater Abzu / Engur sits beneath the earth and waters, capped by wet abyssal clay (im ugu abzu-ka) and available to feed surface waterworks."),
    ("enki", "Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu)", -4, "tradition",
     "Nammu gives birth to Enki, skilled in generative wisdom, who dwells underwater inside the deep subterranean anoxic Abzu / Engur rather than on dry land."),
    ("ninhursag", "Ninhursag & Senior Birth-Goddesses", -4, "tradition",
     "Within that same senior generation, Nammu also gives birth to the other senior gods and goddesses—including Ninhursag and the birth-goddesses skilled in womb-gestation and midwifery."),
    ("watchers", "Junior Gods / dingir tur-tur (later Watchers)", -4, "tradition",
     "The senior gods and goddesses marry and give birth to a younger generation of junior deities (Sumerian dingir tur-tur, later called Watchers)."),
    ("dilmun", "Dilmun (Pre-GOE Irrigated Surface Sanctuary & Nursery Testbed)", -4, "tradition",
     "Dilmun begins as dry, unwatered surface land (Ki) until Enki channels fresh water up from underwater in the anoxic Abzu to sweeten its waters and irrigate its marshes and soil—while the wider planet still lacks atmospheric oxygen, so no aging split exists yet."),
    ("the_planting", "The Planting in Watered Dilmun Ground", -4, "tradition",
     "Ninhursag plants Enki's seed, sprouting eight unfamiliar plants."),
    ("plants_cyanobacteria", "Oxygenic Photosynthesis Producing O2", -4, "observation",
     "Oxygen production begins in water before the atmosphere oxidizes—whether driven by the eight Dilmun plants, aquatic cyanobacteria, or both, the exact biological source does not matter to the oxidation chain."),

    # --- Stratum -3: Great Oxidation Event -> Enki's Sickness -> Eight Deities -> Pause -> Canal Labor -> Breaking Point ---
    ("great_oxidation", "Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun)", -3, "observation",
     "Photosynthetic oxygen overwhelms marine sinks and oxidizes Earth's atmosphere (~2.45–2.32 Ga), exposing both Dilmun and the wider terrestrial surface to free oxygen, enabling aerobic wood-bearing flora, and straining the old anaerobic regime."),
    ("enki_sickness", "Enki Poisoned by Unfamiliar Flora / Oxidation", -3, "tradition",
     "The eight plants have no decreed destinies, so Enki samples some of each to determine what they are; doing so as oxidizing air exposes Dilmun and poisons the old anaerobic world triggers eight acute organ ailments."),
    ("eight_deities", "Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag", -3, "tradition",
     "Ninhursag cures Enki by birthing eight specialist deities (Abu through Ensag)—assigning the plants (under Abu, king of the plants) and outward terrestrial offices to Earth's oxidizing surface while sealing Dilmun as a sheltered non-oxidizing sanctuary under Ensag; whether these newly born deities tolerate the oxidizing surface better than the earlier Watchers is left open by the text."),
    ("terraforming_pause", "Long Terraforming Pause (Model Inference)", -3, "inference",
     "Model inference: Earth is left alone while the newly oxidized, plant-seeded biosphere develops and terraforming takes effect, with the Watchers sheltering inside sealed non-oxidizing Dilmun during the interval."),
    ("terraforming_infra", "Watcher Canal Labor & Silt Hauling (Harali)", -3, "tradition",
     "For the first time, the junior Watchers are put to heavy canal labor in Earth's oxidizing air—digging canals and piling up silt in Harali under senior oversight."),
    ("labor_breaking_point", "Oxidative Canal Labor Breaking Point & Appeal via Nammu", -3, "tradition",
     "This toil pushes the non-aerobic junior Watchers past their oxidative breaking point, and they appeal peacefully through Nammu to Enki for substitute workers."),

    # --- Stratum -2: O2-Adapted Terrestrial Workforce, Homo Lineages & Persisting Watchers ---
    ("humans", "Phase 1 Humans (Oxygen-Adapted Clay-Formed Womb-Gestated Workers)", -2, "tradition",
     "Drawing on Enki's wisdom and the birth-goddesses' established womb-craft, Enki, Nammu, Ninhursag, and seven of the birth-goddesses pinch off wet clay from above the Abzu (im ugu abzu-ka) and shape oxygen-adapted, womb-gestated humans to bear Earth surface work while Watchers retire from forced toil to non-oxidizing Dilmun; excluded from Dilmun refuge, humans roll out naked, helpless, wild, fertile from Day 1, and subject to Earth aging and mortality."),
    ("homo_record", "Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud)", -2, "observation",
     "From this fertile, wild, mortal human population, biological Homo lineages diversify across the terrestrial biosphere—including early Homo, parallel archaic lines, and anatomically early Homo sapiens (~300 ka Jebel Irhoud)—well before written history begins."),

    # --- Stratum 0: Sumerian Phase 2 Civilization, Antediluvian Cities, Me & The Flood ---
    ("sheep_and_grain", "Phase 2 Civilization: Sheep & Grain Brought Down from the Holy Mound", 0, "tradition",
     "Because early humans go naked, eat grass with their mouths, and drink from ditches, Enki and Enlil bring Sheep (wool) and Grain (bread) down from the Holy Mound so humanity can clothe itself, farm, and provision the temples."),
    ("antediluvian_cities", "Kingship Lowered & Five Antediluvian Cities Founded", 0, "tradition",
     "Kingship descends from heaven and the five antediluvian cities are founded and assigned to patron deities—Eridu (Enki), Bad-tibira, Larak, Sippar (Utu; 7th king Enmeduranki in WB 444), and Shuruppak (Sud)—with long antediluvian reigns measured in sars."),
    ("flood_warning", "Assembly Flood Decree & Enki's Wall-Warning to Ziusudra", 0, "tradition",
     "When the divine assembly (An and Enlil) decrees a Flood to sweep over the land—for a reason not preserved in the surviving Sumerian fragment (later Old Babylonian Atrahasis supplies human noise)—Enki speaks to King Ziusudra of Shuruppak through a wall, instructing him to build a great boat to preserve the seed of humanity and animals."),
    ("the_flood", "Seven-Day Flood & Ziusudra Admitted to Immortal Dilmun", 0, "tradition",
     "A seven-day, seven-night storm sweeps over the land (the Sumerian text describes 'the land' of Mesopotamia without establishing whether it reached human populations already dispersed worldwide); Ziusudra survives, sacrifices to An and Enlil, and is granted eternal 'life like a god'—which also enables this oxygen-adapted human to live permanently in sealed non-oxidizing Dilmun."),
    ("post_flood_kingship", "Post-Flood Kingship Restored & Uneven Lifespan Decline", 0, "tradition",
     "After the Flood sweeps over, kingship is lowered from heaven a second time (beginning at Kish), with human reign lengths declining unevenly from antediluvian sars toward normal historical lifespans."),
    ("me_transfer", "Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk", 0, "tradition",
     "Civilizational decrees (me—kingship, priesthood, law, crafts, music) are transferred from Enki's Eridu to Inanna's Uruk via Enki's drunken banquet gift (placed after post-Flood Kish by inference from the King List, as the text itself gives no date)."),
]

DEPENDENCIES = [
    # Stratum -4: Primordial Baseline & Terraforming Setup
    ("ki", "nammu", "songOfTheHoe", "Song of the Hoe lines 1–5 & Enki and Ninmah lines 1–4: Heaven (An) and Earth (Ki) are separated out of the primeval sea (Nammu), establishing dry, unwatered land."),
    ("abzu", "nammu", "enkiAndNinmah", "Subterranean freshwater Abzu lies beneath Nammu's waters."),
    ("enki", "nammu", "enkiAndNinmah", "Enki & Ninmah line 17: Nammu gives birth to her son Enki."),
    ("enki", "abzu", "enkiAndNinmah", "Enki dwells and operates underwater in the Abzu."),
    ("ninhursag", "nammu", "enkiAndNinmah", "Nammu gives birth to the senior gods including Ninhursag and the birth-goddesses."),
    ("watchers", "nammu", "enkiAndNinmah", "Junior gods descend from the early divine generation born of Nammu."),
    ("watchers", "enki", "enkiAndNinmah", "Junior gods serve under senior oversight including Enki."),
    ("watchers", "ninhursag", "enkiAndNinmah", "Enki & Ninmah lines 5–8: senior gods and goddesses marry, become pregnant, and give birth to the junior gods."),
    ("dilmun", "ki", "enkiAndNinhursag", "Enki & Ninhursag: Dilmun begins as dry, unwatered surface land (Ki) before freshwater is piped up from the Abzu."),
    ("dilmun", "enki", "enkiAndNinhursag", "Enki channels freshwater up from underwater in Abzu to sweeten and irrigate Dilmun as a surface testbed."),
    ("dilmun", "abzu", "enkiAndNinhursag", "Dilmun irrigation draws on freshwater from the subterranean Abzu."),
    ("the_planting", "enki", "enkiAndNinhursag", "Enki's seed provides the biological stock for the planting."),
    ("the_planting", "ninhursag", "enkiAndNinhursag", "Ninhursag plants Enki's seed into watered Dilmun ground."),
    ("the_planting", "dilmun", "enkiAndNinhursag", "Biological terraforming begins inside irrigated Dilmun ground."),
    ("plants_cyanobacteria", "the_planting", "enkiAndNinhursag", "Photosynthetic O2 generation follows the initial biological seeding (regardless of exact organism)."),
    ("plants_cyanobacteria", "nammu", "geologicPreOxidation", "Oxygenic photosynthesis begins inside anoxic aquatic waters."),

    # Stratum -4 -> -3: Great Oxidation Event, Botanical Stabilization, Pause & Oxidative Canal Labor
    ("great_oxidation", "plants_cyanobacteria", "geologicPreHuman", "Photosynthetic oxygen overwhelms marine sinks and oxidizes Earth's atmosphere (~2.45–2.32 Ga)."),
    ("enki_sickness", "enki", "enkiAndNinhursag", "Enki samples some of each of the eight uncatalogued plants to determine their destinies."),
    ("enki_sickness", "plants_cyanobacteria", "enkiAndNinhursag", "The eight ailments come directly from sampling some of each of the eight newly planted species."),
    ("enki_sickness", "great_oxidation", "geologicPreHuman", "New oxidizing atmospheric gas poisons the old pre-oxidation anaerobic regime."),
    ("eight_deities", "enki_sickness", "enkiAndNinhursag", "Ninhursag births eight deities specifically to cure Enki's eight organ ailments."),
    ("eight_deities", "ninhursag", "enkiAndNinhursag", "Ninhursag births and assigns all eight specialist deities."),
    ("eight_deities", "dilmun", "enkiAndNinhursag", "Assigning outward flora/offices to the other deities leaves Dilmun sealed as a sheltered non-oxidizing sanctuary under Ensag."),
    ("terraforming_pause", "eight_deities", "geologicPreHuman", "Model inference: Earth is left alone after the eight deities are assigned while terraforming takes effect."),
    ("terraforming_pause", "great_oxidation", "geologicPreHuman", "Model inference: post-GOE aerobic biosphere matures across Earth during the pause."),
    ("terraforming_infra", "terraforming_pause", "enkiAndNinmah", "Watcher canal labor begins only after the terraforming pause on the oxidized, developed planet."),
    ("terraforming_infra", "watchers", "enkiAndNinmah", "Enki & Ninmah lines 9–13: senior gods oversee the work while the minor gods bear the canal toil."),
    ("terraforming_infra", "ki", "enkiAndNinmah", "Enki & Ninmah lines 11–13: junior gods dig canals and pile up silt in Harali on dry land."),
    ("terraforming_infra", "great_oxidation", "geologicPreHuman", "Watcher canal labor takes place in Earth's oxidizing post-GOE atmosphere."),
    ("labor_breaking_point", "terraforming_infra", "enkiAndNinmah", "Crushing canal digging and silt-hauling in Harali drive the Watchers to complain and appeal."),
    ("labor_breaking_point", "great_oxidation", "geologicPreHuman", "Oxidative stress during canal digging occurs strictly after the Great Oxidation Event."),
    ("labor_breaking_point", "eight_deities", "enkiAndNinmah", "Eight specialist deities already exist before the Watchers' labor breaking point."),
    ("labor_breaking_point", "watchers", "enkiAndNinmah", "The junior Watchers themselves endure canal toil in oxidizing air and appeal via Nammu."),

    # Stratum -3 -> -2: O2-Adapted Humans Engineered for Earth Work + Paleolithic Continuation
    ("humans", "labor_breaking_point", "enkiAndNinmah", "Watchers' oxidative breaking point and peaceful Nammu plea directly prompt human creation."),
    ("humans", "great_oxidation", "geologicPreHuman", "Humans are specifically built to run on Earth's oxidizing atmosphere and bear surface work."),
    ("humans", "enki", "enkiAndNinmah", "Enki applies his generative engineering wisdom to design the human substitute."),
    ("humans", "abzu", "enkiAndNinmah", "Enki & Ninmah lines 30–34: Nammu pinches off wet clay from above the subterranean Abzu (im ugu abzu-ka) while birth-goddesses shape it."),
    ("humans", "nammu", "enkiAndNinmah", "Nammu participates with Enki and the birth-goddesses in forming humanity."),
    ("humans", "ninhursag", "enkiAndNinmah", "Ninhursag and seven of the senior birth-goddesses gestate Day-1 fertile humans."),

    # Stratum -2 Biological Homo Record
    ("homo_record", "humans", "geologicHumanEra", "Early Homo, parallel archaic lines, and Homo sapiens descend within fertile, mortal Phase 1 human biology."),

    # Stratum 0: Phase 2 Civilization, Antediluvian Cities, Me & The Flood
    ("sheep_and_grain", "homo_record", "sheepAndGrain", "Debate Between Sheep and Grain lines 20–42: Enki and Enlil bring Sheep and Grain down to naked, grass-eating early humanity."),
    ("sheep_and_grain", "enki", "sheepAndGrain", "Enki proposes to Enlil bringing Sheep and Grain down from the Holy Mound."),
    ("sheep_and_grain", "ki", "sheepAndGrain", "Farming and herding take place across dry terrestrial land (Ki)."),
    ("antediluvian_cities", "sheep_and_grain", "eriduGenesis", "Eridu Genesis: settled cities and temple provisioning build on domesticated agriculture and clothing."),
    ("antediluvian_cities", "humans", "sumerianKingList", "Sumerian King List (WB 444 / WB 62): long antediluvian human reigns precede the Flood."),
    ("flood_warning", "antediluvian_cities", "eriduGenesis", "Eridu Genesis: the Flood decree targets antediluvian humanity; Ziusudra is king of Shuruppak."),
    ("flood_warning", "enki", "eriduGenesis", "Enki warns Ziusudra through a wall to build a great boat."),
    ("the_flood", "flood_warning", "eriduGenesis", "Ziusudra survives the seven-day, seven-night storm by building the boat Enki warned him about."),
    ("the_flood", "eight_deities", "eriduGenesis", "Ziusudra is granted eternal life and settled permanently in sealed non-oxidizing Dilmun (under Ensag)."),
    ("post_flood_kingship", "the_flood", "sumerianKingList", "Sumerian King List (WB 444): after the Flood sweeps over, kingship descends a second time at Kish with lifespans declining unevenly."),
    ("me_transfer", "post_flood_kingship", "inannaAndEnki", "Inanna and Enki / Sumerian King List: Uruk rises to kingship after Kish, receiving the me from Eridu."),
    ("me_transfer", "enki", "inannaAndEnki", "Enki gifts the me to Inanna during a drunken banquet in Eridu."),
]


FACTS = [
    ("primeval_ocean", "Primeval liquid ocean (Nammu) covering the world", -4, 8),
    ("anoxic_atmosphere", "Oxygen-free pre-GOE atmosphere", -4, -4),
    ("dry_land", "Dry, unwatered surface land (Ki) separated from Sky (An)", -4, 8),
    ("subterranean_freshwater", "Subterranean anoxic freshwater deep (Abzu / Engur)", -4, 8),
    ("abzu_clay", "Wet abyssal clay sitting above the subterranean Abzu (im ugu abzu-ka)", -4, 8),
    ("enki_bio_engineering", "Enki's generative wisdom operating underwater from the Abzu", -4, 8),
    ("womb_craft", "Ninhursag and senior birth-goddesses' womb-gestation and midwifery craft", -4, 8),
    ("watcher_workforce", "Junior gods (dingir tur-tur / Watchers) born of the senior generation", -4, 8),
    ("irrigated_soil", "Freshwater-irrigated surface soil and marshes (Dilmun testbed)", -4, 8),
    ("seeded_flora", "Eight unfamiliar plant lineages sprouted in watered Dilmun ground", -4, 8),
    ("oxygenic_photosynthesis", "Oxygenic photosynthesis generating O2 inside water sinks", -4, 8),
    ("atmospheric_o2", "Free atmospheric oxygen and aerobic terrestrial biosphere (post-GOE)", -3, 8),
    ("enki_oxidative_ailments", "Enki's eight acute ailments from sampling unfamiliar flora during oxidation", -3, 8),
    ("specialist_deities", "Eight healing/specialist deities (Abu through Ensag) ordering outward terrestrial ecology", -3, 8),
    ("dilmun_sealed", "Dilmun sealed as a sheltered non-oxidizing sanctuary under Ensag", -3, 8),
    ("biosphere_matured", "Post-GOE terrestrial biosphere matured during the terraforming pause", -3, 8),
    ("surface_earthworks", "Active Watcher canal digging and silt-hauling in Harali under oxidizing air", -3, 8),
    ("oxidative_labor_crisis", "Watchers' oxidative desert canal breaking point and peaceful plea via Nammu", -3, 8),
    ("o2_adapted_humans", "Oxygen-adapted, Day-1 fertile, mortal womb-gestated humans on Earth", -2, 8),
    ("domesticated_agriculture_clothing", "Sheep (wool) and Grain (bread) brought down for human clothing, farming, and temple provisioning", 0, 8),
    ("antediluvian_civilization", "Antediluvian kingship and five cities (Eridu through Shuruppak)", 0, 8),
    ("flood_ark_warning", "Enki's wall-warning to Ziusudra to build a great boat before the Flood", 0, 8),
    ("post_flood_survival", "Human and animal survival through the seven-day Flood with Ziusudra admitted to Dilmun", 0, 8),
    ("post_flood_history", "Post-Flood kingship restored at Kish with lifespans declining unevenly", 0, 8),
    ("civic_decrees_me", "Civilizational decrees (me) transferred from Eridu to post-Flood Uruk", 0, 8),
]

NODE_PROVIDES = [
    ("nammu", "primeval_ocean"),
    ("nammu", "anoxic_atmosphere"),
    ("ki", "dry_land"),
    ("abzu", "subterranean_freshwater"),
    ("abzu", "abzu_clay"),
    ("enki", "enki_bio_engineering"),
    ("ninhursag", "womb_craft"),
    ("watchers", "watcher_workforce"),
    ("dilmun", "irrigated_soil"),
    ("the_planting", "seeded_flora"),
    ("plants_cyanobacteria", "oxygenic_photosynthesis"),
    ("great_oxidation", "atmospheric_o2"),
    ("enki_sickness", "enki_oxidative_ailments"),
    ("eight_deities", "specialist_deities"),
    ("eight_deities", "dilmun_sealed"),
    ("terraforming_pause", "biosphere_matured"),
    ("terraforming_infra", "surface_earthworks"),
    ("labor_breaking_point", "oxidative_labor_crisis"),
    ("humans", "o2_adapted_humans"),
    ("sheep_and_grain", "domesticated_agriculture_clothing"),
    ("antediluvian_cities", "antediluvian_civilization"),
    ("flood_warning", "flood_ark_warning"),
    ("the_flood", "post_flood_survival"),
    ("post_flood_kingship", "post_flood_history"),
    ("me_transfer", "civic_decrees_me"),
]

NODE_REQUIRES = [
    ("ki", "primeval_ocean"),
    ("ki", "anoxic_atmosphere"),
    ("abzu", "primeval_ocean"),
    ("abzu", "anoxic_atmosphere"),
    ("enki", "primeval_ocean"),
    ("enki", "subterranean_freshwater"),
    ("ninhursag", "primeval_ocean"),
    ("watchers", "enki_bio_engineering"),
    ("watchers", "womb_craft"),
    ("dilmun", "dry_land"),
    ("dilmun", "subterranean_freshwater"),
    ("dilmun", "enki_bio_engineering"),
    ("dilmun", "anoxic_atmosphere"),
    ("the_planting", "irrigated_soil"),
    ("the_planting", "enki_bio_engineering"),
    ("the_planting", "womb_craft"),
    ("plants_cyanobacteria", "seeded_flora"),
    ("plants_cyanobacteria", "primeval_ocean"),
    ("plants_cyanobacteria", "anoxic_atmosphere"),
    ("great_oxidation", "oxygenic_photosynthesis"),
    ("enki_sickness", "enki_bio_engineering"),
    ("enki_sickness", "seeded_flora"),
    ("enki_sickness", "atmospheric_o2"),
    ("eight_deities", "enki_oxidative_ailments"),
    ("eight_deities", "womb_craft"),
    ("eight_deities", "irrigated_soil"),
    ("terraforming_pause", "specialist_deities"),
    ("terraforming_pause", "dilmun_sealed"),
    ("terraforming_pause", "atmospheric_o2"),
    ("terraforming_infra", "watcher_workforce"),
    ("terraforming_infra", "dry_land"),
    ("terraforming_infra", "biosphere_matured"),
    ("terraforming_infra", "atmospheric_o2"),
    ("labor_breaking_point", "watcher_workforce"),
    ("labor_breaking_point", "surface_earthworks"),
    ("labor_breaking_point", "specialist_deities"),
    ("labor_breaking_point", "atmospheric_o2"),
    ("humans", "oxidative_labor_crisis"),
    ("humans", "dilmun_sealed"),
    ("humans", "atmospheric_o2"),
    ("humans", "enki_bio_engineering"),
    ("humans", "abzu_clay"),
    ("humans", "womb_craft"),
    ("homo_record", "o2_adapted_humans"),
    ("homo_record", "atmospheric_o2"),
    ("sheep_and_grain", "o2_adapted_humans"),
    ("sheep_and_grain", "enki_bio_engineering"),
    ("sheep_and_grain", "dry_land"),
    ("antediluvian_cities", "domesticated_agriculture_clothing"),
    ("antediluvian_cities", "o2_adapted_humans"),
    ("flood_warning", "antediluvian_civilization"),
    ("flood_warning", "enki_bio_engineering"),
    ("the_flood", "flood_ark_warning"),
    ("the_flood", "dilmun_sealed"),
    ("post_flood_kingship", "post_flood_survival"),
    ("post_flood_kingship", "o2_adapted_humans"),
    ("me_transfer", "post_flood_history"),
    ("me_transfer", "enki_bio_engineering"),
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
            conn.executemany("INSERT INTO facts (id, description, min_stratum, max_stratum) VALUES (?, ?, ?, ?)", FACTS)
            conn.executemany("INSERT INTO node_provides (node_id, fact_id) VALUES (?, ?)", NODE_PROVIDES)
            conn.executemany("INSERT INTO node_requires (node_id, fact_id) VALUES (?, ?)", NODE_REQUIRES)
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
    strata = sorted({n[2] for n in NODES})
    print(f"Seeded {DB_PATH} (Strata {strata[0]}..{strata[-1]}).")
