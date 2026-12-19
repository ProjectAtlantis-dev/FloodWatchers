#!/usr/bin/env python3
"""Incremental SQLite seeder: Pre-Oxidation (Phase -4) through Early Roman Reception (Phase 6)."""

from __future__ import annotations

import sqlite3
from pathlib import Path

ROOT_DIR = Path(__file__).resolve().parent.parent
SCHEMA_PATH = Path(__file__).resolve().parent / "schema.sql"
DB_PATH = ROOT_DIR / "solaris.db"

PHASES = [
    (-4, "Phase -4: Pre-Oxidation Anoxic World"),
    (-3, "Phase -3: Post-Oxidation, Pre-Human Era"),
    (-2, "Phase -2: Human Creation & Pre-Literate Era"),
    (-1, "Phase -1: Old Kingdom Egypt Horizon"),
    (0, "Phase 0: Antediluvian Civilization & The Flood"),
    (1, "Phase 1: Post-Flood & Old Babylonian Era"),
    (2, "Phase 2: Late Bronze Age"),
    (3, "Phase 3: Early 1st Millennium BCE"),
    (4, "Phase 4: Exilic / Persian Era"),
    (5, "Phase 5: Hellenistic / Qumran Era"),
    (6, "Phase 6: Early Roman Reception (~1st c. BCE – 2nd c. CE)"),
    (7, "Phase 7: Late Antiquity (~4th–5th c. CE)"),
    (8, "Phase 8: Early Islamic Reception (~7th c. CE)"),
]

SOURCES = [
    ("enkiAndNinmah", "Enki & Ninmah (Stratum 0)", 0),
    ("enkiAndNinhursag", "Enki & Ninhursag (Stratum 0)", 0),
    ("songOfTheHoe", "The Song of the Hoe (Stratum 0)", 0),
    ("sheepAndGrain", "Debate Between Sheep and Grain (Stratum 0)", 0),
    ("eriduGenesis", "Eridu Genesis / Sumerian Flood Story (Stratum 0)", 0),
    ("sumerianKingList", "Sumerian King List (Stratum 0)", 0),
    ("inannaAndEnki", "Inanna and Enki (Stratum 0)", 0),
    ("enlilAndNinlil", "Enlil and Ninlil (Stratum 0)", 0),
    ("enkiWorldOrder", "Enki and the World Order (Stratum 0)", 0),
    ("enmerkar", "Enmerkar and the Lord of Aratta (Stratum 0)", 0),
    ("deathOfGilgamesh", "The Death of Gilgamesh (Stratum 0)", 0),
    ("atrahasis", "Atrahasis (Stratum 1, Old Babylonian)", 1),
    ("arkTablet", "Old Babylonian Ark Tablet, MS 3026 (Stratum 1, ~1900–1750 BCE)", 1),
    ("etanaOB", "Old Babylonian Etana Epic (Stratum 1)", 1),
    ("hammurabiCode", "Code of Hammurabi, Louvre Sb 8 (Stratum 1, ~1755 BCE)", 1),
    ("adapa", "Myth of Adapa, EA 356 (Stratum 2, ~1350 BCE)", 2),
    ("ugarit", "Ugaritic Baal Cycle, KTU 1.4 VI 46 (Stratum 2, ~1400–1200 BCE)", 2),
    ("gilgameshSB", "Standard Babylonian Epic of Gilgamesh, K 3375 (Stratum 2, ~12th–10th c. BCE)", 2),
    ("merneptahStele", "Merneptah Stele, Cairo CG 34025 (Stratum 2, ~1208 BCE)", 2),
    ("apkalluTexts", "Apkallu Texts: Erra Epic & Bit Meseri (Stratum 3, ~8th–7th c. BCE)", 3),
    ("dssDeut32_8", "Pre-Masoretic Deut 32:8 (4QDeut^j) & Monarchic Psalms / Tel Dan (Stratum 3, ~10th–7th c. BCE)", 3),
    ("genesis", "Genesis, Exilic / Persian Synthesis (Stratum 4, ~6th–5th c. BCE)", 4),
    ("dssEnoch", "Aramaic 1 Enoch / Book of Watchers, 4Q201-202 & 4Q204-206 (Stratum 5, ~3rd–2nd c. BCE)", 5),
    ("dssGiants", "Qumran Book of Giants, 4Q203 & 4Q530-533 (Stratum 5, ~2nd–1st c. BCE)", 5),
    ("dssJubilees", "Jubilees, 4Q216-224 (Stratum 5, ~160–150 BCE)", 5),
    ("daniel", "Daniel, MT/4QDan/LXX (Stratum 5, ~165 BCE)", 5),
    ("mtDeut32_8", "Masoretic Text Deut 32:8 Scribal Alteration (Stratum 5)", 5),
    ("newTestament", "New Testament: Jude & 2 Peter (Stratum 6, ~60–120 CE)", 6),
    ("geologicPreOxidation", "Pre-Oxidation Anoxic Geologic Record (Obs -4)", -4),
    ("geologicPreHuman", "Post-Oxidation Pre-Human Geologic & Paleolithic Record (Obs -3)", -3),
    ("geologicHumanEra", "Paleolithic & Human Fossil Record (Obs -2)", -2),
]

