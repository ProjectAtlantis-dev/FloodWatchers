# The Origin (Lean 4 Dependency Tree)

Generated directly from [FloodWatchers.lean](FloodWatchers.lean) (`DependencyTree.printTree`, kernel-verified acyclic by `DependencyTree.dependency_tree_acyclic`).

Regenerate with:

```sh
lean --run FloodWatchers.lean
```

```text
ORIGIN DEPENDENCY TREE (no unproved cross-branch conflation)
├─ [Stratum -2] Earth (4.54 Ga) & Liquid Surface Water (4.374 Ga)
│     ↳ GeologicRecord.radiometric_earth_precedes_humans
│  └─ [Stratum -2] Great Oxidation Event (oxidizing atmosphere)
│        ↳ HumanBaselines.great_oxidation_precedes_humans
│     ├─ [Stratum -2] [Branch A: Deep-Time Hominids] African Homo (2.8 Ma) -> H. erectus (2.0 Ma) -> Eurasia (1.85 Ma)
│     │     ↳ GeologicRecord.africa_homo_precedes_asia_homo
│     │  └─ [Stratum -2] Archaic Eurasians (600 ka) & Biological Homo sapiens (Jebel Irhoud, 315 ka)
│     │        ↳ GeologicRecord.archaic_eurasians_precede_ooa_wave
│     │     ├─ [Stratum -2] Direct Worker Proof (2 of 21 sites): Nazlet Khater 4 (31 ka BCE, NK2), Scorpion Macehead (3.1 ka BCE)
│     │     │     ↳ GeologicRecord.watcher_fallback_soundness
│     │     └─ [Stratum -2] Out-of-Africa (~60 ka) -> Sahul (50 ka), Siberia-Beringia / White Sands (23-21 ka), Symbolic Art & aDNA Diversity
│     │           ↳ GeologicRecord.out_of_africa_bottleneck_chain, siberia_beringia_americas_adna_chain, adna_hair_diversity_precedes_sagGigga
│     │        └─ [Stratum -2] Strictly Precedes Written Origin Strata (>310 ka pre-literate gap; regional texts non-exhaustive)
│     │              ↳ GeologicRecord.pre_literate_human_gap, geo_defeats_regional_exhaustiveness
│     └─ [Stratum -2] [Branch B: Unattributed Infra -> Watcher Default] Zero Expected Fossils for Small Watcher Populations
│           ↳ GeologicRecord.corpus_watcher_counts_zero_expected_fossils, watcher_fallback_soundness
│        ├─ [Stratum -2] Kalambo Falls (476 ka: interlocking timber + Acheulean tools & cut marks; zero skeleton; builder & tool origin open)
│        │     ↳ GeologicRecord.kalambo_precedes_homo_sapiens, kalambo_builder_identity_open
│        ├─ [Stratum -2] Bruniquel Cave (176.5 ka: ~400 stalagmite rings 336 m deep; zero builder skeleton)
│        │     ↳ GeologicRecord.kalambo_precedes_homo_sapiens
│        └─ [Stratum -2] 19 of 21 Global Mines, Cisterns, Wells, Mounds & Canals (incl. all 5 pre-3000 BCE American sites; zero direct proof)
│              ↳ GeologicRecord.unattributed_infra_admits_watchers, americas_prehistoric_infra_no_direct_worker_proof
│           └─ [Stratum -2] All 21 Pre-Literate Infra Projects Strictly Precede Written Strata
│                 ↳ GeologicRecord.all_prehistoric_infra_precedes_written_strata
├─ [Stratum -1] [Branch C: Old Kingdom Egypt (~2375-2184 BCE)] Nun, Great Ennead (plural council), Non-Violent Creation, Intrinsic Mortality
│     ↳ NorthAfricaStratum.northAfrica_precedes_sumerian, pyramidTexts_defeats_lone_creator, pyramidTexts_defeats_atrahasis_slaughter
│  └─ [Stratum -1] Consistent with Stratum 0 Sumer (defeats Stratum 1 divine slaughter & later lone-creator erasure)
│        ↳ NorthAfricaStratum.pyramidTexts_consistent_with_stratum0
└─ [Stratum 0] [Branch D: Canonical Sumer] Pre-Human Cosmos (Apsu, Dilmun, Kur) & Assembly of Fifty (Enlil under council law)
      ↳ PreHumanEpoch.sumerianPreHumanWorld_valid, SumerianStratum.chief_executive_not_above_council, temporary_banishment_fixes_bug
   └─ [Stratum 0] Non-Human Junior Gods / Watchers Bear Earth Labor -> Ditch-Digging Breaking Point (peaceful appeal via Nammu; no armed siege)
         ↳ PreHumanEpoch.prehuman_laborers_are_nonhuman, labor_crisis_precedes_humans, EarlyBronzeStrata.enkiAndNinmah_defeats_atrahasis_armed_strike
      └─ [Stratum 0] Seven Birth-Goddesses Gestate 7 Founding Batches (no god slain; Day-1 fertility & self-replication forced by perpetual upkeep)
            ↳ SumerianStratum.nammu_wombs_entail_day1_breeding, EarlyBronzeStrata.perpetual_upkeep_forces_self_replication, corpus_sevens_are_complete
         ├─ [Stratum 0] Drunken Banquet: 6 Impaired Prototypes + Umul -> Frailty & Mortality at Creation (no Fall; defeats Augustine)
         │     ↳ SumerianStratum.sumerian_prototyping_defeats_very_good, EarlyBronzeStrata.siduri_defeats_fall_caused_mortality, HumanBaselines.stratum0_defeats_augustine_original_sin
         └─ [Stratum 0] Phase 1 Helpless Feral Rollout (naked, eating grass like sheep; unable to weave or bake)
               ↳ SumerianStratum.two_phase_bootstrap_fixes_bug
            └─ [Stratum 0] Phase 2 Upgrade: Sheep (wool) & Grain (bread) -> Civilized Temple Provisioning (non-sin-gated)
                  ↳ SumerianStratum.sheep_and_grain_transition, HumanBaselines.enkidu_defeats_sin_gated_civilization
               └─ [Stratum 0] High Civilization: Drunken Gift of the Me (Enki -> Inanna -> Uruk; defeats illicit Watcher theft) + Territorial Allotment & Divided Tongues
                     ↳ SumerianStratum.inanna_me_defeats_enoch_illicit_tech, enki_world_order_precedes_ugarit_and_deut, enmerkar_defeats_babel_tower
                  ├─ [Stratum 1-2] Hybrids (2/3-divine Gilgamesh; outbred dilution <1 bp in 33+ gens) & Missed Immortality (Adapa obeys Enki; serpent steals plant -> Kur)
                  │     ↳ EarlyBronzeStrata.gilgamesh_defeats_enoch_demonized_nephilim, GeologicRecord.outbreeding_33_gens_sub_single_bp, HumanBaselines.adapa_defeats_disobedience_only_mortality
                  └─ [Stratum 1] Uncapped Self-Replication (senescence alone fails to cap growth) -> Overpopulation Clamor (rigmu)
                        ↳ EarlyBronzeStrata.perpetual_upkeep_without_cap_triggers_crisis, HumanBaselines.senescence_alone_fails_to_cap_growth, atrahasis_overpop_defeats_enoch_watcher_flood
                     └─ [Stratum 1] Three Sabotaged 1,200-yr Culls (Namtar, Adad, Sea Blockade) -> Assembly Flood Oath (collective complicity)
                           ↳ EarlyBronzeStrata.three_sabotaged_culls_force_flood_oath, atrahasis_complicity_defeats_gilgamesh_coverup
                        └─ [Stratum 0-1] Split Agency (Enki != Enlil) -> Reed-Wall Warning (Ziusudra) -> Round Coracle -> 7-Day Storm & Starving Gods
                              ↳ EarlyBronzeStrata.split_agency_defeats_merged_agency, arkTablet_defeats_genesis_shape, total_wipe_starves_gods
                           └─ [Stratum 0-1] Neither God Punished -> Unique Stable Equilibrium: Permanent Fertility Caps + Lifespan Decay + Ziusudra Quarantined in Dilmun + Delegated Kingship/Law
                                 ↳ EarlyBronzeStrata.neither_god_formally_punished, unique_stable_equilibrium, HumanBaselines.stability_requires_fertility_cap_beyond_oxidation, dilmunVsEarthWorld_verified
```
