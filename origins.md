# The Origin (SQLite Dependency Tree)

Walked directly from [solaris.db](solaris.db) (`79` nodes, `358` direct FK dependencies, `2652` transitive links, `93` Hasse edges).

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
         │     └─ O2 [tradition] Enlil Parts Heaven & Earth and Brings Daylight (Song of the Hoe) (`ki`)
         │           ↳ [also requires: First Emergent Dry Land (~3.3–3.2 Ga)]
         │        ├─ O6 [tradition] Heaven, Earth & the Nether World Divided (`realms_divided`)
         │        │     ↳ [also requires: Senior Gods & Birth-Goddesses (Born of Nammu)]
         │        ├─ O7 [tradition] Junior Gods / dingir tur-tur (later Watchers) (`watchers`)
         │        │     ↳ [also requires: Senior Gods & Birth-Goddesses (Born of Nammu)]
         │        │  └─ O79 [inference] The Surface-Born Watchers Need Food (Model Inference) (`watchers_need_food`)
         │        │     └─ O85 [tradition] Uttu's Price: Fruit from the Gardener (`uttu_price`)
         │        │           ↳ [also requires: Enki's Line in the Marshes: Ninsar, Ninkura, Uttu]
         │        │        └─ O10 [tradition] Eight Plants Grown from Enki's Seed (`the_planting`)
         │        │           └─ O11 [observation] Oxygenic Photosynthesis Producing O2 (`plants_cyanobacteria`)
         │        │              └─ O13 [tradition] Enki Eats the Eight Plants & Decides Their Fate (`enki_sickness`)
         │        │                 └─ O86 [tradition] Ninhursag Curses Enki (`ninhursag_curse`)
         │        │                    └─ O82 [inference] Ninhursag Knows What Her Plants Give Off (Model Inference) (`ninhursag_knows`)
         │        │                       └─ O83 [tradition] Enki Falls Ill (`enki_falls_ill`)
         │        │                          └─ O87 [tradition] The Anuna Sit in the Dust (`anuna_in_dust`)
         │        │                             └─ O88 [inference] Why Ninhursag Comes Back (Model Inference) (`ninhursag_returns`)
         │        │                                └─ O14 [tradition] Eight Specialist Healing Deities Born (`eight_deities`)
         │        │                                   ├─ O91 [tradition] Offices for the Eight Healing Gods (`offices_given`)
         │        │                                   │  ├─ O101 [inference] The Promise of Beer (Model Inference) (`beer_promise`)
         │        │                                   │  │     ↳ [also requires: Oxygen: The Danger (Model Inference)]
         │        │                                   │  └─ O92 [tradition] Abu, King of the Plants (`abu_plant_king`)
         │        │                                   │     └─ O12 [observation] Great Oxidation Event (Oxygen Reaches the Air) (`great_oxidation`)
         │        │                                   │        ├─ O80 [inference] Dilmun Is Sealed (Model Inference) (`dilmun_sealing`)
         │        │                                   │        │     ↳ [also requires: Ninti from the Rib: Breaking Water's Bond Releases Oxygen]
         │        │                                   │        │  ├─ O9 [tradition] Dilmun (Salt Pools Freshened from the Abzu) (`dilmun`)
         │        │                                   │        │  │  └─ O95 [inference] Watchers Multiply in Dilmun (Model Inference) (`watchers_multiply`)
         │        │                                   │        │  │     └─ O96 [inference] Ninkasi Brews Beer from the Mountain Barley (Model Inference) (`ninkasi_beer`)
         │        │                                   │        │  │           ↳ [also requires: The Promise of Beer (Model Inference), Long Biosphere Pause (Model Inference)]
         │        │                                   │        │  │        └─ O97 [inference] Enlil Brings the Watchers Out of Dilmun (Model Inference) (`watchers_brought_out`)
         │        │                                   │        │  │              ↳ [also requires: Heaven, Earth & the Nether World Divided]
         │        │                                   │        │  │           └─ O16 [tradition] Watcher Canal Labor & Silt Hauling (`terraforming_infra`)
         │        │                                   │        │  │              └─ O17 [tradition] Oxidative Canal Labor Breaking Point & Appeal via Nammu (`labor_breaking_point`)
         │        │                                   │        │  │                 └─ O98 [tradition] Nammu Carries the Gods' Tears to Enki (`nammu_appeal`)
         │        │                                   │        │  │                    └─ O18 [tradition] First Humans (Oxygen-Adapted Clay Workers Planted in the Womb) (`humans`)
         │        │                                   │        │  │                       └─ O19 [tradition] Banquet Impaired Prototypes (Enki & Ninmah) (`impaired_prototypes`)
         │        │                                   │        │  │                          └─ O103 [tradition] Umul, the First Nephilim (Enki & Ninmah) (`umul_first_born`)
         │        │                                   │        │  │                             └─ O64 [tradition] Enlil Makes the Black-Headed People (`black_headed_people`)
         │        │                                   │        │  │                                ├─ O20 [observation] The Wild Ones (~2.8 Ma, Ledi-Geraru) (`homo_record`)
         │        │                                   │        │  │                                │  ├─ O24 [tradition] Grain Sought for Sumer (`grain_to_sumer`)
         │        │                                   │        │  │                                │  │  └─ O25 [tradition] Civilization: Sheep & Grain Brought Down from the Holy Mound (`sheep_and_grain`)
         │        │                                   │        │  │                                │  │     ├─ O73 [tradition] Shepherd vs. Farmer: Enki Rules for Grain Over Sheep (Debate between Sheep and Grain) (`shepherd_vs_farmer`)
         │        │                                   │        │  │                                │  │     └─ O26 [tradition] Kingship Lowered & Five Antediluvian Cities Founded (`antediluvian_cities`)
         │        │                                   │        │  │                                │  │           ↳ [also requires: The Black-Headed People Are Told to Build Cities]
         │        │                                   │        │  │                                │  │        ├─ O74 [tradition] Brackish Water Spoils the Gods' Food (Barton Cylinder) (`brackish_food_crisis`)
         │        │                                   │        │  │                                │  │        ├─ O27 [tradition] Seven Antediluvian Apkallu Sages of the Apsu (Erra & Bit Meseri) (`apkallu_sages`)
         │        │                                   │        │  │                                │  │        │     ↳ [also requires: The Seven Fish-Sages, Born in the Water (Bit Meseri)]
         │        │                                   │        │  │                                │  │        └─ O28 [tradition] Human Overpopulation & Noise (`human_noise_culls`)
         │        │                                   │        │  │                                │  │           └─ O60 [tradition] The First Culling: Plague (`plague_cull`)
         │        │                                   │        │  │                                │  │              └─ O61 [tradition] The Second Culling: Drought (`drought_cull`)
         │        │                                   │        │  │                                │  │                 └─ O62 [tradition] The Third Culling: Famine & Closed Wombs (`famine_cull`)
         │        │                                   │        │  │                                │  │                    └─ O63 [tradition] Why the Cullings Failed (`culls_fail`)
         │        │                                   │        │  │                                │  │                       └─ O29 [tradition] Assembly Flood Decree & Enki's Wall-Warning to Ziusudra (`flood_warning`)
         │        │                                   │        │  │                                │  │                          └─ O30 [tradition] Seven-Day Flood & Ziusudra Settled in Dilmun (`the_flood`)
         │        │                                   │        │  │                                │  │                             ├─ O31 [tradition] The World Starts Again After the Flood (`world_restart`)
         │        │                                   │        │  │                                │  │                             │  └─ O33 [tradition] Post-Flood Famine & the Return of Farming (`post_flood_famine`)
         │        │                                   │        │  │                                │  │                             │     └─ O34 [tradition] Post-Flood Kingship Restored & Uneven Lifespan Decline (`post_flood_kingship`)
         │        │                                   │        │  │                                │  │                             │        ├─ O35 [tradition] Adapa Refuses An's Bread & Water by Obeying Enki (Sumerian Adapa, Old Babylonian copies) (`adapa_obedience_mortality`)
         │        │                                   │        │  │                                │  │                             │        │     ↳ [also requires: Fire (Possible Only Once There Is Oxygen)]
         │        │                                   │        │  │                                │  │                             │        ├─ O36 [tradition] Enki's Allotment of Lands, Rivers & Crafts (`world_order_allotment`)
         │        │                                   │        │  │                                │  │                             │        ├─ O37 [tradition] Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk (`me_transfer`)
         │        │                                   │        │  │                                │  │                             │        │     ↳ [also requires: Fire (Possible Only Once There Is Oxygen)]
         │        │                                   │        │  │                                │  │                             │        ├─ O38 [tradition] Divine-Human Offspring (Meskiaggasher, Son of Utu) (`divine_human_hybrids`)
         │        │                                   │        │  │                                │  │                             │        │  └─ O40 [tradition] Gilgamesh (Post-Flood King of Uruk, Son of Ninsumun) (`gilgamesh`)
         │        │                                   │        │  │                                │  │                             │        │     └─ O42 [tradition] Death of Gilgamesh & His Judgeship in the Underworld (`gilgamesh_death`)
         │        │                                   │        │  │                                │  │                             │        ├─ O106 [history] Lapis-Eyed Statues at Mari (~2400 BCE) (`mari_blue_eyes`)
         │        │                                   │        │  │                                │  │                             │        └─ O66 [history] The Kings of Ur Shepherd the Black-Headed People (`ur_shepherd_kings`)
         │        │                                   │        │  │                                │  │                             │           └─ O43 [history] Layered Royal & Legal Delegation (Code of Hammurabi, ~1755 BCE) (`hammurabi_delegation`)
         │        │                                   │        │  │                                │  │                             │                 ↳ [also requires: Transfer of the Me (Civic Decrees & Crafts) from Eridu to Uruk]
         │        │                                   │        │  │                                │  │                             ├─ O32 [tradition] Permanent Post-Flood Reproductive & Mortality Caps (`post_flood_population_caps`)
         │        │                                   │        │  │                                │  │                             ├─ O59 [tradition] Marduk Sends the Craftsmen Down to the Apsu after the Flood (Erra Epic) (`apkallu_banished`)
         │        │                                   │        │  │                                │  │                             │     ↳ [also requires: Seven Antediluvian Apkallu Sages of the Apsu (Erra & Bit Meseri)]
         │        │                                   │        │  │                                │  │                             ├─ O68 [history] Fair- and Red-Haired Youths in Akrotiri Frescoes (Thera, ~1600 BCE) (`akrotiri_fair_hair`)
         │        │                                   │        │  │                                │  │                             ├─ O69 [history] Fair-Haired, Blue-Eyed Libyans in New Kingdom Egyptian Art (~1300–1200 BCE) (`egyptian_libyan_fair_hair`)
         │        │                                   │        │  │                                │  │                             └─ O67 [history] Fair-Haired Humans Attested Outside Mesopotamia (Homer, ~8th c. BCE) (`homer_fair_hair`)
         │        │                                   │        │  │                                │  └─ O105 [observation] Blue Eyes on the Eurasian Steppe (Ancient DNA, ~4500 BCE) (`steppe_blue_eyes`)
         │        │                                   │        │  │                                └─ O65 [tradition] The Black-Headed People Are Told to Build Cities (`black_headed_settle`)
         │        │                                   │        │  ├─ O93 [inference] The Ageless and the Aging Part Ways (Model Inference) (`ageless_split`)
         │        │                                   │        │  │  └─ O94 [inference] The Gods' Refuges from Oxygen (Model Inference) (`gods_refuge`)
         │        │                                   │        │  └─ O15 [inference] Long Biosphere Pause (Model Inference) (`terraforming_pause`)
         │        │                                   │        └─ O70 [tradition] Fire (Possible Only Once There Is Oxygen) (`fire`)
         │        │                                   └─ O81 [tradition] Ninti from the Rib: Breaking Water's Bond Releases Oxygen (`ninti_rib`)
         │        └─ O84 [tradition] Enki's Line in the Marshes: Ninsar, Ninkura, Uttu (`enki_marsh_line`)
         ├─ O5 [tradition] Senior Gods & Birth-Goddesses (Born of Nammu) (`ninhursag`)
         └─ O72 [observation] First Emergent Dry Land (~3.3–3.2 Ga) (`first_dry_land`)
```

- **Roots:** `volcanic_outgassing`
- **Cycles:** `0`
- **Human classification (`v_is_human`):** `TRUE`: `humans`, `impaired_prototypes`, `black_headed_people`, `homo_record`, `gilgamesh` | `FALSE`: `volcanic_outgassing`, `first_storm`, `first_ocean`, `nammu`, `abzu`, `enki`, `ninhursag`, `fish_sages`, `first_dry_land`, `ki`, `realms_divided`, `watchers`, `watchers_need_food`, `enki_marsh_line`, `uttu_price`, `the_planting`, `plants_cyanobacteria`, `enki_sickness`, `ninhursag_curse`, `ninhursag_knows`, `enki_falls_ill`, `anuna_in_dust`, `ninhursag_returns`, `eight_deities`, `offices_given`, `ninti_rib`, `oxygen_dilemma`, `beer_promise`, `abu_plant_king`, `great_oxidation`, `dilmun_sealing`, `dilmun`, `ageless_split`, `gods_refuge`, `watchers_multiply`, `terraforming_pause`, `ninkasi_beer`, `watchers_brought_out`, `terraforming_infra`, `labor_breaking_point`, `nammu_appeal`, `umul_first_born`, `grain_to_sumer`, `sheep_and_grain`, `shepherd_vs_farmer`, `black_headed_settle`, `antediluvian_cities`, `brackish_food_crisis`, `apkallu_sages`, `human_noise_culls`, `plague_cull`, `drought_cull`, `famine_cull`, `culls_fail`, `flood_warning`, `the_flood`, `world_restart`, `post_flood_population_caps`, `apkallu_banished`, `post_flood_famine`, `post_flood_kingship`, `fire`, `adapa_obedience_mortality`, `world_order_allotment`, `me_transfer`, `divine_human_hybrids`, `gilgamesh_death`, `steppe_blue_eyes`, `mari_blue_eyes`, `ur_shepherd_kings`, `hammurabi_delegation`, `akrotiri_fair_hair`, `egyptian_libyan_fair_hair`, `homer_fair_hair`
