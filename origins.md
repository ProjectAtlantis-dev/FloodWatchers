# The Origin (SQLite Dependency Tree)

Walked directly from [solaris.db](solaris.db) (`56` nodes, `292` direct FK dependencies, `1314` transitive links, `67` Hasse edges).

```sh
./runDb        # verify FK constraints/views & rebuild origins.md, origins_plain.md and origins_detailed.md
./viewDb tree  # print walked dependency tree & audit
./askDb ...    # query `depends_on`, `is_human`, `root`, `active`
```

```text
└─ O76 [observation] No Ocean Yet (~4.54 Ga) (`volcanic_outgassing`)
   ├─ O78 [tradition] Heaven & Earth Shout in the Storm (Barton Cylinder) (`first_storm`)
   └─ O77 [observation] The First Ocean (by ~4.37 Ga) (`first_ocean`)
      └─ O1 [tradition] Nammu (Primeval Liquid Ocean) (`nammu`)
         ├─ O3 [tradition] Abzu / Engur (Anoxic Freshwater Subterranean Deep) (`abzu`)
         │  └─ O4 [tradition] Enki (Master Planner & Bio-Engineer Underwater in Anoxic Abzu) (`enki`)
         │        ↳ [also requires: Heaven & Earth Shout in the Storm (Barton Cylinder)]
         │     ├─ O75 [tradition] The Seven Fish-Sages, Born in the Water (Bit Meseri) (`fish_sages`)
         │     └─ O7 [tradition] Junior Gods / dingir tur-tur (later Watchers) (`watchers`)
         │           ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
         │        └─ O79 [inference] The Surface-Born Watchers Need Food (Model Inference) (`watchers_need_food`)
         │           └─ O10 [tradition] The Planting in Watered Dilmun Ground (`the_planting`)
         │              └─ O11 [observation] Oxygenic Photosynthesis Producing O2 (`plants_cyanobacteria`)
         │                    ↳ [also requires: Enlil Parts Heaven & Earth and Brings Daylight (Song of the Hoe)]
         │                 ├─ O13 [tradition] Enki Eats the Eight Plants & Is Cursed with Oxidation (`enki_sickness`)
         │                 └─ O12 [observation] Great Oxidation Event (Oxidizing Atmosphere Exposes Surface & Dilmun) (`great_oxidation`)
         │                    ├─ O14 [tradition] Eight Specialist Healing Deities Born & Dilmun Sealed Under Ensag (`eight_deities`)
         │                    │     ↳ [also requires: Enki Eats the Eight Plants & Is Cursed with Oxidation]
         │                    │  └─ O15 [inference] Long Biosphere Pause (Model Inference) (`terraforming_pause`)
         │                    │     └─ O16 [tradition] Watcher Canal Labor & Silt Hauling (Harali) (`terraforming_infra`)
         │                    │           ↳ [also requires: Heaven, Earth & the Nether World Divided]
         │                    │        └─ O17 [tradition] Oxidative Canal Labor Breaking Point & Appeal via Nammu (`labor_breaking_point`)
         │                    │           └─ O18 [tradition] First Humans (Oxygen-Adapted Clay Workers Planted in the Womb) (`humans`)
         │                    │              └─ O19 [tradition] Banquet Impaired Prototypes & Umul (Enki & Ninmah) (`impaired_prototypes`)
         │                    │                 └─ O20 [observation] Biological Homo & Homo sapiens Fossil Record (~300 ka Jebel Irhoud) (`homo_record`)
         │                    │                    ├─ O24 [tradition] Grain Locked in the Mountain, then Sought for Sumer (`grain_to_sumer`)
         │                    │                    │  └─ O25 [tradition] Civilization: Sheep & Grain Brought Down from the Holy Mound (`sheep_and_grain`)
         │                    │                    │     └─ O73 [tradition] Shepherd vs. Farmer: Enki Rules for Grain Over Sheep (Debate between Sheep and Grain) (`shepherd_vs_farmer`)
         │                    │                    └─ O64 [tradition] The Black-Headed People Are Fashioned (`black_headed_people`)
         │                    │                       └─ O65 [tradition] The Black-Headed People Are Told to Build Cities (`black_headed_settle`)
         │                    │                          └─ O26 [tradition] Kingship Lowered & Five Antediluvian Cities Founded (`antediluvian_cities`)
         │                    │                                ↳ [also requires: Civilization: Sheep & Grain Brought Down from the Holy Mound]
         │                    │                             ├─ O74 [tradition] Brackish Water Spoils the Gods' Food (Barton Cylinder) (`brackish_food_crisis`)
         │                    │                             ├─ O27 [tradition] Seven Antediluvian Apkallu Sages of the Apsu (Erra & Bit Meseri) (`apkallu_sages`)
         │                    │                             │     ↳ [also requires: The Seven Fish-Sages, Born in the Water (Bit Meseri)]
         │                    │                             └─ O28 [tradition] Human Overpopulation & Noise (`human_noise_culls`)
         │                    │                                └─ O60 [tradition] The First Culling: Plague (`plague_cull`)
         │                    │                                   └─ O61 [tradition] The Second Culling: Drought (`drought_cull`)
         │                    │                                      └─ O62 [tradition] The Third Culling: Famine & Closed Wombs (`famine_cull`)
         │                    │                                         └─ O63 [tradition] Why the Cullings Failed (`culls_fail`)
         │                    │                                            └─ O29 [tradition] Assembly Flood Decree & Enki's Wall-Warning to Ziusudra (`flood_warning`)
         │                    │                                               └─ O30 [tradition] Seven-Day Flood & Ziusudra Settled in Dilmun (`the_flood`)
         │                    │                                                  ├─ O31 [tradition] The World Starts Again After the Flood (`world_restart`)
         │                    │                                                  │  └─ O33 [tradition] Post-Flood Famine & the Return of Farming (`post_flood_famine`)
         │                    │                                                  │     └─ O34 [tradition] Post-Flood Kingship Restored & Uneven Lifespan Decline (`post_flood_kingship`)
         │                    │                                                  │        ├─ O35 [tradition] Adapa Refuses An's Bread & Water by Obeying Enki (Sumerian Adapa, Old Babylonian copies) (`adapa_obedience_mortality`)
         │                    │                                                  │        │     ↳ [also requires: Fire (Possible Only Once There Is Oxygen)]
         │                    │                                                  │        ├─ O36 [tradition] Enki's Allotment of Lands, Rivers & Crafts (`world_order_allotment`)
         │                    │                                                  │        ├─ O37 [tradition] Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk (`me_transfer`)
         │                    │                                                  │        │     ↳ [also requires: Fire (Possible Only Once There Is Oxygen)]
         │                    │                                                  │        ├─ O38 [tradition] Divine-Human Offspring (Meskiaggasher, Son of Utu) (`divine_human_hybrids`)
         │                    │                                                  │        │  └─ O40 [tradition] Gilgamesh (Post-Flood King of Uruk, Son of Ninsumun) (`gilgamesh`)
         │                    │                                                  │        │     └─ O42 [tradition] Death of Gilgamesh & His Judgeship in the Underworld (`gilgamesh_death`)
         │                    │                                                  │        └─ O66 [history] The Kings of Ur Shepherd the Black-Headed People (`ur_shepherd_kings`)
         │                    │                                                  │           └─ O43 [history] Layered Royal & Legal Delegation (Code of Hammurabi, ~1755 BCE) (`hammurabi_delegation`)
         │                    │                                                  │                 ↳ [also requires: Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk]
         │                    │                                                  ├─ O32 [tradition] Permanent Post-Flood Reproductive & Mortality Caps (`post_flood_population_caps`)
         │                    │                                                  ├─ O59 [tradition] Marduk Sends the Craftsmen Down to the Apsu after the Flood (Erra Epic) (`apkallu_banished`)
         │                    │                                                  │     ↳ [also requires: Seven Antediluvian Apkallu Sages of the Apsu (Erra & Bit Meseri)]
         │                    │                                                  ├─ O68 [history] Fair- and Red-Haired Youths in Akrotiri Frescoes (Thera, ~1600 BCE) (`akrotiri_fair_hair`)
         │                    │                                                  ├─ O69 [history] Fair-Haired, Blue-Eyed Libyans in New Kingdom Egyptian Art (~1300–1200 BCE) (`egyptian_libyan_fair_hair`)
         │                    │                                                  └─ O67 [history] Fair-Haired Humans Attested Outside Mesopotamia (Homer, ~8th c. BCE) (`homer_fair_hair`)
         │                    └─ O70 [tradition] Fire (Possible Only Once There Is Oxygen) (`fire`)
         ├─ O5 [tradition] Ninhursag & Senior Birth-Goddesses (`ninhursag`)
         └─ O72 [observation] First Emergent Dry Land (~3.3–3.2 Ga) (`first_dry_land`)
            └─ O2 [tradition] Enlil Parts Heaven & Earth and Brings Daylight (Song of the Hoe) (`ki`)
                  ↳ [also requires: Ninhursag & Senior Birth-Goddesses]
               └─ O6 [tradition] Heaven, Earth & the Nether World Divided (`realms_divided`)
```