NODES = [
    # --- Stratum -4: Pre-Oxidation Anoxic World, Terraforming Crew & Biosphere Seeding ---
    ("nammu", "Nammu (Primeval Liquid Ocean under Oxygen-Free Air)", -4, "tradition", "environment",
     "Primeval liquid ocean (Nammu) covers the world under an oxygen-free (anoxic) atmosphere before dry surface terraforming begins."),
    ("ki", "Ki (Dry Anoxic Earth Separated from Sky An)", -4, "tradition", "environment",
     "Heaven (An) and Earth (Ki) are separated (Song of the Hoe; Enki & Ninmah), establishing dry, barren, unwatered surface land under an oxygen-free sky."),
    ("abzu", "Abzu / Engur (Anoxic Freshwater Subterranean Deep)", -4, "tradition", "environment",
     "Subterranean anoxic freshwater Abzu / Engur sits beneath the earth and waters, capped by wet abyssal clay (im ugu abzu-ka) and available to feed surface waterworks."),
    ("enki", "Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu)", -4, "tradition", "agent",
     "Nammu gives birth to Enki, skilled in generative wisdom, who dwells underwater inside the deep subterranean anoxic Abzu / Engur rather than on dry land."),
    ("ninhursag", "Ninhursag & Senior Birth-Goddesses", -4, "tradition", "agent",
     "Within that same senior generation, Nammu also gives birth to the other senior gods and goddesses—including Ninhursag and the birth-goddesses skilled in womb-gestation and midwifery."),
    ("watchers", "Junior Gods / dingir tur-tur (later Watchers)", -4, "tradition", "agent",
     "The senior gods and goddesses marry and give birth to a younger generation of junior deities (Sumerian dingir tur-tur, later called Watchers)."),
    ("dilmun", "Dilmun (Pre-GOE Irrigated Surface Sanctuary & Nursery Testbed)", -4, "tradition", "environment",
     "Dilmun begins as dry, unwatered surface land (Ki). Enki gives it to Ninsikila, who complains that it has no water, so he channels fresh water up from underwater in the anoxic Abzu to sweeten its waters and irrigate its barren ground—while the wider planet still lacks atmospheric oxygen, so no aging split exists yet. (Enki and the World Order likewise has him purify Dilmun and put Ninsikila in charge.)"),
    ("the_planting", "The Planting in Watered Dilmun Ground", -4, "tradition", "event",
     "Ninhursag plants Enki's seed, sprouting eight unfamiliar plants (in Sumerian, the single word 'a' means both water and semen/seed, so irrigation and biological seeding use the same term)."),
    ("plants_cyanobacteria", "Oxygenic Photosynthesis Producing O2", -4, "observation", "agent",
     "Oxygen production begins in water before the atmosphere oxidizes—whether driven by the eight Dilmun plants, aquatic cyanobacteria, or both, the exact biological source does not matter to the oxidation chain."),

    # --- Stratum -3: Great Oxidation Event -> Enki's Sickness -> Eight Deities -> Pause -> Canal Labor -> Breaking Point ---
    ("great_oxidation", "Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun)", -3, "observation", "environment",
     "Photosynthetic oxygen overwhelms marine sinks and oxidizes Earth's atmosphere (~2.45–2.32 Ga), exposing both Dilmun and the wider terrestrial surface to free oxygen, enabling aerobic wood-bearing flora, and straining the old anaerobic regime."),
    ("enki_sickness", "Enki Cursed & Poisoned by Unfamiliar Flora / Oxidation", -3, "tradition", "event",
     "The eight plants have no decreed destinies, so Enki samples some of each to determine what they are; outraged, Ninhursag curses him—withholding her eye of life until he dies—and as oxidizing air exposes Dilmun and poisons the old anaerobic world, Enki suffers eight acute organ ailments."),
    ("eight_deities", "Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag", -3, "tradition", "agent",
     "Persuaded to return, Ninhursag cures Enki by birthing eight specialist deities (Abu through Ensag)—assigning the plants (under Abu, king of the plants) and outward terrestrial offices to Earth's oxidizing surface while making Ninsikila lord of Magan and Ensag lord of Dilmun (the poem has Ninsikila born here although she was given Dilmun at the start, and does not explain it; model inference: sealing Dilmun as a sheltered non-oxidizing, ageless sanctuary begins the aging split, since anyone left outside in the oxidizing air ages; whether these newly born deities tolerate the oxidizing surface better than the earlier Watchers is left open by the text)."),
    ("terraforming_pause", "Long Terraforming Pause (Model Inference)", -3, "inference", "event",
     "Model inference: Earth is left alone while the newly oxidized, plant-seeded biosphere develops and terraforming takes effect, with the Watchers sheltering inside sealed non-oxidizing Dilmun during the interval."),
    ("terraforming_infra", "Watcher Canal Labor & Silt Hauling (Harali)", -3, "tradition", "event",
     "For the first time, the junior Watchers are put to heavy canal labor in Earth's oxidizing air—digging canals and piling up silt in Harali under senior oversight."),
    ("labor_breaking_point", "Oxidative Canal Labor Breaking Point & Appeal via Nammu", -3, "tradition", "event",
     "This toil pushes the non-aerobic junior Watchers past their oxidative breaking point, and they appeal in tears through Nammu to Enki for substitute workers."),

    # --- Stratum -2: O2-Adapted Terrestrial Workforce, Homo Lineages & Persisting Watchers ---
    ("humans", "Phase 1 Humans (Oxygen-Adapted Clay-Formed Womb-Gestated Workers)", -2, "tradition", "agent",
     "Drawing on Enki's wisdom and the birth-goddesses' established womb-craft, Enki, Nammu, Ninhursag, and seven of the birth-goddesses pinch off wet clay from above the Abzu (im ugu abzu-ka) and shape oxygen-adapted, womb-gestated humans to bear Earth surface work, freeing the Watchers from forced toil (model inference: Watchers retire to sealed non-oxidizing Dilmun, while humans—excluded from Dilmun refuge—roll out naked, unprovisioned, wild, fertile from Day 1, and mortal, because Earth's oxidizing air slowly poisons them)."),
    ("impaired_prototypes", "Banquet Impaired Prototypes & Umul (Enki & Ninmah)", -2, "tradition", "event",
     "At the feast, Ninmah (another name for Ninhursag) shapes six impaired people and Enki gives each a fate. Enki then makes Umul, who is too weak to feed himself."),
    ("homo_record", "Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud)", -2, "observation", "agent",
     "From this fertile, wild, mortal human population, biological Homo lineages diversify across the terrestrial biosphere—including early Homo, parallel archaic lines, and anatomically early Homo sapiens (~300 ka Jebel Irhoud)—well before written history begins."),

    # --- Stratum 0: Sumerian Phase 2 Civilization, Assembly Rule of Law, Antediluvian Cities & The Flood ---
    ("assembly_rule_of_law", "Divine Assembly Arrest & Expulsion of Enlil (Nippur)", 0, "tradition", "event",
     "In Nippur's Ki-ur precinct, the fifty great gods and the seven gods who decide destinies arrest Enlil as ritually impure against Ninlil and expel him from the city—establishing assembly rule of law even over the chief executive deity. His road takes him past the river of the underworld (Kur). The poem never describes his return, but it ends by praising him as king, and he is giving orders again in Sheep and Grain (its order relative to Sheep and Grain and the Flood is undated in the text)."),
    ("sheep_and_grain", "Phase 2 Civilization: Sheep & Grain Brought Down from the Holy Mound", 0, "tradition", "event",
     "In the Land, early humans go naked, eat grass and drink from ditches. The gods create Sheep and Grain on the Holy Mound but are not sated by them, so for their own well-being they give them to mankind, and Enki and Enlil send them down. Humans can now weave, farm and fill the storehouses. (Enki and Ninmah instead has bread at the feast after human creation; this model follows Sheep and Grain.) Model inference: organized human labor begins here."),
    ("antediluvian_cities", "Kingship Lowered & Five Antediluvian Cities Founded", 0, "tradition", "event",
     "Kingship descends from heaven and the five antediluvian cities are founded and assigned to patron deities—Eridu (Enki), Bad-tibira, Larak, Sippar (Utu; 7th king Enmeduranki in WB 444), and Shuruppak (Sud)—with long antediluvian reigns measured in sars."),
    ("human_noise_culls", "Human Overpopulation, Noise & the Failed Culls", 0, "tradition", "event",
     "Humans multiply with no limit on births, and their noise keeps Enlil from sleeping. Every 1,200 years he tries to cut their numbers, first with plague, then drought, then famine, and each time Enki helps them survive (from Atrahasis, Stratum 1, as the Sumerian text is broken here; placed after the first cities by inference)."),
    ("flood_warning", "Assembly Flood Decree & Enki's Wall-Warning to Ziusudra", 0, "tradition", "event",
     "When the divine assembly (An and Enlil) decrees a Flood to sweep over the land, because the culls have failed to quiet humanity (the reason is lost in the Sumerian text and comes from Atrahasis), Enki speaks to King Ziusudra of Shuruppak through a wall, instructing him to build a great boat to preserve the seed of humanity and animals (the Old Babylonian Ark Tablet describes it as a round reed-and-bitumen boat)."),
    ("the_flood", "Seven-Day Flood & Ziusudra Admitted to Immortal Dilmun", 0, "tradition", "event",
     "A seven-day, seven-night storm sweeps over the land (the Sumerian text describes 'the land' of Mesopotamia without establishing whether it reached human populations already dispersed worldwide). With no one left to bring offerings, the gods go hungry and thirsty (Atrahasis). Ziusudra survives, bows to Utu, offers sacrifices (no recipient named), and is afterward granted eternal 'life like a god' by An and Enlil—which also enables this oxygen-adapted human to live permanently in sealed non-oxidizing Dilmun. Model inference: the deluge is lethal to mortal oxygen-breathing terrestrial flesh, not to the anoxic-origin gods or Watchers."),

    # --- Stratum 1: Post-Flood Horizon (Kingship Restored, Population Caps, Uruk & Early Historical Law) ---
    ("post_flood_kingship", "Post-Flood Kingship Restored & Uneven Lifespan Decline", 1, "tradition", "event",
     "After the Flood sweeps over, kingship is lowered from heaven a second time (beginning at Kish, where the Anunnaki delegate scepter and crown to human rulers such as Etana), with human reign lengths declining unevenly from antediluvian sars toward normal historical lifespans."),
    ("post_flood_population_caps", "Permanent Post-Flood Reproductive & Mortality Caps", 1, "tradition", "event",
     "So that human numbers and noise never again lead to a Flood, Enki and Nintu institute permanent demographic limits on humanity—infant mortality, barren women, and celibate priestess orders (Atrahasis III vi–vii; conservative post-Flood extension of Stratum 0)."),
    ("me_transfer", "Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk", 1, "tradition", "event",
     "Civilizational decrees (me—kingship, priesthood, law, crafts, music) are transferred from Enki's Eridu to Inanna's Uruk via Enki's drunken banquet gift (placed after post-Flood Kish by inference from the King List, as the text itself gives no date)."),
    ("world_order_allotment", "Enki's Allotment of Lands, Rivers & Crafts", 1, "tradition", "event",
     "Enki allots lands, rivers (including the Tigris and Euphrates), and crafts across Sumer, Akkad, Elam, Martu, Magan, and Meluhha, assigning patron deities to each office (placed in the post-Flood regional horizon by inference, as the text gives no date)."),
    ("speech_diversification", "Enki's Alteration of Human Speech (Incantation of Nudimmud)", 1, "tradition", "event",
     "In Enmerkar's Uruk (post-Flood First Dynasty of Uruk in WB 444), the Incantation of Nudimmud (another name for Enki) recalls a single tongue praising Enlil and Enki altering human speech across Shubur, Hamazi, Sumer, Akkad, and Martu without any rebellious tower (noting the Sumerological debate over past fragmentation vs. future unification)."),
    ("hammurabi_delegation", "Layered Royal & Legal Delegation (Code of Hammurabi, ~1755 BCE)", 1, "history", "event",
     "Dated monumental witness (Louvre Sb 8, ~1755–1750 BCE): Anu and Enlil grant regional mandate to Marduk and civil law under Shamash to Hammurabi to govern the 'black-headed people' (salmat qaqqadim)—confirming delegated human kingship and law in historical Babylon."),

    # --- Stratum 2: Late Bronze Age (~1400–1100 BCE) ---
    ("adapa_obedience_mortality", "Adapa Refuses Bread & Water of Life by Obeying Enki (EA 356, ~1350 BCE)", 2, "tradition", "event",
     "Adapa, sage of Eridu, refuses Anu's Bread and Water of Life by obeying his creator Enki's warning—confirming that mortal humans remain mortal without any act of disobedience."),
    ("ugarit_council", "Levantine Four-Tier Divine Council (Ugarit, KTU 1.4 VI 46)", 2, "tradition", "event",
     "The Ugaritic Baal Cycle (~1400–1200 BCE) attests a four-tier divine household (El and Athirat, seventy sons of Athirat, craftsman Kothar-wa-Khasis, and messengers), corroborating the plural senior-council and junior-deity structure in the Levant."),
    ("gilgamesh_sb_rejuvenation", "Standard Babylonian Gilgamesh & Lost Rejuvenation Plant (K 3375)", 2, "tradition", "event",
     "In the Standard Babylonian recension (Tablet I 48; Tablet XI), Uruk's 2/3-divine king Gilgamesh briefly reaches the immortal Flood survivor (which either relies on his 2/3-divine physiology or reflects Stratum 2 narrative framing, as he is not granted permanent residence) and loses the underwater rejuvenation plant to a serpent—confirming mortality persists post-Flood."),
    ("gilgamesh_death", "Death of Gilgamesh & His Judgeship in the Underworld", 2, "tradition", "event",
     "Gilgamesh dies. Enki asks the gods whether his divine mother can spare him, but after Ziusudra they had sworn that no human would live forever again. Enlil gave him kingship, not eternal life, so he goes down to the underworld (Kur) as its governor and judge of the dead (The Death of Gilgamesh, a Stratum 0 poem, placed here because it looks back on his visit to Ziusudra)."),
    ("merneptah_israel", "Earliest Extrabiblical Attestation of Israel (Merneptah Stele, ~1208 BCE)", 2, "history", "event",
     "Pharaoh Merneptah's Year 5 victory stele (Cairo CG 34025, ~1208 BCE) records 'Israel' (ysrỉꜣr) as a tribal people in Canaan—strictly downstream of Sumerian (Stratum 0) and Old Babylonian (Stratum 1) civilization."),

    # --- Phase 3: Early 1st Millennium BCE (~10th–7th c. BCE, Iron Age & Pre-Genesis Israelite) ---
    ("apkallu_sages", "Seven Antediluvian Apkallu Sages Banished to the Apsu (Erra & Bit Meseri)", 3, "tradition", "event",
     "Iron Age Mesopotamian texts (Erra Epic I 147, 162; Bit Meseri, ~8th–7th c. BCE) describe seven antediluvian fish-sages (apkallu) of the Apsu who instructed humanity and were later banished back to the Apsu—downstream of Enki's Abzu/Eridu tradition and preceding Stratum 5 Watcher accounts."),
    ("israelite_monarchy_council", "Iron Age Israelite Monarchy & Pre-Exilic Divine Council (Tel Dan, 4QDeut^j, Ps 82)", 3, "history", "event",
     "The Aramaic Tel Dan Stele (~9th c. BCE) attests the kingdoms of Israel and the House of David, while pre-exilic Israelite poetry (Deut 32:8 'sons of God' territorial allotment, preserved in the later manuscript 4QDeut^j; Ps 29, 82, 89) preserves West-Semitic divine-council plurality with no Genesis 2–3 Fall doctrine."),

    # --- Phase 4: Exilic & Persian Yehud (~6th–5th c. BCE, Genesis Synthesis) ---
    ("exilic_yehud_transition", "Babylonian Exile & Persian Yehud Synthesis (Genesis 1–50, ~6th–5th c. BCE)", 4, "history", "event",
     "Following the 586 BCE fall of Jerusalem and the Babylonian Exile (597–539 BCE), Persian-era Yehud (Second Temple ~516 BCE) marks the transition from pre-exilic Israelite council-Yahwism into Second Temple Judaism and the final shaping of Genesis 1–50."),

    # --- Phase 5: Hellenistic & Qumran Apocalyptic Horizon (~3rd–1st c. BCE) ---
    ("hellenistic_qumran_horizon", "Hellenistic / Qumran Apocalyptic Horizon (Post-Alexander, ~3rd–1st c. BCE)", 5, "history", "event",
     "Following Alexander the Great's conquests (332–323 BCE), Hellenistic-era Judean and Qumran texts (1 Enoch, Book of Giants, Jubilees, Daniel) merge Mesopotamian Watcher/Apkallu traditions with Second Temple apocalypticism—preserving faithful Watchers (Dan 4) and territorial princes (Dan 10)."),

    # --- Phase 6: Early Roman Reception (~1st c. BCE – 2nd c. CE) ---
    ("roman_watcher_reception", "Early Roman Reception of Watcher & Enochic Traditions (Jude & 2 Peter, ~60–120 CE)", 6, "history", "event",
     "Early Roman-era writings (Jude 6, 14; 2 Peter 2:4) receive the Hellenistic 1 Enoch Watcher-binding and seventh-from-Adam lineage motifs—strictly downstream of Stratum 5."),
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
    ("humans", "labor_breaking_point", "enkiAndNinmah", "Watchers' oxidative breaking point and tearful Nammu plea directly prompt human creation."),
    ("humans", "great_oxidation", "geologicPreHuman", "Humans are specifically built to run on Earth's oxidizing atmosphere and bear surface work."),
    ("humans", "enki", "enkiAndNinmah", "Enki applies his generative engineering wisdom to design the human substitute."),
    ("humans", "abzu", "enkiAndNinmah", "Enki & Ninmah lines 30–34: Nammu pinches off wet clay from above the subterranean Abzu (im ugu abzu-ka) while birth-goddesses shape it."),
    ("humans", "nammu", "enkiAndNinmah", "Nammu participates with Enki and the birth-goddesses in forming humanity."),
    ("humans", "ninhursag", "enkiAndNinmah", "Ninhursag and seven of the senior birth-goddesses gestate Day-1 fertile humans."),

    # Stratum -2 Banquet Prototypes & Biological Homo Record
    ("impaired_prototypes", "humans", "enkiAndNinmah", "Enki & Ninmah: following human creation, Ninmah and Enki hold a banquet and mold six impaired people plus Umul."),
    ("impaired_prototypes", "enki", "enkiAndNinmah", "Enki decrees fates for Ninmah's six impaired people and molds Umul."),
    ("impaired_prototypes", "ninhursag", "enkiAndNinmah", "Ninmah shapes six impaired human prototypes at the banquet."),
    ("homo_record", "humans", "geologicHumanEra", "Early Homo, parallel archaic lines, and Homo sapiens descend within fertile, mortal Phase 1 human biology."),

    # Stratum 0: Phase 2 Civilization, Antediluvian Cities, Me & The Flood
    ("sheep_and_grain", "homo_record", "sheepAndGrain", "Debate Between Sheep and Grain lines 20–42: unsated by Sheep and Grain on the Holy Mound, the gods give them to mankind in the Land for their own well-being."),
    ("sheep_and_grain", "enki", "sheepAndGrain", "Enki proposes to Enlil bringing Sheep and Grain down from the Holy Mound."),
    ("sheep_and_grain", "ki", "sheepAndGrain", "Farming and herding take place across dry terrestrial land (Ki)."),
    ("antediluvian_cities", "sheep_and_grain", "eriduGenesis", "Eridu Genesis: settled cities and temple provisioning build on domesticated agriculture and clothing."),
    ("antediluvian_cities", "humans", "sumerianKingList", "Sumerian King List (WB 444 / WB 62): long antediluvian human reigns precede the Flood."),
    ("human_noise_culls", "antediluvian_cities", "atrahasis", "Humans multiply in the settled, farmed land before the Flood (placement by inference)."),
    ("human_noise_culls", "humans", "atrahasis", "Humans created to work multiply without any limit on births."),
    ("human_noise_culls", "enki", "atrahasis", "Enki helps Atrahasis and his people outlast each cull."),
    ("flood_warning", "human_noise_culls", "atrahasis", "The Flood is decreed after plague, drought and famine fail to reduce human noise."),
    ("flood_warning", "antediluvian_cities", "eriduGenesis", "Eridu Genesis: the Flood decree targets antediluvian humanity; Ziusudra is king of Shuruppak."),
    ("flood_warning", "enki", "eriduGenesis", "Enki warns Ziusudra through a wall to build a great boat."),
    ("the_flood", "flood_warning", "eriduGenesis", "Ziusudra survives the seven-day, seven-night storm by building the boat Enki warned him about."),
    ("the_flood", "eight_deities", "eriduGenesis", "Ziusudra is granted eternal life and settled permanently in sealed non-oxidizing Dilmun (under Ensag)."),
    ("assembly_rule_of_law", "enki", "enlilAndNinlil", "Enlil and Ninlil lines 53–62: the fifty great gods and seven destiny-deciders enforce assembly law in Nippur."),
    ("assembly_rule_of_law", "ninhursag", "enlilAndNinlil", "The senior divine council exercises judicial authority over Enlil."),
    ("assembly_rule_of_law", "ki", "enlilAndNinlil", "The arrest and banishment take place in Nippur's Ki-ur precinct on Earth (Ki)."),

    # Stratum 1: Post-Flood Horizon & Old Babylonian Conservative Extensions
    ("post_flood_kingship", "the_flood", "sumerianKingList", "Sumerian King List (WB 444) & Etana (MLC 1363): after the Flood sweeps over, kingship descends a second time at Kish with lifespans declining unevenly."),
    ("post_flood_population_caps", "the_flood", "atrahasis", "Atrahasis III vi–vii: permanent demographic caps are instituted directly after the Flood."),
    ("post_flood_population_caps", "human_noise_culls", "atrahasis", "The limits on births answer the overpopulation that led to the culls and the Flood."),
    ("post_flood_population_caps", "enki", "atrahasis", "Enki and Nintu establish the post-Flood demographic controls."),
    ("me_transfer", "post_flood_kingship", "inannaAndEnki", "Inanna and Enki / Sumerian King List: Uruk rises to kingship after Kish, receiving the me from Eridu."),
    ("me_transfer", "enki", "inannaAndEnki", "Enki gifts the me to Inanna during a drunken banquet in Eridu."),
    ("world_order_allotment", "post_flood_kingship", "enkiWorldOrder", "Enki and the World Order presupposes the historical regional geography of Sumer, Akkad, Elam, Martu, Dilmun, Magan, and Meluhha."),
    ("world_order_allotment", "enki", "enkiWorldOrder", "Enki personally decrees the fates of the lands, rivers, and crafts."),
    ("speech_diversification", "post_flood_kingship", "enmerkar", "Enmerkar is 2nd king of the post-Flood First Dynasty of Uruk in WB 444."),
    ("speech_diversification", "enki", "enmerkar", "Enmerkar and the Lord of Aratta lines 136–155: Enki (Nudimmud) alters human speech."),
    ("hammurabi_delegation", "post_flood_kingship", "hammurabiCode", "Code of Hammurabi (Louvre Sb 8, ~1755 BCE): historical Babylonian royal and legal delegation descends from post-Flood kingship."),
    ("hammurabi_delegation", "me_transfer", "hammurabiCode", "Civic law and royal offices build on established Mesopotamian institutional decrees (me)."),

    # Stratum 2: Late Bronze Age (~1400–1100 BCE)
    ("adapa_obedience_mortality", "post_flood_kingship", "adapa", "Myth of Adapa (EA 356, ~1350 BCE): Eridu sage tradition operating within mortal post-Flood humanity."),
    ("adapa_obedience_mortality", "enki", "adapa", "Adapa obeys his creator Enki's warning and declines Anu's Bread and Water of Life."),
    ("ugarit_council", "assembly_rule_of_law", "ugarit", "KTU 1.4 VI 46 (~1400–1200 BCE): Levantine corroboration of the plural senior-council and junior-deity hierarchy."),
    ("gilgamesh_sb_rejuvenation", "the_flood", "gilgameshSB", "Standard Babylonian Gilgamesh XI (K 3375): Utnapishtim's Flood account and Enki's rebuke of Enlil descend from the Sumerian Flood tradition."),
    ("gilgamesh_sb_rejuvenation", "me_transfer", "gilgameshSB", "Gilgamesh rules post-Flood Uruk (First Dynasty of Uruk in WB 444)."),
    ("gilgamesh_death", "gilgamesh_sb_rejuvenation", "deathOfGilgamesh", "The gods recall that Gilgamesh had already reached Ziusudra before his death."),
    ("gilgamesh_death", "the_flood", "deathOfGilgamesh", "After Ziusudra alone was spared, the gods swore that no human would live forever again."),
    ("gilgamesh_death", "enki", "deathOfGilgamesh", "Enki asks whether Gilgamesh can escape death because of his divine mother."),
    ("merneptah_israel", "hammurabi_delegation", "merneptahStele", "Merneptah Stele (~1208 BCE) sits centuries downstream of Old Babylonian historical law (~1755 BCE) and Sumerian origins."),

    # Phase 3: Early 1st Millennium BCE (~10th–7th c. BCE)
    ("apkallu_sages", "adapa_obedience_mortality", "apkalluTexts", "Erra Epic I 147, 162 & Bit Meseri (~8th–7th c. BCE): seven antediluvian apkallu sages extend the Eridu/Adapa sage line."),
    ("apkallu_sages", "abzu", "apkalluTexts", "The seven apkallu sages belong to and are banished back to the subterranean Apsu."),
    ("israelite_monarchy_council", "merneptah_israel", "dssDeut32_8", "Iron Age Israelite monarchy (Tel Dan ~9th c. BCE) develops downstream of the ~1208 BCE tribal Israel attestation."),
    ("israelite_monarchy_council", "ugarit_council", "dssDeut32_8", "4QDeut^j Deut 32:8 and Ps 29/82/89 preserve West-Semitic divine-council plurality continuous with Late Bronze Ugarit."),

    # Phase 4: Exilic & Persian Yehud (~6th–5th c. BCE)
    ("exilic_yehud_transition", "israelite_monarchy_council", "genesis", "Babylonian Exile (597–539 BCE) and Persian Yehud follow the Iron Age Israelite/Judean monarchy."),

    # Phase 5: Hellenistic & Qumran (~3rd–1st c. BCE)
    ("hellenistic_qumran_horizon", "exilic_yehud_transition", "dssEnoch", "Post-Alexander Hellenistic Judaism and Qumran literature emerge downstream of Persian-era Yehud."),
    ("hellenistic_qumran_horizon", "apkallu_sages", "dssEnoch", "1 Enoch and Book of Giants draw on earlier Iron Age Mesopotamian Apkallu/Watcher sage motifs."),

    # Phase 6: Early Roman Reception (~60–120 CE)
    ("roman_watcher_reception", "hellenistic_qumran_horizon", "newTestament", "Jude 6, 14 and 2 Peter 2:4 directly cite and receive Stratum 5 1 Enoch Watcher traditions."),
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
    ("irrigated_soil", "Freshwater-irrigated ground in Dilmun (pre-GOE nursery testbed)", -4, 8),
    ("seeded_flora", "Eight unfamiliar plant lineages sprouted in watered Dilmun ground", -4, 8),
    ("oxygenic_photosynthesis", "Oxygenic photosynthesis generating O2 inside water sinks", -4, 8),
    ("atmospheric_o2", "Free atmospheric oxygen and aerobic terrestrial biosphere (post-GOE)", -3, 8),
    ("enki_oxidative_ailments", "Enki's eight acute ailments from sampling unfamiliar flora during oxidation", -3, 8),
    ("specialist_deities", "Eight healing/specialist deities (Abu through Ensag) ordering outward terrestrial ecology", -3, 8),
    ("dilmun_sealed", "Dilmun sealed as a sheltered non-oxidizing sanctuary under Ensag", -3, 8),
    ("biosphere_matured", "Post-GOE terrestrial biosphere matured during the terraforming pause", -3, 8),
    ("surface_earthworks", "Active Watcher canal digging and silt-hauling in Harali under oxidizing air", -3, 8),
    ("oxidative_labor_crisis", "Watchers' oxidative canal labor breaking point and tearful appeal via Nammu", -3, 8),
    ("o2_adapted_humans", "Oxygen-adapted, Day-1 fertile, mortal womb-gestated humans on Earth", -2, 8),
    ("creation_frailty_prototypes", "Banquet impaired prototypes and Umul establishing built-in human frailty at creation", -2, 8),
    ("domesticated_agriculture_clothing", "Sheep and Grain given to mankind in the Land for weaving, farming, and filling divine storehouses", 0, 8),
    ("antediluvian_civilization", "Antediluvian kingship and five cities (Eridu through Shuruppak)", 0, 8),
    ("human_overpopulation", "Unlimited human births, noise, and three failed culls before the Flood (Atrahasis)", 0, 8),
    ("flood_ark_warning", "Enki's wall-warning to Ziusudra to build a great boat before the Flood", 0, 8),
    ("post_flood_survival", "Human and animal survival through the seven-day Flood with Ziusudra admitted to Dilmun", 0, 8),
    ("divine_rule_of_law", "Assembly of fifty great gods enforcing law even over chief executive Enlil", 0, 8),
    ("post_flood_history", "Post-Flood kingship restored at Kish with lifespans declining unevenly", 1, 8),
    ("demographic_caps", "Permanent post-Flood reproductive and mortality caps (Atrahasis III vi–vii)", 1, 8),
    ("civic_decrees_me", "Civilizational decrees (me) transferred from Eridu to post-Flood Uruk", 1, 8),
    ("regional_world_order", "Enki's allotment of lands, Tigris/Euphrates rivers, and crafts across Near Eastern regions", 1, 8),
    ("altered_human_speech", "Enki's alteration of human speech across nations (Incantation of Nudimmud)", 1, 8),
    ("historical_babylonian_law", "Monumental dated royal and civil law delegation (Code of Hammurabi, ~1755 BCE)", 1, 8),
    ("obedience_mortality_confirmed", "Human mortality retained through obedience rather than disobedience (Adapa, EA 356)", 2, 8),
    ("levantine_council_corroborated", "Four-tier plural divine council attested in Late Bronze Levant (Ugarit)", 2, 8),
    ("post_flood_mortality_sealed", "Loss of the rejuvenation plant confirming post-Flood mortality (SB Gilgamesh XI)", 2, 8),
    ("no_human_lives_forever", "The gods' oath after Ziusudra that no human will live forever again (Death of Gilgamesh)", 2, 8),
    ("israel_tribal_attestation", "Earliest extrabiblical attestation of Israel in Canaan (Merneptah Stele, ~1208 BCE)", 2, 8),
    ("apkallu_sage_tradition", "Seven antediluvian apkallu sages of the Apsu (Erra Epic & Bit Meseri)", 3, 8),
    ("pre_exilic_israelite_council", "Iron Age Israelite monarchy & pre-exilic divine-council Yahwism (Tel Dan, 4QDeut^j, Ps 82)", 3, 8),
    ("exilic_yehud_judaism", "Exilic / Persian Yehud transition & final Genesis 1–50 redaction (~6th–5th c. BCE)", 4, 8),
    ("hellenistic_apocalyptic_corpus", "Post-Alexander Hellenistic & Qumran apocalyptic literature (~3rd–1st c. BCE)", 5, 8),
    ("roman_enochic_reception", "Early Roman reception of Hellenistic Watcher & Enochic traditions (~60–120 CE)", 6, 8),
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
    ("impaired_prototypes", "creation_frailty_prototypes"),
    ("sheep_and_grain", "domesticated_agriculture_clothing"),
    ("antediluvian_cities", "antediluvian_civilization"),
    ("human_noise_culls", "human_overpopulation"),
    ("flood_warning", "flood_ark_warning"),
    ("the_flood", "post_flood_survival"),
    ("assembly_rule_of_law", "divine_rule_of_law"),
    ("post_flood_kingship", "post_flood_history"),
    ("post_flood_population_caps", "demographic_caps"),
    ("me_transfer", "civic_decrees_me"),
    ("world_order_allotment", "regional_world_order"),
    ("speech_diversification", "altered_human_speech"),
    ("hammurabi_delegation", "historical_babylonian_law"),
    ("adapa_obedience_mortality", "obedience_mortality_confirmed"),
    ("ugarit_council", "levantine_council_corroborated"),
    ("gilgamesh_sb_rejuvenation", "post_flood_mortality_sealed"),
    ("gilgamesh_death", "no_human_lives_forever"),
    ("merneptah_israel", "israel_tribal_attestation"),
    ("apkallu_sages", "apkallu_sage_tradition"),
    ("israelite_monarchy_council", "pre_exilic_israelite_council"),
    ("exilic_yehud_transition", "exilic_yehud_judaism"),
    ("hellenistic_qumran_horizon", "hellenistic_apocalyptic_corpus"),
    ("roman_watcher_reception", "roman_enochic_reception"),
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
    ("impaired_prototypes", "o2_adapted_humans"),
    ("impaired_prototypes", "enki_bio_engineering"),
    ("impaired_prototypes", "womb_craft"),
    ("homo_record", "o2_adapted_humans"),
    ("homo_record", "atmospheric_o2"),
    ("sheep_and_grain", "o2_adapted_humans"),
    ("sheep_and_grain", "enki_bio_engineering"),
    ("sheep_and_grain", "dry_land"),
    ("antediluvian_cities", "domesticated_agriculture_clothing"),
    ("antediluvian_cities", "o2_adapted_humans"),
    ("human_noise_culls", "o2_adapted_humans"),
    ("human_noise_culls", "antediluvian_civilization"),
    ("flood_warning", "human_overpopulation"),
    ("flood_warning", "antediluvian_civilization"),
    ("flood_warning", "enki_bio_engineering"),
    ("the_flood", "flood_ark_warning"),
    ("the_flood", "dilmun_sealed"),
    ("assembly_rule_of_law", "enki_bio_engineering"),
    ("assembly_rule_of_law", "womb_craft"),
    ("assembly_rule_of_law", "dry_land"),
    ("post_flood_kingship", "post_flood_survival"),
    ("post_flood_kingship", "o2_adapted_humans"),
    ("post_flood_population_caps", "post_flood_survival"),
    ("post_flood_population_caps", "human_overpopulation"),
    ("post_flood_population_caps", "enki_bio_engineering"),
    ("me_transfer", "post_flood_history"),
    ("me_transfer", "enki_bio_engineering"),
    ("world_order_allotment", "post_flood_history"),
    ("world_order_allotment", "enki_bio_engineering"),
    ("speech_diversification", "post_flood_history"),
    ("speech_diversification", "enki_bio_engineering"),
    ("hammurabi_delegation", "post_flood_history"),
    ("hammurabi_delegation", "civic_decrees_me"),
    ("adapa_obedience_mortality", "post_flood_history"),
    ("adapa_obedience_mortality", "enki_bio_engineering"),
    ("ugarit_council", "divine_rule_of_law"),
    ("gilgamesh_sb_rejuvenation", "post_flood_survival"),
    ("gilgamesh_sb_rejuvenation", "civic_decrees_me"),
    ("gilgamesh_death", "post_flood_survival"),
    ("gilgamesh_death", "post_flood_mortality_sealed"),
    ("merneptah_israel", "historical_babylonian_law"),
    ("apkallu_sages", "obedience_mortality_confirmed"),
    ("apkallu_sages", "subterranean_freshwater"),
    ("israelite_monarchy_council", "israel_tribal_attestation"),
    ("israelite_monarchy_council", "levantine_council_corroborated"),
    ("exilic_yehud_transition", "pre_exilic_israelite_council"),
    ("hellenistic_qumran_horizon", "exilic_yehud_judaism"),
    ("hellenistic_qumran_horizon", "apkallu_sage_tradition"),
    ("roman_watcher_reception", "hellenistic_apocalyptic_corpus"),
]

