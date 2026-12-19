#!/usr/bin/env python3
"""The story, its sources and its rules, written into solaris.db."""

from __future__ import annotations

import sqlite3
from pathlib import Path

import keys

ROOT_DIR = Path(__file__).resolve().parent.parent
SCHEMA_PATH = Path(__file__).resolve().parent / "schema.sql"
DB_PATH = ROOT_DIR / "solaris.db"

# Headings of the story: (step each one starts at, heading). Splitting or renaming one never touches a step.
PHASES = [
    ("nammu", "The World Without Oxygen"),
    ("great_oxidation", "After Oxygen, Before Humans"),
    ("humans", "The First Humans"),
    ("grain_to_sumer", "Grain & Sheep Come Down"),
    ("antediluvian_cities", "The First Kings & Cities"),
    ("flood_warning", "The Flood"),
    ("world_restart", "After the Flood"),
    ("ugarit_council", "Late Bronze Age Texts"),
    ("israelite_monarchy_council", "Early 1st Millennium BCE Texts"),
    ("exilic_yehud_transition", "Exilic / Persian Era"),
    ("hellenistic_qumran_horizon", "Hellenistic / Qumran Era"),
    ("late_second_temple", "Late Second Temple Era"),
    ("jesus", "Jesus & Early Christian Reception"),
]

SOURCES = [
    ("pyramidTexts", "Pyramid Texts (Stratum -1, Old Kingdom Egypt, ~2375–2184 BCE)", -1),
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
    ("gilgameshNetherWorld", "Gilgamesh, Enkidu and the Nether World (Stratum 0)", 0),
    ("grainToSumer", "How Grain Came to Sumer (Stratum 0)", 0),
    ("ninurtaExploits", "Ninurta's Exploits / Lugal-e (Stratum 0)", 0),
    ("atrahasis", "Atrahasis (Stratum 1, Old Babylonian)", 1),
    ("gilgameshOB", "Old Babylonian Gilgamesh, Pennsylvania & Sippar tablets (Stratum 1, ~18th–17th c. BCE)", 1),
    ("arkTablet", "Old Babylonian Ark Tablet, MS 3026 (Stratum 1, ~1900–1750 BCE)", 1),
    ("etanaOB", "Old Babylonian Etana Epic (Stratum 1)", 1),
    ("rulersOfLagash", "The Rulers of Lagash (Stratum 1, Old Babylonian)", 1),
    ("adapaSumerian", "Sumerian Adapa, Tell Haddad / Meturan (Stratum 1, Old Babylonian copies)", 1),
    ("hammurabiCode", "Code of Hammurabi, Louvre Sb 8 (Stratum 1, ~1755 BCE)", 1),
    ("adapa", "Myth of Adapa, EA 356 (Stratum 2, ~1350 BCE)", 2),
    ("ugarit", "Ugaritic Baal Cycle, KTU 1.4 VI 46 (Stratum 2, ~1400–1200 BCE)", 2),
    ("gilgameshSB", "Standard Babylonian Epic of Gilgamesh, K 3375 (Stratum 2, ~12th–10th c. BCE)", 2),
    ("merneptahStele", "Merneptah Stele, Cairo CG 34025 (Stratum 2, ~1208 BCE)", 2),
    ("apkalluTexts", "Apkallu Texts: Erra Epic & Bit Meseri (Stratum 3, ~8th–7th c. BCE)", 3),
    ("dssDeut32_8", "Pre-Masoretic Deut 32:8 (4QDeut^j) & Monarchic Psalms / Tel Dan (Stratum 3, ~10th–7th c. BCE)", 3),
    ("genesis", "Genesis, Exilic / Persian Synthesis (Stratum 4, ~6th–5th c. BCE)", 4),
    ("numbers", "Numbers, Pentateuchal Synthesis (Stratum 4, ~6th–5th c. BCE)", 4),
    ("prophetsExilic", "Exilic / Early Post-Exilic Prophets: Ezekiel, Isaiah, Jeremiah (Stratum 4, ~6th c. BCE)", 4),
    ("job", "Book of Job (Stratum 4, ~6th–4th c. BCE)", 4),
    ("dssEnoch", "Aramaic 1 Enoch / Book of Watchers, 4Q201-202 & 4Q204-206 (Stratum 5, ~3rd–2nd c. BCE)", 5),
    ("dssGiants", "Qumran Book of Giants, 4Q203 & 4Q530-533 (Stratum 5, ~2nd–1st c. BCE)", 5),
    ("dssJubilees", "Jubilees, 4Q216-224 (Stratum 5, ~160–150 BCE)", 5),
    ("daniel", "Daniel, MT/4QDan/LXX (Stratum 5, ~165 BCE)", 5),
    ("mtDeut32_8", "Masoretic Text Deut 32:8 Scribal Alteration (Stratum 5)", 5),
    ("parablesEnoch", "Parables of Enoch / 1 Enoch 37–71 (Stratum 6, Late Second Temple, ~1st c. BCE–1st c. CE)", 6),
    ("paulNT", "Pauline Epistles: Romans 5 & 1 Corinthians 15 (Stratum 7, ~50–58 CE)", 7),
    ("gospelMatthewLuke", "Gospels of Matthew & Luke: Birth Narratives (Stratum 7, ~80–90 CE)", 7),
    ("newTestament", "New Testament: Jude & 2 Peter (Stratum 7, ~60–120 CE)", 7),
    ("revelationNT", "Book of Revelation: Rev 12 & 20 (Stratum 7, ~95 CE)", 7),
    ("geologicPreOxidation", "Pre-Oxidation Anoxic Geologic Record (Obs -4)", -4),
    ("geologicPreHuman", "Post-Oxidation Pre-Human Geologic & Paleolithic Record (Obs -3)", -3),
    ("geologicHumanEra", "Paleolithic & Human Fossil Record (Obs -2)", -2),
]

NODES = [
    # --- Pre-Oxidation Anoxic World, Terraforming Crew & Biosphere Seeding ---
    ("nammu", "Nammu (Primeval Liquid Ocean under Oxygen-Free Air)", "tradition", "environment",
     "Nammu is the primeval mother, who gives birth to the senior gods."),
    ("ki", "Ki (Dry Anoxic Earth Separated from Sky An)", "tradition", "environment",
     "Heaven (An) and Earth (Ki) are separated (Song of the Hoe)."),
    ("abzu", "Abzu / Engur (Anoxic Freshwater Subterranean Deep)", "tradition", "environment",
     "The Abzu, also called the Engur, is deep, flowing fresh water underground, with wet clay at its top (im ugu abzu-ka)."),
    ("enki", "Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu)", "tradition", "agent",
     "Nammu gives birth to Enki, skilled in generative wisdom, who dwells underwater, deep in the Abzu / Engur, rather than on dry land."),
    ("ninhursag", "Ninhursag & Senior Birth-Goddesses", "tradition", "agent",
     "Within that same senior generation, Nammu also gives birth to the other senior gods and goddesses—including Ninhursag and the birth-goddesses skilled in womb-gestation and midwifery."),
    ("realms_divided", "Heaven, Earth & the Nether World Divided", "tradition", "event",
     "Once heaven and earth are apart, An takes the heavens for himself and Enlil takes the earth, and the nether world (Kur) is given to Ereshkigal. Enki sets sail for the nether world, and hailstones batter him on the way (Gilgamesh, Enkidu and the Nether World)."),
    ("watchers", "Junior Gods / dingir tur-tur (later Watchers)", "tradition", "agent",
     "The senior gods and goddesses marry and give birth to a younger generation of junior deities (Sumerian dingir tur-tur, later called Watchers)."),
    ("assembly_rule_of_law", "Divine Assembly Arrest & Expulsion of Enlil (Nippur)", "tradition", "event",
     "In Nippur, Enlil has sex with Ninlil after she refuses him, and she conceives the moon god Suen, also called Nanna. In the Ki-ur, the fifty great gods and the seven gods who decide destinies arrest Enlil as ritually impure and expel him from the city, so even the chief god answers to the assembly. Ninlil follows him. At the river of the underworld (Kur) she conceives Ninazu, and at the ferry Enbilulu. The poem ends by praising Enlil as king, without describing his return (Enlil and Ninlil)."),
    ("dilmun", "Dilmun (Pre-GOE Irrigated Surface Sanctuary & Nursery Testbed)", "tradition", "environment",
     "Dilmun begins as dry, unwatered surface land (Ki). Enki gives it to Ninsikila, who complains that it has no water, so he channels fresh water up from underground to sweeten its waters and irrigate its barren ground. (Enki and the World Order likewise has him purify Dilmun and put Ninsikila in charge.)"),
    ("the_planting", "The Planting in Watered Dilmun Ground", "tradition", "event",
     "Ninhursag takes Enki's seed from Uttu and grows eight plants that Enki does not know."),
    ("plants_cyanobacteria", "Oxygenic Photosynthesis Producing O2", "observation", "agent",
     "Oxygen production begins in water before the atmosphere oxidizes—whether driven by the eight Dilmun plants, aquatic cyanobacteria, or both, the exact biological source does not matter to the oxidation chain."),

    # --- Great Oxidation Event -> Enki's Sickness -> Eight Deities -> Pause -> Canal Labor -> Breaking Point ---
    ("great_oxidation", "Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun)", "observation", "environment",
     "Photosynthetic oxygen overwhelms marine sinks and oxidizes Earth's atmosphere (~2.45–2.32 Ga), exposing both Dilmun and the wider terrestrial surface to free oxygen, enabling aerobic wood-bearing flora, and straining the old anaerobic regime."),
    ("enki_sickness", "Enki Cursed & Poisoned by Unfamiliar Flora / Oxidation", "tradition", "event",
     "The eight plants have no decreed destinies, so Enki samples some of each to determine what they are; outraged, Ninhursag curses him—withholding her eye of life until he dies—and Enki falls ill with pain in eight parts of his body."),
    ("eight_deities", "Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag", "tradition", "agent",
     "Persuaded to return, Ninhursag cures Enki by birthing eight specialist deities (Abu through Ensag)—giving them offices: Abu becomes king of the plants, Ninsikila lord of Magan and Ensag lord of Dilmun (the poem has Ninsikila born here although she was given Dilmun at the start, and does not explain it)."),
    ("terraforming_pause", "Long Terraforming Pause (Model Inference)", "inference", "event",
     "Model inference: Earth is left alone while the newly oxidized, plant-seeded biosphere develops and terraforming takes effect, with the Watchers sheltering inside sealed non-oxidizing Dilmun during the interval."),
    ("terraforming_infra", "Watcher Canal Labor & Silt Hauling (Harali)", "tradition", "event",
     "The junior Watchers are put to heavy canal labor—digging canals and piling up silt in Harali under senior oversight."),
    ("labor_breaking_point", "Oxidative Canal Labor Breaking Point & Appeal via Nammu", "tradition", "event",
     "This toil pushes the junior Watchers to breaking point, and they appeal in tears through Nammu to Enki for substitute workers."),

    # --- O2-Adapted Terrestrial Workforce, Homo Lineages & Persisting Watchers ---
    ("humans", "First Humans (Oxygen-Adapted Clay Workers Planted in the Womb)", "tradition", "agent",
     "Drawing on Enki's wisdom and the birth-goddesses' established womb-craft, Enki, Nammu, Ninhursag, and seven of the birth-goddesses pinch off wet clay from above the Abzu (im ugu abzu-ka) and shape womb-gestated humans to take over the work, freeing the Watchers from forced toil. Enki has them set to work as soon as they are made, carrying baskets. In the Song of the Hoe, Enlil has the first human placed in a brick mould and people break through the soil like plants. The Sumerian Flood Story has An, Enlil, Enki and Ninhursag make humans together."),
    ("impaired_prototypes", "Banquet Impaired Prototypes & Umul (Enki & Ninmah)", "tradition", "event",
     "At the feast, Enki and Ninmah drink beer, Ninmah (another name for Ninhursag) shapes six impaired people and Enki gives each a fate. Enki then makes Umul, who is too weak to take bread or feed himself."),
    ("homo_record", "Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud)", "observation", "agent",
     "From this fertile, wild, mortal human population, biological Homo lineages diversify across the terrestrial biosphere—including early Homo, parallel archaic lines, and anatomically early Homo sapiens (~300 ka Jebel Irhoud)—well before written history begins."),
    ("kalambo_falls", "Joined Timber at Kalambo Falls (~476 ka, Builder Unknown)", "observation", "event",
     "At Kalambo Falls in Zambia, two logs are notched and fitted together (~476,000 years ago), after the first humans appear. Watchers and humans both existed by then, so either or both could have built it. The wood survives because it lay in waterlogged ground with almost no oxygen: the same oxygen that lets trees grow also rots them."),
    ("early_symbolic_art", "First Known Drawings & Figure Paintings (Blombos, Sulawesi)", "observation", "event",
     "People begin to make pictures: a cross-hatched ochre drawing at Blombos Cave in South Africa (~73,000 years ago), then painted figures on cave walls in Sulawesi, Indonesia (at least ~51,200 years ago)."),
    ("human_dispersal", "Homo sapiens Spread Out of Africa to Australia & the Americas", "observation", "event",
     "Homo sapiens spread out of Africa and across the world. The ancestors of all non-Africans mix with Neanderthals (~50,000–43,000 years ago), people are living in Australia by about 50,000 years ago, and footprints at White Sands, New Mexico put them in the Americas by ~23,000–21,000 years ago (that date is still debated)."),

    # --- Sumerian Civilization, Assembly Rule of Law, Antediluvian Cities & The Flood ---
    ("grain_to_sumer", "Grain Locked in the Mountain, then Sought for Sumer", "tradition", "event",
     "People eat grass like sheep and do not know grain, barley or flax. An brings these down from heaven, but Enlil piles the barley up in the mountain and locks it away, so Sumer has none. The brothers Ninazu and Ninmada want to bring it down to Sumer. Enlil has not allowed it, so they turn to the sun god Utu for help (How Grain Came to Sumer; the tablet breaks off here)."),
    ("sheep_and_grain", "Civilization: Sheep & Grain Brought Down from the Holy Mound", "tradition", "event",
     "In the Land, early humans go naked, eat grass and drink from ditches. The gods create Sheep and Grain on the Holy Mound but are not sated by them, so for their own well-being they give them to mankind as sustenance, and Enki and Enlil send them down. Sheep gets a sheepfold, Grain gets a field, plough and team, and together they fill the storerooms of the Land."),
    ("antediluvian_cities", "Kingship Lowered & Five Antediluvian Cities Founded", "tradition", "event",
     "Kingship descends from heaven and the five antediluvian cities are founded and assigned to patron deities—Eridu (Enki), Bad-tibira, Larak, Sippar (Utu; 7th king Enmeduranki in WB 444), and Shuruppak (Sud)—with long antediluvian reigns measured in sars."),
    ("human_noise_culls", "Human Overpopulation, Noise & the Failed Culls", "tradition", "event",
     "Humans multiply with no limit on births, and their noise keeps Enlil from sleeping. Every few centuries (600 or 1,200 years, depending on the translation) he tries to cut their numbers, first with plague, then drought, then famine, and each time Enki helps them survive (from Atrahasis, Stratum 1, as the Sumerian text is broken here)."),
    ("flood_warning", "Assembly Flood Decree & Enki's Wall-Warning to Ziusudra", "tradition", "event",
     "When the divine assembly (An and Enlil) decrees a Flood to sweep over the land, because the culls have failed to quiet humanity (the reason is lost in the Sumerian text and comes from Atrahasis), Enki warns King Ziusudra through a wall, telling him to build a great boat to preserve the seed of humanity and animals (Enki's name and instructions come from Atrahasis, as the Sumerian lines are broken; the Old Babylonian Ark Tablet describes it as a round reed-and-bitumen boat)."),
    ("the_flood", "Seven-Day Flood & Ziusudra Admitted to Immortal Dilmun", "tradition", "event",
     "A seven-day, seven-night storm sweeps over the land (the Sumerian text describes 'the land' of Mesopotamia without establishing whether it reached human populations already dispersed worldwide). With no one left to bring offerings, the gods go hungry and thirsty (Atrahasis). Ziusudra survives, bows to Utu, offers sacrifices (no recipient named), and is afterward granted eternal 'life like a god' by An and Enlil and settled in Dilmun."),

    # --- Post-Flood Horizon (Kingship Restored, Population Caps, Uruk & Early Historical Law) ---
    ("world_restart", "The World Starts Again After the Flood", "tradition", "event",
     "All the lands, low and high, lie flattened. The Anuna gods have no evening meal, and no dwellings are laid out. An, Enlil, Enki and Ninhursag preserve the seed of mankind, and the black-headed people are made afresh. The four-legged animals spread widely, there are fish and fowl in the marshes, and the greenery of the high steppe is gathered in joy. The canals are not yet dug (Sumerian Adapa)."),
    ("post_flood_population_caps", "Permanent Post-Flood Reproductive & Mortality Caps", "tradition", "event",
     "So that human numbers and noise never again lead to a Flood, Enki and Nintu institute permanent demographic limits on humanity—infant mortality, barren women, and celibate priestess orders (Atrahasis III vi–vii; conservative post-Flood extension of Stratum 0)."),
    ("post_flood_famine", "Post-Flood Famine & the Return of Farming", "tradition", "event",
     "The Flood destroys the countries, but the seed of mankind is preserved and An and Enlil call mankind by name again. Kingship has not yet come back from heaven. People stay young for 100 years and live another 100 after that, but they do no work: no canals are dug, they rely on rain, and there is famine in Girsu. They are then given the pickaxe, the spade, the earth basket and the plough, barley grows again (The Rulers of Lagash), and the canals are put in order (Sumerian Adapa)."),
    ("post_flood_kingship", "Post-Flood Kingship Restored & Uneven Lifespan Decline", "tradition", "event",
     "After the Flood sweeps over, kingship is lowered from heaven a second time (beginning at Kish, where the Anunnaki delegate scepter and crown to human rulers such as Etana), with human reign lengths declining unevenly from antediluvian sars toward normal historical lifespans."),
    ("world_order_allotment", "Enki's Allotment of Lands, Rivers & Crafts", "tradition", "event",
     "Enki decrees the fates of Sumer and Meluhha, puts Ninsikila in charge of Dilmun and gives animals to the Martu nomads, while Elam's houses are destroyed. He fills the Tigris and puts a god in charge of each task, such as Enbilulu over the Tigris and Euphrates."),
    ("me_transfer", "Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk", "tradition", "event",
     "Civilizational decrees (me—kingship, priesthood, law, crafts, music) are transferred from Enki's Eridu to Inanna's Uruk via Enki's drunken banquet gift."),
    ("divine_human_hybrids", "Divine-Human Offspring (Meskiaggasher, Son of Utu; Gilgamesh, Son of Ninsumun)", "tradition", "event",
     "Gods and humans produce mortal divine-human offspring: in the post-Flood First Dynasty of Uruk, Meskiaggasher is named as the son of the sun god Utu, and four kings later Gilgamesh is born to the goddess Ninsumun (later Ninsun), a king without equal yet still mortal."),
    ("speech_diversification", "Enki's Alteration of Human Speech (Incantation of Nudimmud)", "tradition", "event",
     "In Enmerkar's Uruk (post-Flood First Dynasty of Uruk in WB 444), the Incantation of Nudimmud (another name for Enki) recalls a single tongue praising Enlil and Enki altering human speech across Shubur, Hamazi, Sumer, Akkad, and Martu (noting the Sumerological debate over past fragmentation vs. future unification)."),
    ("gilgamesh", "Gilgamesh (Post-Flood King of Uruk, Son of Ninsumun)", "tradition", "agent",
     "Post-Flood king of the First Dynasty of Uruk (Sumerian King List), born to the goddess Ninsumun (later Ninsun), praised as a king without equal yet still mortal (The Death of Gilgamesh)."),
    ("gilgamesh_sb_rejuvenation", "Standard Babylonian Gilgamesh & Lost Rejuvenation Plant (K 3375)", "tradition", "event",
     "In the Standard Babylonian recension (Tablet I 48; Tablet XI), Uruk's 2/3-divine king Gilgamesh briefly reaches the immortal Flood survivor (which either relies on his 2/3-divine physiology or reflects Stratum 2 narrative framing, as he is not granted permanent residence) and loses the underwater rejuvenation plant to a serpent—confirming mortality persists post-Flood."),
    ("gilgamesh_death", "Death of Gilgamesh & His Judgeship in the Underworld", "tradition", "event",
     "After reaching Ziusudra in his dwelling place, Gilgamesh dies. Enki asks the gods whether his divine mother can spare him, but after Ziusudra they had sworn that no human would live forever again. Enlil gave him kingship, not eternal life, so he goes down to the underworld (Kur) as its governor and judge of the dead (The Death of Gilgamesh, a Stratum 0 poem)."),
    ("hammurabi_delegation", "Layered Royal & Legal Delegation (Code of Hammurabi, ~1755 BCE)", "history", "event",
     "Dated monumental witness (Louvre Sb 8, ~1755–1750 BCE): Anu and Enlil grant regional mandate to Marduk and civil law under Shamash to Hammurabi to govern the 'black-headed people' (salmat qaqqadim)—confirming delegated human kingship and law in historical Babylon."),

    # --- Late Bronze Age (~1400–1100 BCE) ---
    ("adapa_obedience_mortality", "Adapa Refuses An's Bread & Water by Obeying Enki (Sumerian Adapa, Old Babylonian copies)", "tradition", "event",
     "After the Flood, Kish is the pillar of the land and a man is chosen as shepherd, but mankind is confused and has no directive. Adapa, the sage of Eridu, is out catching carp for Enki's meals when the South Wind blows in fury. He breaks its wing, and for seven days and nights it does not blow. An calls him up to heaven. Enki has warned him that the bread and water there are presents of death, so he refuses them, and An laughs that Enki has prevented him from giving his breath to the people. The great gods answer that the wing will be put in order, and the commands, ordinances and powers of An emerge in the land."),
    ("ugarit_council", "Levantine Four-Tier Divine Council (Ugarit, KTU 1.4 VI 46)", "tradition", "event",
     "The Ugaritic Baal Cycle (~1400–1200 BCE) attests a four-tier divine household (El and Athirat, seventy sons of Athirat, craftsman Kothar-wa-Khasis, and messengers), corroborating the plural senior-council and junior-deity structure in the Levant."),
    ("merneptah_israel", "Earliest Extrabiblical Attestation of Israel (Merneptah Stele, ~1208 BCE)", "history", "event",
     "Pharaoh Merneptah's Year 5 victory stele (Cairo CG 34025, ~1208 BCE) records 'Israel' (ysrỉꜣr) as a tribal people in Canaan—strictly downstream of Sumerian (Stratum 0) and Old Babylonian (Stratum 1) civilization."),

    # --- Early 1st Millennium BCE (~10th–7th c. BCE, Iron Age & Pre-Genesis Israelite) ---
    ("apkallu_sages", "Seven Antediluvian Apkallu Sages Banished to the Apsu (Erra & Bit Meseri)", "tradition", "event",
     "Seven fish-sages (apkallu) of the Apsu, wise like Enki their lord, teach people and advise the kings before the Flood. After the Flood they are sent back down to the Apsu and told not to come up again (from the Erra Epic and later sage lists, Stratum 3 and after, as no Sumerian text we hold tells of them)."),
    ("israelite_monarchy_council", "Iron Age Israelite Monarchy & Pre-Exilic Divine Council (Tel Dan, 4QDeut^j, Ps 82)", "history", "event",
     "The Aramaic Tel Dan Stele (~9th c. BCE) attests the kingdoms of Israel and the House of David, while pre-exilic Israelite poetry (Deut 32:8 'sons of God' territorial allotment, preserved in the later manuscript 4QDeut^j; Ps 29, 82, 89) preserves West-Semitic divine-council plurality."),

    # --- Exilic & Persian Yehud (~6th–5th c. BCE, Genesis Synthesis) ---
    ("exilic_yehud_transition", "Babylonian Exile & Persian Yehud Synthesis (Genesis 1–50, ~6th–5th c. BCE)", "history", "event",
     "Following the 586 BCE fall of Jerusalem and the Babylonian Exile (597–539 BCE), Persian-era Yehud (Second Temple ~516 BCE) marks the transition from pre-exilic Israelite council-Yahwism into Second Temple Judaism and the final shaping of Genesis 1–50."),

    # --- Hellenistic & Qumran Apocalyptic Horizon (~3rd–1st c. BCE) ---
    ("hellenistic_qumran_horizon", "Hellenistic / Qumran Apocalyptic Horizon (Post-Alexander, ~3rd–1st c. BCE)", "history", "event",
     "Following Alexander the Great's conquests (332–323 BCE), Hellenistic-era Judean and Qumran texts (1 Enoch, Book of Giants, Jubilees, Daniel) merge Mesopotamian Watcher/Apkallu traditions with Second Temple apocalypticism—preserving faithful Watchers (Dan 4) and territorial princes (Dan 10)."),

    # --- Late Second Temple Jewish (~1st c. BCE – 1st c. CE, Pre-Jesus) ---
    ("late_second_temple", "Late Second Temple Jewish Apocalyptic (Parables of Enoch, ~1st c. BCE–1st c. CE)", "history", "event",
     "Late Second Temple Jewish writings before and around the turn of the era (such as the Parables of Enoch, 1 Enoch 37–71) expand earlier Hellenistic Watcher traditions—introducing the Son of Man figure and placing a Watcher (Gadreel) in Eden."),

    # --- Jesus & Early Christian Reception (~4 BCE – 120 CE) ---
    ("jesus", "Birth of Jesus of Nazareth (~4 BCE)", "history", "agent",
     "Born in Judea to a human mother (Mary) via divine conception from the Holy Spirit (Matthew 1:18; Luke 1:35)—the Stratum 7 divine-human offspring pattern."),
    ("roman_watcher_reception", "Early Christian Reception (Paul, Jude, 2 Peter, Revelation, ~50–120 CE)", "history", "event",
     "Early Christian writings (~50–120 CE) build directly on Stratum 4–6 Jewish traditions: Paul (Rom 5; 1 Cor 15) extends Genesis 3's Adam-mortality framing, Jude 6, 14 and 2 Peter 2:4–5 cite 1 Enoch's Watcher-binding and seventh-from-Adam lineage, and Revelation 12/20 merges the Eden serpent with abyss-bound rebels."),
]

