# The Origin (Formal Edition with Primary Citations & Lean Traceability)

This document is the cited, audited companion to `origins_clean.md`. Every narrative beat is constrained by the verified composition-era precedence rules in `FloodWatchers.lean` (Stratum 0 Sumerian > Stratum 1 Old Babylonian > Stratum 2 Late Bronze Age), with later strata (Archaic Greek, Torah, Qumran, New Testament, Pseudo-Apollodorus) excluded from overriding earlier witnesses.

---

## 1. The Pre-Human Order
- **Cosmology (`Apsu`, `Dilmun`, `Kur`):** Before humanity exists (`∀ x, ¬ Human x`), the cosmos already contains Enki’s subterranean freshwater abyss (**Apsu**), the pure eastern divine-only realm (**Dilmun**), and the dusty underworld (**Kur**).
  - **Citations:** *Enki and Ninmah* (ETCSL 1.1.2, lines 1–29; principal witnesses `CBS 2168 + 2202 + 11327 + 12738 + 13386 + N 1889`, `BM 12845`); *Enki and Ninhursag* (ETCSL 1.1.1, lines 1–30; `CBS 4561`, Penn Museum); *Inanna’s Descent to the Netherworld* (ETCSL 1.4.1; `CBS 9800`, `CBS 15212`, `Ni 368`).
  - **Lean rules:** `PreHumanEpoch.IsPreHuman`, `PreHumanEpoch.sumerianPreHumanWorld_valid`, `SumerianStratum.dilmun_temporal_fix`.
- **Four-Tier Divine Household & Rule of Law:** The **Assembly of Fifty Great Gods** governs a four-tier hierarchy: Senior Council (An, Nammu, Enlil, Enki, Ninmah), 70 ruling sons, craftsman deities, and junior worker-gods (*dingir tur-tur*). Even the chief executive Enlil is subject to Assembly law: when judged sexually impure with Ninlil, the Fifty arrest him in Nippur and banish him temporarily to Kur before his later restoration.
  - **Citations:** *Enlil and Ninlil* (ETCSL 1.2.1, lines 53–62; `CBS 9205`, `CBS 8176 + 8315 + 13853`, `CBS 10309 + 10412`); Ugaritic Baal Cycle (`KTU 1.4 VI 46`, ~1400–1200 BCE; cf. L. Handy’s 4-tier pantheon model).
  - **Lean rules:** `SumerianStratum.chief_executive_not_above_council`, `SumerianStratum.temporary_banishment_fixes_bug`, `EarlyBronzeStrata.four_tier_collapse_must_merge`, `PreHumanEpoch.prehuman_enlil_precedent_and_sanitization`.
  - **Audit caveat:** Placing ETCSL 1.2.1 strictly inside `PreHumanEpoch` and prior to the Flood is a synthesized cross-text timeline; ETCSL 1.2.1 itself is a Nippur city-theogony that does not explicitly state `∀ x, ¬ Human x`.
- **The Divine Labor Crisis:** The junior gods dig the Tigris and Euphrates, dredge the canals, and haul silt baskets until they break down and cry out for relief.
  - **Citations:** *Enki and Ninmah* (ETCSL 1.1.2, lines 1–24; `CBS 2168 + 2202 + 11327 + 12738 + 13386`, `BM 12845`); *Atrahasis* Tablet I (OB Sippar, Ku-Aya recension, `BM 78941 + 78943`, ~1650–1600 BCE, lines 1–189, Lambert & Millard).
  - **Lean rules:** `PreHumanEpoch.labor_crisis_precedes_humans`, `SumerianStratum.sumerian_labor_defeats_genesis`.

---

## 2. The Seven Founding Batches & the Banquet Prototypes
- **Creation Recipe & Emancipation:** Nammu wakes Enki in the Apsu. Together, Enki, Nammu, Ninmah, and the **seven birth-goddesses** (*Šassūrātu*: Ninimma, Šuzi-ana, Ninmada, Ninbarag, Ninmug, Šaršar/Mušdama, Ninguna) pinch clay from above the Apsu and gestate **seven founding batches** of working humans. Taking over the baskets emancipates the unbanished junior gods into administrative and ruling offices, and womb-gestation makes the seven founding lines viable and fertile from Day One.
  - **Citations:** *Enki and Ninmah* (ETCSL 1.1.2, lines 25–49; `CBS 2168 + 2202 + 11327 + 12738 + 13386`, `CBS 2210`, `BM 12845`); *Atrahasis* Tablet I (`BM 78941 + 78943`, lines 208–260: expands the recipe to clay + slain rebel junior god *Wê-ila* [`ṭēmu` intellect, `eṭemmu` spirit] + gods’ spittle + 14 womb-goddesses yielding 7 male and 7 female founders).
  - **Lean rules:** `SumerianStratum.enkiAndNinmah_defeats_atrahasis_slaughter`, `SumerianStratum.origin_mechanisms_exclusive` (selecting womb-gestation over *Song of the Hoe*, ETCSL 5.5.4), `SumerianStratum.junior_not_permanent`, `SumerianStratum.nammu_wombs_entail_day1_breeding`, `SumerianStratum.corpus_sevens_are_complete`, `ClayAndCommitteeBlood.hybrid_traits_deduced`.
  - **Audit caveat:** ETCSL 1.1.2 *omits* divine slaughter rather than explicitly denying it; modeling omission as `NoGodSlainForCreation` (`∀ g, ¬ SlainForCreation g`) is an interpretive choice.
