# The Origin (SQLite Dependency Tree)

Walked directly from [solaris.db](solaris.db) (`49` nodes, `133` direct FK dependencies, `854` transitive links, `58` Hasse edges).

```sh
./runDb        # verify FK constraints/views & rebuild origins.md / origins_plain.md
./viewDb tree  # print walked dependency tree & audit
./askDb ...    # query `depends_on`, `is_human`, `root`, `active`
```

```text
└─ [tradition] Nammu (Primeval Liquid Ocean under Oxygen-Free Air) (`nammu`)
   ├─ [tradition] Ki (Dry Anoxic Earth Separated from Sky An) (`ki`)
   ├─ [tradition] Abzu / Engur (Anoxic Freshwater Subterranean Deep) (`abzu`)
   │  └─ [tradition] Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu) (`enki`)
   │     ├─ [tradition] Heaven, Earth & the Nether World Divided (`realms_divided`)
   │     │     ↳ [also requires: Ki (Dry Anoxic Earth Separated from Sky An)]
   │     │  └─ [tradition] Divine Assembly Arrest & Expulsion of Enlil (Nippur) (`assembly_rule_of_law`)
   │     │        ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │     │     └─ [tradition] Levantine Four-Tier Divine Council (Ugarit, KTU 1.4 VI 46) (`ugarit_council`)
   │     ├─ [tradition] Junior Gods / dingir tur-tur (later Watchers) (`watchers`)
   │     │     ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │     └─ [tradition] Dilmun (Pre-GOE Irrigated Surface Sanctuary & Nursery Testbed) (`dilmun`)
   │           ↳ [also requires: Ki (Dry Anoxic Earth Separated from Sky An)]
   │        └─ [tradition] The Planting in Watered Dilmun Ground (`the_planting`)
   │              ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │           └─ [observation] Oxygenic Photosynthesis Producing O2 (`plants_cyanobacteria`)
   │              └─ [observation] Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun) (`great_oxidation`)
   │                 ├─ [tradition] Enki Cursed & Poisoned by Unfamiliar Flora / Oxidation (`enki_sickness`)
   │                 │  └─ [tradition] Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag (`eight_deities`)
   │                 │     └─ [inference] Long Terraforming Pause (Model Inference) (`terraforming_pause`)
   │                 │        └─ [tradition] Watcher Canal Labor & Silt Hauling (Harali) (`terraforming_infra`)
   │                 │              ↳ [also requires: Junior Gods / dingir tur-tur (later Watchers)]
   │                 │           └─ [tradition] Oxidative Canal Labor Breaking Point & Appeal via Nammu (`labor_breaking_point`)
   │                 │              └─ [tradition] First Humans (Oxygen-Adapted Clay Workers Planted in the Womb) (`humans`)
   │                 │                 ├─ [tradition] Banquet Impaired Prototypes & Umul (Enki & Ninmah) (`impaired_prototypes`)
   │                 │                 └─ [observation] Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud) (`homo_record`)
   │                 │                    ├─ [observation] First Known Drawings & Figure Paintings (Blombos, Sulawesi) (`early_symbolic_art`)
   │                 │                    ├─ [observation] Homo sapiens Spread Out of Africa to Australia & the Americas (`human_dispersal`)
   │                 │                    └─ [tradition] Grain Locked in the Mountain, then Sought for Sumer (`grain_to_sumer`)
   │                 │                          ↳ [also requires: Heaven, Earth & the Nether World Divided]
   │                 │                       └─ [tradition] Civilization: Sheep & Grain Brought Down from the Holy Mound (`sheep_and_grain`)
   │                 │                          └─ [tradition] Kingship Lowered & Five Antediluvian Cities Founded (`antediluvian_cities`)
   │                 │                             ├─ [tradition] Seven Antediluvian Apkallu Sages Banished to the Apsu (Erra & Bit Meseri) (`apkallu_sages`)
   │                 │                             └─ [tradition] Human Overpopulation, Noise & the Failed Culls (`human_noise_culls`)
   │                 │                                └─ [tradition] Assembly Flood Decree & Enki's Wall-Warning to Ziusudra (`flood_warning`)
   │                 │                                   └─ [tradition] Seven-Day Flood & Ziusudra Admitted to Immortal Dilmun (`the_flood`)
   │                 │                                      ├─ [tradition] Permanent Post-Flood Reproductive & Mortality Caps (`post_flood_population_caps`)
   │                 │                                      └─ [tradition] Post-Flood Famine & the Return of Farming (`post_flood_famine`)
   │                 │                                         └─ [tradition] Post-Flood Kingship Restored & Uneven Lifespan Decline (`post_flood_kingship`)
   │                 │                                            ├─ [tradition] Adapa Refuses Bread & Water of Life by Obeying Enki (EA 356, ~1350 BCE) (`adapa_obedience_mortality`)
   │                 │                                            ├─ [tradition] Enki's Allotment of Lands, Rivers & Crafts (`world_order_allotment`)
   │                 │                                            ├─ [tradition] Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk (`me_transfer`)
   │                 │                                            │  └─ [history] Layered Royal & Legal Delegation (Code of Hammurabi, ~1755 BCE) (`hammurabi_delegation`)
   │                 │                                            │     └─ [history] Earliest Extrabiblical Attestation of Israel (Merneptah Stele, ~1208 BCE) (`merneptah_israel`)
   │                 │                                            │        └─ [history] Iron Age Israelite Monarchy & Pre-Exilic Divine Council (Tel Dan, 4QDeut^j, Ps 82) (`israelite_monarchy_council`)
   │                 │                                            │              ↳ [also requires: Levantine Four-Tier Divine Council (Ugarit, KTU 1.4 VI 46)]
   │                 │                                            │           └─ [history] Babylonian Exile & Persian Yehud Synthesis (Genesis 1–50, ~6th–5th c. BCE) (`exilic_yehud_transition`)
   │                 │                                            │              └─ [history] Hellenistic / Qumran Apocalyptic Horizon (Post-Alexander, ~3rd–1st c. BCE) (`hellenistic_qumran_horizon`)
   │                 │                                            │                    ↳ [also requires: Seven Antediluvian Apkallu Sages Banished to the Apsu (Erra & Bit Meseri)]
   │                 │                                            │                 └─ [history] Late Second Temple Jewish Apocalyptic (Parables of Enoch, ~1st c. BCE–1st c. CE) (`late_second_temple`)
   │                 │                                            │                    └─ [history] Early Christian Reception (Paul, Jude, 2 Peter, Revelation, ~50–120 CE) (`roman_watcher_reception`)
   │                 │                                            ├─ [tradition] Divine-Human Offspring (Meskiaggasher, Son of Utu; Gilgamesh, Son of Ninsumun) (`divine_human_hybrids`)
   │                 │                                            │  └─ [tradition] Gilgamesh (Post-Flood King of Uruk, Son of Ninsumun) (`gilgamesh`)
   │                 │                                            │     └─ [tradition] Standard Babylonian Gilgamesh & Lost Rejuvenation Plant (K 3375) (`gilgamesh_sb_rejuvenation`)
   │                 │                                            │           ↳ [also requires: Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk]
   │                 │                                            │        └─ [tradition] Death of Gilgamesh & His Judgeship in the Underworld (`gilgamesh_death`)
   │                 │                                            └─ [tradition] Enki's Alteration of Human Speech (Incantation of Nudimmud) (`speech_diversification`)
   │                 └─ [observation] Joined Timber at Kalambo Falls (~476 ka, Builder Unknown) (`kalambo_falls`)
   └─ [tradition] Ninhursag & Senior Birth-Goddesses (`ninhursag`)
```