# An inference that answers one of the TOPICS must agree with the accepted text: (node, kind): (topic, answer).
INFERENCE_ANSWERS = {
    ("sheep_and_grain", "mechanism"): ("human_labor_start", "when_made"),
    ("humans", "joining"): ("human_creation_mechanism", "planted_in_the_womb"),
}

# What this model adds beyond the texts: (node, kind, statement, fact that rests on it or None). Printed apart from the step.
NODE_INFERENCES = [
    ("nammu", "mechanism",
     "Nammu is the first ocean (her name is written with the sign for the deep water, engur). It covered the world under air with no oxygen.", None),
    ("ki", "mechanism", "The land is dry, barren and unwatered, under a sky with no oxygen.", None),
    ("abzu", "mechanism", "The water of the Abzu has no oxygen in it, and it can feed waterworks on the surface.", None),
    ("dilmun", "mechanism", "The air of the wider planet still has no oxygen, so there is no aging split yet.", None),
    ("the_planting", "mechanism",
     "She plants the seed in the watered ground; the Sumerian word 'a' means both water and semen.", None),
    ("enki_sickness", "mechanism", "This is when oxygen in the air reaches Dilmun and poisons the old world that lived without it.", None),
    ("terraforming_infra", "mechanism", "This is the first time the Watchers do heavy work in Earth's oxidizing air.", None),
    ("labor_breaking_point", "mechanism",
     "The oxidizing air is what wore the Watchers down, because they come from the world before oxygen.", None),
    ("eight_deities", "mechanism",
     "Dilmun is now sealed off from the oxidizing air as an ageless sanctuary. Anyone left outside ages, which begins the aging split.", "dilmun_sealed"),
    ("humans", "joining",
     "Both accounts of how humans were made are true: a human is planted in the womb as a seed is planted in the ground (the same word "
     "'a' means water and seed), and people have reproduced that way ever since. Enki's part and Enlil's part fit one story.", None),
    ("humans", "mechanism",
     "Humans are adapted to oxygen so they can work on Earth's surface, but the oxidizing air slowly poisons them, which makes them mortal. "
     "The Watchers retire to sealed Dilmun—they can still walk the Earth, they just start to oxidize like humans when outside Dilmun—while "
     "humans are left outside it: naked, unprovisioned, wild and fertile from Day 1.",
     "o2_adapted_humans"),
    ("sheep_and_grain", "mechanism",
     "People now have wool and farmed food.", None),
    ("realms_divided", "placement",
     "The poem puts this in the most distant days, together with the parting of heaven and earth. It also looks back on the first bread "
     "and the fame of mankind in the same breath, and does not say which came first.", None),
    ("grain_to_sumer", "placement", "This comes before Sheep and Grain, because Sumer still has no barley here, and by the end of that poem the storerooms of the Land are full. Neither poem gives a date or mentions the other.", None),
    ("human_noise_culls", "placement", "This comes after the first cities.", None),
    ("the_flood", "mechanism",
     "Eternal life lets Ziusudra, an oxygen-adapted human, live in sealed Dilmun. The Flood kills people who breathe oxygen on land, but "
     "not the gods or Watchers, who come from the world before oxygen.", None),
    ("assembly_rule_of_law", "placement",
     "This comes before Dilmun gets its water, because that water comes from the temple of Nanna, who is conceived here.", None),
    ("me_transfer", "placement", "This comes after Enki shares out the offices, because Inanna complains there that she has none, and before the kings of Uruk, because kingship is among the me she brings to Uruk. The poem gives no date.", None),
    ("world_order_allotment", "placement", "This comes after the Flood, when these lands are known; the poem gives no date.", None),
    ("gilgamesh_death", "placement", "This comes after his journey, because the poem looks back on his visit to Ziusudra.", None),
]

# What each step needs: (step, what it needs, source, note[, "inference" if the link is our own]).
# (step, step it needs, source, note, proof). Proof is the passage that shows it, or "inference" when the link is ours.
# It may be left out only for a source whose text we do not hold.
DEPENDENCIES = [
    # Primordial Baseline & Terraforming Setup
    ("ki", "nammu", "songOfTheHoe", "Song of the Hoe lines 1–5 & Enki and Ninmah lines 1–4: Heaven (An) and Earth (Ki) are separated out of the primeval sea (Nammu), establishing dry, unwatered land.", "inference"),
    ("abzu", "nammu", "enkiAndNinmah", "Subterranean freshwater Abzu lies beneath Nammu's waters.", "inference"),
    ("enki", "nammu", "enkiAndNinmah", "Enki & Ninmah line 17: Nammu gives birth to her son Enki.", "nm_substitute"),
    ("enki", "abzu", "enkiAndNinmah", "Enki dwells and operates underwater in the Abzu.", "nm_engur"),
    ("ninhursag", "nammu", "enkiAndNinmah", "Nammu gives birth to the senior gods including Ninhursag and the birth-goddesses.", "nm_substitute"),
    ("realms_divided", "ki", "gilgameshNetherWorld", "Gilgamesh, Enkidu and the Nether World lines 1-26: heaven and earth are separated, then shared out.", "gn_realms"),
    ("realms_divided", "enki", "gilgameshNetherWorld", "Gilgamesh, Enkidu and the Nether World lines 1-26: Enki sets sail for the nether world.", "gn_sail"),
    ("watchers", "nammu", "enkiAndNinmah", "Junior gods descend from the early divine generation born of Nammu.", "nm_substitute"),
    ("watchers", "enki", "enkiAndNinmah", "Junior gods serve under senior oversight including Enki.", "nm_toil"),
    ("watchers", "ninhursag", "enkiAndNinmah", "Enki & Ninmah lines 5–8: senior gods and goddesses marry, become pregnant, and give birth to the junior gods.", "nm_toil"),
    ("dilmun", "ki", "enkiAndNinhursag", "Enki & Ninhursag: Dilmun begins as dry, unwatered surface land (Ki) before freshwater is piped up from the Abzu.", "nh_no_quay"),
    ("dilmun", "enki", "enkiAndNinhursag", "Enki channels freshwater up from underwater in Abzu to sweeten and irrigate Dilmun as a surface testbed.", "nh_city"),
    ("dilmun", "abzu", "enkiAndNinhursag", "Dilmun irrigation draws on freshwater from the subterranean Abzu.", "nh_water"),
    ("the_planting", "enki", "enkiAndNinhursag", "Enki's seed provides the biological stock for the planting.", "nh_semen"),
    ("the_planting", "ninhursag", "enkiAndNinhursag", "Ninhursag plants Enki's seed into watered Dilmun ground.", "nh_plants"),
    ("the_planting", "dilmun", "enkiAndNinhursag", "Biological terraforming begins inside irrigated Dilmun ground.", "inference"),
    ("plants_cyanobacteria", "the_planting", "enkiAndNinhursag", "Photosynthetic O2 generation follows the initial biological seeding (regardless of exact organism).", "inference"),
    ("plants_cyanobacteria", "nammu", "geologicPreOxidation", "Oxygenic photosynthesis begins inside anoxic aquatic waters."),

    # Great Oxidation Event, Botanical Stabilization, Pause & Oxidative Canal Labor
    ("great_oxidation", "plants_cyanobacteria", "geologicPreHuman", "Photosynthetic oxygen overwhelms marine sinks and oxidizes Earth's atmosphere (~2.45–2.32 Ga)."),
    ("enki_sickness", "enki", "enkiAndNinhursag", "Enki samples some of each of the eight uncatalogued plants to determine their destinies.", "nh_ate"),
    ("enki_sickness", "plants_cyanobacteria", "enkiAndNinhursag", "The eight ailments come directly from sampling some of each of the eight newly planted species.", "nh_destiny"),
    ("enki_sickness", "great_oxidation", "geologicPreHuman", "New oxidizing atmospheric gas poisons the old pre-oxidation anaerobic regime.", "inference"),
    ("eight_deities", "enki_sickness", "enkiAndNinhursag", "Ninhursag births eight deities specifically to cure Enki's eight organ ailments.", "nh_ribs"),
    ("eight_deities", "ninhursag", "enkiAndNinhursag", "Ninhursag births and assigns all eight specialist deities.", "nh_births"),
    ("eight_deities", "dilmun", "enkiAndNinhursag", "Ensag becomes lord of Dilmun. That Dilmun is then sealed off from oxygen is our reading.", "nh_offices"),
    ("terraforming_pause", "eight_deities", "geologicPreHuman", "Model inference: Earth is left alone after the eight deities are assigned while terraforming takes effect.", "inference"),
    ("terraforming_pause", "great_oxidation", "geologicPreHuman", "Model inference: post-GOE aerobic biosphere matures across Earth during the pause.", "inference"),
    ("terraforming_infra", "terraforming_pause", "enkiAndNinmah", "The junior gods dig canals on land already fit for work. That this follows a long pause, after oxygen, is our reading.", "inference"),
    ("terraforming_infra", "watchers", "enkiAndNinmah", "Enki & Ninmah lines 9–13: senior gods oversee the work while the minor gods bear the canal toil.", "nm_toil"),
    ("terraforming_infra", "ki", "enkiAndNinmah", "Enki & Ninmah lines 11–13: junior gods dig canals and pile up silt in Harali on dry land.", "nm_toil"),
    ("terraforming_infra", "great_oxidation", "geologicPreHuman", "Watcher canal labor takes place in Earth's oxidizing post-GOE atmosphere.", "inference"),
    ("labor_breaking_point", "terraforming_infra", "enkiAndNinmah", "Crushing canal digging and silt-hauling in Harali drive the Watchers to complain and appeal.", "nm_toil"),
    ("labor_breaking_point", "great_oxidation", "geologicPreHuman", "Oxidative stress during canal digging occurs strictly after the Great Oxidation Event.", "inference"),
    ("labor_breaking_point", "eight_deities", "enkiAndNinmah", "Eight specialist deities already exist before the Watchers' labor breaking point.", "inference"),
    ("labor_breaking_point", "watchers", "enkiAndNinmah", "The junior Watchers themselves endure the canal toil and appeal via Nammu.", "nm_substitute"),

    # O2-Adapted Humans Engineered for Earth Work + Paleolithic Continuation
    ("humans", "labor_breaking_point", "enkiAndNinmah", "The Watchers' tears and Nammu's plea directly prompt human creation.", "nm_substitute"),
    ("humans", "great_oxidation", "geologicPreHuman", "Humans are specifically built to run on Earth's oxidizing atmosphere and bear surface work.", "inference"),
    ("humans", "enki", "enkiAndNinmah", "Enki applies his generative engineering wisdom to design the human substitute.", "nm_substitute"),
    ("humans", "abzu", "enkiAndNinmah", "Enki & Ninmah lines 24–37: Nammu kneads clay from the top of the Abzu (im ugu abzu-ka), the birth-goddesses nip it off, and Nammu brings the form into existence.", "nm_clay"),
    ("humans", "nammu", "enkiAndNinmah", "Nammu participates with Enki and the birth-goddesses in forming humanity.", "nm_clay"),
    ("humans", "ninhursag", "enkiAndNinmah", "Ninmah (Ninhursag) assists and seven goddesses stand by while Nammu gives birth to the human (lines 24-37).", "nm_clay"),

    # Banquet Prototypes & Biological Homo Record
    ("impaired_prototypes", "humans", "enkiAndNinmah", "Enki & Ninmah: following human creation, Ninmah and Enki hold a banquet and mold six impaired people plus Umul.", "inference"),
    ("impaired_prototypes", "enki", "enkiAndNinmah", "Enki decrees fates for Ninmah's six impaired people and molds Umul.", "nm_beer"),
    ("impaired_prototypes", "ninhursag", "enkiAndNinmah", "Ninmah shapes six impaired human prototypes at the banquet.", "nm_first_impaired"),
    ("homo_record", "humans", "geologicHumanEra", "Early Homo, parallel archaic lines, and Homo sapiens descend within fertile, mortal human biology.", "inference"),

    ("kalambo_falls", "great_oxidation", "geologicHumanEra", "Barham et al. 2023 (Nature 622): shaped, interlocking logs. Trees need an oxygenated atmosphere. No link to any builder is claimed."),
    ("early_symbolic_art", "homo_record", "geologicHumanEra", "Blombos drawing (Henshilwood et al. 2018) and Leang Karampuang paintings (Oktaviana et al. 2024) are later than the earliest Homo sapiens fossils."),
    ("human_dispersal", "homo_record", "geologicHumanEra", "Neanderthal gene flow dates (Max Planck / Berkeley 2024), Madjedbebe, and White Sands (Bennett et al. 2021) all follow the African Homo sapiens record."),

    # Civilization, Antediluvian Cities, Me & The Flood
    ("grain_to_sumer", "homo_record", "grainToSumer", "How Grain Came to Sumer lines 1-12: people already exist, eating grass like sheep.", "gs_grass"),
    ("grain_to_sumer", "realms_divided", "grainToSumer", "How Grain Came to Sumer lines 1-12: An, who holds the heavens, brings grain down from the interior of heaven.", "gs_grass"),
    ("sheep_and_grain", "grain_to_sumer", "grainToSumer", "Grain has to come down from heaven, and Sumer has to be without barley, before Grain is given her field and plough in the Land.", "inference"),
    ("sheep_and_grain", "homo_record", "sheepAndGrain", "Debate Between Sheep and Grain lines 20–42: unsated by Sheep and Grain on the Holy Mound, the gods give them to mankind in the Land for their own well-being.", "sg_before"),
    ("sheep_and_grain", "enki", "sheepAndGrain", "Enki proposes to Enlil bringing Sheep and Grain down from the Holy Mound.", "sg_sent"),
    ("sheep_and_grain", "ki", "sheepAndGrain", "Farming and herding take place across dry terrestrial land (Ki).", "sg_plough"),
    ("antediluvian_cities", "sheep_and_grain", "eriduGenesis", "Eridu Genesis: settled cities and temple provisioning build on domesticated agriculture and clothing.", "inference"),
    ("antediluvian_cities", "humans", "sumerianKingList", "Sumerian King List (WB 444 / WB 62): long antediluvian human reigns precede the Flood.", "kl_first"),
    ("human_noise_culls", "antediluvian_cities", "atrahasis", "Humans multiply in the settled, farmed land before the Flood (placement by inference).", "inference"),
    ("human_noise_culls", "humans", "atrahasis", "Humans created to work multiply without any limit on births.", "at_noise"),
    ("human_noise_culls", "enki", "atrahasis", "Enki helps Atrahasis and his people outlast each cull.", "at_enki_advises"),
    ("flood_warning", "human_noise_culls", "atrahasis", "The Flood is decreed after plague, drought and famine fail to reduce human noise.", "at_flood_plan"),
    ("flood_warning", "antediluvian_cities", "eriduGenesis", "Eridu Genesis: the Flood decree targets the people of the first cities; Ziusudra is a king.", "eg_cities"),
    ("flood_warning", "enki", "eriduGenesis", "A voice warns Ziusudra through a wall. The speaker's name is lost; we take him to be Enki, as in Atrahasis.", "eg_wall"),
    ("the_flood", "flood_warning", "eriduGenesis", "Ziusudra survives the seven-day, seven-night storm by building the boat Enki warned him about.", "eg_storm"),
    ("the_flood", "eight_deities", "eriduGenesis", "Ziusudra is granted eternal life and settled in Dilmun. That Dilmun is sealed off from oxygen is our reading.", "eg_dilmun"),
    ("assembly_rule_of_law", "enki", "enlilAndNinlil", "Enlil and Ninlil lines 53–62: the fifty great gods and seven destiny-deciders enforce assembly law in Nippur.", "inference"),
    ("assembly_rule_of_law", "ninhursag", "enlilAndNinlil", "The senior divine council exercises judicial authority over Enlil.", "inference"),
    ("assembly_rule_of_law", "realms_divided", "enlilAndNinlil", "Enlil's road passes the river of the underworld.", "en_river"),
    ("assembly_rule_of_law", "ki", "enlilAndNinlil", "The arrest and banishment take place in Nippur's Ki-ur precinct on Earth (Ki).", "en_arrest"),

    # Post-Flood Horizon & Old Babylonian Conservative Extensions
    ("world_restart", "the_flood", "adapaSumerian", "Lines 4-7: it opens after the Flood has swept over and flattened all the lands.", "as_flood"),
    ("world_restart", "enki", "adapaSumerian", "Lines 11-12: An, Enlil, Enki and Ninhursaga preserve the seed of mankind.", "as_seed"),
    ("world_restart", "ninhursag", "adapaSumerian", "Lines 11-12: Ninhursaga is one of the four who preserve the seed of mankind.", "as_seed"),
    ("world_restart", "humans", "adapaSumerian", "Lines 12-13: the seed kept is that of the people already made.", "as_seed"),
    ("world_restart", "terraforming_infra", "adapaSumerian", "Line 17: the canals have to be dug again.", "as_canals"),
    ("post_flood_famine", "world_restart", "rulersOfLagash", "Lines 1-31: the seed of mankind is preserved and the people rise; after that comes the famine.", "rl_flood"),
    ("post_flood_kingship", "world_restart", "adapaSumerian", "Lines 11-26: mankind is preserved first, and later a man is chosen as shepherd at Kish.", "as_kish"),
    ("post_flood_famine", "the_flood", "rulersOfLagash", "The Rulers of Lagash lines 1-16: it opens after the Flood has swept over and destroyed the countries.", "rl_flood"),
    ("post_flood_famine", "sheep_and_grain", "rulersOfLagash", "The Rulers of Lagash lines 17-65: farming, already given to mankind before the Flood, has lapsed and is set up again.", "rl_tools"),
    ("post_flood_kingship", "post_flood_famine", "rulersOfLagash", "The Rulers of Lagash lines 1-16: in those days kingship 'had not yet come out from heaven'.", "rl_flood"),
    ("post_flood_kingship", "the_flood", "sumerianKingList", "Sumerian King List (WB 444) & Etana (MLC 1363): after the Flood sweeps over, kingship descends a second time at Kish with lifespans declining unevenly.", "kl_second"),
    ("divine_human_hybrids", "post_flood_kingship", "deathOfGilgamesh", "The Death of Gilgamesh: Gilgamesh rules post-Flood Uruk as the son of the goddess Ninsumun.", "dg_hero"),
    ("divine_human_hybrids", "ninhursag", "deathOfGilgamesh", "Divine parentage from the goddess Ninsumun within the divine lineage.", "inference"),
    ("gilgamesh", "divine_human_hybrids", "deathOfGilgamesh", "Gilgamesh is born of divine-human parentage as the mortal son of the goddess Ninsumun.", "dg_hero"),
    ("post_flood_population_caps", "the_flood", "atrahasis", "Atrahasis III vi–vii: permanent demographic caps are instituted directly after the Flood.", "at_nintu"),
    ("post_flood_population_caps", "human_noise_culls", "atrahasis", "The limits on births answer the overpopulation that led to the culls and the Flood.", "inference"),
    ("post_flood_population_caps", "enki", "atrahasis", "Enki and Nintu establish the post-Flood demographic controls.", "at_nintu"),
    ("me_transfer", "post_flood_kingship", "inannaAndEnki", "Inanna and Enki / Sumerian King List: Uruk rises to kingship after Kish, receiving the me from Eridu.", "inference"),
    ("me_transfer", "enki", "inannaAndEnki", "Enki gifts the me to Inanna during a drunken banquet in Eridu.", "ie_drinking"),
    ("world_order_allotment", "post_flood_kingship", "enkiWorldOrder", "Enki and the World Order presupposes the historical regional geography of Sumer, Elam, Martu, Dilmun, Magan, and Meluhha.", "inference"),
    ("world_order_allotment", "enki", "enkiWorldOrder", "Enki personally decrees the fates of the lands, rivers, and crafts.", "wo_meluha"),
    ("speech_diversification", "post_flood_kingship", "sumerianKingList", "Enmerkar is 2nd king of the post-Flood First Dynasty of Uruk in WB 444.", "kl_uruk_order"),
    ("speech_diversification", "enki", "enmerkar", "Enmerkar and the Lord of Aratta lines 136–155: Enki (Nudimmud) alters human speech.", "em_speech"),
    ("hammurabi_delegation", "post_flood_kingship", "hammurabiCode", "Code of Hammurabi (Louvre Sb 8, ~1755 BCE): historical Babylonian royal and legal delegation descends from post-Flood kingship."),
    ("hammurabi_delegation", "me_transfer", "hammurabiCode", "Civic law and royal offices build on established Mesopotamian institutional decrees (me)."),

    # Late Bronze Age (~1400–1100 BCE)
    ("adapa_obedience_mortality", "post_flood_kingship", "adapaSumerian", "Sumerian Adapa, lines 4-26: after the Flood, Kish is the pillar of the land and a man is chosen as shepherd; then the story of Adapa begins.", "as_kish"),
    ("adapa_obedience_mortality", "enki", "adapaSumerian", "Lines 136-172: Adapa obeys Enki's warning and refuses An's bread and water.", "as_kept"),
    ("ugarit_council", "assembly_rule_of_law", "ugarit", "KTU 1.4 VI 46 (~1400–1200 BCE): Levantine corroboration of the plural senior-council and junior-deity hierarchy."),
    ("gilgamesh_sb_rejuvenation", "the_flood", "gilgameshSB", "Standard Babylonian Gilgamesh XI (K 3375): Utnapishtim's Flood account and Enki's rebuke of Enlil descend from the Sumerian Flood tradition."),
    ("gilgamesh_sb_rejuvenation", "me_transfer", "gilgameshSB", "Gilgamesh rules post-Flood Uruk (First Dynasty of Uruk in WB 444)."),
    ("gilgamesh_sb_rejuvenation", "gilgamesh", "gilgameshSB", "Standard Babylonian Gilgamesh I 48 builds on Gilgamesh's divine-human parentage (2/3 divine, 1/3 human)."),
    ("gilgamesh_death", "gilgamesh_sb_rejuvenation", "deathOfGilgamesh", "The gods recall that Gilgamesh had already reached Ziusudra before his death.", "dg_reached"),
    ("gilgamesh_death", "the_flood", "deathOfGilgamesh", "After Ziusudra alone was spared, the gods swore that no human would live forever again.", "dg_oath"),
    ("gilgamesh_death", "realms_divided", "deathOfGilgamesh", "Gilgamesh goes down to govern the dead in the nether world.", "dg_governor"),
    ("gilgamesh_death", "enki", "deathOfGilgamesh", "Enki asks whether Gilgamesh can escape death because of his divine mother.", "dg_oath"),
    ("merneptah_israel", "hammurabi_delegation", "merneptahStele", "Merneptah Stele (~1208 BCE) sits centuries downstream of Old Babylonian historical law (~1755 BCE) and Sumerian origins."),

    # Early 1st Millennium BCE (~10th–7th c. BCE)
    ("apkallu_sages", "antediluvian_cities", "apkalluTexts", "The sage lists pair the seven sages with the kings before the Flood."),
    ("apkallu_sages", "abzu", "apkalluTexts", "The seven apkallu sages belong to and are banished back to the subterranean Apsu."),
    ("israelite_monarchy_council", "merneptah_israel", "dssDeut32_8", "Iron Age Israelite monarchy (Tel Dan ~9th c. BCE) develops downstream of the ~1208 BCE tribal Israel attestation.", "inference"),
    ("israelite_monarchy_council", "ugarit_council", "dssDeut32_8", "4QDeut^j Deut 32:8 and Ps 29/82/89 preserve West-Semitic divine-council plurality continuous with Late Bronze Ugarit.", "inference"),

    # Exilic & Persian Yehud (~6th–5th c. BCE)
    ("exilic_yehud_transition", "israelite_monarchy_council", "genesis", "Babylonian Exile (597–539 BCE) and Persian Yehud follow the Iron Age Israelite/Judean monarchy.", "inference"),

    # Hellenistic & Qumran (~3rd–1st c. BCE)
    ("hellenistic_qumran_horizon", "exilic_yehud_transition", "dssEnoch", "Post-Alexander Hellenistic Judaism and Qumran literature emerge downstream of Persian-era Yehud.", "inference"),
    ("hellenistic_qumran_horizon", "apkallu_sages", "dssEnoch", "1 Enoch and Book of Giants draw on earlier Iron Age Mesopotamian Apkallu/Watcher sage motifs.", "inference"),

    # Late Second Temple & Early Christian Reception
    ("late_second_temple", "hellenistic_qumran_horizon", "parablesEnoch", "Late Second Temple Parables of Enoch builds on earlier Hellenistic Book of Watchers traditions.", "inference"),
    ("jesus", "late_second_temple", "gospelMatthewLuke", "Jesus is born in 1st-century Judea downstream of Late Second Temple Jewish traditions.", "inference"),
    ("jesus", "divine_human_hybrids", "gospelMatthewLuke", "Matthew 1:18 and Luke 1:35 describe Mary conceiving Jesus from the Holy Spirit, placing his birth in the divine-human offspring lineage.", "matt_luke_birth"),
    ("roman_watcher_reception", "jesus", "paulNT", "Early Christian epistles and Revelation build on the Jesus movement alongside Second Temple Jewish traditions.", "inference"),
    ("roman_watcher_reception", "late_second_temple", "newTestament", "Early Christian writings emerge downstream of Second Temple Jewish apocalyptic traditions.", "inference"),
    ("roman_watcher_reception", "hellenistic_qumran_horizon", "newTestament", "Jude 6, 14 and 2 Peter 2:4 directly cite and receive Stratum 5 1 Enoch Watcher traditions.", "nt_jude6"),
]