# (stable key, role, node) -- keys describe the role and must never change; names live in FIGURE_NAMES.
FIGURES = [
    ("primeval_sea", "The primeval sea, mother of the senior gods", "nammu"),
    ("sky_god", "God of the sky and head of the assembly", None),
    ("executive_god", "Chief executive of the assembly", None),
    ("freshwater_wisdom_god", "God of the fresh water below the earth, and of wisdom", "enki"),
    ("mother_goddess", "Mother and birth goddess", "ninhursag"),
    ("sun_god", "God of the sun", None),
    ("love_war_goddess", "Goddess of love and war, patron of Uruk", None),
    ("junior_gods", "The junior gods who do the labor", "watchers"),
    ("fish_sages", "The seven sages of the Apsu", None),
    ("flood_survivor", "The man who survives the Flood by boat", None),
    ("uruk_hero_king", "King of Uruk and hero of the epic", None),
    ("dilmun_first_ruler", "Daughter of Enki and Ninhursag, first given Dilmun, later lord of Magan", None),
    ("dilmun_later_lord", "Lord of Dilmun, born to heal Enki", None),
]

# (figure, name, source, link, checked) -- checked = 1 when the name was read in the ETCSL translation.
FIGURE_NAMES = [
    ("primeval_sea", "Nammu", "enkiAndNinmah", "primary", 1),
    ("sky_god", "An", "eriduGenesis", "primary", 1),
    ("sky_god", "An", "enkiAndNinmah", "primary", 1),
    ("sky_god", "Anu", "atrahasis", "translation", 0),
    ("sky_god", "Anu", "hammurabiCode", "translation", 0),
    ("sky_god", "Anu", "adapa", "translation", 0),
    ("sky_god", "Anu", "gilgameshSB", "translation", 0),
    ("executive_god", "Enlil", "enlilAndNinlil", "primary", 1),
    ("executive_god", "Nunamnir", "enlilAndNinlil", "other_name", 1),
    ("executive_god", "Enlil", "eriduGenesis", "primary", 1),
    ("executive_god", "Enlil", "atrahasis", "primary", 0),
    ("executive_god", "Enlil", "gilgameshSB", "primary", 0),
    ("freshwater_wisdom_god", "Enki", "enkiAndNinmah", "primary", 1),
    ("freshwater_wisdom_god", "Nudimmud", "enkiAndNinmah", "other_name", 1),
    ("freshwater_wisdom_god", "Enki", "enkiAndNinhursag", "primary", 1),
    ("freshwater_wisdom_god", "Enki", "eriduGenesis", "primary", 1),
    ("freshwater_wisdom_god", "Nudimmud", "eriduGenesis", "other_name", 1),
    ("freshwater_wisdom_god", "Enki", "inannaAndEnki", "primary", 1),
    ("freshwater_wisdom_god", "Enki", "enmerkar", "primary", 1),
    ("freshwater_wisdom_god", "Nudimmud", "enmerkar", "other_name", 1),
    ("freshwater_wisdom_god", "Enki", "atrahasis", "primary", 0),
    ("freshwater_wisdom_god", "Ea", "adapa", "translation", 0),
    ("freshwater_wisdom_god", "Ea", "gilgameshSB", "translation", 0),
    ("mother_goddess", "Ninhursag", "enkiAndNinhursag", "primary", 1),
    ("mother_goddess", "Nintud", "enkiAndNinhursag", "other_name", 1),
    ("mother_goddess", "Ninmah", "enkiAndNinmah", "other_name", 1),
    ("mother_goddess", "Ninhursag", "eriduGenesis", "primary", 1),
    ("mother_goddess", "Nintud", "eriduGenesis", "other_name", 1),
    ("mother_goddess", "Nintu", "atrahasis", "other_name", 0),
    ("mother_goddess", "Mami", "atrahasis", "other_name", 0),
    ("mother_goddess", "Belet-ili", "gilgameshSB", "other_name", 0),
    ("sun_god", "Utu", "eriduGenesis", "primary", 1),
    ("sun_god", "Shamash", "hammurabiCode", "translation", 0),
    ("sun_god", "Shamash", "gilgameshSB", "translation", 0),
    ("love_war_goddess", "Inanna", "inannaAndEnki", "primary", 1),
    ("love_war_goddess", "Inanna", "enmerkar", "primary", 1),
    ("love_war_goddess", "Ishtar", "gilgameshSB", "translation", 0),
    ("junior_gods", "minor gods (dingir tur-tur)", "enkiAndNinmah", "primary", 1),
    ("junior_gods", "Igigi", "atrahasis", "same_role", 0),
    ("junior_gods", "Watchers", "dssEnoch", "same_role", 0),
    ("junior_gods", "Watchers", "daniel", "same_role", 0),
    ("junior_gods", "angels who sinned", "newTestament", "same_role", 0),
    ("fish_sages", "apkallu", "apkalluTexts", "primary", 0),
    ("flood_survivor", "Ziusudra", "eriduGenesis", "primary", 1),
    ("flood_survivor", "Atrahasis", "atrahasis", "same_role", 0),
    ("flood_survivor", "Atrahasis", "arkTablet", "same_role", 0),
    ("flood_survivor", "Utnapishtim", "gilgameshSB", "same_role", 0),
    ("flood_survivor", "Noah", "genesis", "same_role", 0),
    ("uruk_hero_king", "Gilgamesh", "sumerianKingList", "primary", 1),
    ("uruk_hero_king", "Gilgamesh", "deathOfGilgamesh", "primary", 1),
    ("flood_survivor", "Ziusudra", "deathOfGilgamesh", "primary", 1),
    ("freshwater_wisdom_god", "Enki", "deathOfGilgamesh", "primary", 1),
    ("executive_god", "Enlil", "deathOfGilgamesh", "primary", 1),
    ("uruk_hero_king", "Gilgamesh", "gilgameshSB", "primary", 0),
    ("uruk_hero_king", "Gilgamesh", "dssGiants", "primary", 0),
    # Not Ninhursag: she calls Enki father (line 29), and Ninhursag gives birth to her (lines 254-280).
    ("dilmun_first_ruler", "Ninsikila", "enkiAndNinhursag", "primary", 1),
    ("dilmun_first_ruler", "Ninsikila", "enkiWorldOrder", "primary", 1),
    ("dilmun_later_lord", "Ensag", "enkiAndNinhursag", "primary", 1),
]

