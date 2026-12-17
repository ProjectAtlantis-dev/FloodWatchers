# The Origin (Lean 4 Dependency Tree)

Generated directly from [FloodWatchers.lean](FloodWatchers.lean) (`DependencyTree.printTree`, bidirectionally verified against atomic primary-source facts by `DependencyTree.tree_satisfies_all_corpus_facts` and `DependencyTree.every_tree_edge_derived_by_prolog`, with Prolog fixpoint consistency & zero-orphan actor audit `prolog_corpus_consistent`, and 7 automated regression proofs `prolog_catches_all_seven_bugs`).

Regenerate with:

```sh
lean --run FloodWatchers.lean
```

```text
ORIGIN DEPENDENCY TREE (dependency-ordered; no witness ordering prior to Stratum 0)
├─ [Obs -2] Earth (4.54 Ga) & Liquid Surface Water (4.374 Ga)
│     ↳ GeologicRecord.radiometric_earth_precedes_humans
│  └─ [Obs -2] Great Oxidation Event (oxidizing atmosphere — aerobic biosphere precondition)
│        ↳ HumanBaselines.great_oxidation_precedes_humans
└─ [Stratum 0 / Obs -1] Pre-Human Cosmos (Nun/Apsu, Dilmun, Kur) & Plural Council (Great Ennead / Assembly of Fifty; Enlil under council law)
      ↳ PreHumanEpoch.sumerianPreHumanWorld_valid, NorthAfricaStratum.pyramidTexts_consistent_with_stratum0, SumerianStratum.chief_executive_not_above_council
   ├─ [Stratum 0] Dilmun 8-Plants & Rib/Ninti (Enki eats 8 plants -> rib illness healed by Ninti; ti = rib/life pun; pre-human, no serpent)
   │     ↳ SumerianStratum.rib_life_pun_sumerian_not_hebrew, PreHumanEpoch.sumerianPreHumanWorld_valid
   └─ [Stratum 0] Non-Human Junior Gods / Watchers Bear Earth Labor (pre-human start; Watchers persist afterward)
         ↳ PreHumanEpoch.prehuman_laborers_are_nonhuman, labor_crisis_precedes_humans, SumerianStratum.spawned_lineage_still_around
      ├─ [Obs -2] [Watcher-Default Principle] Zero Expected Fossils for Small Watcher Populations (unattributed infra defaults to persisting Watchers)
      │     ↳ GeologicRecord.corpus_watcher_counts_zero_expected_fossils, watcher_fallback_soundness
      └─ [Stratum 0] Ditch-Digging Breaking Point (peaceful appeal via Nammu; no armed siege)
            ↳ PreHumanEpoch.labor_crisis_precedes_humans, EarlyBronzeStrata.enkiAndNinmah_defeats_atrahasis_armed_strike
         └─ [Stratum 0 / Obs -1] Human Creation = Phase 1 Helpless Feral Rollout: 7 Birth-Goddesses Gestate 7 Fertile Batches (naked, grazing like sheep; no bread/weaving/kingship yet; survived & bred)
               ↳ SumerianStratum.nammu_wombs_entail_day1_breeding, two_phase_bootstrap_fixes_bug, spawned_lineage_still_around, NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter
            ├─ [Obs -2] Deep-Time Hominid Lineage: African Homo (2.8 Ma) -> H. erectus (2.0 Ma) -> Eurasia (1.85 Ma) -> Archaic Eurasians (600 ka)
            │     ↳ GeologicRecord.africa_homo_precedes_asia_homo, archaic_eurasians_precede_ooa_wave
            │  └─ [Obs -2] [Watcher-Default Infra] Kalambo Falls (476 ka: interlocking timber + Acheulean tools; zero skeleton; post-600 ka, pre-H. sapiens)
            │        ↳ GeologicRecord.kalambo_precedes_homo_sapiens, kalambo_builder_identity_open
            │     └─ [Obs -2] Observed Biological Homo sapiens (Jebel Irhoud, 315 ka) -> Out-of-Africa (~60 ka) -> Sahul (50 ka), Americas (23-21 ka), Art & aDNA Diversity
            │           ↳ GeologicRecord.out_of_africa_bottleneck_chain, siberia_beringia_americas_adna_chain, adna_hair_diversity_precedes_sagGigga, geo_conflicts_regional_exhaustiveness
            │        ├─ [Obs -2] [Watcher-Default Infra] Bruniquel Cave (176.5 ka: ~400 stalagmite rings 336 m deep; zero builder skeleton; persisting Watchers)
            │        │     ↳ GeologicRecord.kalambo_precedes_homo_sapiens
            │        │  └─ [Obs -2] [Watcher-Default Infra] 19 of 21 Global Mines, Cisterns, Wells, Mounds & Canals (40 ka-3.1 ka BCE; incl. all 5 American sites; zero direct human proof)
            │        │        ↳ GeologicRecord.unattributed_infra_admits_watchers, americas_prehistoric_infra_no_direct_worker_proof
            │        └─ [Obs -2] Direct Human Worker Proof (Paleolithic): Nazlet Khater 4 (31 ka BCE, NK2 miner)
            │              ↳ GeologicRecord.watcher_fallback_soundness
            └─ [Stratum 0] Phase 2 Upgrade: Sheep (wool/weaving) & Grain (bread/beer) -> Civilized Temple Provisioning (non-sin-gated)
                  ↳ SumerianStratum.sheep_and_grain_transition, HumanBaselines.enkidu_defeats_sin_gated_civilization
               └─ [Stratum 2] Eridu (First Antediluvian City) & Adapa: Missed Immortality (Adapa obeys Enki; mortality not caused by disobedience)
                     ↳ HumanBaselines.adapa_defeats_disobedience_only_mortality
                  └─ [Stratum 0] High Civilization: Drunken Gift of the Me (Enki in Eridu -> Inanna -> Uruk; kingship & crafts; defeats illicit Watcher theft) + Territorial Allotment & Divided Tongues
                        ↳ SumerianStratum.inanna_me_defeats_enoch_illicit_tech, enki_world_order_precedes_ugarit_and_deut, enmerkar_defeats_babel_tower
                     ├─ [Stratum 0 / Obs -1] Drunken Wager (Enki & Ninmah): 6 Impaired Humans + Umul -> Disability, Frailty & Senescence in Urban Society (no Fall; defeats Augustine)
                     │     ↳ SumerianStratum.sumerian_prototyping_defeats_very_good, EarlyBronzeStrata.siduri_defeats_fall_caused_mortality, HumanBaselines.stratum0_defeats_augustine_original_sin
                     ├─ [Obs -2] Direct Human Worker Proof (Hydraulic State): Scorpion Macehead Canal (3.1 ka BCE)
                     │     ↳ GeologicRecord.watcher_fallback_soundness
                     └─ [Stratum 1] Uncapped Self-Replication (senescence alone fails to cap growth) -> Overpopulation Clamor (rigmu)
                           ↳ EarlyBronzeStrata.perpetual_upkeep_without_cap_triggers_crisis, HumanBaselines.senescence_alone_fails_to_cap_growth, atrahasis_overpop_defeats_enoch_watcher_flood
                        └─ [Stratum 1] Three Sabotaged 1,200-yr Culls (Namtar, Adad, Sea Blockade) -> Assembly Flood Oath (collective complicity)
                              ↳ EarlyBronzeStrata.three_sabotaged_culls_force_flood_oath, atrahasis_complicity_defeats_gilgamesh_coverup
                           └─ [Stratum 0-1] Split Agency (Enki != Enlil) -> Reed-Wall Warning (Ziusudra) -> Round Coracle -> 7-Day Storm & Divine Hunger (Two-Workforce Crisis)
                                 ↳ EarlyBronzeStrata.split_agency_defeats_merged_agency, arkTablet_defeats_genesis_shape, prehuman_watchers_survive_by_working
                              └─ [Stratum 0-1] Neither God Punished -> Unique Stable Equilibrium: Permanent Fertility Caps + Lifespan Decay + Ziusudra Quarantined in Dilmun + Delegated Kingship/Law
                                    ↳ EarlyBronzeStrata.neither_god_formally_punished, two_workforce_unique_stable_equilibrium, HumanBaselines.stability_requires_fertility_cap_beyond_oxidation, dilmunVsEarthWorld_verified
                                 └─ [Stratum 0-2] Post-Flood Hybrids: 2/3-Divine Gilgamesh (First Dynasty of Uruk; outbred dilution <1 bp in 33+ gens; mortal -> Kur; defeats Enochic demonization)
                                       ↳ EarlyBronzeStrata.gilgamesh_defeats_enoch_demonized_nephilim, GeologicRecord.outbreeding_33_gens_sub_single_bp
                                    └─ [Stratum 2] Post-Flood Serpent & Plant of Youth (Gilgamesh XI: serpent steals rejuvenation plant after Flood; separate from Dilmun rib/Ninti)
                                          ↳ MesopotamianParallels.gilgamesh_and_eden_shared_serpent_plant
```