# Start dates in years before present (BCE + 1950, or 1950 - CE). v_date_violations checks them against strata and dependencies.
NODE_DATES = [
    ("great_oxidation", 2_450_000_000),
    ("homo_record", 2_800_000),
    ("kalambo_falls", 476_000),
    ("early_symbolic_art", 73_000),
    ("human_dispersal", 60_000),
    ("hammurabi_delegation", 1755 + 1950),
    ("merneptah_israel", 1208 + 1950),
    ("israelite_monarchy_council", 900 + 1950),
    ("exilic_yehud_transition", 586 + 1950),
    ("hellenistic_qumran_horizon", 332 + 1950),
    ("late_second_temple", 50 + 1950),
    ("jesus", 4 + 1950),
    ("roman_watcher_reception", 1950 - 60),
]

# Built by someone, with no direct evidence of who. v_possible_builders works out who could have. Not story steps, except where a
# node is given. Dates are the earliest in sources.md; BCE dates are converted with BCE + 1950.
# (id, name, place, what, years ago, node)
UNATTRIBUTED_SITES = [
    ("kalambo_falls", "Kalambo Falls", "Zambia", "Two notched logs fitted together", None, "kalambo_falls"),
    ("bruniquel", "Bruniquel Cave", "France", "Rings of ~400 broken stalagmites, 336 m inside the cave", 176_500, None),
    ("lion_cavern", "Lion Cavern, Ngwenya", "Eswatini", "Ochre mine", 48_000, None),
    ("quintana_roo", "Quintana Roo ochre mines", "Mexico", "Ochre mines in caves now under water", 12_000, None),
    ("san_ramon_15", "San Ramón 15", "Chile", "Ochre mining trenches", 12_000, None),
    ("gobekli_tepe", "Göbekli Tepe cisterns", "Southeast Anatolia", "Rock-cut cisterns and rainwater channels", 9000 + 1950, None),
    ("mylouthkia", "Kissonerga-Mylouthkia", "Cyprus", "Water wells cut into bedrock", 8300 + 1950, None),
    ("jericho_ditch", "Jericho rock-cut ditch", "Jordan Valley", "Rock-cut ditch, wall and tower", 8300 + 1950, None),
    ("kuk_swamp", "Kuk Swamp", "Papua New Guinea", "Drainage channels for farming", 8000 + 1950, None),
    ("wadi_abu_tulayha", "Wadi Abu Tulayha", "Jordan", "Stone dams across a wadi", 7500 + 1950, None),
    ("nabta_playa", "Nabta Playa", "Egypt", "Deep desert wells", 7500 + 1950, None),
    ("bashidang", "Bashidang", "China", "Ditch and moat around a settlement", 7000 + 1950, None),
    ("atlit_yam", "Atlit-Yam", "Israel", "Stone-lined wells, now under water", 6900 + 1950, None),
    ("keweenaw", "Keweenaw Peninsula", "Michigan, USA", "Copper mining pits", 6500 + 1950, None),
    ("choga_mami", "Choga Mami & Tell es-Sawwan", "Iraq", "Irrigation canals", 6000 + 1950, None),
    ("eridu_canals", "Eridu canal network", "Iraq", "Irrigation canals off the old Euphrates", 6000 + 1950, None),
    ("zana_valley", "Zaña Valley", "Peru", "Irrigation canals", 4700 + 1950, None),
    ("budj_bim", "Budj Bim", "Australia", "Channels, weirs and ponds for trapping eels", 4600 + 1950, None),
    ("jawa", "Jawa", "Jordan", "Masonry dam, canals and reservoirs", 3500 + 1950, None),
    ("watson_brake", "Watson Brake", "Louisiana, USA", "Eleven earth mounds joined by ridges", 3500 + 1950, None),
    ("liangzhu", "Liangzhu", "China", "Dams, levees and city canals", 3100 + 1950, None),
]
WORKFORCE_FACTS = ["watcher_workforce", "o2_adapted_humans"]

FACTS = [
    ("primeval_ocean", "Primeval liquid ocean (Nammu) covering the world"),
    ("anoxic_atmosphere", "Oxygen-free pre-GOE atmosphere"),
    ("dry_land", "Dry, unwatered surface land (Ki) separated from Sky (An)"),
    ("subterranean_freshwater", "Subterranean anoxic freshwater deep (Abzu / Engur)"),
    ("abzu_clay", "Wet abyssal clay sitting above the subterranean Abzu (im ugu abzu-ka)"),
    ("enki_bio_engineering", "Enki's generative wisdom operating underwater from the Abzu"),
    ("womb_craft", "Ninhursag and senior birth-goddesses' womb-gestation and midwifery craft"),
    ("watcher_workforce", "Junior gods (dingir tur-tur / Watchers) born of the senior generation"),
    ("irrigated_soil", "Freshwater-irrigated ground in Dilmun (pre-GOE nursery testbed)"),
    ("seeded_flora", "Eight unfamiliar plant lineages sprouted in watered Dilmun ground"),
    ("oxygenic_photosynthesis", "Oxygenic photosynthesis generating O2 inside water sinks"),
    ("atmospheric_o2", "Free atmospheric oxygen and aerobic terrestrial biosphere (post-GOE)"),
    ("timber", "Aerobic wood-bearing trees and timber enabled by atmospheric oxygen"),
    ("enki_oxidative_ailments", "Enki's eight acute ailments from sampling unfamiliar flora during oxidation"),
    ("specialist_deities", "Eight healing/specialist deities (Abu through Ensag) ordering outward terrestrial ecology"),
    ("dilmun_sealed", "Dilmun sealed as a sheltered non-oxidizing sanctuary under Ensag"),
    ("biosphere_matured", "Post-GOE terrestrial biosphere matured during the terraforming pause"),
    ("watcher_food", "Pre-human food and sustenance produced by the gods/Watchers before humans exist"),
    ("bread", "Bread (ninda) made by the gods/Watchers before humans learn to farm"),
    ("beer", "Beer brewed and drunk by the gods/Watchers before humans"),
    ("surface_earthworks", "Active Watcher canal digging and silt-hauling in Harali under oxidizing air"),
    ("oxidative_labor_crisis", "Watchers' oxidative canal labor breaking point and tearful appeal via Nammu"),
    ("o2_adapted_humans", "Oxygen-adapted, Day-1 fertile, mortal womb-gestated humans on Earth"),
    ("creation_frailty_prototypes", "Banquet impaired prototypes and Umul establishing built-in human frailty at creation"),
    ("symbolic_pictures", "Humans making drawings and painted figures"),
    ("worldwide_humans", "Homo sapiens living on every inhabited continent"),
    ("nether_world", "The nether world (Kur) set apart from heaven and earth and given to Ereshkigal"),
    ("grain_sought_for_sumer", "Barley locked in the mountain by Enlil and sought for Sumer by Ninazu and Ninmada"),
    ("world_renewed", "People, animals and plants spread again after the Flood"),
    ("post_flood_farming", "Farming tools given again after the post-Flood famine, before kingship returns"),
    ("domesticated_agriculture_clothing", "Sheep and Grain given to mankind in the Land as sustenance, filling its storerooms"),
    ("antediluvian_civilization", "Antediluvian kingship and five cities (Eridu through Shuruppak)"),
    ("human_overpopulation", "Unlimited human births, noise, and three failed culls before the Flood (Atrahasis)"),
    ("flood_ark_warning", "Enki's wall-warning to Ziusudra to build a great boat before the Flood"),
    ("boat", "Reed-and-bitumen boat built to survive the Flood"),
    ("post_flood_survival", "Human and animal survival through the seven-day Flood with Ziusudra admitted to Dilmun"),
    ("divine_rule_of_law", "Assembly of fifty great gods enforcing law even over chief executive Enlil"),
    ("post_flood_history", "Post-Flood kingship restored at Kish with lifespans declining unevenly"),
    ("divine_human_offspring", "Mortal divine-human offspring born from divine-human parentage (Gilgamesh, son of Ninsumun)"),
    ("demographic_caps", "Permanent post-Flood reproductive and mortality caps (Atrahasis III vi–vii)"),
    ("civic_decrees_me", "Civilizational decrees (me) transferred from Eridu to post-Flood Uruk"),
    ("regional_world_order", "Enki's allotment of lands, Tigris/Euphrates rivers, and crafts across Near Eastern regions"),
    ("altered_human_speech", "Enki's alteration of human speech across nations (Incantation of Nudimmud)"),
    ("historical_babylonian_law", "Monumental dated royal and civil law delegation (Code of Hammurabi, ~1755 BCE)"),
    ("obedience_mortality_confirmed", "Human mortality retained through obedience rather than disobedience (Adapa, EA 356)"),
    ("levantine_council_corroborated", "Four-tier plural divine council attested in Late Bronze Levant (Ugarit)"),
    ("post_flood_mortality_sealed", "Loss of the rejuvenation plant confirming post-Flood mortality (SB Gilgamesh XI)"),
    ("no_human_lives_forever", "The gods' oath after Ziusudra that no human will live forever again (Death of Gilgamesh)"),
    ("israel_tribal_attestation", "Earliest extrabiblical attestation of Israel in Canaan (Merneptah Stele, ~1208 BCE)"),
    ("apkallu_sage_tradition", "Seven antediluvian apkallu sages of the Apsu (Erra Epic & Bit Meseri)"),
    ("pre_exilic_israelite_council", "Iron Age Israelite monarchy & pre-exilic divine-council Yahwism (Tel Dan, 4QDeut^j, Ps 82)"),
    ("exilic_yehud_judaism", "Exilic / Persian Yehud transition & final Genesis 1–50 redaction (~6th–5th c. BCE)"),
    ("hellenistic_apocalyptic_corpus", "Post-Alexander Hellenistic & Qumran apocalyptic literature (~3rd–1st c. BCE)"),
    ("late_second_temple_corpus", "Late Second Temple pre-Christian Jewish apocalyptic corpus (Parables of Enoch)"),
    ("jesus_movement", "First-century Jesus movement in Roman Judea (~4 BCE–30 CE)"),
    ("roman_enochic_reception", "Early Christian reception of Enochic & biblical traditions (Paul, Jude, 2 Peter, Revelation)"),
]

NODE_PROVIDES = [
    ("nammu", "primeval_ocean"),
    ("nammu", "anoxic_atmosphere"),
    ("ki", "dry_land"),
    ("realms_divided", "nether_world"),
    ("abzu", "subterranean_freshwater"),
    ("abzu", "abzu_clay"),
    ("enki", "enki_bio_engineering"),
    ("ninhursag", "womb_craft"),
    ("watchers", "watcher_workforce"),
    ("dilmun", "irrigated_soil"),
    ("the_planting", "seeded_flora"),
    ("plants_cyanobacteria", "oxygenic_photosynthesis"),
    ("great_oxidation", "atmospheric_o2"),
    ("great_oxidation", "timber"),
    ("enki_sickness", "enki_oxidative_ailments"),
    ("eight_deities", "specialist_deities"),
    ("eight_deities", "dilmun_sealed"),
    ("terraforming_pause", "biosphere_matured"),
    ("terraforming_pause", "watcher_food"),
    ("terraforming_infra", "surface_earthworks"),
    ("terraforming_infra", "bread"),
    ("terraforming_infra", "beer"),
    ("labor_breaking_point", "oxidative_labor_crisis"),
    ("humans", "o2_adapted_humans"),
    ("impaired_prototypes", "creation_frailty_prototypes"),
    ("early_symbolic_art", "symbolic_pictures"),
    ("human_dispersal", "worldwide_humans"),
    ("grain_to_sumer", "grain_sought_for_sumer"),
    ("sheep_and_grain", "domesticated_agriculture_clothing"),
    ("antediluvian_cities", "antediluvian_civilization"),
    ("human_noise_culls", "human_overpopulation"),
    ("flood_warning", "flood_ark_warning"),
    ("flood_warning", "boat"),
    ("the_flood", "post_flood_survival"),
    ("assembly_rule_of_law", "divine_rule_of_law"),
    ("world_restart", "world_renewed"),
    ("post_flood_famine", "post_flood_farming"),
    ("post_flood_kingship", "post_flood_history"),
    ("divine_human_hybrids", "divine_human_offspring"),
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
    ("late_second_temple", "late_second_temple_corpus"),
    ("jesus", "jesus_movement"),
    ("roman_watcher_reception", "roman_enochic_reception"),
]

