# The Origin (SQLite Dependency Tree)

Walked directly from [solaris.db](solaris.db) (`54` nodes, `203` direct FK dependencies, `1097` transitive links, `65` Hasse edges).

```sh
./runDb        # verify FK constraints/views & rebuild origins.md / origins_plain.md
./viewDb tree  # print walked dependency tree & audit
./askDb ...    # query `depends_on`, `is_human`, `root`, `active`
```

```text
└─ O1 [tradition] Nammu (Primeval Liquid Ocean under Oxygen-Free Air) (`nammu`)
   ├─ O2 [tradition] Ki (Dry Anoxic Earth Separated from Sky An) (`ki`)
   ├─ O3 [tradition] Abzu / Engur (Anoxic Freshwater Subterranean Deep) (`abzu`)
   │  └─ O4 [tradition] Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu) (`enki`)
   │     ├─ O6 [tradition] Heaven, Earth & the Nether World Divided (`realms_divided`)
   │     │     ↳ [also requires: Ki (Dry Anoxic Earth Separated from Sky An)]
   │     │  └─ O8 [tradition] Divine Assembly Arrest & Expulsion of Enlil (Nippur) (`assembly_rule_of_law`)
   │     │        ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │     │     └─ O44 [tradition] Levantine Four-Tier Divine Council (Ugarit, KTU 1.4 VI 46) (`ugarit_council`)
   │     │           ↳ [also requires: Junior Gods / dingir tur-tur (later Watchers)]
   │     ├─ O7 [tradition] Junior Gods / dingir tur-tur (later Watchers) (`watchers`)
   │     │     ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │     └─ O9 [tradition] Dilmun (Pre-GOE Irrigated Surface Sanctuary & Nursery Testbed) (`dilmun`)
   │           ↳ [also requires: Ki (Dry Anoxic Earth Separated from Sky An)]
   │        └─ O10 [tradition] The Planting in Watered Dilmun Ground (`the_planting`)
   │              ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │           └─ O11 [observation] Oxygenic Photosynthesis Producing O2 (`plants_cyanobacteria`)
   │              └─ O12 [observation] Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun) (`great_oxidation`)
   │                 ├─ O13 [tradition] Enki Cursed & Poisoned by Unfamiliar Flora / Oxidation (`enki_sickness`)
   │                 │  └─ O14 [tradition] Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag (`eight_deities`)
   │                 │     └─ O15 [inference] Long Terraforming Pause (Model Inference) (`terraforming_pause`)
   │                 │           ↳ [also requires: Junior Gods / dingir tur-tur (later Watchers)]
   │                 │        └─ O16 [tradition] Watcher Canal Labor & Silt Hauling (Harali) (`terraforming_infra`)
   │                 │           └─ O17 [tradition] Oxidative Canal Labor Breaking Point & Appeal via Nammu (`labor_breaking_point`)
   │                 │              └─ O18 [tradition] First Humans (Oxygen-Adapted Clay Workers Planted in the Womb) (`humans`)
   │                 │                 ├─ O19 [tradition] Banquet Impaired Prototypes & Umul (Enki & Ninmah) (`impaired_prototypes`)
   │                 │                 └─ O20 [observation] Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud) (`homo_record`)
   │                 │                    ├─ O22 [observation] First Known Drawings & Figure Paintings (Blombos, Sulawesi) (`early_symbolic_art`)
   │                 │                    ├─ O23 [observation] Homo sapiens Spread Out of Africa to Australia & the Americas (`human_dispersal`)
   │                 │                    └─ O24 [tradition] Grain Locked in the Mountain, then Sought for Sumer (`grain_to_sumer`)
   │                 │                          ↳ [also requires: Heaven, Earth & the Nether World Divided]
   │                 │                       └─ O25 [tradition] Civilization: Sheep & Grain Brought Down from the Holy Mound (`sheep_and_grain`)
   │                 │                          └─ O26 [tradition] Kingship Lowered & Five Antediluvian Cities Founded (`antediluvian_cities`)
   │                 │                             ├─ O27 [tradition] Seven Antediluvian Apkallu Sages Banished to the Apsu (Erra & Bit Meseri) (`apkallu_sages`)
   │                 │                             └─ O28 [tradition] Human Overpopulation, Noise & the Failed Culls (`human_noise_culls`)
   │                 │                                └─ O29 [tradition] Assembly Flood Decree & Enki's Wall-Warning to Ziusudra (`flood_warning`)
   │                 │                                   └─ O30 [tradition] Seven-Day Flood & Ziusudra Admitted to Immortal Dilmun (`the_flood`)
   │                 │                                      ├─ O31 [tradition] The World Starts Again After the Flood (`world_restart`)
   │                 │                                      │  └─ O33 [tradition] Post-Flood Famine & the Return of Farming (`post_flood_famine`)
   │                 │                                      │     └─ O34 [tradition] Post-Flood Kingship Restored & Uneven Lifespan Decline (`post_flood_kingship`)
   │                 │                                      │        ├─ O35 [tradition] Adapa Refuses An's Bread & Water by Obeying Enki (Sumerian Adapa, Old Babylonian copies) (`adapa_obedience_mortality`)
   │                 │                                      │        ├─ O36 [tradition] Enki's Allotment of Lands, Rivers & Crafts (`world_order_allotment`)
   │                 │                                      │        ├─ O37 [tradition] Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk (`me_transfer`)
   │                 │                                      │        │  └─ O43 [history] Layered Royal & Legal Delegation (Code of Hammurabi, ~1755 BCE) (`hammurabi_delegation`)
   │                 │                                      │        │     ├─ O56 [tradition] Abraham Called from Ur to Canaan & Covenant with the God of Abraham (Gen 11:31–17:19) (`abraham`)
   │                 │                                      │        │     └─ O45 [history] Earliest Extrabiblical Attestation of Israel (Merneptah Stele, ~1208 BCE) (`merneptah_israel`)
   │                 │                                      │        │        └─ O46 [history] Iron Age Israelite Monarchy & Pre-Exilic Divine Council (Tel Dan, 4QDeut^j, Ps 82) (`israelite_monarchy_council`)
   │                 │                                      │        │              ↳ [also requires: Levantine Four-Tier Divine Council (Ugarit, KTU 1.4 VI 46)]
   │                 │                                      │        │           └─ O52 [tradition] First Temple of Solomon in Jerusalem (1 Kings 6–8; 2 Kings 25:9) (`solomon_first_temple`)
   │                 │                                      │        │              └─ O53 [history] Neo-Babylonian Empire: Nebuchadnezzar II & Judah's Rebellions (597–586 BCE) (`nebuchadnezzar_judah_rebellions`)
   │                 │                                      │        │                 └─ O47 [history] Babylonian Exile & Persian Yehud Synthesis (Genesis 1–50, ~6th–5th c. BCE) (`exilic_yehud_transition`)
   │                 │                                      │        │                    └─ O48 [history] Hellenistic / Qumran Apocalyptic Horizon (Post-Alexander, ~3rd–1st c. BCE) (`hellenistic_qumran_horizon`)
   │                 │                                      │        │                          ↳ [also requires: Seven Antediluvian Apkallu Sages Banished to the Apsu (Erra & Bit Meseri)]
   │                 │                                      │        │                       └─ O50 [history] Birth of Jesus of Nazareth (~4 BCE) (`jesus`)
   │                 │                                      │        │                             ↳ [also requires: Divine-Human Offspring (Meskiaggasher, Son of Utu)]
   │                 │                                      │        │                          └─ O54 [history] Death of Jesus of Nazareth (~30 CE; Tacitus Annals 15.44, 1 Cor 15:3) (`jesus_death`)
   │                 │                                      │        │                             └─ O55 [history] Witnesses Report Seeing Jesus after His Death (1 Cor 15:5–8) (`jesus_appearances`)
   │                 │                                      │        ├─ O38 [tradition] Divine-Human Offspring (Meskiaggasher, Son of Utu) (`divine_human_hybrids`)
   │                 │                                      │        │  └─ O40 [tradition] Gilgamesh (Post-Flood King of Uruk, Son of Ninsumun) (`gilgamesh`)
   │                 │                                      │        │     └─ O41 [tradition] Standard Babylonian Gilgamesh & Lost Rejuvenation Plant (K 3375) (`gilgamesh_sb_rejuvenation`)
   │                 │                                      │        │           ↳ [also requires: Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk]
   │                 │                                      │        │        └─ O42 [tradition] Death of Gilgamesh & His Judgeship in the Underworld (`gilgamesh_death`)
   │                 │                                      │        └─ O39 [tradition] Enki and the Languages of Mankind (Incantation of Nudimmud) (`speech_diversification`)
   │                 │                                      └─ O32 [tradition] Permanent Post-Flood Reproductive & Mortality Caps (`post_flood_population_caps`)
   │                 └─ O21 [observation] Joined Timber at Kalambo Falls (~476 ka, Builder Unknown) (`kalambo_falls`)
   └─ O5 [tradition] Ninhursag & Senior Birth-Goddesses (`ninhursag`)
```

