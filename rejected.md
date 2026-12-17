# Rejected Claims

Every claim below has been **formally defeated** in `FloodWatchers.lean` (`RejectedClaims.rejectedClaims`, verified by `rejectedClaims_all_verified`) under the rule **earlier stratum strictly outweighs later stratum** (`stratum earlier < stratum later`).

Entries are organized by the **stratum of the rejected claim** (Stratum 1 through Stratum 7; Stratum 0 and Stratum 3 currently have no defeated entries). Each entry states the exact logical conflict proven in Lean (`∀ w, ¬ (earlier.holds w ∧ later.holds w)`). Retired duplicate or superseded formalizations are logged separately at the bottom (`RejectedClaims.supersededDuplicates`).

---

## Stratum 1 — Old Babylonian (~1900–1600 BCE)

### 1. Igigi Armed Strike & Night Siege of Ekur (*Atrahasis* I 38–189)
- **Defeated by:** Stratum 0 — *Enki and Ninmah* (ETCSL 1.1.2, lines 12–29)
- **Later claim (Stratum 1):** The junior gods burn their tools and mount an armed night siege of Enlil’s temple Ekur (`ArmedSiegeOfEkur ∧ ¬ ResolvedPeacefullyViaNammuInApsu`), shifting the crisis to an Enlil/Anu war-council to set up rebel execution.
- **Earlier claim (Stratum 0):** The junior gods weep and complain, and Nammu carries their tears peacefully down to Enki in the Apsu for a direct technical fix (`ResolvedPeacefullyViaNammuInApsu ∧ ¬ ArmedSiegeOfEkur`).
- **Exact conflict:** A single world cannot satisfy both `¬ ArmedSiegeOfEkur` (Stratum 0) and `ArmedSiegeOfEkur` (Stratum 1). Also provably fails `ConservativeStratum1Extension`.
- **Lean proof:** `EarlyBronzeStrata.enkiAndNinmah_defeats_atrahasis_armed_strike`

### 2. Slaughter of Rebel God *Wê-ila* to Animate Clay (*Atrahasis* I 208–230)
- **Defeated by:** Stratum `-1` — Old Kingdom *Pyramid Texts* (`PT 600`, `PT 527`, Saqqara ~2375–2184 BCE; consistent with Stratum 0 *Enki and Ninmah* via `NorthAfricaStratum.pyramidTexts_consistent_with_stratum0`)
- **Later claim (Stratum 1):** A rebel junior god (*Wê-ila*) is executed so his flesh and blood can be mixed with clay (`GodSlainForCreation`).
- **Earlier claim (Stratum `-1`):** Primordial creation proceeds from the abyss waters and Great Ennead without any god being slain (`¬ GodSlainForCreation`).
- **Exact conflict:** Direct contradiction on `¬ GodSlainForCreation` (Stratum `-1`) vs. `GodSlainForCreation` (Stratum 1).
- **Scope note:** This defeats **only divine slaughter as a creation mechanism** (`GodSlainForCreation`), *not* blood sacrifice in general—Egypt practiced 1st Dynasty Abydos retainer sacrifice (~3000–2890 BCE), routine Old Kingdom temple bull/ox slaughter, and even divine-slaughter imagery in Unas's *Cannibal Hymn* (`PT 273–274`), none of which are cosmogonic creation myths.
- **Lean proof:** `NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter` *(supersedes the retired Stratum 0 duplicate `SumerianStratum.enkiAndNinmah_defeats_atrahasis_slaughter` and the retired Stratum 1 → Stratum 4 rule `ClayAndCommitteeBlood.committeeBlood_defeats_sanitized_dust`; see Retired Duplicates below)*

---

## Stratum 2 — Late Bronze Age (~1400–1100 BCE)

### 3. Solo-Enlil Flood Scapegoat Cover-Up (*Gilgamesh* SB XI 168–170)
- **Defeated by:** Stratum 1 — *Atrahasis* III iii–iv
- **Later claim (Stratum 2):** Erases Nintu’s confession and pins the Flood solely on Enlil acting without deliberation (`EnlilScapegoatedAsSolo ∧ ¬ MotherGoddessAdmitsComplicity`).
- **Earlier claim (Stratum 1):** The full Assembly voted the Flood oath and Nintu explicitly confesses her own complicity (`AssemblyVotedFlood ∧ MotherGoddessAdmitsComplicity ∧ ¬ EnlilScapegoatedAsSolo`).
- **Exact conflict:** Directly contradicts on `MotherGoddessAdmitsComplicity` vs. `¬ MotherGoddessAdmitsComplicity` (and `¬ EnlilScapegoatedAsSolo` vs. `EnlilScapegoatedAsSolo`).
- **Lean proof:** `EarlyBronzeStrata.atrahasis_complicity_defeats_gilgamesh_coverup`

---

## Stratum 3 — Early 1st Millennium BCE (~8th–7th c. BCE)