NODE_REQUIRES = [
    ("ki", "primeval_ocean"),
    ("ki", "anoxic_atmosphere"),
    ("realms_divided", "dry_land"),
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
    ("terraforming_infra", "watcher_food"),
    ("terraforming_infra", "atmospheric_o2"),
    ("labor_breaking_point", "watcher_workforce"),
    ("labor_breaking_point", "surface_earthworks"),
    ("labor_breaking_point", "specialist_deities"),
    ("labor_breaking_point", "atmospheric_o2"),
    ("humans", "oxidative_labor_crisis"),
    ("humans", "dilmun_sealed"),
    ("humans", "atmospheric_o2"),
    ("humans", "biosphere_matured"),
    ("humans", "enki_bio_engineering"),
    ("humans", "abzu_clay"),
    ("humans", "womb_craft"),
    ("impaired_prototypes", "o2_adapted_humans"),
    ("impaired_prototypes", "enki_bio_engineering"),
    ("impaired_prototypes", "womb_craft"),
    ("impaired_prototypes", "bread"),
    ("impaired_prototypes", "beer"),
    ("homo_record", "o2_adapted_humans"),
    ("homo_record", "atmospheric_o2"),
    ("kalambo_falls", "atmospheric_o2"),
    ("kalambo_falls", "timber"),
    ("early_symbolic_art", "o2_adapted_humans"),
    ("human_dispersal", "o2_adapted_humans"),
    ("sheep_and_grain", "o2_adapted_humans"),
    ("sheep_and_grain", "enki_bio_engineering"),
    ("sheep_and_grain", "dry_land"),
    ("grain_to_sumer", "dry_land"),
    ("sheep_and_grain", "grain_sought_for_sumer"),
    ("grain_to_sumer", "o2_adapted_humans"),
    ("antediluvian_cities", "domesticated_agriculture_clothing"),
    ("antediluvian_cities", "o2_adapted_humans"),
    ("human_noise_culls", "o2_adapted_humans"),
    ("human_noise_culls", "antediluvian_civilization"),
    ("flood_warning", "human_overpopulation"),
    ("flood_warning", "antediluvian_civilization"),
    ("flood_warning", "enki_bio_engineering"),
    ("the_flood", "flood_ark_warning"),
    ("the_flood", "boat"),
    ("the_flood", "dilmun_sealed"),
    ("assembly_rule_of_law", "enki_bio_engineering"),
    ("assembly_rule_of_law", "womb_craft"),
    ("assembly_rule_of_law", "dry_land"),
    ("assembly_rule_of_law", "nether_world"),
    ("world_restart", "post_flood_survival"),
    ("world_restart", "o2_adapted_humans"),
    ("world_restart", "surface_earthworks"),
    ("post_flood_famine", "world_renewed"),
    ("post_flood_kingship", "world_renewed"),
    ("post_flood_famine", "post_flood_survival"),
    ("post_flood_famine", "o2_adapted_humans"),
    ("post_flood_famine", "domesticated_agriculture_clothing"),
    ("post_flood_famine", "surface_earthworks"),
    ("post_flood_kingship", "post_flood_farming"),
    ("post_flood_kingship", "post_flood_survival"),
    ("post_flood_kingship", "o2_adapted_humans"),
    ("divine_human_hybrids", "post_flood_history"),
    ("divine_human_hybrids", "o2_adapted_humans"),
    ("divine_human_hybrids", "womb_craft"),
    ("gilgamesh", "divine_human_offspring"),
    ("gilgamesh", "o2_adapted_humans"),
    ("gilgamesh", "atmospheric_o2"),
    ("post_flood_population_caps", "post_flood_survival"),
    ("post_flood_population_caps", "human_overpopulation"),
    ("post_flood_population_caps", "enki_bio_engineering"),
    ("me_transfer", "post_flood_history"),
    ("me_transfer", "enki_bio_engineering"),
    ("me_transfer", "beer"),
    ("world_order_allotment", "post_flood_history"),
    ("world_order_allotment", "enki_bio_engineering"),
    ("speech_diversification", "post_flood_history"),
    ("speech_diversification", "enki_bio_engineering"),
    ("hammurabi_delegation", "post_flood_history"),
    ("hammurabi_delegation", "civic_decrees_me"),
    ("adapa_obedience_mortality", "post_flood_history"),
    ("adapa_obedience_mortality", "enki_bio_engineering"),
    ("adapa_obedience_mortality", "bread"),
    ("ugarit_council", "divine_rule_of_law"),
    ("gilgamesh_sb_rejuvenation", "post_flood_survival"),
    ("gilgamesh_sb_rejuvenation", "civic_decrees_me"),
    ("gilgamesh_sb_rejuvenation", "divine_human_offspring"),
    ("gilgamesh_death", "post_flood_survival"),
    ("gilgamesh_death", "nether_world"),
    ("gilgamesh_death", "post_flood_mortality_sealed"),
    ("gilgamesh_death", "divine_human_offspring"),
    ("merneptah_israel", "historical_babylonian_law"),
    ("apkallu_sages", "antediluvian_civilization"),
    ("apkallu_sages", "subterranean_freshwater"),
    ("israelite_monarchy_council", "israel_tribal_attestation"),
    ("israelite_monarchy_council", "levantine_council_corroborated"),
    ("exilic_yehud_transition", "pre_exilic_israelite_council"),
    ("hellenistic_qumran_horizon", "exilic_yehud_judaism"),
    ("hellenistic_qumran_horizon", "apkallu_sage_tradition"),
    ("late_second_temple", "hellenistic_apocalyptic_corpus"),
    ("jesus", "late_second_temple_corpus"),
    ("jesus", "divine_human_offspring"),
    ("jesus", "o2_adapted_humans"),
    ("jesus", "atmospheric_o2"),
    ("roman_watcher_reception", "jesus_movement"),
    ("roman_watcher_reception", "late_second_temple_corpus"),
    ("roman_watcher_reception", "hellenistic_apocalyptic_corpus"),
]

# (stable key, role, node) -- keys describe the role and must never change; names live in FIGURE_NAMES.
FIGURES = [
    ("first_alone_god", "The first god, alone before all others", None),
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
    ("uruk_hero_king", "King of Uruk and hero of the epic", "gilgamesh"),
    ("dilmun_first_ruler", "Daughter of Enki and Ninhursag, first given Dilmun, later lord of Magan", None),
    ("dilmun_later_lord", "Lord of Dilmun, born to heal Enki", None),
    ("nazarene_messiah", "First-century Judean teacher and messianic figure of the New Testament", "jesus"),
]

# (figure, name, source, link, checked) -- checked = 1 when the name was read in a translation (ETCSL; Mercer for the Pyramid Texts).
FIGURE_NAMES = [
    ("first_alone_god", "Atum", "pyramidTexts", "primary", 1),
    ("primeval_sea", "Nammu", "enkiAndNinmah", "primary", 1),
    ("sky_god", "An", "eriduGenesis", "primary", 1),
    ("sky_god", "An", "enkiAndNinmah", "primary", 1),
    ("sky_god", "Anu", "atrahasis", "translation", 0),
    ("sky_god", "Anu", "hammurabiCode", "translation", 0),
    ("sky_god", "Anu", "adapa", "translation", 1),
    ("sky_god", "Anu", "gilgameshSB", "translation", 0),
    ("sky_god", "El", "ugarit", "same_role", 0),
    ("sky_god", "Elyon", "dssDeut32_8", "same_role", 1),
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
    ("freshwater_wisdom_god", "Ea", "adapa", "translation", 1),
    ("freshwater_wisdom_god", "Ea", "gilgameshSB", "translation", 0),
    ("freshwater_wisdom_god", "Ea", "apkalluTexts", "translation", 0),
    ("mother_goddess", "Ninhursag", "enkiAndNinhursag", "primary", 1),
    ("mother_goddess", "Nintud", "enkiAndNinhursag", "other_name", 1),
    ("mother_goddess", "Ninmah", "enkiAndNinmah", "other_name", 1),
    ("mother_goddess", "Ninhursag", "eriduGenesis", "primary", 1),
    ("mother_goddess", "Nintud", "eriduGenesis", "other_name", 1),
    ("mother_goddess", "Ninhursag", "ninurtaExploits", "primary", 1),
    ("mother_goddess", "Ninmah", "ninurtaExploits", "other_name", 1),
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
    ("junior_gods", "seventy sons of Athirat", "ugarit", "same_role", 0),
    ("junior_gods", "sons of God", "dssDeut32_8", "same_role", 1),
    ("junior_gods", "sons of God", "genesis", "same_role", 1),
    ("junior_gods", "sons of God", "job", "same_role", 1),
    ("junior_gods", "Watchers", "dssEnoch", "same_role", 1),
    ("junior_gods", "Watchers", "daniel", "same_role", 1),
    ("junior_gods", "Watchers", "dssJubilees", "same_role", 1),
    ("junior_gods", "angels who sinned", "newTestament", "same_role", 1),
    ("fish_sages", "apkallu", "apkalluTexts", "primary", 0),
    ("flood_survivor", "Ziusudra", "eriduGenesis", "primary", 1),
    ("flood_survivor", "Atrahasis", "atrahasis", "same_role", 0),
    ("flood_survivor", "Atrahasis", "arkTablet", "same_role", 0),
    ("flood_survivor", "Utnapishtim", "gilgameshSB", "same_role", 0),
    ("flood_survivor", "Noah", "genesis", "same_role", 1),
    ("uruk_hero_king", "Gilgamesh", "sumerianKingList", "primary", 1),
    ("uruk_hero_king", "Gilgamesh", "deathOfGilgamesh", "primary", 1),
    ("flood_survivor", "Ziusudra", "deathOfGilgamesh", "primary", 1),
    ("freshwater_wisdom_god", "Enki", "deathOfGilgamesh", "primary", 1),
    ("executive_god", "Enlil", "deathOfGilgamesh", "primary", 1),
    ("uruk_hero_king", "Gilgamesh", "gilgameshSB", "primary", 0),
    ("uruk_hero_king", "Gilgamesh", "dssGiants", "primary", 1),
    # Not Ninhursag: she calls Enki father (line 29), and Ninhursag gives birth to her (lines 254-280).
    ("dilmun_first_ruler", "Ninsikila", "enkiAndNinhursag", "primary", 1),
    ("dilmun_first_ruler", "Ninsikila", "enkiWorldOrder", "primary", 1),
    ("dilmun_later_lord", "Ensag", "enkiAndNinhursag", "primary", 1),
    ("nazarene_messiah", "Jesus", "paulNT", "primary", 1),
    ("nazarene_messiah", "Jesus", "gospelMatthewLuke", "primary", 1),
]

# Topics that are about one figure: a rejection there depends on the later source meaning the same figure.
TOPIC_FIGURES = {
    "watcher_labor_crisis_nature": "junior_gods",
    "flood_survivor_residence": "flood_survivor",
    "gilgamesh_historical_era": "uruk_hero_king",
}

# How this model joins equally early texts that give one answer between them. Shown as our reading, not as a quote.
TOPIC_READINGS = {
    "first_gods_parent": "Atum comes first, alone, and could have made Nammu, who then bears the senior gods",
    "human_creation_mechanism": "The human is planted in the womb, as a seed is planted in the ground",
    "human_makers": "The gods make humans together",
}

TOPICS = [
    ("pre_goe_aerobic_flora", "Were there fruit and trees before oxygen?"),
    ("early_goe_talking_mammals", "Was there a talking fox when oxygen first appeared?"),
    ("first_gods_parent", "Where did the first gods come from?"),
    ("gods_before_humans", "Did humans exist from the beginning?"),
    ("human_creation_mechanism", "How were humans made?"),
    ("human_makers", "Who made humans?"),
    ("human_purpose", "Why were humans made?"),
    ("human_labor_start", "When do humans start working?"),
    ("judge_of_gods", "Who judges a god who does wrong?"),
    ("dilmun_patron_ruler", "Who is first given Dilmun?"),
    ("watcher_labor_crisis_nature", "What did the junior gods (Watchers) do about their labor?"),
    ("creation_perfection", "Were humans created flawless?"),
    ("divine_beer_intoxication", "Do the gods ever get drunk on beer?"),
    ("clothing_culture_trigger", "Does human clothing and civilization require moral sin?"),
    ("bread_origin", "Who created bread?"),
    ("beer_origin", "Who created beer?"),
    ("farming_and_weaving_origin", "Who created farming and weaving?"),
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
    ("adapa_era", "When did Adapa live?"),
    ("sage_initial_commission", "Were the antediluvian instructors originally commissioned, or rogue rebels from the start?"),
    ("deut32_8_territorial_council", "Who were the nations divided among (Deut 32:8)?"),
    ("origin_of_sin_jared_gap", "Did human sin begin in Eden, or only when the Watchers descended in Jared's days?"),
    ("nephilim_post_flood", "Were Nephilim strictly wiped out before the Flood?"),
    ("fertility_onset", "When could humans first have children?"),
    ("childbirth_institutions", "When were the customs of childbirth and marriage set up?"),
    ("hybrid_moral_valence", "Are divine-human hybrids heroic mortals, or cursed cannibal giants?"),
    ("restoration_framing", "Is Israel's restoration an earthly Davidic rule, or a cosmic Watcher-war apocalypse?"),
    ("watcher_in_eden", "Did Watchers descend only in Jared's days, or did a Watcher mislead Eve in Eden?"),
    ("eden_serpent_identity", "Was the Eden serpent an earthly beast of the field, or Satan cast from heaven?"),
    ("satan_role_in_council", "What is Satan's role in the divine council?"),
    ("post_flood_human_immortality", "Can any human after Ziusudra escape death and live forever?"),
]