# Topics that are about one figure: a rejection there depends on the later source meaning the same figure.
TOPIC_FIGURES = {
    "watcher_labor_crisis_nature": "junior_gods",
    "flood_survivor_residence": "flood_survivor",
    "gilgamesh_historical_era": "uruk_hero_king",
}

TOPICS = [
    ("pre_goe_aerobic_flora", "Were there fruit and trees before oxygen?"),
    ("early_goe_talking_mammals", "Was there a talking fox when oxygen first appeared?"),
    ("human_creation_mechanism", "How were humans made?"),
    ("dilmun_patron_ruler", "Who is first given Dilmun?"),
    ("watcher_labor_crisis_nature", "What did the junior gods (Watchers) do about their labor?"),
    ("creation_perfection", "Were humans created flawless?"),
    ("human_mortality_origin", "Why do humans die?"),
    ("flood_cause", "Why was the Flood sent?"),
    ("flood_decree_authority", "Who decreed the Flood?"),
    ("flood_sender_and_rescuer", "Did the same god send the Flood and save the survivor?"),
    ("flood_survivor_residence", "Where does the Flood survivor live?"),
    ("flood_vessel_construction", "What kind of boat survived the Flood?"),
    ("post_flood_births", "Were human births limited after the Flood?"),
    ("language_diversification_cause", "Why are there many languages?"),
    ("civic_crafts_origin", "Where did crafts and civilization come from?"),
    ("gilgamesh_historical_era", "When did Gilgamesh live?"),
    ("deut32_8_territorial_council", "Who were the nations divided among (Deut 32:8)?"),
]