- **Roots:** `nammu`
- **Cycles:** `0`
- **Human classification (`v_is_human`):** `TRUE`: `humans`, `homo_record`, `gilgamesh`, `abraham`, `jesus` | `FALSE`: `nammu`, `ki`, `abzu`, `enki`, `ninhursag`, `realms_divided`, `watchers`, `assembly_rule_of_law`, `dilmun`, `the_planting`, `plants_cyanobacteria`, `great_oxidation`, `enki_sickness`, `eight_deities`, `terraforming_pause`, `terraforming_infra`, `labor_breaking_point`, `impaired_prototypes`, `kalambo_falls`, `early_symbolic_art`, `human_dispersal`, `grain_to_sumer`, `sheep_and_grain`, `antediluvian_cities`, `apkallu_sages`, `human_noise_culls`, `flood_warning`, `the_flood`, `world_restart`, `post_flood_population_caps`, `post_flood_famine`, `post_flood_kingship`, `adapa_obedience_mortality`, `world_order_allotment`, `me_transfer`, `divine_human_hybrids`, `speech_diversification`, `gilgamesh_sb_rejuvenation`, `gilgamesh_death`, `hammurabi_delegation`, `ugarit_council`, `merneptah_israel`, `israelite_monarchy_council`, `solomon_first_temple`, `nebuchadnezzar_judah_rebellions`, `exilic_yehud_transition`, `hellenistic_qumran_horizon`, `jesus_death`, `jesus_appearances`