SOURCE_CLAIMS = [
    # Physical / geologic floor vs. textual anachronisms
    ("geologicPreOxidation", "pre_goe_aerobic_flora", "absent", "great_oxidation", "observation",
     "No aerobic flowering fruit or woody trees exist prior to the Great Oxidation Event."),
    ("enkiAndNinhursag", "pre_goe_aerobic_flora", "present", "the_planting", "text",
     "Garden fruit (cucumbers, apples, grapes) and a plant called the 'tree' plant appear. Placing them before oxygen is our reading."),

    ("geologicPreHuman", "early_goe_talking_mammals", "absent", "great_oxidation", "observation",
     "Complex aerobic terrestrial mammals (and speech-capable foxes) do not exist at the early Great Oxidation boundary."),
    ("enkiAndNinhursag", "early_goe_talking_mammals", "present", "enki_sickness", "text",
     "A talking fox offers to bring Ninhursag back to Enki. Placing this when oxygen first appeared is our reading."),

    # First gods: the two texts name different children, so they are read as one line. That Atum made Nammu is this model's inference.
    ("pyramidTexts", "first_gods_parent", "atum_then_nammu", "nammu", "text",
     "Atum brings forth Shu and Tefnut by himself, and the Great Ennead of Heliopolis are his children (PT 600, sections 1652-1655)."),
    ("enkiAndNinmah", "first_gods_parent", "atum_then_nammu", "nammu", "text",
     "Nammu is the primeval mother who gave birth to the senior gods (lines 12-23)."),

    # A world before humans (Egypt and Sumer agree)
    ("pyramidTexts", "gods_before_humans", "humans_come_later", "humans", "text",
     "The king is born of Atum before sky, earth, people, gods and death came into being (PT 571, sections 1466-1467)."),
    ("enkiAndNinmah", "gods_before_humans", "humans_come_later", "humans", "text",
     "The gods are already born and digging canals when they ask for a substitute to take over their toil (lines 1-23)."),

    # Human creation: the two Stratum 0 texts are read as one account (clay planted in the womb, people sprouting like seed).
    # That reading is this model's inference; each statement below keeps to its own text.
    ("enkiAndNinmah", "human_creation_mechanism", "planted_in_the_womb", "humans", "text",
     "Humans are formed from wet clay from the top of the Abzu: the birth-goddesses nip it off, and Nammu gives birth to the human while they stand by."),
    ("songOfTheHoe", "human_creation_mechanism", "planted_in_the_womb", "humans", "text",
     "Enlil has the hoe place the first model of mankind in the brick mould at Uzumua, and people break through the soil (lines 18-27)."),
    ("atrahasis", "human_creation_mechanism", "slain_god_blood_clay", "humans", "text",
     "Humans are formed by slaughtering the god We-ila (also read Ilawela or Geshtu-e) and mixing his flesh and blood with clay (Atrahasis I 208–230)."),

    # Who made humans: the Flood Story names four gods together, Enki and Enlil included, so the other two are read as parts of one story.
    ("eriduGenesis", "human_makers", "gods_together", "humans", "text",
     "An, Enlil, Enki and Ninhursag fashion the black-headed people together (Segment A 10-14)."),
    ("enkiAndNinmah", "human_makers", "gods_together", "humans", "text",
     "Enki, Nammu and the birth-goddesses make humans together."),
    ("songOfTheHoe", "human_makers", "gods_together", "humans", "text",
     "Enlil has the first model of mankind placed in the brick mould."),
    ("genesis", "human_makers", "one_god", "humans", "text",
     "Genesis 2:7 has one god form man alone, though 1:26 still says 'let us make man'."),

    # What humans were for
    ("enkiAndNinmah", "human_purpose", "take_over_the_gods_labor", "humans", "text",
     "Nammu asks Enki to make a substitute so that the gods can be freed from their toil (lines 12-23)."),
    ("atrahasis", "human_purpose", "take_over_the_gods_labor", "humans", "text",
     "Humans are made to bear the labor of the Igigi."),
    ("genesis", "human_purpose", "rule_the_earth", "humans", "text",
     "Genesis 1:26-28 makes humans to fill the earth and rule it. In 2:15 the man tends the garden, but no gods are relieved of work."),

    # When human labor starts
    ("enkiAndNinmah", "human_labor_start", "when_made", "humans", "text",
     "Enki has the work of carrying baskets imposed on humans as part of making them (lines 24-37)."),

    # Who judges the gods
    ("enlilAndNinlil", "judge_of_gods", "assembly", "assembly_rule_of_law", "text",
     "The fifty great gods and the seven who decide destinies arrest Enlil and expel him from the city (lines 53-62)."),
    ("dssDeut32_8", "judge_of_gods", "one_god", "assembly_rule_of_law", "text",
     "In Psalm 82 God alone judges the other gods in the council, and sentences them to die like men."),
    ("dssEnoch", "judge_of_gods", "one_god", "assembly_rule_of_law", "text",
     "In 1 Enoch 10 the Lord alone sentences the Watchers, and sends Raphael and Michael to bind them."),

    # First ruler of Dilmun (two Stratum 0 texts agree)
    ("enkiAndNinhursag", "dilmun_patron_ruler", "ninsikila", "dilmun", "text",
     "Enki gives Dilmun to Ninsikila at the opening (lines 29-32); Ensag becomes its lord only at the end (lines 272-280)."),
    ("enkiWorldOrder", "dilmun_patron_ruler", "ninsikila", "dilmun", "text",
     "Enki purifies Dilmun and puts Ninsikila in charge of it (lines 238-247)."),

    # Watcher labor crisis nature (Stratum 0 baseline vs Strata 1, 4, 5, 6)
    ("enkiAndNinmah", "watcher_labor_crisis_nature", "tearful_appeal_via_nammu", "labor_breaking_point", "text",
     "The junior gods (dingir tur-tur) weep over their canal toil, and Nammu asks Enki for a substitute to free them from it."),
    ("atrahasis", "watcher_labor_crisis_nature", "armed_night_siege_enlil", "labor_breaking_point", "text",
     "Junior gods burn their tools and surround Enlil's house at night, ready to fight (Atrahasis I 41–77)."),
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
     "Death is part of being human from birth, 'what the cutting of your umbilical cord involved'."),
    ("gilgameshOB", "human_mortality_origin", "built_in_at_creation", "gilgamesh_death", "text",
     "The tavern-keeper tells Gilgamesh that the gods gave death to mankind when they made them, and kept life for themselves."),
    ("adapaSumerian", "adapa_era", "after_the_flood", "adapa_obedience_mortality", "text",
     "Adapa's story begins after the Flood, when Kish is the pillar of the land."),
    ("adapa", "human_mortality_origin", "built_in_at_creation", "adapa_obedience_mortality", "text",
     "Ea gives Adapa wisdom but not eternal life, and Adapa stays mortal while obeying him."),
    ("genesis", "human_mortality_origin", "fall_disobedience_only", "adapa_obedience_mortality", "text",
     "Genesis 2–3 attributes human mortality and toil solely to Eden disobedience."),
    ("paulNT", "human_mortality_origin", "adam_sin_brought_death", "roman_watcher_reception", "text",
     "Paul (Rom 5:12–21; 1 Cor 15:21–22) teaches that death entered the world through one man Adam's sin."),

    # Why the Flood was sent (the Sumerian reason is lost, so Atrahasis is the earliest)
    ("atrahasis", "flood_cause", "human_noise", "human_noise_culls", "text",
     "Human numbers and noise keep Enlil from sleeping, and plague, drought and famine fail to reduce them."),
    ("genesis", "flood_cause", "human_wickedness", "human_noise_culls", "text",
     "Genesis 6:5–7 sends the Flood because humans have become wicked."),
    ("dssEnoch", "flood_cause", "watcher_corruption", "human_noise_culls", "text",
     "1 Enoch 10 sends the Flood because the Watchers and their secret teachings have corrupted the earth."),

    ("dssJubilees", "flood_cause", "watcher_corruption", "human_noise_culls", "text",
     "Jubilees 7:21-25 sends the Flood because the Watchers took human wives, and bloodshed and uncleanness followed."),
    ("newTestament", "flood_cause", "moral_purge_ungodly", "roman_watcher_reception", "text",
     "2 Peter 2:5 frames the Flood as God's moral judgment on 'the world of the ungodly', preserving Noah as a preacher of righteousness."),

    # One god or several behind the Flood and the rescue
    ("eriduGenesis", "flood_sender_and_rescuer", "different_gods", "flood_warning", "text",
     "An and Enlil announce the Flood, and a voice warns Ziusudra through the wall. The surviving lines do not name the speaker; we take him to be Enki, as in Atrahasis."),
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
    ("enmerkar", "language_diversification_cause", "enki_alters_speech", "speech_diversification", "text",
     "Enki alters human speech (Enmerkar 136–155)."),
    ("genesis", "language_diversification_cause", "rebellious_tower_babel", "speech_diversification", "text",
     "Genesis 11:1–9 attributes human language fragmentation to a rebellious tower at Babel."),

    # Civic crafts & me origin (Stratum 0 vs Stratum 5)
    ("inannaAndEnki", "civic_crafts_origin", "given_by_enki", "me_transfer", "text",
     "Enki gives the civic decrees (me) and crafts to Inanna."),
    ("dssEnoch", "civic_crafts_origin", "stolen_by_rebel_watchers", "me_transfer", "text",
     "1 Enoch 7–8 claims human crafts, metallurgy, and civic arts entered the world through illicit Watcher theft and corruption."),

    # Gilgamesh historical era (Stratum 0 vs Stratum 5)
    ("sumerianKingList", "gilgamesh_historical_era", "post_flood_uruk_king", "gilgamesh_sb_rejuvenation", "text",
     "Sumerian King List (WB 444): Gilgamesh is a post-Flood king of the First Dynasty of Uruk."),
    ("dssGiants", "gilgamesh_historical_era", "antediluvian_giant", "gilgamesh_sb_rejuvenation", "text",
     "Qumran Book of Giants (4Q530) reframes Gilgamesh as an antediluvian Watchers' giant destroyed in the Flood era."),

    # Antediluvian sages' initial commission (Stratum 3 Apkallu vs Stratum 5 1 Enoch)
    ("apkalluTexts", "sage_initial_commission", "commissioned_by_enki", "apkallu_sages", "text",
     "In the Erra Epic and Bit Meseri, the seven antediluvian apkallu sages were originally commissioned by Ea (Enki) to instruct humanity before being banished back to the Apsu."),
    ("dssEnoch", "sage_initial_commission", "rogue_rebels_ab_initio", "apkallu_sages", "text",
     "1 Enoch 6–8 erases any prior divine commission, presenting the Watchers as rogue rebels from the start."),

    # Deut 32:8 territorial council (Stratum 3 vs Stratum 5)
    ("dssDeut32_8", "deut32_8_territorial_council", "sons_of_god", "israelite_monarchy_council", "text",
     "Pre-Masoretic Deut 32:8 (preserved in 4QDeut^j and LXX): 'according to the number of the sons of God' (bene elohim)."),
    ("mtDeut32_8", "deut32_8_territorial_council", "sons_of_israel", "israelite_monarchy_council", "text",
     "Masoretic Text Deut 32:8 alters the territorial allotment to 'according to the number of the sons of Israel'."),

    # Divine beer intoxication (Stratum 0 vs Stratum 4)
    ("enkiAndNinmah", "divine_beer_intoxication", "gods_drunk_on_beer", "impaired_prototypes", "text",
     "Enki and Ninmah drink beer until their hearts are elated and then shape impaired humans at the feast (lines 52–61)."),
    ("genesis", "divine_beer_intoxication", "sober_deity_drunken_noah", "impaired_prototypes", "text",
     "Genesis removes divine intoxication entirely and shifts post-Flood drunkenness onto the human survivor Noah (Gen 9:20–21)."),

    # Sinless clothing/culture vs sin-gated clothing (Stratum 1 vs Stratum 4)
    ("gilgameshOB", "clothing_culture_trigger", "sinless_transition", "sheep_and_grain", "text",
     "In Old Babylonian Gilgamesh (Pennsylvania Tablet), Enkidu moves from wildness to bread, beer, and clothing without any moral sin."),
    ("genesis", "clothing_culture_trigger", "sin_gated_clothing", "sheep_and_grain", "text",
     "Genesis 3:7, 21 ties awareness of nakedness and clothing directly to eating the forbidden fruit in Eden."),

    # Origin of sin: Eden before Jared vs all sin from Azazel in Jared's days (Stratum 4 vs Stratum 5)
    ("genesis", "origin_of_sin_jared_gap", "eden_before_jared", "exilic_yehud_transition", "text",
     "Genesis 3–4 places human sin and violence in Eden and with Cain, generations before Jared."),
    ("dssEnoch", "origin_of_sin_jared_gap", "all_sin_from_azazel_jared", "exilic_yehud_transition", "text",
     "1 Enoch 6:6, 10:8 ascribes all sin to Azazel and the Watchers descending on Mount Hermon in the days of Jared."),

    # Post-Flood Nephilim vs strictly pre-Flood Nephilim (Stratum 4 vs Stratum 5)
    ("numbers", "nephilim_post_flood", "post_flood_nephilim", "exilic_yehud_transition", "text",
     "Numbers 13:33 reports Nephilim (the Anakim) still living in Canaan after the Flood."),
    ("dssEnoch", "nephilim_post_flood", "strictly_pre_flood", "exilic_yehud_transition", "text",
     "1 Enoch 10 restricts the Nephilim/giants strictly to the pre-Flood era, wiped out before the Flood ends."),

    # Earthly Davidic restoration vs Hellenistic apocalyptic Watcher war (Stratum 4 vs Stratum 5)
    ("prophetsExilic", "restoration_framing", "earthly_davidic_restoration", "exilic_yehud_transition", "text",
     "Exilic prophecy (Jer 23, Ezek 34/37) frames Israel's restoration around an earthly righteous Davidic ruler without a cosmic Watcher war."),
    ("dssEnoch", "restoration_framing", "apocalyptic_watcher_war", "exilic_yehud_transition", "text",
     "Post-Alexander 1 Enoch shifts deliverance into a cosmic apocalypse of imprisoned Watchers and demonic conflict."),

    # Fertility and childbirth customs at creation (Stratum 1; Jubilees 3 does not contradict it, see SET_ASIDE)
    ("atrahasis", "fertility_onset", "fertile_at_creation", "humans", "text",
     "The first humans are made as seven males and seven females, and rules for women giving birth are set at the same time."),
    ("atrahasis", "childbirth_institutions", "set_at_creation", "humans", "text",
     "While the first humans are being made, Mami sets the rules for people: a mud brick put down for seven days where a woman gives birth, and wives and husbands choosing each other."),

    # Divine-human hybrid valence (Stratum 0 & 1 Gilgamesh vs Stratum 5 1 Enoch & Book of Giants)
    ("deathOfGilgamesh", "hybrid_moral_valence", "heroic_mortal_hybrid", "gilgamesh_death", "text",
     "Gilgamesh, son of the goddess Ninsumun, is praised as a king without equal, and still dies like other humans."),
    ("gilgameshOB", "hybrid_moral_valence", "heroic_mortal_hybrid", "gilgamesh_death", "text",
     "Old Babylonian Gilgamesh makes the goddess Ninsun's son a renowned king and hero who cannot escape death."),
    ("dssEnoch", "hybrid_moral_valence", "cursed_cannibal_giants", "gilgamesh_death", "text",
     "1 Enoch 7 makes the children of Watchers and women giants who devour mankind."),
    ("dssGiants", "hybrid_moral_valence", "cursed_cannibal_giants", "gilgamesh_death", "text",
     "The Qumran Book of Giants (4Q530) counts Gilgamesh himself among those giants."),

    # Watchers in Jared's days vs Gadreel in Eden (Stratum 5 vs Stratum 6)
    ("dssEnoch", "watcher_in_eden", "jared_descent_only", "hellenistic_qumran_horizon", "text",
     "Aramaic 1 Enoch (4Q201; 1 Enoch 6:6) places the Watchers' descent strictly on Mount Hermon in the days of Jared, not in Eden."),
    ("parablesEnoch", "watcher_in_eden", "gadreel_in_eden", "late_second_temple", "text",
     "Parables of Enoch (1 Enoch 69:6) claims the Watcher Gadreel misled Eve in Eden."),

    # Eden serpent: earthly beast vs Satan cast from heaven (Stratum 4 vs Stratum 7)
    ("genesis", "eden_serpent_identity", "crafty_earthly_beast", "exilic_yehud_transition", "text",
     "Genesis 3:1 introduces the serpent strictly as 'more crafty than any other beast of the field that the LORD God had made'."),
    ("revelationNT", "eden_serpent_identity", "satan_dragon_cast_from_heaven", "roman_watcher_reception", "text",
     "Revelation 12:9 and 20:2 equate 'that ancient serpent' with the devil and Satan, cast down from heaven and bound in the abyss."),

    # Satan's role in the divine council (Stratum 4 Job vs Stratum 7 Revelation)
    ("job", "satan_role_in_council", "council_prosecutor", "exilic_yehud_transition", "text",
     "In Job 1:6 and 2:1, Satan appears among the sons of God in the divine council and acts under the LORD's authority."),
    ("revelationNT", "satan_role_in_council", "cast_out_rebel_dragon", "roman_watcher_reception", "text",
     "Revelation 12:9 portrays Satan as a rebel dragon thrown down from heaven with his angels."),

    # Post-Flood human immortality (Stratum 0 Death of Gilgamesh vs Stratum 7 Paul)
    ("deathOfGilgamesh", "post_flood_human_immortality", "none_after_ziusudra", "gilgamesh_death", "text",
     "After Ziusudra, the gods swore by heaven and earth that no human will be allowed to live forever any more."),
    ("paulNT", "post_flood_human_immortality", "bodily_resurrection_eternal_life", "roman_watcher_reception", "text",
     "Paul (1 Cor 15:21) proclaims that through one man, Jesus, comes the resurrection of the dead."),

    # Bread, beer, farming and weaving precede humans (Stratum 0: Watchers/gods had them first and taught humans)
    ("enkiAndNinmah", "bread_origin", "watchers", "impaired_prototypes", "text",
     "The gods already have bread at their feast right after humans are made, and Ninmah offers bread to Umul."),
    ("sheepAndGrain", "bread_origin", "watchers", "sheep_and_grain", "text",
     "The gods create Grain on the Holy Mound and give it as sustenance to mankind, who did not know about eating bread before."),
    ("enkiAndNinmah", "beer_origin", "watchers", "impaired_prototypes", "text",
     "Enki and Ninmah drink beer at the gods' feast right after humans are made."),
    ("grainToSumer", "farming_and_weaving_origin", "watchers", "grain_to_sumer", "text",
     "An brings grain, barley and flax down from the interior of heaven to people who used to eat grass."),
    ("sheepAndGrain", "farming_and_weaving_origin", "watchers", "sheep_and_grain", "text",
     "The gods create Sheep and Grain on the Holy Mound, give them to mankind as sustenance for the gods' own well-being, and give Grain her field and plough."),
]

ORIGIN_TOPICS = [
    ("bread", "bread_origin"),
    ("beer", "beer_origin"),
    ("farming_and_weaving", "farming_and_weaving_origin"),
]

# Concrete nouns/resources that cannot appear as "ghost nouns" in any node summary:
# any step mentioning `term` must either provide or require `fact_id` (checked by v_untracked_noun_uses).
TRACKED_NOUNS = [
    ("bread", "bread"),
    ("beer", "beer"),
    ("drunken", "beer"),
    ("clay", "abzu_clay"),
    ("canals", "surface_earthworks"),
    ("silt", "surface_earthworks"),
    ("logs", "timber"),
    ("wood", "timber"),
    ("trees", "timber"),
    ("boat", "boat"),
    ("reed", "boat"),
    ("bitumen", "boat"),
    ("weave", "domesticated_agriculture_clothing"),
    ("ochre", "symbolic_pictures"),
    ("paintings", "symbolic_pictures"),
]

# Left out on purpose: (id, name, search term, reason, decided by, date). The build fails if the term reappears in the model;
# use None when only one use of the evidence was dropped.
# When something is dropped, add it here in the same change, so the decision and its reason survive.
SET_ASIDE = [
    ("kalambo_pre_human", "Kalambo Falls as pre-human Watcher work", None,
     "It is dated after the first humans appear (~476,000 years ago), so it comes after them, and nothing in the story depends on "
     "who built it. The site itself stays in the story, where Watchers, humans or both could have built it.", "user", "2026-12-19"),
    ("jubilees_post_fall_childbirth", "Jubilees 3 as putting fertility, childbirth and marriage after the Fall", None,
     "Jubilees does not say this. Adam 'knew' Eve before they entered Eden (3:6), marriage is set there (3:7), and the childbirth law "
     "is tied to their entry into Eden (3:8-14), before the serpent comes. Only their first child comes after they leave (3:34). "
     "The claim was carried over from the model used before this database.", "model", "2026-12-19"),
]

# Looked like a contradiction, but is not: (id, node, evidence, reason, decided by, date)
CLEARED_CONFLICTS = [
    ("atum_and_nammu", "nammu",
     "Egypt's Atum as the first god, alone (Pyramid Texts)",
     "The Egyptian and Sumerian accounts arose at the same time, so neither is a later rewrite of the other, including on "
     "whether the water or Atum came first. Atum could have made Nammu, who then bears the senior gods. The texts name different children, and neither says where "
     "Nammu came from. This is our reading; no text says Atum made her.",
     "user", "2026-12-19"),
    ("needles_and_tame_sheep", "sheep_and_grain",
     "Bone sewing needles (~45,000 years old) and the first tame sheep (~11,000-8,000 BCE)",
     "Sheep and Grain gives no dates, so finds with dates cannot contradict when people got clothes and sheep. It also describes wool "
     "weaving and farming in the Land, not whether Ice Age hunters ever sewed hides.",
     "user", "2026-12-19"),
    ("watchers_own_food_before_humans", "sheep_and_grain",
     "Bread and beer at the gods' feast right after human creation (Enki and Ninmah)",
     "The gods and Watchers existed long before humans and were already making food of their own; they were not starving until "
     "humans learned to farm. Sheep and Grain says early humans in the Land did not yet know bread or clothing until the gods gave "
     "them Sheep and Grain, which does not contradict the gods already having bread at their own feast.",
     "user", "2026-12-19"),
]


MOTIFS = [
    ("eastern_land", "A blessed land in the east"),
    ("water_from_ground", "Water rises from the ground and waters the land"),
    ("rib_and_life", "A female figure made from a rib, with a name tied to life or the rib"),
    ("eaten_plant_curse", "Eating a plant brings a curse"),
    ("made_from_earth", "Humans made from clay or earth"),
    ("made_to_work", "Humans made to work the land"),
    ("gods_forced_labor", "Gods do forced labor, digging and carrying"),
    ("naked_then_clothed", "Humans go naked, then get clothing"),
    ("tigris_euphrates", "The Tigris and Euphrates set in place by a god"),
    ("serpent_and_lost_life", "A serpent costs a man renewed or lasting life"),
    ("kingship_from_the_gods", "The gods hand kingship down to people"),
    ("council_of_gods", "Many gods sit in council"),
    ("lands_given_to_gods", "Gods or spirits are put over particular lands"),
    ("sent_below", "Teachers or Watchers are sent below the earth and kept there"),
    ("divine_human_offspring", "Gods or Watchers have children with humans"),
    ("food_of_life_missed", "A man misses the food that gives eternal life"),
]

# Tag only what the source itself says. Never write that one source comes from another; v_motif_trace finds that.
SOURCE_MOTIFS = [
    ("eriduGenesis", "eastern_land", "Dilmun lies 'where the sun rises' (Segment E)", 1),
    ("genesis", "eastern_land", "God plants a garden 'eastward in Eden' (2:8)", 1),
    ("enkiAndNinhursag", "water_from_ground", "Fresh water runs out of the ground and waters Dilmun (lines 50-62)", 1),
    ("genesis", "water_from_ground", "A mist goes up from the earth and waters the ground (2:6)", 1),
    ("enkiAndNinhursag", "rib_and_life", "Ninti is born for Enki's hurting ribs; 'ti' is the word for rib, and scholars note that it also means life (lines 264-271)", 1),
    ("genesis", "rib_and_life", "Woman is made from the man's rib and named Eve, 'mother of all living' (2:21-22, 3:20)", 1),
    ("enkiAndNinhursag", "eaten_plant_curse", "Enki eats the eight plants and Ninhursag curses him (lines 198-227)", 1),
    ("genesis", "eaten_plant_curse", "The couple eat the forbidden fruit and curses follow (3:6-19)", 1),
    ("enkiAndNinmah", "made_from_earth", "Humans are formed from clay from above the Abzu (lines 24-37)", 1),
    ("songOfTheHoe", "made_from_earth", "The first model of mankind is put in the brick mould and people break through the soil (lines 18-27)", 1),
    ("atrahasis", "made_from_earth", "Humans are made from clay (I 208-230)", 1),
    ("genesis", "made_from_earth", "Man is formed from the dust of the ground (2:7)", 1),
    ("enkiAndNinmah", "made_to_work", "Humans take over the minor gods' labor", 1),
    ("atrahasis", "made_to_work", "Humans take over the Igigi's labor", 1),
    ("genesis", "made_to_work", "Man is put in the garden 'to dress it and to keep it' (2:15)", 1),
    ("enkiAndNinmah", "gods_forced_labor", "The minor gods dig canals and pile up silt in Harali", 1),
    ("ninurtaExploits", "gods_forced_labor", "The gods of the Land have to carry the hoe and the basket as corvée work (lines 334-346)", 1),
    ("atrahasis", "gods_forced_labor", "The gods bear the load before humans are made", 1),
    ("sheepAndGrain", "naked_then_clothed", "Early humans know nothing of clothes and go naked; then the gods give them Sheep", 1),
    ("genesis", "naked_then_clothed", "The couple are naked, then sew leaves and are given coats of skins (2:25, 3:7, 3:21)", 1),
    ("enkiWorldOrder", "tigris_euphrates", "Enki fills the Tigris and puts Enbilulu in charge of the Tigris and Euphrates (lines 250-273)", 1),
    ("genesis", "tigris_euphrates", "The river of Eden feeds the Tigris (Hiddekel) and Euphrates (2:10-14)", 1),
    ("gilgameshSB", "serpent_and_lost_life", "A serpent steals the plant that would renew Gilgamesh (XI)", 0),
    ("genesis", "serpent_and_lost_life", "The serpent persuades the couple to eat, and they are cut off from the tree of life (3:1-24)", 1),
    ("revelationNT", "serpent_and_lost_life", "Identifies 'that ancient serpent' with the devil and Satan (Rev 12:9, 20:2)", 1),
    ("sumerianKingList", "kingship_from_the_gods", "Kingship descends from heaven, and again after the Flood", 1),
    ("rulersOfLagash", "kingship_from_the_gods", "After the Flood, kingship has not yet come out from heaven (lines 1-16)", 1),
    ("etanaOB", "kingship_from_the_gods", "The Anunnaki give the scepter and crown to a human king", 0),
    ("hammurabiCode", "kingship_from_the_gods", "Anu and Bel (Enlil) call Hammurabi to rule (prologue)", 1),
    ("enlilAndNinlil", "council_of_gods", "Fifty great gods and seven who decide destinies (lines 53-62)", 1),
    ("ugarit", "council_of_gods", "The seventy sons of Athirat (KTU 1.4 VI 46)", 0),
    ("dssDeut32_8", "council_of_gods", "God stands in the council and judges among the gods (Ps 82:1)", 1),
    ("job", "council_of_gods", "The sons of God present themselves before the LORD, with Satan among them (Job 1:6, 38:7)", 1),
    ("daniel", "council_of_gods", "A sentence comes 'by the decree of the watchers' (4:17)", 1),
    ("enkiWorldOrder", "lands_given_to_gods", "Enki puts Ninsikila in charge of Dilmun (lines 238-247)", 1),
    ("gilgameshNetherWorld", "lands_given_to_gods", "An takes the heavens, Enlil the earth, and Ereshkigal is given the nether world (lines 1-26)", 1),
    ("dssDeut32_8", "lands_given_to_gods", "The nations are divided by the number of the sons of God (Deut 32:8)", 1),
    ("dssJubilees", "lands_given_to_gods", "Spirits are placed over the nations, but not over Israel (15:31-32)", 1),
    ("daniel", "lands_given_to_gods", "The princes of Persia and Greece (10:13, 10:20)", 1),
    ("apkalluTexts", "sent_below", "The craftsmen are sent down to the Apsu and told not to come back up (Erra I 147)", 1),
    ("dssEnoch", "sent_below", "The Watchers are bound in the valleys of the earth (10:12)", 1),
    ("dssJubilees", "sent_below", "The Watchers are bound in the depths of the earth (5:6-10)", 1),
    ("newTestament", "sent_below", "The angels who sinned are chained in Tartarus (2 Peter 2:4; Jude 6)", 1),
    ("revelationNT", "sent_below", "The dragon / ancient serpent is cast down and bound in the abyss (Rev 12:9, 20:1-3)", 1),
    ("deathOfGilgamesh", "divine_human_offspring", "Gilgamesh is the mortal son of the goddess Ninsumun", 1),
    ("sumerianKingList", "divine_human_offspring", "Meskiaggasher, founder of Uruk's first dynasty, is the son of Utu", 1),
    ("gilgameshOB", "divine_human_offspring", "Gilgamesh is born to the goddess Ninsun yet remains mortal", 0),
    ("gilgameshSB", "divine_human_offspring", "Gilgamesh is described as two-thirds divine and one-third human (Tablet I 48)", 0),
    ("genesis", "divine_human_offspring", "The sons of God take human wives and father the mighty men of old (Gen 6:1-4)", 1),
    ("dssEnoch", "divine_human_offspring", "The Watchers take human wives and father the giants (1 Enoch 6-7)", 1),
    ("dssGiants", "divine_human_offspring", "Counts Gilgamesh among the giant offspring of the Watchers (4Q530)", 1),
    ("gospelMatthewLuke", "divine_human_offspring", "Mary conceives Jesus from the Holy Spirit, who is called the Son of God (Matt 1:18; Luke 1:35)", 1),
    ("adapaSumerian", "food_of_life_missed", "Adapa refuses An's bread and water on Enki's advice, which keeps An from giving his breath to the people", 1),
    ("adapa", "food_of_life_missed", "Adapa refuses the bread and water of life on Ea's advice", 1),
    ("genesis", "food_of_life_missed", "The couple are sent away before they can eat from the tree of life and live forever (3:22-24)", 1),
]