SOURCE_CLAIMS = [
    # Physical / geologic floor vs. textual anachronisms
    ("geologicPreOxidation", "pre_goe_aerobic_flora", "absent", "great_oxidation", "observation",
     "No aerobic flowering fruit or woody trees exist prior to the Great Oxidation Event (Stratum -3)."),
    ("enkiAndNinhursag", "pre_goe_aerobic_flora", "present", "the_planting", "text",
     "Garden produce (cucumbers, apples, grapes) and literal woody 'tree-plant' labels appear prior to atmospheric oxidation."),

    ("geologicPreHuman", "early_goe_talking_mammals", "absent", "great_oxidation", "observation",
     "Complex aerobic terrestrial mammals (and speech-capable foxes) do not exist at the early Great Oxidation boundary."),
    ("enkiAndNinhursag", "early_goe_talking_mammals", "present", "enki_sickness", "text",
     "A talking fox retrieves Ninhursag to heal Enki during the early oxidation crisis."),

    # Human creation mechanism (Stratum 0 peer conflict + Stratum 1 witness defeat)
    ("enkiAndNinmah", "human_creation_mechanism", "abzu_clay_womb_gestation", "humans", "text",
     "Humans are formed bloodlessly from wet clay pinched off above the Abzu and womb-gestated by the birth-goddesses."),
    ("songOfTheHoe", "human_creation_mechanism", "earth_sprouting_pickaxe", "humans", "text",
     "Enlil has the hoe place the first model of mankind in the brick mould at Uzumua, and people break through the soil (lines 18-27)."),
    ("atrahasis", "human_creation_mechanism", "slain_god_blood_clay", "humans", "text",
     "Humans are formed by slaughtering rebel god We-ila (Geshtu-e) and mixing his blood with clay (Atrahasis I 208–230)."),

    # Dilmun patron ruler (Stratum 0 peer conflict)
    ("enkiAndNinhursag", "dilmun_patron_ruler", "ninsikila", "dilmun", "text",
     "Enki gives Dilmun to Ninsikila at the opening (lines 29-32); Ensag becomes its lord only at the end (lines 272-280)."),
    ("enkiWorldOrder", "dilmun_patron_ruler", "ninsikila", "dilmun", "text",
     "Enki purifies Dilmun and puts Ninsikila in charge of it (lines 238-247)."),

    # Watcher labor crisis nature (Stratum 0 baseline vs Strata 1, 4, 5, 6)
    ("enkiAndNinmah", "watcher_labor_crisis_nature", "tearful_appeal_via_nammu", "labor_breaking_point", "text",
     "Earth-native junior gods (dingir tur-tur) appeal in tears through Nammu and are relieved of their canal toil."),
    ("atrahasis", "watcher_labor_crisis_nature", "armed_night_siege_enlil", "labor_breaking_point", "text",
     "Junior gods burn their tools and violently besiege Enlil's house at night (Atrahasis I 41–77)."),
    ("dssEnoch", "watcher_labor_crisis_nature", "rebellious_angels_bound", "labor_breaking_point", "text",
     "1 Enoch 6–10 reframes the Watchers as rebellious heavenly angels who swear an oath on Mount Hermon and are bound underground."),
    ("newTestament", "watcher_labor_crisis_nature", "rebellious_angels_tartarus", "labor_breaking_point", "text",
     "Jude 6 and 2 Peter 2:4 adopt the rebellious-angels-bound-in-Tartarus framing from Stratum 5 1 Enoch."),

    # Creation perfection (Stratum 0 vs Stratum 4)
    ("enkiAndNinmah", "creation_perfection", "built_in_frailty_and_impaired", "impaired_prototypes", "text",
     "Creation includes Ninmah's six impaired people, and Enki's Umul."),
    ("genesis", "creation_perfection", "all_very_good", "impaired_prototypes", "text",
     "Genesis 1:31 pronounces all human creation 'very good'."),

    # Human mortality origin: the atmosphere is this model's inference, so a text has to defeat Genesis.
    ("enkiAndNinmah", "human_mortality_origin", "oxidizing_atmosphere", "humans", "inference",
     "Humans work in Earth's oxidizing air, outside sheltered Dilmun, and that air ages and kills them."),
    ("deathOfGilgamesh", "human_mortality_origin", "built_in_at_creation", "gilgamesh_death", "text",
     "Death is part of being human from birth, 'what the cutting of your umbilical cord involved', and no disobedience is involved."),
    ("adapa", "human_mortality_origin", "built_in_at_creation", "adapa_obedience_mortality", "text",
     "Ea gives Adapa wisdom but not eternal life, and Adapa stays mortal while obeying him."),
    ("genesis", "human_mortality_origin", "fall_disobedience_only", "adapa_obedience_mortality", "text",
     "Genesis 2–3 attributes human mortality and toil solely to Eden disobedience."),

    # Why the Flood was sent (the Sumerian reason is lost, so Atrahasis is the earliest)
    ("atrahasis", "flood_cause", "human_noise", "human_noise_culls", "text",
     "Human numbers and noise keep Enlil from sleeping, and plague, drought and famine fail to reduce them."),
    ("genesis", "flood_cause", "human_wickedness", "human_noise_culls", "text",
     "Genesis 6:5–7 sends the Flood because humans have become wicked."),
    ("dssEnoch", "flood_cause", "watcher_corruption", "human_noise_culls", "text",
     "1 Enoch 10 sends the Flood because the Watchers and their secret teachings have corrupted the earth."),

    # One god or several behind the Flood and the rescue
    ("eriduGenesis", "flood_sender_and_rescuer", "different_gods", "flood_warning", "text",
     "An and Enlil announce the Flood, and Enki warns Ziusudra through the wall."),
    ("genesis", "flood_sender_and_rescuer", "same_god", "flood_warning", "text",
     "Genesis 6:6–14 has one god make humans, regret it, send the Flood, and warn Noah."),

    # Births after the Flood
    ("atrahasis", "post_flood_births", "limited", "post_flood_population_caps", "text",
     "Enki and Nintu limit births through infant death, women who cannot bear, and priestesses barred from having children."),
    ("genesis", "post_flood_births", "unlimited", "post_flood_population_caps", "text",
     "Genesis 9:1–11 tells Noah's family to 'be fruitful, and multiply' and promises there will never be another such Flood."),

    # Flood decree authority (Stratum 0 vs Stratum 2)
    ("eriduGenesis", "flood_decree_authority", "divine_assembly", "flood_warning", "text",
     "The Flood is decreed by the divine assembly (An and Enlil)."),
    ("gilgameshSB", "flood_decree_authority", "solo_enlil_unilateral", "flood_warning", "text",
     "Standard Babylonian Gilgamesh XI pins the Flood solely on Enlil acting without deliberation."),

    # Flood survivor residence (Stratum 0 vs Stratum 2)
    ("eriduGenesis", "flood_survivor_residence", "dilmun", "the_flood", "text",
     "Ziusudra is granted eternal 'life like a god' and settled permanently in Dilmun."),
    ("gilgameshSB", "flood_survivor_residence", "mouth_of_the_rivers", "the_flood", "text",
     "Standard Babylonian Gilgamesh XI relocates the immortal Flood survivor 'far away, at the mouth of the rivers'."),

    # Flood vessel construction (Stratum 1 vs Strata 4 & 8)
    ("arkTablet", "flood_vessel_construction", "round_reed_bitumen_coracle", "flood_warning", "text",
     "Old Babylonian Ark Tablet (MS 3026): a round reed-and-bitumen coracle (quffa)."),
    ("genesis", "flood_vessel_construction", "rectangular_wooden_barge", "flood_warning", "text",
     "Genesis 6:15 specifies a rectangular wooden barge (300 x 50 x 30 cubits)."),

    # Language diversification (Stratum 0 vs Stratum 4)
    ("enmerkar", "language_diversification_cause", "enki_direct_no_tower", "speech_diversification", "text",
     "Enki alters human speech directly without any rebellious tower (Enmerkar 136–155)."),
    ("genesis", "language_diversification_cause", "rebellious_tower_babel", "speech_diversification", "text",
     "Genesis 11:1–9 attributes human language fragmentation to a rebellious tower at Babel."),

    # Civic crafts & me origin (Stratum 0 vs Stratum 5)
    ("inannaAndEnki", "civic_crafts_origin", "given_by_enki", "me_transfer", "text",
     "Civic decrees (me) and crafts were given by Enki, not taught by rebel Watchers."),
    ("dssEnoch", "civic_crafts_origin", "stolen_by_rebel_watchers", "me_transfer", "text",
     "1 Enoch 7–8 claims human crafts, metallurgy, and civic arts entered the world through illicit Watcher theft and corruption."),

    # Gilgamesh historical era (Stratum 0 vs Stratum 5)
    ("sumerianKingList", "gilgamesh_historical_era", "post_flood_uruk_king", "gilgamesh_sb_rejuvenation", "text",
     "Sumerian King List (WB 444): Gilgamesh is a post-Flood king of the First Dynasty of Uruk."),
    ("dssGiants", "gilgamesh_historical_era", "antediluvian_giant", "gilgamesh_sb_rejuvenation", "text",
     "Qumran Book of Giants (4Q530) reframes Gilgamesh as an antediluvian Watchers' giant destroyed in the Flood era."),

    # Deut 32:8 territorial council (Stratum 3 vs Stratum 5)
    ("dssDeut32_8", "deut32_8_territorial_council", "sons_of_god", "israelite_monarchy_council", "text",
     "Pre-Masoretic Deut 32:8 (preserved in 4QDeut^j and LXX): 'according to the number of the sons of God' (bene elohim)."),
    ("mtDeut32_8", "deut32_8_territorial_council", "sons_of_israel", "israelite_monarchy_council", "text",
     "Masoretic Text Deut 32:8 alters the territorial allotment to 'according to the number of the sons of Israel'."),
]

