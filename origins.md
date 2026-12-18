# The Origin (SQLite Dependency Tree)

Walked directly from [solaris.db](solaris.db) (`14` nodes, `33` direct FK dependencies, `78` transitive links, `17` Hasse edges).

```sh
./runDb        # verify FK constraints/views & rebuild origins.md / origins_plain.md
./viewDb tree  # print walked dependency tree & audit
./askDb ...    # query `depends_on`, `is_human`, `assumed_start_stratum`, `active`
```

```text
└─ [tradition] Nammu (Primeval Liquid Ocean under Oxygen-Free Air) (`nammu`)
   ├─ [tradition] Abzu / Engur (Freshwater Submerged Deep) (`abzu`)
   │  └─ [tradition] Enki (Son of Nammu in Submerged Anoxic Abzu) (`enki`)
   │     ├─ [tradition] Junior Gods / dingir tur-tur (later Watchers) (`watchers`)
   │     │     ↳ [also requires: Ninhursag & Senior Anuna Gods]
   │     └─ [tradition] Dilmun (Pre-GOE Watered Realm) (`dilmun`)
   │        └─ [tradition] The Planting in Watered Dilmun Soil (`the_planting`)
   │              ↳ [also requires: Ninhursag & Senior Anuna Gods]
   │           └─ [observation] Sprouted Flora / Aquatic Cyanobacteria Producing O2 (`plants_cyanobacteria`)
   │              └─ [observation] Great Oxidation Event (Oxygen Sky Separates from Dilmun) (`great_oxidation`)
   │                 ├─ [tradition] Enki Poisoned by Unfamiliar Flora / Oxidation (`enki_sickness`)
   │                 │  └─ [tradition] Eight Healing Deities Born (Abu through Ensag) (`eight_deities`)
   │                 │     └─ [tradition] Oxidative Labor Breaking Point & Appeal via Nammu (`labor_breaking_point`)
   │                 │           ↳ [also requires: Junior Gods / dingir tur-tur (later Watchers)]
   │                 │        └─ [tradition] Phase 1 Humans (Oxygen-Adapted Womb-Gestated Workers) (`humans`)
   │                 └─ [observation] Post-GOE Watcher Infrastructure (e.g. Kalambo Falls, ~476 ka) (`kalambo_falls`)
   │                       ↳ [also requires: Junior Gods / dingir tur-tur (later Watchers)]
   └─ [tradition] Ninhursag & Senior Anuna Gods (`ninhursag`)
```

- **Roots (default `-4`):** `nammu`
- **Cycles:** `0`
- **Human classification (`v_is_human`):** `humans` (`enki`, `watchers`, `kalambo_falls` = `FALSE`)