*No entries currently rejected from Stratum 3 (Hesiod and the Apkallu texts currently defeat later Stratum 5–6 claims rather than being defeated by Strata 0–2).*

---

## Stratum 4 — Biblical / Torah (~6th–5th c. BCE)

### 4. Erasure of the Divine Labor Crisis (Genesis 1–2 Stewardship Rewrite)
- **Defeated by:** Stratum 0 — *Enki and Ninmah* (ETCSL 1.1.2, lines 1–49)
- **Later claim (Stratum 4):** Humans are created as garden stewards with no prior junior-god canal-labor relief (`¬ JuniorGodsRelievedByHumans`).
- **Earlier claim (Stratum 0):** Junior gods dug the canals and humans were created specifically to relieve them (`JuniorGodsRelievedByHumans`).
- **Exact conflict:** Direct negation: `JuniorGodsRelievedByHumans` vs. `¬ JuniorGodsRelievedByHumans`.
- **Lean proof:** `SumerianStratum.sumerian_labor_defeats_genesis` (sanitization record: `SumerianStratum.humanLabor_sanitization`)

### 5. Creation Pronounced "Very Good" (Genesis 1:31)
- **Defeated by:** Stratum 0 — *Enki and Ninmah* (ETCSL 1.1.2, lines 50–141)
- **Later claim (Stratum 4):** All human creation is pronounced completely *"very good"* at creation, with frailty entering only via a later moral Fall (`AllCreatedVeryGood`, implying no impaired prototypes at creation).
- **Earlier claim (Stratum 0):** Drunken Enki and Ninmah deliberately mold six impaired prototypes plus non-viable Umul during the creation banquet (`∃ h, ImpairedAtCreation h`).
- **Exact conflict:** `AllCreatedVeryGood` (`∀ h, ¬ ImpairedAtCreation h`) contradicts the existential witness `∃ h, ImpairedAtCreation h`.
- **Lean proof:** `SumerianStratum.sumerian_prototyping_defeats_very_good`

### 6. Tower of Babel as Origin of Divided Languages (Genesis 11:1–9)
- **Defeated by:** Stratum 0 — *Enmerkar and the Lord of Aratta* (ETCSL 1.8.2.3, lines 136–155, Kramer reading)
- **Later claim (Stratum 4):** Language fragmentation is triggered by human rebellion building a sky-tower (`TriggeredByTowerRebellion`).
- **Earlier claim (Stratum 0):** Enki alters human speech directly with no rebellious tower (`¬ TriggeredByTowerRebellion`).
- **Exact conflict:** Direct negation: `¬ TriggeredByTowerRebellion` vs. `TriggeredByTowerRebellion`.
- **Lean proof:** `SumerianStratum.enmerkar_defeats_babel_tower`

### 7. Rectangular Wooden Barge Ark Geometry (Genesis 6:14–16)
- **Defeated by:** Stratum 1 — Old Babylonian Ark Tablet (`MS 3026`, ed. Finkel 2014)
- **Later claim (Stratum 4):** The Flood vessel is a 300×50×30 cubit rectangular barge (`shape = HullShape.rectangularBarge`).
- **Earlier claim (Stratum 1):** The Flood vessel is a massive round reed-and-bitumen coracle (*quffa*) (`shape = HullShape.roundCoracle`).
- **Exact conflict:** Distinct constructors of `HullShape`: `HullShape.roundCoracle ≠ HullShape.rectangularBarge`.
- **Lean proof:** `EarlyBronzeStrata.arkTablet_defeats_genesis_shape`

### 8. Merged Maker = Flood-Sender Deity (Genesis 6:6–7)
- **Defeated by:** Stratum 0 — *Eridu Genesis* (`CBS 10673`)
- **Later claim (Stratum 4):** The deity who made humans and the deity who decreed the Flood are identical (`∀ m f, MadeHumans m → OrderedFlood f → m = f`), forcing divine self-conflict/regret.
- **Earlier claim (Stratum 0):** Distinct deities fill the two roles—Enki makes/warns, Enlil/Assembly decrees (`∃ m f, m ≠ f ∧ MadeHumans m ∧ OrderedFlood f ∧ TippedOffHero m`).
- **Exact conflict:** Stratum 4 forces `m = f`, contradicting Stratum 0’s `m ≠ f`.
- **Lean proof:** `EarlyBronzeStrata.split_agency_defeats_merged_agency`

### 9. Unconditional Post-Flood Rainbow Covenant (Genesis 9:11–17)
- **Defeated by:** Stratum 1 — *Atrahasis* III vi–vii
- **Later claim (Stratum 4):** Post-Flood settlement is an unconditional vow never to flood again, without permanent reproductive caps (`UnconditionalVowNoFlood ∧ ¬ PopulationCapsInstalled`).
- **Earlier claim (Stratum 1):** Post-Flood settlement pairs Nintu’s lapis-lazuli fly necklace with permanent breeding caps (barrenness, *Pāšittu*, celibate priestesses) and no unconditional vow (`PopulationCapsInstalled ∧ ¬ UnconditionalVowNoFlood`).
- **Exact conflict:** Contradicts on both `¬ UnconditionalVowNoFlood` vs. `UnconditionalVowNoFlood` and `PopulationCapsInstalled` vs. `¬ PopulationCapsInstalled`.
- **Lean proof:** `EarlyBronzeStrata.atrahasis_postflood_defeats_unconditional_rainbow`