# The modern translations are copyrighted, so only short quotes are stored here; full copies go in texts/ (git-ignored).
# (source, translator, url, local full copy, date read)
ETCSL = "ETCSL, University of Oxford (Black, Cunningham, Robson, Zólyomi et al.)"
SOURCE_TEXTS = [
    (source, ETCSL, f"https://etcsl.orinst.ox.ac.uk/section{section}/{page}.htm", f"etcsl/{page}.htm", "2026-12-19")
    for source, section, page in [
        ("enkiAndNinhursag", 1, "tr111"),
        ("enkiAndNinmah", 1, "tr112"),
        ("enkiWorldOrder", 1, "tr113"),
        ("enlilAndNinlil", 1, "tr121"),
        ("inannaAndEnki", 1, "tr131"),
        ("eriduGenesis", 1, "tr174"),
        ("deathOfGilgamesh", 1, "tr1813"),
        ("enmerkar", 1, "tr1823"),
        ("gilgameshNetherWorld", 1, "tr1814"),
        ("grainToSumer", 1, "tr176"),
        ("ninurtaExploits", 1, "tr162"),
        ("rulersOfLagash", 2, "tr212"),
        ("sumerianKingList", 2, "tr211"),
        ("sheepAndGrain", 5, "tr532"),
        ("songOfTheHoe", 5, "tr554"),
    ]
] + [
    ("adapaSumerian", "A. Annus, A. Cavigneaux & B. Özdemir, CDLI Literary 002295 composite (P480325)", "https://cdli.earth/P480325",
     "adapa/cdli_P480325_en.txt", "2026-12-19"),
    ("adapa", "R. W. Rogers, Cuneiform Parallels to the Old Testament (1912)", "https://archive.org/details/cuneiformparalle00rogerich (public domain)",
     "adapa/rogers_1912.txt", "2026-12-19"),
    ("atrahasis", "Stephanie Dalley, Myths from Mesopotamia (revised edition)", "Oxford University Press (printed book)",
     "atrahasis/dalley.txt", "2026-12-19"),
    ("dssEnoch", "R. H. Charles, The Book of Enoch (1912) / Qumran 4Q201-206", "Oxford: Clarendon Press (public domain)",
     "enoch/charles_1enoch.txt", "2026-12-19"),
    ("dssGiants", "Florentino García Martínez & Eibert J. C. Tigchelaar / Loren T. Stuckenbruck (4Q530)", "Brill (printed edition)",
     "giants/4q530.txt", "2026-12-19"),
    ("dssJubilees", "R. H. Charles, The Book of Jubilees (1913) / Qumran 4Q216-224", "Oxford: Clarendon Press (public domain)",
     "jubilees/charles_jubilees.txt", "2026-12-19"),
    ("daniel", "American Standard Version (1901) / MT-4QDan", "Public domain",
     "bible/daniel_asv.txt", "2026-12-19"),
    ("mtDeut32_8", "Revised Standard Version (MT reading)", "National Council of Churches",
     "bible/deut32_rsv.txt", "2026-12-19"),
    ("dssDeut32_8", "English Standard Version (4QDeut^j / Ps 82)", "Crossway",
     "bible/deut32_ps82_esv.txt", "2026-12-19"),
    ("genesis", "King James Version (public domain) & ESV (3:1)", "Public domain / Crossway",
     "bible/genesis_kjv.txt", "2026-12-19"),
    ("numbers", "English Standard Version", "Crossway",
     "bible/numbers_esv.txt", "2026-12-19"),
    ("prophetsExilic", "English Standard Version (Jer 23; Ezek 34, 37)", "Crossway",
     "bible/prophets_esv.txt", "2026-12-19"),
    ("job", "English Standard Version (Job 1, 38)", "Crossway",
     "bible/job_esv.txt", "2026-12-19"),
    ("parablesEnoch", "R. H. Charles, The Book of Enoch (1912)", "Oxford: Clarendon Press (public domain)",
     "enoch/charles_parables.txt", "2026-12-19"),
    ("paulNT", "English Standard Version (Rom 5; 1 Cor 15)", "Crossway",
     "bible/paul_esv.txt", "2026-12-19"),
    ("gospelMatthewLuke", "English Standard Version (Matt 1; Luke 1)", "Crossway",
     "bible/matt_luke_esv.txt", "2026-12-19"),
    ("newTestament", "English Standard Version (2 Peter 2; Jude)", "Crossway",
     "bible/jude_2pet_esv.txt", "2026-12-19"),
    ("revelationNT", "English Standard Version (Rev 12, 20)", "Crossway",
     "bible/revelation_esv.txt", "2026-12-19"),
]

# (id, source, segment, lines as numbered in the translation, quote). "[...]" is our cut; "......" is a gap in the tablet.
PASSAGES = [
    ("nm_toil", "enkiAndNinmah", "", "1-11",
     "when the goddesses ...... became pregnant and gave birth [...] the senior gods oversaw the work, while the minor gods were bearing the toil. The gods were digging the canals and piling up the silt in Harali."),
    ("nm_substitute", "enkiAndNinmah", "", "12-23",
     "Namma, the primeval mother who gave birth to the senior gods, took the tears of the gods to the one who lay sleeping [...] to her son [...] create a substitute (?) for the gods so that they can be freed from their toil!"),
    ("nm_engur", "enkiAndNinmah", "", "12-23",
     "the creator of all the senior gods, Enki lay on his bed, not waking up from his sleep, in the deep engur, in the flowing water"),
    ("nm_clay", "enkiAndNinmah", "", "24-37",
     "You should knead clay from the top of the abzu; the birth-goddesses (?) will nip off the clay and you shall bring the form into existence. Let Ninmah act as your assistant [...] stand by as you give birth."),
    ("nm_baskets", "enkiAndNinmah", "", "24-37",
     "Impose on him the work of carrying baskets. [...] let Ninmah impose on him the work of carrying baskets."),
    ("nm_bread", "enkiAndNinmah", "", "44-51", "All the princely birth-goddesses (?) ...... ate delicate reed (?) and bread."),
    ("nm_beer", "enkiAndNinmah", "", "52-55", "Enki and Ninmah drank beer, their hearts became elated"),
    ("nm_first_impaired", "enkiAndNinmah", "", "56-61",
     "Ninmah took clay from the top of the abzu in her hand and she fashioned from it first a man who could not bend his outstretched weak hands."),
    ("nm_umul", "enkiAndNinmah", "", "83-91", "this was Umul: its head was afflicted"),
    ("nm_umul_bread", "enkiAndNinmah", "", "92-101", "She offered him bread to eat but he could not reach out for it."),
    ("nm_sister", "enkiAndNinmah", "", "102-111", "I gave it bread. My sister"),

    ("nh_city", "enkiAndNinhursag", "", "29-32", "You have given a city, Dilmun. You have given a city. What does your giving avail me?"),
    ("nh_no_quay", "enkiAndNinhursag", "", "33-39", "a city that has no river quay. [...] A city that has no fields, glebe or furrow"),
    ("nh_water", "enkiAndNinhursag", "", "50-54", "from the mouth of the waters running underground, fresh waters ran out of the ground for her."),
    ("nh_pools", "enkiAndNinhursag", "", "55-62", "Her pools of salt water indeed became pools of fresh water."),
    ("nh_garden", "enkiAndNinhursag", "", "147-151", "bring apples with their stems sticking out (?), bring grapes in their clusters"),
    ("nh_semen", "enkiAndNinhursag", "", "186-189", "Ninhursaja removed the semen from the thighs."),
    ("nh_plants", "enkiAndNinhursag", "", "190-197", "She grew the 'tree' plant, she grew the 'honey' plant"),
    ("nh_destiny", "enkiAndNinhursag", "", "198-201", "I have not determined the destiny of these plants. What is this one? What is that one?"),
    ("nh_ate", "enkiAndNinhursag", "", "202-210", "cut it off for him and Enki ate it."),
    ("nh_curse", "enkiAndNinhursag", "", "220-227", "Until his dying day, I will never look upon him with life-giving eye."),
    ("nh_fox", "enkiAndNinhursag", "", "220-227", "But a fox was able to speak to Enlil: \"If I bring Ninhursaja to you, what will be my reward?\""),
    ("nh_births", "enkiAndNinhursag", "", "254-263", "She gave birth to Ab-u out of it. [...] She gave birth to Ninsikila out of it."),
    ("nh_ribs", "enkiAndNinhursag", "", "264-271", "\"My ribs (ti) hurt me.\" She gave birth to Ninti out of it."),
    ("nh_offices", "enkiAndNinhursag", "", "272-280",
     "Ab-u shall become king of the grasses, Ninsikila shall become lord of Magan [...] Ensag shall become lord of Dilmun."),

    ("sh_separate", "songOfTheHoe", "", "1-7", "hasten to separate heaven from earth, and hasten to separate earth from heaven"),
    ("sh_mould", "songOfTheHoe", "", "18-27",
     "he had it place the first model of mankind in the brick mould. His Land started to break through the soil towards Enlil."),

    ("sg_before", "sheepAndGrain", "", "12-25",
     "The people of those days did not know about eating bread. They did not know about wearing clothes; they went about with naked limbs in the Land. Like sheep they ate grass with their mouths and drank water from the ditches."),
    ("sg_given", "sheepAndGrain", "", "26-36",
     "on the Holy Mound, they created Sheep and Grain. [...] but were not sated. For their own well-being in the holy sheepfold, they gave them to mankind as sustenance."),
    ("sg_no_grain", "sheepAndGrain", "", "12-25", "there was no small grain, grain from the mountains or grain from the holy habitations."),
    ("sg_sent", "sheepAndGrain", "", "37-42", "Enki and Enlil, having spoken their holy word, sent Sheep and Grain down from the Holy Mound."),
    ("sg_plough", "sheepAndGrain", "", "43-53", "For Grain they made her field and gave her the plough, yoke and team."),
    ("sg_stores", "sheepAndGrain", "", "54-64", "They filled the store-rooms of the Land with stock."),

    ("eg_made", "eriduGenesis", "Segment A", "10-14", "After An, Enlil, Enki and Ninhursaja had fashioned the black-headed people"),
    ("eg_cities", "eriduGenesis", "Segment B", "6-18",
     "The first of the cities, Eridug, was given to Nudimmud the leader. [...] The fourth, Zimbir, was given to hero Utu. The fifth, Curupppag, was given to Sud."),
    ("eg_wall", "eriduGenesis", "Segment C", "1-27",
     "Enki took counsel with himself. [...] Side-wall, I will speak words to you [...] The verdict, the word of the divine assembly, cannot be revoked. The order announced by An and Enlil cannot be overturned."),
    ("eg_storm", "eriduGenesis", "Segment D", "1-11",
     "waves and windstorms had rocked the huge boat for seven days and seven nights [...] Zi-ud-sura the king prostrated himself before Utu. The king sacrificed oxen"),
    ("eg_dilmun", "eriduGenesis", "Segment E", "3-11",
     "they granted him life like a god, they brought down to him eternal life. [...] they settled Zi-ud-sura the king in an overseas country, in the land Dilmun, where the sun rises."),

    ("kl_first", "sumerianKingList", "", "1-39",
     "After the kingship descended from heaven, the kingship was in Eridug. [...] In 5 cities 8 kings; they ruled for 241200 years. Then the flood swept over."),
    ("kl_second", "sumerianKingList", "", "40-94", "After the flood had swept over, and the kingship had descended from heaven, the kingship was in Kic."),
    ("kl_meskiaggasher", "sumerianKingList", "", "95-133", "In E-ana, Mec-ki-aj-gacer, the son of Utu, became lord and king [...] Mec-ki-aj-gacer entered the sea and disappeared."),
    ("kl_gilgamesh", "sumerianKingList", "", "95-133", "Gilgamec, whose father was a phantom (?), the lord of Kulaba, ruled for 126 years."),

    ("gn_realms", "gilgameshNetherWorld", "Version A, from Nibru, Urim, and elsewhere", "1-26",
     "when An had taken the heavens for himself, when Enlil had taken the earth for himself, when the nether world had been given to Erec-kigala as a gift"),
    ("gn_sail", "gilgameshNetherWorld", "Version A, from Nibru, Urim, and elsewhere", "1-26",
     "when Enki set sail for the nether world [...] against Enki a storm of large hailstones arose."),
    ("gs_grass", "grainToSumer", "", "1-12",
     "Men used to eat grass with their mouths like sheep. In those times, they did not know grain, barley or flax. An brought these down from the interior of heaven. [...] Enlil piled up the barley, gave it to the mountain. [...] He closed off access to the wide-open hill."),
    ("gs_fetch", "grainToSumer", "", "13-20", "Let us make barley known in Sumer, which knows no barley."),
    ("gs_command", "grainToSumer", "", "21-27", "since Enlil has not given the command, how can we go there to the mountain?"),
    ("gs_utu", "grainToSumer", "", "28-31", "He raised his hands towards Utu"),
    ("ne_corvee", "ninurtaExploits", "", "334-346",
     "the gods of the Land were subject to servitude, and had to carry the hoe and the basket -- this was their corvée work"),
    ("ne_name", "ninurtaExploits", "", "390-410", "Henceforth people shall speak of Ninhursaja."),
    ("rl_flood", "rulersOfLagash", "", "1-16",
     "After the flood had swept over and brought about the destruction of the countries; [...] the seed of mankind was preserved [...] but kingship and the crown of the city had not yet come out from heaven"),
    ("rl_youth", "rulersOfLagash", "", "1-16", "the carefree youth of man lasted for 100 years and, following his upbringing, he lasted for another 100 years."),
    ("rl_famine", "rulersOfLagash", "", "17-31",
     "However, he did not do any work. [...] there was famine in Jirsu. Canals were not dug [...] the people relied on rain"),
    ("rl_tools", "rulersOfLagash", "", "50-65",
     "he established for the people the pickaxe, the spade, the earth basket, and the plough, which mean life for the Land. Then he turned his attention to making barley sprout."),
    ("as_flood", "adapaSumerian", "", "4-7", "After the flood swept over, [...] After the destruction of the lands came about, [...] After all the lands, low and high, were completely flattened,"),
    ("as_anuna", "adapaSumerian", "", "8-10", "The Anuna-gods of heaven and earth-- where were they? [...] The evening meal did not exist, nothing existed. [...] Dwelling-places were not laid out"),
    ("as_seed", "adapaSumerian", "", "11-13", "An, Enlil, Enki, and Ninhursaga ... [...] They preserved the seed of mankind, ... [...] The black-headed were preserved, accomplished afresh..."),
    ("as_animals", "adapaSumerian", "", "14-16", "The animals, the quadrupeds ... widely [...] The lofty reed and marshes ... fish and fowl ... [...] The greenery of the high steppe was assembled in joy."),
    ("as_canals", "adapaSumerian", "", "17-20", "At that time, the canals were not yet dug, their places not established, [...] The inhabitants of all the lands were digging, the people ... [...] They put the canals ... in order."),
    ("as_kish", "adapaSumerian", "", "25-26", "Kish, the city, the pillar of the land ... [...] At that time, a man was chosen as shepherd ..."),
    ("as_guide", "adapaSumerian", "", "57", "Mankind was all confused, they had no directive."),
    ("as_wind", "adapaSumerian", "", "109-113", "The South Wind, the furious wind, ... [...] Adaba, the citizen of Eridu ... [...] He broke the wing of the South Wind ... [...] Seven days and seven nights passed, the South Wind did not blow in the land."),
    ("as_fishing", "adapaSumerian", "", "101-107", "At that time, Adaba the sage ... [...] With his hand he caught carp ... [...] The meals of Enki ..."),
    ("as_warning", "adapaSumerian", "", "140", "The bread and water are presents of death; should he offer it to you, you must not accept them!"),
    ("as_refuses", "adapaSumerian", "", "167-168", "An was eating bread, he offered it to him, he did not accept it. [...] He offered water to him"),
    ("as_kept", "adapaSumerian", "", "171-172", "An said: \"Eat, drink!\" and laughed: [...] Father Enki of the green space prevented me from giving my breath to the people."),
    ("as_mended", "adapaSumerian", "", "176-178", "He will put the wing of the South Wind in order, then it will be able to rise. [...] The commands, ordinances, and powers of An emerged in the land."),
    ("ad_wisdom", "adapa", "", "p. 69", "He granted him wisdom, but he did not grant him eternal life."),
    ("ad_warning", "adapa", "", "p. 74", "Food of death they will set before thee, 30 Eat not. Water of death they will set before thee, Drink not."),
    ("ad_refuses", "adapa", "", "p. 76", "They brought him, but he ate not."),
    ("ad_mortal", "adapa", "", "p. 76", "thou shalt not live."),
    ("ad_back", "adapa", "", "p. 76", "Take him and bring him back to his earth."),
    ("ie_drinking", "inannaAndEnki", "Segment C", "27-30", "Enki and Inana were drinking beer together in the abzu"),
    ("ie_crafts", "inannaAndEnki", "Segment D", "10-13",
     "Holy Inana received the craft of the carpenter, the craft of the coppersmith, the craft of the scribe [...] I will give them to holy Inana, my daughter"),

    ("en_suen", "enlilAndNinlil", "", "35-53", "At this one intercourse, at this one kissing he poured the seed of Suen-Acimbabbar into her womb."),
    ("en_refuses", "enlilAndNinlil", "", "22-34", 'The king said to her, "I want to have sex with you!", but he could not make her let him.'),
    ("en_ninazu", "enlilAndNinlil", "", "91-116", "he poured into her womb the seed of Ninazu, the king who stretches measuring lines over the fields."),
    ("en_enbilulu", "enlilAndNinlil", "", "117-142", "he poured into her womb the seed of Enbilulu, the inspector of canals."),
    ("nh_nanna", "enkiAndNinhursag", "", "50-54", "from Nanna's radiant high temple, from the mouth of the waters running underground, fresh waters ran out of the ground for her."),
    ("nh_ninazu", "enkiAndNinhursag", "", "272-280", "Ningiriudu shall marry Ninazu"),
    ("wo_inana", "enkiWorldOrder", "", "387-390", "Inana, lacking any functions -- Inana came in to see her father Enki in his house, weeping to him"),
    ("ie_kingship", "inannaAndEnki", "Segment J", "6-10", "you have brought with you shepherdship, you have brought with you kingship."),
    ("kl_uruk_order", "sumerianKingList", "", "95-133", "Mec-ki-aj-gacer, the son of Utu, became lord and king [...] Enmerkar, the son of Mec-ki-aj-gacer, the king of Unug, who built Unug [...] Gilgamec, whose father was a phantom (?)"),
    ("dg_reached", "deathOfGilgamesh", "A version from Me-Turan, Segment F", "1-22", "you reached Zi-ud-sura in his dwelling place"),
    ("en_arrest", "enlilAndNinlil", "", "54-64",
     "the fifty great gods and the seven gods who decide destinies had Enlil arrested in the Ki-ur. Enlil, the ritually impure, left the city."),
    ("en_river", "enlilAndNinlil", "", "91-116", "Enlil approached the man of the Id-kura river of the underworld, the man-eating river."),
    ("en_king", "enlilAndNinlil", "", "143-154", "Enlil in heaven, Enlil is king!"),

    ("wo_sumer", "enkiWorldOrder", "", "192-209", "Sumer, Great Mountain, land of heaven and earth"),
    ("wo_meluha", "enkiWorldOrder", "", "219-220", "Then he proceeded to the land of Meluha. Enki, lord of the Abzu, decreed its fate"),
    ("wo_dilmun", "enkiWorldOrder", "", "238-247", "He cleansed and purified the land of Dilmun. He placed Ninsikila in charge of it."),
    ("wo_elam", "enkiWorldOrder", "", "238-247",
     "Elam and Marhaci ....... ...... to devour ....... The king endowed with strength by Enlil destroyed their houses"),
    ("wo_martu", "enkiWorldOrder", "", "248-249", "Enki presented animals to those who have no city, who have no houses, to the Martu nomads."),
    ("wo_tigris", "enkiWorldOrder", "", "250-266", "ejaculated and filled the Tigris with flowing water."),
    ("wo_enbilulu", "enkiWorldOrder", "", "267-273",
     "submits to verification the devouring force of Tigris and Euphrates [...] Enbilulu, the inspector of waterways."),

    ("em_speech", "enmerkar", "", "134-155",
     "may they all address Enlil together in a single language! [...] Enki, the lord of abundance [...] shall change the speech in their mouths, as many as he had placed there, and so the speech of mankind is truly one."),

    ("dg_kingship", "deathOfGilgamesh", "A version from Nibru, Segment E", "12-27",
     "has made kingship your destiny, but not eternal life [...] You must have been told that this is what the cutting of your umbilical cord involved."),
    ("dg_oath", "deathOfGilgamesh", "A version from Me-Turan, Segment F", "23-37",
     "Then you made me swear by heaven and by earth, and ...... that no human will be allowed to live forever (?) any more. [...] could not he escape because of his mother?"),
    ("dg_hero", "deathOfGilgamesh", "Another version from Nibru", "37-42",
     "Gilgamec, the son of Ninsumun, ...... offshoot ......; no king who could match him has ever been born"),
    ("dg_governor", "deathOfGilgamesh", "A version from Me-Turan, Segment F", "38-41",
     "Let Gilgamec as a ghost, below among the dead, be the governor of the nether world."),

    # Atrahasis: Dalley's translation numbers no lines, so passages give her tablet, column and page.
    ("at_siege", "atrahasis", "Tablet I, column ii", "p. 10",
     "Set fire to their tools, [...] It was night, the middle watch, The house was surrounded"),
    ("at_load", "atrahasis", "Tablet I, column iv", "p. 15", "Create primeval man, that he may bear the yoke! [...] Let man bear the load of the gods!"),
    ("at_slain", "atrahasis", "Tablet I, column iv", "p. 15",
     "Ilawela who had intelligence, [...] They slaughtered in their assembly. Nintu mixed clay With his flesh and blood."),
    ("at_wombs", "atrahasis", "Tablet I, column v (Standard Babylonian copy)", "p. 16",
     "She pinched off fourteen pieces (of clay), [...] Womb-goddesses, seven and seven. Seven created males, Seven created females"),
    ("at_birth_rules", "atrahasis", "Tablet I, column v (Standard Babylonian copy)", "pp. 16-17",
     "In the house of a woman who is giving birth The mud brick shall be put down for seven days. [...] In gardens and waysides A wife and her husband choose each other."),
    ("at_tenth_month", "atrahasis", "Tablet I, columns v-vi", "p. 17",
     "The womb-goddesses were assembled And Nintu was present. [...] When the tenth month came, She slipped in (?) a staff and opened the womb."),
    ("at_noise", "atrahasis", "Tablet I, column vii", "p. 18",
     "The noise of mankind has become too much, I am losing sleep over their racket. Give the order that suruppu-disease shall break out"),
    ("at_drought", "atrahasis", "Tablet II, column i", "p. 20", "Cut off food supplies to the people! [...] Let Adad wipe away his rain."),
    ("at_famine", "atrahasis", "Tablet II, column v (Standard Babylonian copy)", "p. 25", "They cut off food for the people"),
    ("at_enki_advises", "atrahasis", "Tablet I, column vii", "p. 19",
     "Enki made his voice heard And spoke to his servant: [...] Start [an uprising] in your own house"),
    ("at_flood_plan", "atrahasis", "Tablet II, column vii", "p. 28", "You bestowed noise on mankind, [...] You must ... and [create a flood]"),
    ("at_nintu", "atrahasis", "Tablet III, column vi", "p. 34",
     "I made sure life was preserved [...] Enki made his voice heard And spoke to the womb-goddess Nintu, 'You are the womb-goddess who decrees destinies."),
    ("at_wall", "atrahasis", "Tablet III, column i", "pp. 29-30",
     "Wall, listen constantly to me! Reed hut, make sure you attend to all my words! Dismantle the house, build a boat, [...] save living things"),
    ("at_hungry", "atrahasis", "Tablet III, column iii", "p. 32", "The great gods, the Anunna, Stayed parched and famished."),
    ("at_limits", "atrahasis", "Tablet III, column vii", "p. 35",
     "To snatch the baby from its mother's lap. [...] They shall be taboo, and thus control childbirth."),

    # Stratum 5: 1 Enoch, Book of Giants (4Q530), Jubilees, Daniel, MT Deut 32:8
    ("en_hermon", "dssEnoch", "Chapter 6", "6",
     "And they were in all two hundred; who descended in the days of Jared on the summit of Mount Hermon, and they called it Mount Hermon, because they had sworn and bound themselves by mutual imprecations upon it."),
    ("en_giants", "dssEnoch", "Chapter 7", "1-5",
     "they took unto themselves wives [...] And they became pregnant, and they bare great giants [...] And when men could no longer sustain them, the giants turned against them and devoured mankind."),
    ("en_azazel_crafts", "dssEnoch", "Chapter 8", "1-2",
     "And Azazel taught men to make swords, and knives, and shields, and breastplates, and made known to them the metals of the earth and the art of working them [...] And there arose much godlessness [...] and became corrupt in all their ways."),
    ("en_deluge", "dssEnoch", "Chapter 10", "2",
     "the whole earth will be destroyed, and a deluge is about to come upon the whole earth, and will destroy all that is on it."),
    ("en_raphael_sin", "dssEnoch", "Chapter 10", "4-8",
     "Bind Azazel hand and foot, and cast him into the darkness [...] And the whole earth has been corrupted through the works that were taught by Azazel: to him ascribe all sin."),
    ("en_destroy_giants", "dssEnoch", "Chapter 10", "9-15",
     "Proceed against the bastards and the reprobates [...] destroy the children of the Watchers from amongst men [...] And destroy all the spirits of the reprobate and the children of the Watchers, because they have wronged mankind."),
    ("en_michael_bind", "dssEnoch", "Chapter 10", "11-12",
     "And the Lord said unto Michael: [...] bind them fast for seventy generations in the valleys of the earth, till the day of their judgement and of their consummation"),

    ("bg_gilgamesh", "dssGiants", "4Q530, Column II", "1-5",
     "[...] Concerning the death of our souls... all his companions. And Ohyah made known to them what Gilgamesh had said to him."),

    ("jub_bound", "dssJubilees", "Chapter 5", "6",
     "And against the angels whom He had sent upon the earth, He was exceedingly wroth, and He gave commandment to root them out of all their dominion, and He bade us to bind them in the depths of the earth"),
    ("jub_flood", "dssJubilees", "Chapter 7", "21",
     "For owing to these three things came the flood upon the earth, namely, owing to the fornication wherein the Watchers against the law of their ordinances went a whoring after the daughters of men, and took themselves wives of all which they chose: and they made the beginning of uncleanness."),
    ("jub_nations", "dssJubilees", "Chapter 15", "31-32",
     "He placed spirits in authority over them to lead them astray from Him. But over Israel He did not appoint any angel or spirit, for He alone is their ruler"),

    ("dan_watchers", "daniel", "Chapter 4", "17",
     "This matter is by the decree of the watchers, and the demand by the word of the holy ones: to the intent that the living may know that the Most High ruleth in the kingdom of men"),
    ("dan_princes", "daniel", "Chapter 10", "13, 20",
     "But the prince of the kingdom of Persia withstood me one and twenty days; but, lo, Michael, one of the chief princes, came to help me [...] and when I go forth, lo, the prince of Greece shall come."),

    ("mt_deut32_8", "mtDeut32_8", "Chapter 32", "8",
     "When the Most High gave to the nations their inheritance, when he separated the sons of men, he fixed the bounds of the peoples according to the number of the sons of Israel."),

    # Strata 3-4 & pre-Jesus Second Temple: Pre-Masoretic Deut 32:8 / Ps 82, Genesis, Numbers, Exilic Prophets, Job, Parables of Enoch
    ("dt32_sons", "dssDeut32_8", "Deuteronomy 32", "8",
     "When the Most High gave the nations their inheritance, when he divided mankind, he fixed the borders of the peoples according to the number of the sons of God."),
    ("ps82_council", "dssDeut32_8", "Psalm 82", "1, 6-7",
     "God has taken his place in the divine council; in the midst of the gods he holds judgment [...] I said, 'You are gods, sons of the Most High, all of you; nevertheless, like men you shall die, and fall like any prince.'"),

    ("gen_1_26", "genesis", "Chapter 1", "26-28",
     "And God said, Let us make man in our image, after our likeness: and let them have dominion [...] Be fruitful, and multiply, and replenish the earth, and subdue it"),
    ("gen_1_31", "genesis", "Chapter 1", "31",
     "And God saw every thing that he had made, and, behold, it was very good."),
    ("gen_2_6", "genesis", "Chapter 2", "6-8",
     "But there went up a mist from the earth, and watered the whole face of the ground. And the LORD God formed man of the dust of the ground [...] And the LORD God planted a garden eastward in Eden"),
    ("gen_2_10", "genesis", "Chapter 2", "10-14",
     "And a river went out of Eden to water the garden [...] And the name of the third river is Hiddekel [...] And the fourth river is Euphrates."),
    ("gen_2_15", "genesis", "Chapter 2", "15",
     "And the LORD God took the man, and put him into the garden of Eden to dress it and to keep it."),
    ("gen_2_21", "genesis", "Chapter 2", "21-25",
     "and he took one of his ribs [...] And the rib, which the LORD God had taken from man, made he a woman [...] And they were both naked, the man and his wife, and were not ashamed."),
    ("gen_3_1", "genesis", "Chapter 3", "1",
     "Now the serpent was more crafty than any other beast of the field that the LORD God had made."),
    ("gen_3_6", "genesis", "Chapter 3", "6-7, 19-21",
     "she took of the fruit thereof, and did eat [...] they sewed fig leaves together [...] for dust thou art, and unto dust shalt thou return. And Adam called his wife's name Eve; because she was the mother of all living. [...] did the LORD God make coats of skins, and clothed them."),
    ("gen_3_22", "genesis", "Chapter 3", "22-24",
     "lest he put forth his hand, and take also of the tree of life, and eat, and live for ever: Therefore the LORD God sent him forth from the garden of Eden"),
    ("gen_4_8", "genesis", "Chapter 4", "8",
     "Cain rose up against Abel his brother, and slew him."),
    ("gen_6_1", "genesis", "Chapter 6", "1-4",
     "the sons of God saw the daughters of men that they were fair; and they took them wives of all which they chose [...] There were giants in the earth in those days [...] mighty men which were of old"),
    ("gen_6_5", "genesis", "Chapter 6", "5-7, 14-15",
     "GOD saw that the wickedness of man was great in the earth [...] And it repented the LORD that he had made man [...] Make thee an ark of gopher wood [...] The length of the ark shall be three hundred cubits, the breadth of it fifty cubits, and the height of it thirty cubits."),
    ("gen_9_1", "genesis", "Chapter 9", "1, 11",
     "And God blessed Noah and his sons, and said unto them, Be fruitful, and multiply, and replenish the earth. [...] neither shall there any more be a flood to destroy the earth."),
    ("gen_9_20", "genesis", "Chapter 9", "20-21",
     "And Noah began to be an husbandman, and he planted a vineyard: And he drank of the wine, and was drunken"),
    ("gen_11_4", "genesis", "Chapter 11", "4-9",
     "Go to, let us build us a city and a tower [...] let us go down, and there confound their language [...] Therefore is the name of it called Babel"),

    ("num_13_33", "numbers", "Chapter 13", "33",
     "And there we saw the Nephilim (the sons of Anak, who come from the Nephilim), and we seemed to ourselves like grasshoppers, and so we seemed to them."),

    ("jer_23_5", "prophetsExilic", "Jeremiah 23", "5",
     "Behold, the days are coming, declares the LORD, when I will raise up for David a righteous Branch, and he shall reign as king and deal wisely, and shall execute justice and righteousness in the land."),
    ("ezek_34_23", "prophetsExilic", "Ezekiel 34 / 37", "34:23; 37:24",
     "And I will set up over them one shepherd, my servant David, and he shall feed them [...] My servant David shall be king over them, and they shall all have one shepherd."),

    ("job_1_6", "job", "Chapter 1 / 38", "1:6; 38:7",
     "Now there was a day when the sons of God came to present themselves before the LORD, and Satan also came among them. [...] when the morning stars sang together and all the sons of God shouted for joy"),

    ("pe_gadreel", "parablesEnoch", "Chapter 69", "6",
     "And the third was named Gadreel: he it is who showed the children of men all the blows of death, and he led astray Eve, and showed the shield and the coat of mail, and the sword for battle"),

    ("paul_rom5", "paulNT", "Romans 5 / 1 Corinthians 15", "5:12; 15:21",
     "Therefore, just as sin came into the world through one man, and death through sin, and so death spread to all men because all sinned [...] For as by a man came death, by a man has come also the resurrection of the dead."),
    ("matt_luke_birth", "gospelMatthewLuke", "Matthew 1 / Luke 1", "1:18; 1:35",
     "When his mother Mary had been betrothed to Joseph, before they came together she was found to be with child from the Holy Spirit. [...] therefore the child to be born will be called holy—the Son of God."),
    ("nt_2pet2", "newTestament", "2 Peter 2", "4-5",
     "For if God did not spare angels when they sinned, but cast them into hell and committed them to chains of gloomy darkness [...] preserved Noah, a herald of righteousness, with seven others, when he brought a flood upon the world of the ungodly"),
    ("nt_jude6", "newTestament", "Jude", "6",
     "And the angels who did not stay within their own position of authority, but left their proper dwelling, he has kept in eternal chains under gloomy darkness until the judgment of the great day"),
    ("rev_12_20", "revelationNT", "Revelation 12 / 20", "12:9; 20:2",
     "And the great dragon was thrown down, that ancient serpent, who is called the devil and Satan, the deceiver of the whole world—he was thrown down to the earth, and his angels were thrown down with him. [...] and bound him for a thousand years"),
]