- **The Drunken Banquet Prototypes:** At the celebratory feast, a drunken Enki and Ninmah mold **six impaired prototypes** (weak hands, blind, paralyzed feet, chronic leaking, barren woman, intersex/no genitalia)—none viable as canal laborers and several non-reproducing—whom Enki keeps alive by assigning palace/craft niches. Enki then molds **Umul**, a frail, completely non-viable human for whom Ninmah can find no fate. Human frailty thus enters at creation without any prior moral sin.
  - **Citations:** *Enki and Ninmah* (ETCSL 1.1.2, lines 50–141; `CBS 2168 + 2202 + 11327 + 12738 + 13386`, `BM 12845`).
  - **Lean rules:** `SumerianStratum.prototyping_refutes_very_good_and_fall_only`, `SumerianStratum.sumerian_prototyping_defeats_very_good`.

---

## 3. Phase 2 Intervention & the Transfer of Civilization
- **Two-Phase Bootstrap (Sheep & Grain):** In Phase 1, the baseline humans wander naked and graze on grass like wild animals, unable to feed the gods. The council intervenes with a Phase 2 upgrade, sending down **Sheep** (wool/clothing) and **Grain** (bread), drawing humans apart from the wild herds and enabling temple offerings.
  - **Citations:** *Debate Between Sheep and Grain* (ETCSL 5.3.2, lines 1–42; `CBS 14005`, `CBS 14078`, `CBS 6983 + 11085 + 15303`); parallel wild-to-civilized transition in Old Babylonian *Gilgamesh* (Pennsylvania Tablet `CBS 7771`, ~18th c. BCE: Enkidu).
  - **Lean rules:** `SumerianStratum.two_phase_bootstrap_fixes_bug`, `SumerianStratum.sheep_and_grain_transition`, `HumanBaselines.enkidu_defeats_sin_gated_civilization`.
- **The *Me* of Uruk:** Enki, keeper of the *me* (decrees of kingship, priesthood, law, crafts, music), hosts Inanna in Eridu, gets drunk, and gifts her the *me* for Uruk. When he sobers up and attempts to reclaim them, she outruns his envoys and docks safely at Uruk. Civilization thus transfers by intoxicated divine gift rather than illicit theft.
  - **Citations:** *Inanna and Enki* (ETCSL 1.3.1; `CBS 13571 + 13602 + 13617 + 13623 + 13629`, `CBS 15283`).
  - **Lean rules:** `SumerianStratum.inanna_me_defeats_enoch_illicit_tech`.
  - **Note on Apkallu:** The 7 antediluvian *Apkallu* sages (*Erra Epic* I 147; *Bīt Mēseri*) belong to **Stratum 3** (~8th–7th c. BCE) and are therefore excluded from the Stratum 0–2 origin layer.
- **Dilmun & the `ti` ("Rib" = "Life") Pun:** In divine-only Dilmun, Enki eats Ninhursag’s eight forbidden plants and falls ill in eight body parts, including his rib (`ti`). Ninhursag births **Ninti** (*Lady of the Rib* / *Lady of Life*) to heal him.
  - **Citations:** *Enki and Ninhursag* (ETCSL 1.1.1, lines 190–278; `CBS 4561`, Penn Museum).
  - **Lean rules:** `SumerianStratum.rib_life_pun_sumerian_not_hebrew`.

---

## 4. World Order, Divided Tongues, Hybrids & Mortality
- **Territorial Allotment:** Enki sets the world order, assigning lands, rivers, and crafts across the Near Eastern / Indian Ocean horizon (Sumer, Akkad, Elam, Martu, Dilmun, Magan, Meluhha) to the ruling deities. (The texts do not describe global racial or continental differentiation.)
  - **Citations:** *Enki and the World Order* (ETCSL 1.1.3; `CBS 4562`, `CBS 6888`, `CBS 6901`).
  - **Lean rules:** `SumerianStratum.enki_world_order_precedes_ugarit_and_deut`.