- **Roots:** `nammu`
- **Cycles:** `0`
- **Human classification (`v_is_human`):** `TRUE`: `humans`, `homo_record`, `gilgamesh` | `FALSE`: `nammu`, `ki`, `abzu`, `enki`, `ninhursag`, `realms_divided`, `watchers`, `assembly_rule_of_law`, `dilmun`, `the_planting`, `plants_cyanobacteria`, `great_oxidation`, `enki_sickness`, `eight_deities`, `terraforming_pause`, `terraforming_infra`, `labor_breaking_point`, `impaired_prototypes`, `kalambo_falls`, `early_symbolic_art`, `human_dispersal`, `grain_to_sumer`, `sheep_and_grain`, `antediluvian_cities`, `apkallu_sages`, `human_noise_culls`, `flood_warning`, `the_flood`, `post_flood_population_caps`, `post_flood_famine`, `post_flood_kingship`, `adapa_obedience_mortality`, `world_order_allotment`, `me_transfer`, `divine_human_hybrids`, `speech_diversification`, `gilgamesh_sb_rejuvenation`, `gilgamesh_death`, `hammurabi_delegation`, `ugarit_council`, `merneptah_israel`, `israelite_monarchy_council`, `exilic_yehud_transition`, `hellenistic_qumran_horizon`, `late_second_temple`, `roman_watcher_reception`