# (source, topic, passages)
CLAIM_PASSAGES = [
    ("enkiAndNinmah", "beer_origin", ["nm_beer"]),
    ("enkiAndNinmah", "bread_origin", ["nm_bread", "nm_umul_bread"]),
    ("enkiAndNinmah", "creation_perfection", ["nm_first_impaired", "nm_umul"]),
    ("enkiAndNinmah", "divine_beer_intoxication", ["nm_beer"]),
    ("enkiAndNinmah", "first_gods_parent", ["nm_substitute"]),
    ("enkiAndNinmah", "gods_before_humans", ["nm_toil", "nm_substitute"]),
    ("enkiAndNinmah", "human_creation_mechanism", ["nm_clay"]),
    ("enkiAndNinmah", "human_labor_start", ["nm_baskets"]),
    ("enkiAndNinmah", "human_makers", ["nm_clay"]),
    ("enkiAndNinmah", "human_purpose", ["nm_substitute"]),
    ("enkiAndNinmah", "watcher_labor_crisis_nature", ["nm_toil", "nm_substitute"]),
    ("enkiAndNinhursag", "dilmun_patron_ruler", ["nh_city", "nh_offices"]),
    ("enkiAndNinhursag", "early_goe_talking_mammals", ["nh_fox"]),
    ("enkiAndNinhursag", "pre_goe_aerobic_flora", ["nh_garden", "nh_plants"]),
    ("songOfTheHoe", "human_creation_mechanism", ["sh_mould"]),
    ("songOfTheHoe", "human_makers", ["sh_mould"]),
    ("sheepAndGrain", "bread_origin", ["sg_before", "sg_given"]),
    ("sheepAndGrain", "farming_and_weaving_origin", ["sg_given", "sg_sent", "sg_plough"]),
    ("grainToSumer", "farming_and_weaving_origin", ["gs_grass"]),
    ("eriduGenesis", "flood_decree_authority", ["eg_wall"]),
    ("eriduGenesis", "flood_sender_and_rescuer", ["eg_wall"]),
    ("eriduGenesis", "flood_survivor_residence", ["eg_dilmun"]),
    ("eriduGenesis", "human_makers", ["eg_made"]),
    ("sumerianKingList", "gilgamesh_historical_era", ["kl_second", "kl_gilgamesh"]),
    ("inannaAndEnki", "civic_crafts_origin", ["ie_crafts"]),
    ("enlilAndNinlil", "judge_of_gods", ["en_arrest"]),
    ("enkiWorldOrder", "dilmun_patron_ruler", ["wo_dilmun"]),
    ("enmerkar", "language_diversification_cause", ["em_speech"]),
    ("adapaSumerian", "adapa_era", ["as_flood", "as_kish"]),
    ("adapa", "human_mortality_origin", ["ad_wisdom", "ad_mortal"]),
    ("deathOfGilgamesh", "human_mortality_origin", ["dg_kingship"]),
    ("deathOfGilgamesh", "hybrid_moral_valence", ["dg_hero", "dg_oath"]),
    ("atrahasis", "childbirth_institutions", ["at_birth_rules"]),
    ("atrahasis", "fertility_onset", ["at_wombs", "at_birth_rules"]),
    ("atrahasis", "flood_cause", ["at_noise", "at_drought", "at_famine"]),
    ("atrahasis", "human_creation_mechanism", ["at_slain"]),
    ("atrahasis", "human_purpose", ["at_load"]),
    ("atrahasis", "post_flood_births", ["at_limits"]),
    ("atrahasis", "watcher_labor_crisis_nature", ["at_siege"]),
    ("dssEnoch", "civic_crafts_origin", ["en_azazel_crafts"]),
    ("dssEnoch", "flood_cause", ["en_deluge", "en_raphael_sin"]),
    ("dssEnoch", "hybrid_moral_valence", ["en_giants"]),
    ("dssEnoch", "judge_of_gods", ["en_raphael_sin", "en_michael_bind"]),
    ("dssEnoch", "nephilim_post_flood", ["en_destroy_giants"]),
    ("dssEnoch", "origin_of_sin_jared_gap", ["en_hermon", "en_raphael_sin"]),
    ("dssEnoch", "restoration_framing", ["en_michael_bind", "en_destroy_giants"]),
    ("dssEnoch", "sage_initial_commission", ["en_hermon", "en_azazel_crafts"]),
    ("dssEnoch", "watcher_in_eden", ["en_hermon"]),
    ("dssEnoch", "watcher_labor_crisis_nature", ["en_hermon", "en_michael_bind"]),
    ("dssGiants", "gilgamesh_historical_era", ["bg_gilgamesh"]),
    ("dssGiants", "hybrid_moral_valence", ["bg_gilgamesh"]),
    ("dssJubilees", "flood_cause", ["jub_flood"]),
    ("mtDeut32_8", "deut32_8_territorial_council", ["mt_deut32_8"]),
    ("dssDeut32_8", "deut32_8_territorial_council", ["dt32_sons"]),
    ("dssDeut32_8", "judge_of_gods", ["ps82_council"]),
    ("genesis", "clothing_culture_trigger", ["gen_3_6"]),
    ("genesis", "creation_perfection", ["gen_1_31"]),
    ("genesis", "divine_beer_intoxication", ["gen_9_20"]),
    ("genesis", "eden_serpent_identity", ["gen_3_1"]),
    ("genesis", "flood_cause", ["gen_6_5"]),
    ("genesis", "flood_sender_and_rescuer", ["gen_6_5"]),
    ("genesis", "flood_vessel_construction", ["gen_6_5"]),
    ("genesis", "human_makers", ["gen_1_26", "gen_2_6"]),
    ("genesis", "human_mortality_origin", ["gen_3_6", "gen_3_22"]),
    ("genesis", "human_purpose", ["gen_1_26", "gen_2_15"]),
    ("genesis", "language_diversification_cause", ["gen_11_4"]),
    ("genesis", "origin_of_sin_jared_gap", ["gen_3_6", "gen_4_8"]),
    ("genesis", "post_flood_births", ["gen_9_1"]),
    ("numbers", "nephilim_post_flood", ["num_13_33"]),
    ("prophetsExilic", "restoration_framing", ["jer_23_5", "ezek_34_23"]),
    ("parablesEnoch", "watcher_in_eden", ["pe_gadreel"]),
    ("job", "satan_role_in_council", ["job_1_6"]),
    ("paulNT", "human_mortality_origin", ["paul_rom5"]),
    ("newTestament", "flood_cause", ["nt_2pet2"]),
    ("newTestament", "watcher_labor_crisis_nature", ["nt_2pet2", "nt_jude6"]),
    ("revelationNT", "eden_serpent_identity", ["rev_12_20"]),
    ("revelationNT", "satan_role_in_council", ["rev_12_20"]),
    ("deathOfGilgamesh", "post_flood_human_immortality", ["dg_oath"]),
    ("paulNT", "post_flood_human_immortality", ["paul_rom5"]),
]