MOTIFS = [
    ("eastern_land", "A blessed land in the east"),
    ("water_from_ground", "Water rises from the ground and waters the land"),
    ("rib_and_life", "A female figure made from a rib, with a name tied to life or the rib"),
    ("eaten_plant_curse", "Eating a plant brings a curse"),
    ("made_from_earth", "Humans made from clay or earth"),
    ("made_to_work", "Humans made to work the land"),
    ("naked_then_clothed", "Humans go naked, then get clothing"),
    ("tigris_euphrates", "The Tigris and Euphrates set in place by a god"),
    ("serpent_and_lost_life", "A serpent costs a man renewed or lasting life"),
    ("food_of_life_missed", "A man misses the food that gives eternal life"),
]

# Tag only what the source itself says. Never write that one source comes from another; v_motif_trace finds that.
SOURCE_MOTIFS = [
    ("eriduGenesis", "eastern_land", "Dilmun lies 'where the sun rises' (Segment E)", 1),
    ("genesis", "eastern_land", "God plants a garden 'eastward in Eden' (2:8)", 1),
    ("enkiAndNinhursag", "water_from_ground", "Fresh water runs out of the ground and waters Dilmun (lines 50-62)", 1),
    ("genesis", "water_from_ground", "A mist goes up from the earth and waters the ground (2:6)", 1),
    ("enkiAndNinhursag", "rib_and_life", "Ninti is born for Enki's hurting ribs; Sumerian 'ti' means both rib and life (lines 264-271)", 1),
    ("genesis", "rib_and_life", "Woman is made from the man's rib and named Eve, 'mother of all living' (2:21-22, 3:20)", 1),
    ("enkiAndNinhursag", "eaten_plant_curse", "Enki eats the eight plants and Ninhursag curses him (lines 198-227)", 1),
    ("genesis", "eaten_plant_curse", "The couple eat the forbidden fruit and curses follow (3:6-19)", 1),
    ("enkiAndNinmah", "made_from_earth", "Humans are formed from clay from above the Abzu (lines 24-37)", 1),
    ("songOfTheHoe", "made_from_earth", "The first model of mankind is put in the brick mould and people break through the soil (lines 18-27)", 1),
    ("atrahasis", "made_from_earth", "Humans are made from clay mixed with a slain god's blood (I 208-230)", 0),
    ("genesis", "made_from_earth", "Man is formed from the dust of the ground (2:7)", 1),
    ("enkiAndNinmah", "made_to_work", "Humans take over the minor gods' labor", 1),
    ("atrahasis", "made_to_work", "Humans take over the Igigi's labor", 0),
    ("genesis", "made_to_work", "Man is put in the garden 'to dress it and to keep it' (2:15)", 1),
    ("sheepAndGrain", "naked_then_clothed", "Early humans go naked until they are given sheep and can weave", 1),
    ("genesis", "naked_then_clothed", "The couple are naked, then sew leaves and are given coats of skins (2:25, 3:7, 3:21)", 1),
    ("enkiWorldOrder", "tigris_euphrates", "Enki fills the Tigris and puts Enbilulu in charge of the Tigris and Euphrates (lines 250-273)", 1),
    ("genesis", "tigris_euphrates", "The river of Eden feeds the Tigris (Hiddekel) and Euphrates (2:10-14)", 1),
    ("gilgameshSB", "serpent_and_lost_life", "A serpent steals the plant that would renew Gilgamesh (XI)", 0),
    ("genesis", "serpent_and_lost_life", "The serpent persuades the couple to eat, and they are cut off from the tree of life (3:1-24)", 1),
    ("adapa", "food_of_life_missed", "Adapa refuses the bread and water of life on Ea's advice", 0),
    ("genesis", "food_of_life_missed", "The couple are sent away before they can eat from the tree of life and live forever (3:22-24)", 1),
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
            conn.executemany("INSERT INTO phases (stratum, label) VALUES (?, ?)", PHASES)
            conn.executemany("INSERT INTO sources (id, label, stratum) VALUES (?, ?, ?)", SOURCES)
            conn.executemany("INSERT INTO nodes (id, name, stratum, layer, kind, summary) VALUES (?, ?, ?, ?, ?, ?)", NODES)
            conn.executemany("INSERT INTO dependencies (node_id, depends_on_id, source_id, note) VALUES (?, ?, ?, ?)", DEPENDENCIES)
            conn.executemany("INSERT INTO facts (id, description, min_stratum, max_stratum) VALUES (?, ?, ?, ?)", FACTS)
            conn.executemany("INSERT INTO node_provides (node_id, fact_id) VALUES (?, ?)", NODE_PROVIDES)
            conn.executemany("INSERT INTO node_requires (node_id, fact_id) VALUES (?, ?)", NODE_REQUIRES)
            conn.executemany("INSERT INTO figures (id, role, node_id) VALUES (?, ?, ?)", FIGURES)
            conn.executemany(
                "INSERT INTO figure_names (figure_id, name, source_id, link, checked) VALUES (?, ?, ?, ?, ?)", FIGURE_NAMES
            )
            conn.executemany(
                "INSERT INTO topics (id, description, figure_id) VALUES (?, ?, ?)",
                [(tid, desc, TOPIC_FIGURES.get(tid)) for tid, desc in TOPICS],
            )
            conn.executemany(
                "INSERT INTO source_claims (source_id, topic_id, value, node_id, epistemic_status, statement) VALUES (?, ?, ?, ?, ?, ?)",
                SOURCE_CLAIMS,
            )
            conn.executemany("INSERT INTO motifs (id, description) VALUES (?, ?)", MOTIFS)
            conn.executemany(
                "INSERT INTO source_motifs (source_id, motif_id, detail, checked) VALUES (?, ?, ?, ?)", SOURCE_MOTIFS
            )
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