- **Language Fragmentation:** All humankind initially praises Enlil in one primeval tongue until Enki alters human speech into distinct regional languages.
  - **Citations:** *Enmerkar and the Lord of Aratta* (ETCSL 1.8.2.3, lines 136–155, Kramer reading; `CBS 10435`, `CBS 10436`, `CBS 13644`, `CBS 14232`, `CBS 15110`).
  - **Lean rules:** `SumerianStratum.enmerkar_defeats_babel_tower`.
  - **Audit caveat:** Modern Sumerologists (Vanstiphout, Alster, Mittermayer) debate whether lines 147–155 describe a past estrangement of speech (Kramer) or a future unification of speech under Enlil.
- **Antediluvian Longevity, Hybrids & Mortality:** Pre-flood kings reign for tens of thousands of years (up to 43,200 years for En-men-lu-ana of Bad-tibira), and divine–human hybrids like **Gilgamesh** (2/3 divine, 1/3 human) walk the earth alongside one-off steppe builds like Enkidu. Yet humanity misses immortality twice:
  1. **Adapa** is summoned to heaven and offered the Bread and Water of Life by Anu, but **obeys** his maker Enki’s warning and refuses them, remaining mortal.
  2. **Gilgamesh** retrieves the seabed plant of rejuvenation (*"Old Man Becomes Young"*), only for a serpent to steal it while he bathes.
  - Every unexempted mortal descends to **Kur**.
  - **Citations:** *Sumerian King List* (ETCSL 2.1.1; `WB 444` & `WB 62`, ~2100–1800 BCE); *Gilgamesh* OB (`CBS 7771` Penn Tablet & `YBC 2178` Yale Tablet, ~18th c. BCE) & SB Tablet I 48, Tablet XI (`K 3375`, British Museum, ~12th–10th c. BCE); *Myth of Adapa* (Amarna Tablet `EA 356` / `VAT 348`, ~1350 BCE).
  - **Lean rules:** `EarlyBronzeStrata.gilgamesh_majority_divine_hybrid`, `HumanBaselines.adapa_defeats_disobedience_only_mortality`, `MesopotamianParallels.gilgamesh_and_eden_shared_serpent_plant`, `HumanBaselines.unexempted_mortal_to_kur`, `HumanBaselines.lifespan_monotonic_decay`.

---

## 5. The Flood & Revised Post-Flood Terms
- **Overpopulation Trigger, Three Sabotaged Culls, Assembly Oath & Split Agency:** The self-replicating human population grows with no built-in cap until its clamor (*rigmu*) robs Enlil—now restored as chief executive—of sleep. Enlil first attempts **three targeted culls** spaced 1,200 years apart—plague (Namtar), drought (Adad), and a total sky/earth/sea blockade—and Enki sabotages all three (coaching Atrahasis to direct exclusive offerings to Namtar and Adad, then secretly loosening the sea-bolt at night). With every targeted cull bypassed, Enlil drives the **Assembly** into decreeing a Flood and binds the great gods by oath (An and Enlil decree it in *Eridu Genesis*; in *Atrahasis* II vii–viii Nintu consents and Enki is bound under protest). Because **Maker (Enki) ≠ Flood-Sender (Enlil)**, Enki warns **Ziusudra**—circumventing the direct-speech oath by speaking to a reed wall—with zero divine self-conflict.
  - **Citations:** *Eridu Genesis* (ETCSL 1.7.4; `CBS 10673`, Penn Museum, Nippur — bottom third of 6-column tablet, trad. ~2000 BCE, OB MS ~1650–1600 BCE); *Atrahasis* Tablets I–II & III i (`BM 78941 + 78943`, `BM 78942 + 78971`, ~1650–1600 BCE, Lambert & Millard).
  - **Audit note (Stratum 0 vs. Stratum 1 backfill):** Stratum 0 (`CBS 10673`) preserves only that the Assembly (An and Enlil) decreed the Flood, Enki warned Ziusudra via a wall, Ziusudra survived the 7-day storm and sacrificed to Utu, and An and Enlil settled him in Dilmun. Because the top two-thirds of `CBS 10673` are broken off, the overpopulation trigger, three sabotaged pre-Flood culls, coracle specs, and post-Flood breeding caps are **Stratum 1 backfills** (*Atrahasis* / `MS 3026`) filling non-contradicted gaps.
  - **Lean rules:** `EarlyBronzeStrata.three_cull_cycles_eq_one_sar`, `EarlyBronzeStrata.slow_single_enforcer_cull_fails`, `EarlyBronzeStrata.namtar_and_adad_both_flipped`, `EarlyBronzeStrata.putting_maker_on_watch_breaks_blockade`, `EarlyBronzeStrata.gilgamesh_targeted_checks_require_enki_truce`, `EarlyBronzeStrata.three_sabotaged_culls_force_flood_oath`, `EarlyBronzeStrata.atrahasisEscalation_verified`, `EarlyBronzeStrata.split_agency_defeats_merged_agency`, `EarlyBronzeStrata.splitAgencyWorld_no_self_conflict`, `RedactionAndCensorship.floodWarner_sanitization`.