- **Roots:** `volcanic_outgassing`
- **Cycles:** `0`
- **Human classification (`v_is_human`):** `TRUE`: `humans`, `impaired_prototypes`, `homo_record`, `black_headed_people`, `gilgamesh` | `FALSE`: `volcanic_outgassing`, `first_storm`, `first_ocean`, `nammu`, `abzu`, `enki`, `ninhursag`, `fish_sages`, `first_dry_land`, `ki`, `realms_divided`, `watchers`, `watchers_need_food`, `the_planting`, `plants_cyanobacteria`, `enki_sickness`, `great_oxidation`, `eight_deities`, `terraforming_pause`, `fire`, `terraforming_infra`, `labor_breaking_point`, `grain_to_sumer`, `sheep_and_grain`, `shepherd_vs_farmer`, `black_headed_settle`, `antediluvian_cities`, `brackish_food_crisis`, `apkallu_sages`, `human_noise_culls`, `plague_cull`, `drought_cull`, `famine_cull`, `culls_fail`, `flood_warning`, `the_flood`, `world_restart`, `post_flood_population_caps`, `apkallu_banished`, `post_flood_famine`, `post_flood_kingship`, `adapa_obedience_mortality`, `world_order_allotment`, `me_transfer`, `divine_human_hybrids`, `gilgamesh_death`, `ur_shepherd_kings`, `hammurabi_delegation`, `akrotiri_fair_hair`, `egyptian_libyan_fair_hair`, `homer_fair_hair`