### 10. Sin-Gated Clothing and Civilization (Genesis 3:7)
- **Defeated by:** Stratum 1 — OB *Gilgamesh* Pennsylvania Tablet (`CBS 7771`)
- **Later claim (Stratum 4):** Transition from nakedness/wildness to clothing and culture requires prior moral sin (`∀ h, SeparatedFromAnimals h → CommittedMoralSin h`).
- **Earlier claim (Stratum 1):** Clay-formed Enkidu leaves the wild herds and becomes clothed/civilized through cultural initiation (bread, beer, garments) without committing moral sin (`∃ h, SeparatedFromAnimals h ∧ ¬ CommittedMoralSin h`).
- **Exact conflict:** Stratum 1’s sinless civilized witness `h` contradicts Stratum 4’s universal requirement `SeparatedFromAnimals h → CommittedMoralSin h`.
- **Lean proof:** `HumanBaselines.enkidu_defeats_sin_gated_civilization`

### 11. Disobedience as Sole Path to Lost Immortality (Genesis 3)
- **Defeated by:** Stratum 2 — *Myth of Adapa* (Amarna `EA 356`)
- **Later claim (Stratum 4):** Humanity misses immortality solely through disobedience (`∀ h, MissedImmortality h → DisobeyedCreator h`).
- **Earlier claim (Stratum 2):** Adapa misses the Bread and Water of Life specifically by *obeying* his creator Enki’s warning (`∃ h, MissedImmortality h ∧ ¬ DisobeyedCreator h`).
- **Exact conflict:** Adapa’s obedient witness contradicts Stratum 4’s universal `MissedImmortality h → DisobeyedCreator h`.
- **Lean proof:** `HumanBaselines.adapa_defeats_disobedience_only_mortality`

### 12. Sober-Only Deity Sanitization — Erasing Divine Beer-Intoxication (Genesis)
- **Defeated by:** Stratum 0 — *Enki and Ninmah* (ETCSL 1.1.2, lines 50–141) & *Inanna and Enki* (ETCSL 1.3.1); echoed in Stratum 2 *Book of the Heavenly Cow* (~1350–1290 BCE)
- **Later claim (Stratum 4):** Erases divine beer-intoxication completely (`SoberOmniscientOnly ∧ ¬ DeityIntoxicatedByBeer`), relocating post-crisis drunkenness onto the human survivor instead (Noah, Gen 9:20–21).
- **Earlier claim (Stratum 0):** Deities get drunk on beer and irreversibly alter human fate—Enki and Ninmah molding impaired prototypes at the creation banquet, and Enki drunkenly gifting the *me* to Inanna (`DeityIntoxicatedByBeer ∧ AltersHumanFate ∧ ¬ SoberOmniscientOnly`).
- **Exact conflict:** Direct contradiction on `DeityIntoxicatedByBeer` vs. `¬ DeityIntoxicatedByBeer` (and `¬ SoberOmniscientOnly` vs. `SoberOmniscientOnly`).
- **Lean proof:** `NorthAfricaStratum.sumerian_beer_defeats_genesis_sober_sanitization` (sanitization record: `NorthAfricaStratum.divineIntoxication_sanitization`)

---

## Stratum 5 — Hellenistic / Qumran / Masoretic Redaction (~3rd–1st c. BCE)

