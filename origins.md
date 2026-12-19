# The Origin (SQLite Dependency Tree)

Walked directly from [solaris.db](solaris.db) (`23` nodes, `52` direct FK dependencies, `239` transitive links, `26` Hasse edges).

```sh
./runDb        # verify FK constraints/views & rebuild origins.md / origins_plain.md
./viewDb tree  # print walked dependency tree & audit
./askDb ...    # query `depends_on`, `is_human`, `assumed_start_stratum`, `active`
```

```text
└─ [tradition] Nammu (Primeval Liquid Ocean under Oxygen-Free Air) (`nammu`)
   ├─ [tradition] Ki (Dry Anoxic Earth Separated from Sky An) (`ki`)
   ├─ [tradition] Abzu / Engur (Anoxic Freshwater Subterranean Deep) (`abzu`)
   │  └─ [tradition] Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu) (`enki`)
   │     ├─ [tradition] Junior Gods / dingir tur-tur (later Watchers) (`watchers`)
   │     │     ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │     └─ [tradition] Dilmun (Pre-GOE Irrigated Surface Sanctuary & Nursery Testbed) (`dilmun`)
   │           ↳ [also requires: Ki (Dry Anoxic Earth Separated from Sky An)]
   │        └─ [tradition] The Planting in Watered Dilmun Ground (`the_planting`)
   │              ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
   │           └─ [observation] Oxygenic Photosynthesis Producing O2 (`plants_cyanobacteria`)
   │              └─ [observation] Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun) (`great_oxidation`)
   │                 └─ [tradition] Enki Poisoned by Unfamiliar Flora / Oxidation (`enki_sickness`)
   │                    └─ [tradition] Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag (`eight_deities`)
   │                       └─ [inference] Long Terraforming Pause (Model Inference) (`terraforming_pause`)
   │                          └─ [tradition] Watcher Canal Labor & Silt Hauling (Harali) (`terraforming_infra`)
   │                                ↳ [also requires: Junior Gods / dingir tur-tur (later Watchers)]
   │                             └─ [tradition] Oxidative Canal Labor Breaking Point & Appeal via Nammu (`labor_breaking_point`)
   │                                └─ [tradition] Phase 1 Humans (Oxygen-Adapted Clay-Formed Womb-Gestated Workers) (`humans`)
   │                                   └─ [observation] Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud) (`homo_record`)
   │                                      └─ [tradition] Phase 2 Civilization: Sheep & Grain Brought Down from the Holy Mound (`sheep_and_grain`)
   │                                         └─ [tradition] Kingship Lowered & Five Antediluvian Cities Founded (`antediluvian_cities`)
   │                                            └─ [tradition] Assembly Flood Decree & Enki's Wall-Warning to Ziusudra (`flood_warning`)
   │                                               └─ [tradition] Seven-Day Flood & Ziusudra Admitted to Immortal Dilmun (`the_flood`)
   │                                                  └─ [tradition] Post-Flood Kingship Restored & Uneven Lifespan Decline (`post_flood_kingship`)
   │                                                     └─ [tradition] Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk (`me_transfer`)
   └─ [tradition] Ninhursag & Senior Birth-Goddesses (`ninhursag`)
```

- **Roots (default `-4`):** `nammu`
- **Cycles:** `0`
- **Human classification (`v_is_human`):** `TRUE`: `humans`, `homo_record`, `sheep_and_grain`, `antediluvian_cities`, `flood_warning`, `the_flood`, `post_flood_kingship`, `me_transfer` | `FALSE`: `nammu`, `ki`, `abzu`, `enki`, `ninhursag`, `watchers`, `dilmun`, `the_planting`, `plants_cyanobacteria`, `great_oxidation`, `enki_sickness`, `eight_deities`, `terraforming_pause`, `terraforming_infra`, `labor_breaking_point`