- **The Round Coracle & God-Starvation Blowback:** Following Enki’s blueprint, the hero builds a massive **round reed-and-bitumen coracle** (*quffa*) and brings animals aboard to preserve life through the seven-day storm. Because the gods rely on human offerings for food, total annihilation immediately backfires—leaving the gods starving and crowding around the post-Flood sacrifice *"like flies."*
  - **Citations:** Old Babylonian Ark Tablet (**`MS 3026`**, Schøyen Collection, ~1900–1750 BCE, ed. I. Finkel 2014); *Atrahasis* Tablet III iv–v (`BM 78942 + 78971`); *Gilgamesh* SB XI 160–162 (`K 3375`, British Museum).
  - **Lean rules:** `EarlyBronzeStrata.arkTablet_defeats_genesis_shape`, `EarlyBronzeStrata.total_wipe_starves_gods`.
- **Assembly Complicity, Cover-Up Defeated & Unique Stable Equilibrium:**
  - **Collective complicity outweighs the later solo-Enlil cover-up:** In Stratum 1 (*Atrahasis* III iii–iv), Nintu explicitly confesses her own consent in the Assembly (*"How could I, with them, command total destruction in the Assembly?"*). Stratum 2 (*Gilgamesh* SB XI 168–170) drops her confession and scapegoats Enlil as acting *lā imtalku* ("without deliberation / recklessness"). Under Stratum 1 > Stratum 2, collective Assembly complicity defeats the later solo-scapegoat cover-up.
  - **Why neither god is formally punished:** Because the Assembly itself authorized the Flood, Enlil is **not** banished or demoted (unlike *Enlil and Ninlil*); he takes only a ritual/social sanction—Nintu lifts her **lapis-lazuli fly necklace**, swears never to forget, and bars him from the offering (*Atrahasis* III vi; *Gilgamesh* SB XI 163–169). When Enlil discovers a survivor and accuses Enki, Enki beats the oath-breach charge via the reed-wall / dream technicality (*Atrahasis* III vi; *Gilgamesh* XI 196–198), rebukes Enlil to demand targeted checks—lions, wolves, famine, or plague—instead (*Gilgamesh* SB XI 180–195), and escapes formal punishment. **Humanity** absorbs the permanent cost.
  - **Unique stable equilibrium (breeding capped with Maker buy-in):** Because wiping humans out starves the gods, uncapped breeding causes noise crises, and unilateral culls get sabotaged by Enki, the **only stable regime** is surviving humans + permanent reproductive caps co-designed by Enki and Nintu (barren women, the *Pāšittu* infant-snatching demon, and celibate priestess classes: *Atrahasis* III vii), paired with monotonic lifespan decay across later eras—not an unconditional rainbow covenant.
  - **Dilmun opened:** By rare decree, Ziusudra is exempted from Kur, granted eternal life, and settled in Dilmun—ending its pre-Flood divine-only status (*Eridu Genesis* ETCSL 1.7.4, Segment E; too fragmentary to preserve a post-flood vow).
  - **Territorial governance continues:** The ruling sons remain over their allotted territories.
  - **Citations:** *Eridu Genesis* (ETCSL 1.7.4, Segment E; `CBS 10673`); *Atrahasis* Tablet III iii–vii (`BM 78942 + 78971`); *Gilgamesh* SB Tablet XI 163–198 (`K 3375`, British Museum).
  - **Lean rules:** `EarlyBronzeStrata.atrahasis_complicity_defeats_gilgamesh_coverup`, `EarlyBronzeStrata.floodComplicity_coverup_sanitization`, `EarlyBronzeStrata.neither_god_formally_punished`, `EarlyBronzeStrata.mesopotamianFloodAccountability_consistent`, `EarlyBronzeStrata.unique_stable_equilibrium`, `EarlyBronzeStrata.atrahasisPostFloodEquilibrium_stable`, `EarlyBronzeStrata.atrahasis_postflood_defeats_unconditional_rainbow`, `RedactionAndCensorship.breeding_sanitization`, `HumanBaselines.lifespan_monotonic_decay`, `SumerianStratum.dilmun_temporal_fix`, `TextualPrecedence.splitCouncilWorld_consistent`.