### 13. Lone-Creator Erasure of the Plural Divine Council (Masoretic Redaction)
- **Defeated by:** Stratum `-1` — Old Kingdom *Pyramid Texts* (`PT 600` §1655a–b, `PT 217`, Unas ~2375 BCE)
- **Later claim (Stratum 5):** Later Masoretic/monotheistic redaction collapses creation to a lone creator with no plural divine council (`¬ DivineCouncilPresent`), leaving Gen 1:26 (*"Let us make man in our image"*) and Gen 3:22 (*"like one of us"*) as un-erased fossils.
- **Earlier claim (Stratum `-1`):** A plural divine council (Great Ennead; consistent with Stratum 0's Assembly of 50) presides at creation (`DivineCouncilPresent`).
- **Exact conflict:** Direct contradiction on `DivineCouncilPresent` (Stratum `-1`) vs. `¬ DivineCouncilPresent` (Stratum 5).
- **Lean proof:** `NorthAfricaStratum.pyramidTexts_defeats_lone_creator` (sanitization record: `NorthAfricaStratum.pluralCreation_sanitization`)

### 14. MT Deut 32:8 "Sons of Israel" Scribal Alteration (Masoretic Text)
- **Defeated by:** Stratum 4 — Pre-Masoretic Deut 32:8 (`4QDeut^j`, LXX; cf. `4QDeut^q` at Deut 32:43)
- **Later claim (Stratum 5):** Nations are apportioned according to the number of the *"sons of Israel"* (`AllottedBySonsOfIsrael`, excluding divine-council allotment).
- **Earlier claim (Stratum 4):** Nations are apportioned according to the number of the *"sons of God"* (`AllottedBySonsOfGod`).
- **Exact conflict:** The two apportionment formulas are mutually exclusive (`¬ (AllottedBySonsOfGod ∧ AllottedBySonsOfIsrael)`).
- **Lean proof:** `TextualPrecedence.dssDeut32_defeats_mt`

### 15. Illicit Watcher Theft of Civilization & Arts (Aramaic *1 Enoch* 7–8)
- **Defeated by:** Stratum 0 — *Inanna and Enki* (ETCSL 1.3.1)
- **Later claim (Stratum 5):** High civilization (metallurgy, arts, decrees) reaches humanity via illicit Watcher rebellion/theft (`IllicitRebelTransfer ∧ ¬ GiftedByKeeper`).
- **Earlier claim (Stratum 0):** Enki (keeper of the *me*) drunkenly gifts the decrees of civilization to Inanna for Uruk (`GiftedByKeeper ∧ ¬ IllicitRebelTransfer`).
- **Exact conflict:** Direct contradiction on `¬ IllicitRebelTransfer` vs. `IllicitRebelTransfer` (and `GiftedByKeeper` vs. `¬ GiftedByKeeper`).
- **Lean proof:** `SumerianStratum.inanna_me_defeats_enoch_illicit_tech`

### 16. Executive Immunity from Abyss Banishment (*1 Enoch* Watcher Paradigm)
- **Defeated by:** Stratum 0 — *Enlil and Ninlil* (ETCSL 1.2.1, lines 53–62)
- **Later claim (Stratum 5):** Only subordinate Watchers can be cast into the underworld abyss; the chief executive is immune (`∀ d, ChiefExecutive d → ¬ BanishedToKur d`).
- **Earlier claim (Stratum 0):** The Assembly of Fifty arrests chief executive Enlil himself in Nippur for sexual impurity and banishes him to Kur (`∃ d, ChiefExecutive d ∧ BanishedToKur d`).
- **Exact conflict:** Enlil’s banishment witness `∃ d, ChiefExecutive d ∧ BanishedToKur d` directly contradicts `∀ d, ChiefExecutive d → ¬ BanishedToKur d`.
- **Lean proof:** `PreHumanEpoch.prehuman_enlil_precedent_and_sanitization`

### 17. Post-Fall-Only Human Fertility (*Jubilees* 3 / `4QJub`)
- **Defeated by:** Stratum 0 — *Enki and Ninmah* (ETCSL 1.1.2, lines 25–49)
- **Later claim (Stratum 5):** Human reproduction begins only after expulsion from Eden (`¬ Day1Fertile`).
- **Earlier claim (Stratum 0):** Gestation through Nammu and the seven birth-goddesses produces viable, fertile human lines from Day One (`Day1Fertile`).
- **Exact conflict:** Direct negation: `Day1Fertile` vs. `¬ Day1Fertile`.
- **Lean proof:** `SumerianStratum.nammu_wombs_defeat_post_fall_breeding`

### 18. Childbirth & Family Institutions as Post-Fall Origin (*Jubilees* 3)
- **Defeated by:** Stratum 1 — *Atrahasis* I 260–305
- **Later claim (Stratum 5):** Childbirth and family institutions originate only after the Fall (`ChildbirthIsPostFallCurse ∧ ¬ NineDayBirthBrickRitual`; Genesis 1:28 is pre-Fall and Gen 3:16 only intensifies pain, whereas *Jubilees* 3 explicitly delays procreation until post-Eden).
- **Earlier claim (Stratum 1):** Ten-month lunar gestation, the 9-day birth-brick (*libittu*) ritual, and marriage rejoicing are instituted at creation (`TenMonthLunarGestation ∧ NineDayBirthBrickRitual ∧ MarriageAtCreation ∧ ¬ ChildbirthIsPostFallCurse`).
- **Exact conflict:** Direct negation on `¬ ChildbirthIsPostFallCurse` vs. `ChildbirthIsPostFallCurse`.
- **Lean proof:** `EarlyBronzeStrata.atrahasis_birth_institutions_defeat_postfall_origin`

### 19. Demonization of Nephilim / Divine–Human Hybrids as Cursed Mutants (*1 Enoch* 7–15 & *Book of Giants* `4Q530`)
- **Defeated by:** Stratum 1 — OB *Gilgamesh* (and echoed in Stratum 4 Genesis 6:4 *"mighty men of old, men of renown"*)
- **Later claim (Stratum 5):** Writes divine–human hybrids off as cursed, cannibalistic abominations whose disembodied spirits become demons (`HybridExists ∧ CursedAbomination ∧ ¬ RenownedHeroicLineage`) — with Qumran `4Q530` literally naming Gilgamesh as one of the giants.
- **Earlier claim (Stratum 1):** Divine–human hybrids (2/3-divine Gilgamesh) are renowned, heroic rulers, not cursed abominations (`HybridExists ∧ RenownedHeroicLineage ∧ ¬ CursedAbomination`).
- **Exact conflict:** Direct contradiction on `¬ CursedAbomination` vs. `CursedAbomination` (and `RenownedHeroicLineage` vs. `¬ RenownedHeroicLineage`).
- **Lean proof:** `EarlyBronzeStrata.gilgamesh_defeats_enoch_demonized_nephilim` (sanitization record: `EarlyBronzeStrata.nephilimDemonization_sanitization`)

### 20. Watcher / Nephilim Corruption as Trigger for the Flood (*1 Enoch* 10)
- **Defeated by:** Stratum 1 — *Atrahasis* Tablets I–II (`BM 78941 + 78943`, `BM 78942 + 78971`)
- **Later claim (Stratum 5):** Rewrites the Flood as a moral purge triggered by rebel Watchers and their hybrid offspring (`WatcherHybridCorruptionTrigger ∧ ¬ OverpopulationTrigger`).
- **Earlier claim (Stratum 1):** The Flood is triggered by uncapped human overpopulation/noise (*rigmu*) after Enki sabotages three targeted culls (`OverpopulationTrigger ∧ ¬ WatcherHybridCorruptionTrigger`).
- **Exact conflict:** Direct contradiction on `¬ WatcherHybridCorruptionTrigger` vs. `WatcherHybridCorruptionTrigger` (and `OverpopulationTrigger` vs. `¬ OverpopulationTrigger`).
- **Lean proof:** `EarlyBronzeStrata.atrahasis_overpop_defeats_enoch_watcher_flood`

### 21. Condemned Culture-Bringer Valence (*1 Enoch* 8–10 Azazel vs. Hesiod's Prometheus)
- **Defeated by:** Stratum 3 — Hesiod (*Theogony* 507–616, *Works and Days* 42–105, ~700 BCE)
- **Later claim (Stratum 5):** Reframes the forbidden-tech bringer as a condemned corruptor rather than humanity's benefactor (`∃ x, GivesForbiddenTech x ∧ ¬ JudgedHeroic x`).
- **Earlier claim (Stratum 3):** The culture-bringer who defies the sky-god to give humanity forbidden tech is judged heroic (`∀ x, GivesForbiddenTech x → JudgedHeroic x`).
- **Exact conflict:** The existential witness `∃ x, GivesForbiddenTech x ∧ ¬ JudgedHeroic x` contradicts the universal `∀ x, GivesForbiddenTech x → JudgedHeroic x`.
- **Lean proof:** `(RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.cultureBringer_sanitization).1`

### 22. Uncommissioned Rebel Watchers (*1 Enoch* 6 vs. Commissioned *Apkallu*)
- **Defeated by:** Stratum 3 — *Apkallu* texts (*Erra Epic* I 147, 162 & *Bīt Mēseri*, ~8th–7th c. BCE)
- **Later claim (Stratum 5):** Erases any prior divine commission so the Watchers are uncommissioned rebels from the start (`¬ OriginallyCommissioned`).
- **Earlier claim (Stratum 3):** The heavenly culture-bringers (*apkallū*) were legitimately commissioned by Enki to instruct humanity before later overstepping (`OriginallyCommissioned`).
- **Exact conflict:** Direct negation: `OriginallyCommissioned` vs. `¬ OriginallyCommissioned`.
- **Lean proof:** `(RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.apkalluCommission_sanitization).1`

### 23. Strict All-Sin-from-Azazel Reading (*1 Enoch* 10:8 vs. Genesis 3)
- **Defeated by:** Stratum 4 — Genesis 3
- **Later claim (Stratum 5):** Under `WatchersOnlyFromJared` (Watchers descend only in Jared's days), a strict literal reading of *1 Enoch* 10:8 (*"to Azazel ascribe all sin"*) requires active Watchers for any sin (`StrictAzazelAllSin`).
- **Earlier claim (Stratum 4):** Sin already enters humanity in Eden (`Gen3_SinInEden`), generations before Jared's days.
- **Exact conflict:** Under `WatchersOnlyFromJared`, `Gen3_SinInEden` and `StrictAzazelAllSin` cannot both hold (`OriginOfSin.eden_vs_strict_azazel`).
- **Lean proof:** `TextualPrecedence.gen3_defeats_strict_azazel`

### 24. Strictly Pre-Flood-Only Nephilim (*1 Enoch* vs. Numbers 13:33)
- **Defeated by:** Stratum 4 — Numbers 13:33
- **Later claim (Stratum 5):** Under `Gen7_23` (all non-Ark flesh perishes) and `NoNephilOnArk`, the Enochic view restricts Nephilim strictly to the pre-Flood era (`OnlyPreFlood`).
- **Earlier claim (Stratum 4):** Numbers 13:33 taken as a literal report attests Nephilim living in Canaan after the Flood (`Num13_33`).
- **Exact conflict:** Under `Gen7_23 ∧ NoNephilOnArk`, `Num13_33` and `OnlyPreFlood` cannot both hold (`Nephilim.puzzle`).
- **Lean proof:** `TextualPrecedence.numbers_defeats_dss_only_preflood`

---

## Stratum 6 — 1st c. BCE – 2nd c. CE

### 25. Gadreel in Eden (*Parables of Enoch* 69:6)
- **Defeated by:** Stratum 5 — Qumran Aramaic *1 Enoch* 6:6 (`4Q201–202`, `4Q204–206`)
- **Later claim (Stratum 6):** A fallen Watcher (Gadreel) is already present in Eden to lead Eve astray (`WatcherInEden`).
- **Earlier claim (Stratum 5):** The Watchers descend on Mount Hermon only in the days of Jared, generations after Eden (`WatchersOnlyFromJared`, which entails `¬ WatcherInEden`).
- **Exact conflict:** `WatchersOnlyFromJared` rules out any Watcher presence during Eden, contradicting `WatcherInEden`.
- **Lean proof:** `TextualPrecedence.dssEnoch_defeats_gadreel_in_eden`

### 26. Rebel-Titan Son on the Ark (Pseudo-Apollodorus, *Bibliotheca* 1.7.2)
- **Defeated by:** Stratum 4 — Genesis 6–7 (and Stratum 5 Qumran *1 Enoch* / *1QapGen*)
- **Later claim (Stratum 6):** The Flood survivor (Deucalion) is the son of the rebel benefactor (Prometheus) (`RebelLineageOnArk`).
- **Earlier claim (Stratum 4):** The Flood purges rebel/corrupted lineage; the Ark survivor is strictly uncorrupted (`¬ RebelLineageOnArk`).
- **Exact conflict:** Direct negation: `¬ RebelLineageOnArk` vs. `RebelLineageOnArk`.
- **Lean proof:** `GreekMythos.genesis_noah_purity_defeats_apollodorus_deucalion`

---

## Stratum 7 — Late Antiquity (4th–5th c. CE)

### 27. Humans Created Immortal Until a Moral Fall (Late Antiquity / Augustine)
- **Defeated by:** Stratum 1 — OB *Gilgamesh* Sippar Tablet (`VAT 4105 + BM 96974`, col. iii 1–14)
- **Later claim (Stratum 7):** Humans were created immortal and death entered solely via a moral Fall (`CreatedImmortalUntilSin ∧ ¬ MortalityAssignedAtInit`; Genesis 3:22 itself presupposes baseline mortality without the Tree of Life).
- **Earlier claim (Stratum 1):** Siduri states death was assigned to mankind at creation while the gods kept eternal life (`MortalityAssignedAtInit ∧ LifeRetainedByGods ∧ ¬ CreatedImmortalUntilSin`).
- **Exact conflict:** Direct contradiction on `MortalityAssignedAtInit` vs. `¬ MortalityAssignedAtInit` (and `¬ CreatedImmortalUntilSin` vs. `CreatedImmortalUntilSin`).
- **Lean proof:** `EarlyBronzeStrata.siduri_defeats_fall_caused_mortality`

### 28. Original Sin — *Peccatum Originale* (Augustine ~396–430 CE, Council of Carthage 418 CE)
- **Defeated by:** Stratum 0 — *Enki and Ninmah* (ETCSL 1.1.2, lines 50–141) & Stratum 1 — OB *Gilgamesh* Sippar Tablet (`VAT 4105 + BM 96974`, col. iii 1–14); consistent with Stratum `-1` *Pyramid Texts* (`PT 571`)
- **Later claim (Stratum 7):** Mortality, congenital frailty, and inherited guilt enter humanity biologically through a single ancestral Fall (`InheritedGuiltFromOneFall ∧ ¬ MortalityBuiltInAtCreation ∧ ¬ FrailtyBuiltInAtCreation`), built on the Old Latin rendering of Paul’s Greek *eph' hō* ("because") in Romans 5:12 as *in quo* ("in whom [Adam] all sinned").
- **Earlier claim (Stratum 0 / Stratum 1):** Both mortality and congenital physical frailty were built into humanity at creation, with no biologically inherited guilt (`MortalityBuiltInAtCreation ∧ FrailtyBuiltInAtCreation ∧ ¬ InheritedGuiltFromOneFall`).
- **Exact conflict:** Direct contradiction on `¬ InheritedGuiltFromOneFall` vs. `InheritedGuiltFromOneFall`, `MortalityBuiltInAtCreation` vs. `¬ MortalityBuiltInAtCreation`, and `FrailtyBuiltInAtCreation` vs. `¬ FrailtyBuiltInAtCreation`.
- **Lean proof:** `HumanBaselines.stratum0_defeats_augustine_original_sin` (sanitization record: `HumanBaselines.originalSin_sanitization`; retired Stratum 1 duplicate `HumanBaselines.siduri_defeats_augustine_original_sin` logged below)

---

## Retired Duplicate / Superseded Formalizations

Every entry below was formally audited, retired from active Lean rules to eliminate duplicate or conflicting formalizations, and recorded in `RejectedClaims.supersededDuplicates` (verified by `RejectedClaims.supersededDuplicates_all_valid`: every retired rule is replaced by a canonical rule at an equal or strictly earlier stratum).

| # | Retired Rule (Stratum) | Canonical Replacement (Stratum) | Reason |
|---|---|---|---|
| D1 | `ClayAndCommitteeBlood.committeeBlood_defeats_sanitized_dust` + `committeeBlood_sanitization` (Stratum 1) | `NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter` (Stratum `-1`) | **Internal tension:** treated Stratum 1 slain-god blood (*Wê-ila*) as winning over Genesis even though Stratum `-1` *Pyramid Texts* already defeat divine slaughter. `ClayAndCommitteeBlood` remains strictly conditional. |
| D2 | `SumerianStratum.enkiAndNinmah_defeats_atrahasis_slaughter` (Stratum 0) | `NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter` (Stratum `-1`) | **Duplicate defeat:** superseded by the strictly earlier Stratum `-1` *Pyramid Texts* proof (Stratum 0 remains consistent via `pyramidTexts_consistent_with_stratum0`). |
| D3 | `RedactionAndCensorship.humanLabor_sanitization` on `HumanOriginMyth` (Stratum 1) | `SumerianStratum.sumerian_labor_defeats_genesis` + `SumerianStratum.humanLabor_sanitization` (Stratum 0) | **Duplicate + defeated premise:** anchored to Stratum 1 *Atrahasis* and proved its conflict via defeated `ContainsRebelGodBlood`; consolidated onto Stratum 0 `LaborCrisisWorld`. |
| D4 | `MesopotamianParallels.atrahasis_defeats_genesis_warner` + `RedactionAndCensorship.floodWarner_sanitization` (Stratum 1) | `EarlyBronzeStrata.split_agency_defeats_merged_agency` + `EarlyBronzeStrata.floodWarner_sanitization` (Stratum 0) | **Duplicate defeat:** Stratum 1 `FloodTradition` duplicate consolidated onto Stratum 0 *Eridu Genesis* `FloodAgencyWorld`. |
| D5 | `RedactionAndCensorship.breeding_sanitization` on `BreedingModel` (Stratum 1) | `EarlyBronzeStrata.atrahasis_postflood_defeats_unconditional_rainbow` + `EarlyBronzeStrata.postFloodSettlement_sanitization` (Stratum 1) | **Duplicate model:** merged `BreedingModel` into `PostFloodSettlement` so there is one canonical post-Flood settlement rule. |
| D6 | `RedactionAndCensorship.pluralCreation_sanitization` on `Creation.Scene` (Stratum 1) | `NorthAfricaStratum.pyramidTexts_defeats_lone_creator` + `NorthAfricaStratum.pluralCreation_sanitization` (Stratum `-1`) | **Duplicate defeat:** Stratum 1 *Atrahasis* duplicate consolidated onto Stratum `-1` *Pyramid Texts* (Great Ennead). |
| D7 | `GreekMythos.dss_noah_purity_defeats_apollodorus_deucalion` (Stratum 5) | `GreekMythos.genesis_noah_purity_defeats_apollodorus_deucalion` (Stratum 4) | **Redundant double-defeat:** same target (`deucalionRebelOnArkClaim`); superseded by earlier Stratum 4 Genesis defeat. |
| D8 | `HumanBaselines.siduri_defeats_augustine_original_sin` (Stratum 1) | `HumanBaselines.stratum0_defeats_augustine_original_sin` (Stratum 0) | **Redundant double-defeat:** same target (`augustineOriginalSinClaim`); superseded by earlier Stratum 0 *Enki and Ninmah* defeat. |
| D9 | `GeologicRecord.gebeleinManAGingerHairBCE` (`BM EA 32751`, ~3400 BCE, Stratum `-2`) | `GeologicRecord.motalaSHGLightHairBCE` (aDNA `6000` BCE) + `GeologicRecord.ramessesIIRedHairBCE` (`CG 61078` microscopy `1213` BCE, Stratum `-2`) | **Taphonomic bleaching risk:** dark hair buried in hot alkaline Egyptian sand can oxidize/bleach toward ginger without melanosome microscopy or aDNA; retired from active proofs in favor of rock-solid aDNA and forensically verified microscopy. |
| D10 | Karelia/Samara EHG (~8000–5500 BCE) & Cheddar Man/Loschbour/La Braña WHG (~8000–5000 BCE, Stratum `-2`) | `GeologicRecord.afontovaGora3BlondAlleleBCE` (`15000` BCE) + `GeologicRecord.villabruna1BlueEyeAlleleBCE` (`12000` BCE) + `GeologicRecord.motalaSHGLightHairBCE` (`6000` BCE, Stratum `-2`) | **Redundant intermediate benchmarks:** `KITLG` blond and `HERC2` blue-eye alleles are already anchored strictly earlier by Afontova Gora 3 and Villabruna 1, and combined `HERC2`/`KITLG`/`MC1R` by Motala SHG. |
| D11 | El Sidrón / Monte Lessini Neanderthals (~45000 BCE, independent `MC1R` Arg307Gly, Stratum `-2`) | `GeologicRecord.motalaSHGLightHairBCE` (`6000` BCE *Homo sapiens* `MC1R`, Stratum `-2`) | **Outgroup exclusion:** independent Neanderthal `MC1R` mutation (Lalueza-Fox et al., *Science* 2007) not inherited by modern *Homo sapiens*. |
| D12 | Queen Hetepheres II painted relief (Giza `G 7530–7540`, ~2550 BCE, Stratum `-1`) | `GeologicRecord.afontovaGora3BlondAlleleBCE` (`15000` BCE aDNA, Stratum `-2`) + `KV 17` Seti I Libyans (~1290 BCE unambiguous painting) | **Iconographic ambiguity:** modern Egyptologists debate whether the yellow/red-striped depiction shows blond hair or a ceremonial linen headcloth/wig. |
| D13 | Pyramids as pre-Flood knowledge vaults (Medieval King Saurid / Al-Mas'udi / *Akhbar al-Zaman*, ~9th–15th c. CE, Stratum `8`) | `NorthAfricaStratum.pyramidTextsCosmosClaim` (Stratum `-1` *Pyramid Texts*) | **Late medieval legend:** ~3,300+ years after Old Kingdom pyramids, fusing Josephus's two Sethian pillars with Giza; strictly defeated by Stratum `-1` *Pyramid Texts* (royal resurrection/star-ascent, no Flood myth). |
| D14 | Norse *Edda* Ymir slaughter & Bergelmir blood-deluge (~1220–1270 CE, Stratum `8`) | `NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter` (Stratum `-1`) | **Late medieval outside corpus:** ~3,300+ years after Stratum `0` Sumer in Christian-era Iceland; slain-primordial-being creation is defeated by Stratum `-1` non-violent creation. |
| D15 | Archbishop Ussher `2350 BCE` global Flood bottleneck (1650 CE, Stratum `8`; formerly misattributed to `Source.genesis`) | `GeologicRecord.out_of_africa_bottleneck_chain` (Stratum `-2` genomics: ~60,000 BP OOA bottleneck) | **Anachronistic misattribution:** Genesis gives only relative AM 1656, never `2350 BCE` (Ussher 1650 CE). A `2350 BCE` single-family global bottleneck is defeated by Stratum `-2` genomics. |
| D16 | `GeologicRecord.universalUniformPhenotypeClaim` (`Source.genesis` misattribution, Stratum `4`) | `GeologicRecord.adna_refutes_uniform_phenotype` (Stratum `-2` source-free logical check) | **Strawman misattribution:** Genesis never claims all humans had black hair and brown eyes (Gen 25:25 calls Esau *"red"*). Replaced by a source-free logical check. |
| D17 | Unstated human-only digger assumption on prehistoric infrastructure (Stratum `-2` anti-pattern) | `GeologicRecord.watcher_fallback_soundness` + `GeologicRecord.unattributed_infra_admits_watchers` (Stratum `-2`) | **Methodological error (example of what not to do):** assuming Stratum `-2` earthworks/canals prove human workers without direct skeletal or iconographic proof violates our epistemic rule; only sites with direct human proof (`Nazlet Khater 4`, `Scorpion Macehead`) are human-attributed, while the other 19 cataloged projects (including all 5 American sites) remain open to Watcher attribution. |
| D18 | Global biological reading of *"humans not needed until difficult canals"* (no *Homo sapiens* before ~5700 BCE, Stratum `-2`) | `GeologicRecord.difficulty_threshold_fork` + `GeologicRecord.nazletKhaterDirectHumanMiningBCE` (`31000` BCE, Stratum `-2`) | **Refuted by Stratum `-2` fossils/archaeology:** Jebel Irhoud (`315 ka`) and Nazlet Khater 4 (`31,000` BCE, `NK2` *Homo sapiens* mining burial) predate Choga Mami (`5,700` BCE) by >25,000 years. Only the regional difficulty-threshold reading (Watchers handling pre-threshold works until perpetual alluvial silt-dredging required a regional human workforce) survives. |