# (source, motif, passages)
MOTIF_PASSAGES = [
    ("enkiAndNinmah", "made_from_earth", ["nm_clay"]),
    ("enkiAndNinmah", "made_to_work", ["nm_substitute", "nm_baskets"]),
    ("enkiAndNinhursag", "eaten_plant_curse", ["nh_ate", "nh_curse"]),
    ("enkiAndNinhursag", "rib_and_life", ["nh_ribs"]),
    ("enkiAndNinhursag", "water_from_ground", ["nh_water", "nh_pools"]),
    ("songOfTheHoe", "made_from_earth", ["sh_mould"]),
    ("enkiAndNinmah", "gods_forced_labor", ["nm_toil"]),
    ("ninurtaExploits", "gods_forced_labor", ["ne_corvee"]),
    ("atrahasis", "gods_forced_labor", ["at_load"]),
    ("rulersOfLagash", "kingship_from_the_gods", ["rl_flood"]),
    ("gilgameshNetherWorld", "lands_given_to_gods", ["gn_realms"]),
    ("adapaSumerian", "food_of_life_missed", ["as_warning", "as_refuses", "as_kept"]),
    ("adapa", "food_of_life_missed", ["ad_warning", "ad_refuses"]),
    ("sheepAndGrain", "naked_then_clothed", ["sg_before", "sg_given"]),
    ("eriduGenesis", "eastern_land", ["eg_dilmun"]),
    ("sumerianKingList", "kingship_from_the_gods", ["kl_first", "kl_second"]),
    ("sumerianKingList", "divine_human_offspring", ["kl_meskiaggasher"]),
    ("enlilAndNinlil", "council_of_gods", ["en_arrest"]),
    ("enkiWorldOrder", "lands_given_to_gods", ["wo_dilmun"]),
    ("deathOfGilgamesh", "divine_human_offspring", ["dg_hero", "dg_oath"]),
    ("enkiWorldOrder", "tigris_euphrates", ["wo_tigris", "wo_enbilulu"]),
    ("atrahasis", "made_from_earth", ["at_slain"]),
    ("atrahasis", "made_to_work", ["at_load"]),
    ("daniel", "council_of_gods", ["dan_watchers"]),
    ("daniel", "lands_given_to_gods", ["dan_princes"]),
    ("dssEnoch", "divine_human_offspring", ["en_giants"]),
    ("dssEnoch", "sent_below", ["en_michael_bind"]),
    ("dssGiants", "divine_human_offspring", ["bg_gilgamesh"]),
    ("dssJubilees", "lands_given_to_gods", ["jub_nations"]),
    ("dssJubilees", "sent_below", ["jub_bound"]),
    ("dssDeut32_8", "council_of_gods", ["ps82_council"]),
    ("dssDeut32_8", "lands_given_to_gods", ["dt32_sons"]),
    ("job", "council_of_gods", ["job_1_6"]),
    ("genesis", "divine_human_offspring", ["gen_6_1"]),
    ("genesis", "eastern_land", ["gen_2_6"]),
    ("genesis", "eaten_plant_curse", ["gen_3_6"]),
    ("genesis", "food_of_life_missed", ["gen_3_22"]),
    ("genesis", "made_from_earth", ["gen_2_6"]),
    ("genesis", "made_to_work", ["gen_2_15"]),
    ("genesis", "naked_then_clothed", ["gen_2_21", "gen_3_6"]),
    ("genesis", "rib_and_life", ["gen_2_21", "gen_3_6"]),
    ("genesis", "serpent_and_lost_life", ["gen_3_1", "gen_3_22"]),
    ("genesis", "tigris_euphrates", ["gen_2_10"]),
    ("genesis", "water_from_ground", ["gen_2_6"]),
    ("newTestament", "sent_below", ["nt_2pet2", "nt_jude6"]),
    ("revelationNT", "sent_below", ["rev_12_20"]),
    ("revelationNT", "serpent_and_lost_life", ["rev_12_20"]),
    ("gospelMatthewLuke", "divine_human_offspring", ["matt_luke_birth"]),
]

# (step, passages)
NODE_PASSAGES = [
    ("nammu", ["nm_substitute"]),
    ("ki", ["sh_separate"]),
    ("abzu", ["nm_engur", "nm_clay", "nh_water"]),
    ("enki", ["nm_substitute", "nm_engur"]),
    ("ninhursag", ["nm_substitute", "nm_clay", "nm_sister"]),
    ("watchers", ["nm_toil"]),
    ("dilmun", ["nh_city", "nh_no_quay", "nh_water", "nh_pools", "wo_dilmun"]),
    ("the_planting", ["nh_semen", "nh_plants"]),
    ("enki_sickness", ["nh_destiny", "nh_ate", "nh_curse", "nh_ribs"]),
    ("eight_deities", ["nh_births", "nh_ribs", "nh_offices"]),
    ("terraforming_infra", ["nm_toil", "ne_corvee"]),
    ("labor_breaking_point", ["nm_substitute"]),
    ("humans", ["nm_clay", "nm_baskets", "sh_mould", "eg_made"]),
    ("human_noise_culls", ["at_noise", "at_drought", "at_famine"]),
    ("world_restart", ["as_flood", "as_anuna", "as_seed", "as_animals", "as_canals"]),
    ("post_flood_population_caps", ["at_limits"]),
    ("impaired_prototypes", ["nm_beer", "nm_first_impaired", "nm_umul", "nm_umul_bread"]),
    ("assembly_rule_of_law", ["en_refuses", "en_suen", "en_arrest", "en_river", "en_ninazu", "en_enbilulu", "en_king"]),
    ("sheep_and_grain", ["sg_no_grain", "sg_before", "sg_given", "sg_sent", "sg_plough", "sg_stores"]),
    ("realms_divided", ["gn_realms", "gn_sail"]),
    ("grain_to_sumer", ["gs_grass", "gs_fetch", "gs_command", "gs_utu"]),
    ("post_flood_famine", ["rl_flood", "rl_youth", "rl_famine", "rl_tools", "as_canals"]),
    ("antediluvian_cities", ["eg_cities", "kl_first"]),
    ("flood_warning", ["eg_wall", "at_noise", "at_wall"]),
    ("the_flood", ["eg_storm", "eg_dilmun", "at_hungry"]),
    ("post_flood_kingship", ["kl_second"]),
    ("adapa_obedience_mortality", ["as_flood", "as_kish", "as_guide", "as_fishing", "as_wind", "as_warning", "as_refuses", "as_kept", "as_mended"]),
    ("me_transfer", ["ie_drinking", "ie_crafts"]),
    ("world_order_allotment", ["wo_sumer", "wo_meluha", "wo_dilmun", "wo_elam", "wo_martu", "wo_tigris", "wo_enbilulu"]),
    ("speech_diversification", ["em_speech"]),
    ("gilgamesh_death", ["dg_reached", "dg_kingship", "dg_oath", "dg_governor"]),
    ("divine_human_hybrids", ["kl_meskiaggasher", "dg_hero", "dg_oath"]),
    ("gilgamesh", ["kl_gilgamesh", "dg_hero", "dg_oath"]),
]

# Claims each step is told on, as source/question. If one of them is rejected, the step falls out of the story,
# and so does every step that needs it (v_fallen_steps).
CLAIMS_NEEDED = [
    ("nammu", ["enkiAndNinmah/first_gods_parent"]),
    ("assembly_rule_of_law", ["enlilAndNinlil/judge_of_gods"]),
    ("dilmun", ["enkiAndNinhursag/dilmun_patron_ruler", "enkiWorldOrder/dilmun_patron_ruler"]),
    ("great_oxidation", ["geologicPreOxidation/pre_goe_aerobic_flora"]),
    ("labor_breaking_point", ["enkiAndNinmah/watcher_labor_crisis_nature"]),
    ("humans", ["enkiAndNinmah/human_creation_mechanism", "songOfTheHoe/human_creation_mechanism", "eriduGenesis/human_makers", "enkiAndNinmah/human_makers", "songOfTheHoe/human_makers", "enkiAndNinmah/human_purpose", "enkiAndNinmah/human_labor_start"]),
    ("impaired_prototypes", ["enkiAndNinmah/creation_perfection", "enkiAndNinmah/divine_beer_intoxication", "enkiAndNinmah/bread_origin", "enkiAndNinmah/beer_origin"]),
    ("grain_to_sumer", ["grainToSumer/farming_and_weaving_origin"]),
    ("sheep_and_grain", ["sheepAndGrain/bread_origin", "sheepAndGrain/farming_and_weaving_origin"]),
    ("apkallu_sages", ["apkalluTexts/sage_initial_commission"]),
    ("human_noise_culls", ["atrahasis/flood_cause"]),
    ("flood_warning", ["eriduGenesis/flood_sender_and_rescuer", "eriduGenesis/flood_decree_authority", "arkTablet/flood_vessel_construction"]),
    ("the_flood", ["eriduGenesis/flood_survivor_residence"]),
    ("post_flood_population_caps", ["atrahasis/post_flood_births"]),
    ("adapa_obedience_mortality", ["adapaSumerian/adapa_era"]),
    ("me_transfer", ["inannaAndEnki/civic_crafts_origin"]),
    ("speech_diversification", ["enmerkar/language_diversification_cause"]),
    ("gilgamesh_sb_rejuvenation", ["sumerianKingList/gilgamesh_historical_era"]),
    ("gilgamesh_death", ["deathOfGilgamesh/human_mortality_origin", "deathOfGilgamesh/hybrid_moral_valence", "deathOfGilgamesh/post_flood_human_immortality"]),
    ("israelite_monarchy_council", ["dssDeut32_8/deut32_8_territorial_council"]),
    ("hellenistic_qumran_horizon", ["dssEnoch/watcher_in_eden"]),
    ("late_second_temple", ["parablesEnoch/watcher_in_eden"]),
    ("roman_watcher_reception", ["newTestament/watcher_labor_crisis_nature", "paulNT/human_mortality_origin", "revelationNT/eden_serpent_identity"]),
]

# Dependencies that only put a step later than another: (step, the step it comes after, how we know, passage, note).
# They go in the same table as DEPENDENCIES, marked 'after'. Steps have no number, so any two neighbours in the story must be
# linked in one list or the other; the build fails if two steps could be swapped. 'source' needs a passage, 'date' needs both
# steps dated, and 'inference' is our own placement.
AFTER = [
    ("human_noise_culls", "apkallu_sages", "inference", None, "The sages serve from the first king on; the noise builds up over the reigns that follow."),
    ("world_order_allotment", "adapa_obedience_mortality", "inference", None, "Adapa's story opens while Kish leads. No text orders it against Enki sharing out the offices."),
    ("ugarit_council", "hammurabi_delegation", "inference", None, "Placed by the age of the tablets: ~1755 BCE, then ~1400-1200 BCE."),
    ("abzu", "ki", "inference", None, "Heaven and earth are parted first; the Abzu lies under the earth."),
    ("ninhursag", "enki", "inference", None, "Both are Nammu's children. No text says who is older."),
    ("realms_divided", "ninhursag", "inference", None, "The senior gods are born before they share out the world."),
    ("watchers", "realms_divided", "inference", None, "The senior gods hold their realms before the younger gods work under them."),
    ("assembly_rule_of_law", "watchers", "inference", None, "The fifty great gods have been born by the time they arrest Enlil."),
    ("homo_record", "impaired_prototypes", "inference", None, "The feast is for the first humans made; the human lines spread afterwards."),
    ("kalambo_falls", "homo_record", "date", None, "About 2.8 million years ago, then about 476,000."),
    ("early_symbolic_art", "kalambo_falls", "date", None, "About 476,000 years ago, then about 73,000."),
    ("human_dispersal", "early_symbolic_art", "date", None, "About 73,000 years ago, then about 60,000."),
    ("grain_to_sumer", "human_dispersal", "inference", None, "No text dates the coming of grain. People are taken to have reached Sumer before it did."),
    ("merneptah_israel", "ugarit_council", "inference", None, "Placed by the age of the tablets: ~1400-1200 BCE, then the stele of ~1208 BCE."),
    ("dilmun", "assembly_rule_of_law", "source", "nh_nanna", "Nanna, conceived here, already has a temple when Dilmun gets its water."),
    ("eight_deities", "assembly_rule_of_law", "source", "nh_ninazu", "Ninazu, conceived here, is promised a wife when the eight deities are born."),
    ("grain_to_sumer", "assembly_rule_of_law", "source", "gs_fetch", "Ninazu, conceived here, wants to fetch the barley."),
    ("world_order_allotment", "assembly_rule_of_law", "source", "wo_enbilulu", "Enbilulu, conceived here, is put over the Tigris and Euphrates."),
    ("grain_to_sumer", "humans", "source", "gs_grass", "People already exist and eat grass."),
    ("the_flood", "antediluvian_cities", "source", "kl_first", "The five cities rule, then the Flood sweeps over."),
    ("post_flood_population_caps", "world_restart", "inference", None, "People are brought back first, then their births are limited. No text we hold has both."),
    ("post_flood_famine", "post_flood_population_caps", "inference", None, "The limits end the Flood story itself; the famine is in the years that follow."),
    ("me_transfer", "world_order_allotment", "inference", "wo_inana", "Inanna has no functions yet. That the me then supply them is our reading."),
    ("divine_human_hybrids", "me_transfer", "inference", "ie_kingship", "Kingship is among the me brought to Uruk, so this comes before Uruk's first king."),
    ("speech_diversification", "divine_human_hybrids", "source", "kl_uruk_order", "Enmerkar is the son of Meskiaggasher."),
    ("gilgamesh", "speech_diversification", "source", "kl_uruk_order", "Enmerkar rules Uruk before Gilgamesh."),
    ("hammurabi_delegation", "gilgamesh_death", "inference", None, "Gilgamesh belongs to Uruk's first dynasty, long before Hammurabi (~1755 BCE)."),
]

# What our statement says that the passage does not. Fixing the statement means deleting its line here.
CLAIM_GAPS = [
    ("songOfTheHoe", "human_creation_mechanism",
     "Filed under 'planted in the womb', but this poem has a brick mould and people breaking through the soil, with no womb."),
    ("songOfTheHoe", "human_makers", "Filed under 'the gods make humans together', but here Enlil acts alone; Ninmena then starts human reproduction."),
    ("enmerkar", "language_diversification_cause",
     "Here Enki 'shall change the speech' so that mankind's speech 'is truly one': a future joining of languages, not the cause of many."),
]
MOTIF_GAPS = [
]
NODE_GAPS = [
    ("apkallu_sages", "We hold only quotations of the Erra Epic and the sage lists in reference works, not a full edition."),
    ("hammurabi_delegation", "We do not hold the text of the Code; this rests on published editions."),
    ("ugarit_council", "We do not hold the text of the Baal Cycle; this rests on published editions."),
    ("merneptah_israel", "We do not hold the text of the stele; this rests on published editions."),
    ("exilic_yehud_transition", "The dates and the shaping of Genesis rest on modern history books; no quote is attached."),
    ("humans", "'Like plants' is our comparison."),
]


def key_rows() -> list[tuple[str, str]]:
    """Every row that carries a permanent number, as (kind, name); see keys.py."""
    return [("O", n[0]) for n in NODES] + [("S", s[0]) for s in SOURCES] + [("C", f"{c[0]}/{c[1]}") for c in SOURCE_CLAIMS]


def seed_db(db_path: Path = DB_PATH) -> None:
    nums = keys.with_new(keys.read_keys(), key_rows())
    if db_path.exists():
        db_path.unlink()

    conn = sqlite3.connect(db_path)
    try:
        conn.execute("PRAGMA foreign_keys = ON;")
        conn.executescript(SCHEMA_PATH.read_text(encoding="utf-8"))
        conn.execute("PRAGMA foreign_keys = ON;")
        with conn:
            conn.executemany("INSERT INTO sources (id, label, stratum, num) VALUES (?, ?, ?, ?)",
                             [(*s, nums["S", s[0]]) for s in SOURCES])
            conn.executemany("INSERT INTO nodes (id, name, layer, kind, summary, num) VALUES (?, ?, ?, ?, ?, ?)",
                             [(*n, nums["O", n[0]]) for n in NODES])
            conn.executemany("INSERT INTO phases (first_node_id, label) VALUES (?, ?)", PHASES)
            conn.executemany(
                "INSERT INTO dependencies (node_id, depends_on_id, source_id, note, basis) VALUES (?, ?, ?, ?, ?)",
                [(*row[:4], "inference" if row[4:] == ("inference",) else "source") for row in DEPENDENCIES])
            conn.executemany(
                "INSERT INTO unattributed_sites (id, name, place, what, years_ago, node_id) VALUES (?, ?, ?, ?, ?, ?)",
                UNATTRIBUTED_SITES,
            )
            conn.executemany("INSERT INTO node_dates (node_id, years_ago) VALUES (?, ?)", NODE_DATES)
            conn.executemany("INSERT INTO facts (id, description) VALUES (?, ?)", FACTS)
            conn.executemany("INSERT INTO workforce_facts (fact_id) VALUES (?)", [(f,) for f in WORKFORCE_FACTS])
            conn.executemany("INSERT INTO node_provides (node_id, fact_id) VALUES (?, ?)", NODE_PROVIDES)
            conn.executemany("INSERT INTO node_requires (node_id, fact_id) VALUES (?, ?)", NODE_REQUIRES)
            conn.executemany("INSERT INTO figures (id, role, node_id) VALUES (?, ?, ?)", FIGURES)
            conn.executemany(
                "INSERT INTO figure_names (figure_id, name, source_id, link, checked) VALUES (?, ?, ?, ?, ?)", FIGURE_NAMES
            )
            conn.executemany(
                "INSERT INTO topics (id, description, figure_id, reading) VALUES (?, ?, ?, ?)",
                [(tid, desc, TOPIC_FIGURES.get(tid), TOPIC_READINGS.get(tid)) for tid, desc in TOPICS],
            )
            conn.executemany(
                "INSERT INTO source_claims (source_id, topic_id, value, node_id, epistemic_status, statement, num) VALUES (?, ?, ?, ?, ?, ?, ?)",
                [(*c, nums["C", f"{c[0]}/{c[1]}"]) for c in SOURCE_CLAIMS],
            )
            conn.executemany("INSERT INTO origin_topics (thing, topic_id) VALUES (?, ?)", ORIGIN_TOPICS)
            conn.executemany("INSERT INTO tracked_nouns (term, fact_id) VALUES (?, ?)", TRACKED_NOUNS)
            conn.executemany(
                "INSERT INTO set_aside (id, name, search_term, reason, decided_by, decided_on) VALUES (?, ?, ?, ?, ?, ?)", SET_ASIDE
            )
            conn.executemany(
                "INSERT INTO cleared_conflicts (id, node_id, evidence, reason, decided_by, decided_on) VALUES (?, ?, ?, ?, ?, ?)",
                CLEARED_CONFLICTS,
            )
            conn.executemany(
                "INSERT INTO node_inferences (node_id, kind, statement, fact_id, topic_id, answer) VALUES (?, ?, ?, ?, ?, ?)",
                [(*row, *INFERENCE_ANSWERS.get((row[0], row[1]), (None, None))) for row in NODE_INFERENCES],
            )
            conn.executemany("INSERT INTO motifs (id, description) VALUES (?, ?)", MOTIFS)
            conn.executemany(
                "INSERT INTO source_motifs (source_id, motif_id, detail, checked) VALUES (?, ?, ?, ?)", SOURCE_MOTIFS
            )
            conn.executemany(
                "INSERT INTO source_texts (source_id, translator, url, local_file, read_on) VALUES (?, ?, ?, ?, ?)", SOURCE_TEXTS
            )
            conn.executemany("INSERT INTO passages (id, source_id, segment, lines, quote) VALUES (?, ?, ?, ?, ?)", PASSAGES)
            conn.executemany("INSERT INTO claim_passages (source_id, topic_id, passage_id) VALUES (?, ?, ?)",
                             [(s, t, p) for s, t, ps in CLAIM_PASSAGES for p in ps])
            conn.executemany("INSERT INTO motif_passages (source_id, motif_id, passage_id) VALUES (?, ?, ?)",
                             [(s, m, p) for s, m, ps in MOTIF_PASSAGES for p in ps])
            conn.executemany("INSERT INTO node_passages (node_id, passage_id) VALUES (?, ?)",
                             [(n, p) for n, ps in NODE_PASSAGES for p in ps])
            conn.executemany("UPDATE dependencies SET passage_id = ? WHERE node_id = ? AND depends_on_id = ?",
                             [(row[4], row[0], row[1]) for row in DEPENDENCIES if len(row) > 4 and row[4] != "inference"])
            conn.executemany(
                "INSERT INTO dependencies (node_id, claim_num, note) VALUES (?, ?, 'The step is told on this claim.')",
                [(n, nums["C", c]) for n, cs in CLAIMS_NEEDED for c in cs])
            conn.executemany(
                "INSERT INTO dependencies (node_id, depends_on_id, kind, basis, passage_id, source_id, note) "
                "VALUES (?1, ?2, 'after', ?3, ?4, (SELECT source_id FROM passages WHERE id = ?4), ?5)", AFTER)
            conn.executemany("INSERT INTO claim_gaps (source_id, topic_id, gap) VALUES (?, ?, ?)", CLAIM_GAPS)
            conn.executemany("INSERT INTO motif_gaps (source_id, motif_id, gap) VALUES (?, ?, ?)", MOTIF_GAPS)
            conn.executemany("INSERT INTO node_gaps (node_id, gap) VALUES (?, ?)", NODE_GAPS)
    finally:
        conn.close()


def ensure_fresh_db(db_path: Path = DB_PATH) -> None:
    if not db_path.exists():
        seed_db(db_path)
        return
    db_mtime = db_path.stat().st_mtime
    if SCHEMA_PATH.stat().st_mtime > db_mtime or Path(__file__).stat().st_mtime > db_mtime or (
            keys.KEYS_PATH.exists() and keys.KEYS_PATH.stat().st_mtime > db_mtime):
        seed_db(db_path)


if __name__ == "__main__":
    seed_db()
    print(f"Seeded {DB_PATH} ({len(NODES)} steps).")
