# Primary Sources by Stratum (Asserted Witnesses)

This document catalogs the **asserted primary witnesses** organized by stratum as formalized in `FloodWatchers.lean` (`TextualPrecedence.Source` and `TextualPrecedence.stratum`). It includes **only sources contributing positive assertions** to the model; sources and claims that are formally defeated/rejected are tracked separately in [rejected.md](rejected.md).

## Scope & Methodological Notes

- **Assertions only:** Purely rejected witnesses (such as MT Deut 32:8 `Source.deuteronomy`, *Parables of Enoch* `Source.enochParables`, Pseudo-Apollodorus `Source.apollodorus`, and Augustine `Source.augustine`) and rejected sub-claims from otherwise retained texts are excluded here and logged in [rejected.md](rejected.md).
- **Composition date vs. manuscript date:** Textual strata (`-1` through `6`) are ordered by **composition / textual-era date**, not by the physical age of the surviving copy. Most Stratum 0 Sumerian compositions survive on Old Babylonian (19th–17th c. BCE) Nippur school tablets, and several Stratum 2 compositions survive primarily on 7th c. BCE Neo-Assyrian copies. Both dates are listed where they differ.
- **Modeled vs. auxiliary sources:** Each entry indicates its Lean constructor in `TextualPrecedence.Source`. Primary texts referenced directly in `FloodWatchers.lean` without their own `Source` constructor (*Inanna's Descent*, *4QInstruction / 4Q417*, *Berossus*) are marked **Auxiliary reference**.

---

## Stratum -2 — Geologic / Physical Record (Pre-Textual Floor)

*Named, radiometrically dated physical benchmarks establishing the absolute floor (`GeologicRecord.stratum_ge_neg2`). Formally asserts only that Earth strictly precedes humans; provably agnostic on the Watchers (`GeologicRecord.geologic_agnostic_on_watchers`, `corpus_watcher_counts_zero_expected_fossils`).*

- **Radiometric Earth & Hominin Benchmarks** — `Source.geologicRecord`
  - **Primary Specimens & Measurements:**
    - **Canyon Diablo meteorite** (`Pb-Pb` isochron, Patterson 1956): **~4,540,000,000 yrs BP** (Earth formation).
    - **Jack Hills detrital zircon** (Western Australia, `U-Pb`, Wilde et al. 2001; Valley et al. 2014): **~4,374,000,000 yrs BP** (oldest terrestrial crust mineral).
    - **Jebel Irhoud `Irhoud 1–11`** (Morocco, TL/ESR, Hublin et al. / Richter et al., *Nature* 2017): **~315,000 yrs BP** (earliest known anatomically modern *Homo sapiens*).
  - **Role in model:** Establishes `EarthPrecedesHumans` (`315,000 < 4,374,000,000 < 4,540,000,000`), consistent with Stratum `-1` (`PT 571`) and Stratum `0` (`PreHumanEpoch`); establishes the taphonomic zero-expected-fossil bound for small populations (50–200).
- **Pre-Literate Mesopotamian Temple-Provisioning Archaeology** — `Source.geologicRecord`
  - **Primary Sites & Archives:**
    - **Eridu Temple VII–VI** (southern Iraq, Ubaid period, ~4000–3500 BCE): earliest monumental elevated mudbrick temple platforms at Enki's traditional cult center.
    - **Uruk Anu Ziggurat / White Temple** (Warka, Uruk period, ~3500–3100 BCE): pre-ziggurat stepped mudbrick temple platform.
    - **Uruk IV–III Proto-Cuneiform Accounting Tablets** (`ATU` / `MSVO` archives, ~3200–3000 BCE): administrative ration and offering records tracking barley, beer, sheep, and corvée labor around the temple.
  - **Role in model:** Physically corroborates that elevated temple platforms at Eridu/Uruk and organized grain/sheep/beer provisioning preceded both Stratum `-1` (*Pyramid Texts*, ~2375 BCE) and Stratum `0` Sumerian literature (~2100–1900 BCE), while remaining strictly agnostic on whether deities literally inhabited the shrines (`GeologicRecord.temple_provisioning_archaeology_precedes_texts`, `GeologicRecord.archaeology_corroborates_institutions_agnostic_on_deities`).

---

## Stratum -1 — North Africa: Old Kingdom Egypt (~2375–2184 BCE)

*Old Kingdom royal funerary inscriptions carved in limestone at Saqqara — the earliest deciphered mythological corpus, strictly preceding Stratum 0 Sumerian literary tablets (~2100–1900 BCE).*

- ***Pyramid Texts*** — `Source.pyramidTexts`
  - **Catalog & Witnesses:** Saqqara royal pyramids of **Unas** (~2375–2345 BCE), **Teti**, **Pepi I** (~2332–2283 BCE), **Merenre**, and **Pepi II** (~2278–2184 BCE); specifically **`PT 217`** (Unas), **`PT 486`** (§1040a–d, Pepi I), **`PT 527`** (§1248a–d, Pepi I), **`PT 571`** (§1466b–d, Pepi I), and **`PT 600`** (§1652a–1655b, Pepi II).
  - **Dating:** ~2375–2184 BCE (5th–6th Dynasties, Old Kingdom Egypt).
  - **Role in model:** Primordial abyssal waters (`Nun`), pre-human cosmos (sky & earth preceding humans in `PT 571`), plural divine council (Great Ennead in `PT 600`, `PT 217`), creation without divine slaughter (`PT 527`, `PT 600`), and baseline mortality with rare exemption (`PT 571`, `PT 217`).

---

## Stratum 0 — Sumerian (~2100–1900 BCE)

*Ur III / Isin–Larsa literary tradition, preserved primarily on Old Babylonian Nippur tablets (~18th–17th c. BCE). Standard composite corpus: Electronic Text Corpus of Sumerian Literature (ETCSL).*

- ***Enki and Ninmah*** — `Source.enkiAndNinmah`
  - **Catalog & Witnesses:** ETCSL `1.1.2`; `CBS 2168 + 2202 + 11327 + 12738 + 13386 + N 1889`, `CBS 2210`, `BM 12845` (principal Nippur / OB witnesses).
  - **Dating:** Tradition ~2100–1900 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Junior gods' canal-labor crisis; peaceful mediation via Nammu in the Apsu; Apsu-clay creation by Nammu, Ninmah, and the seven birth-goddesses (*Šassūrātu*); drunken banquet prototypes (six impaired humans + Umul).

- ***Enki and Ninhursag*** — `Source.enkiAndNinhursag`
  - **Catalog & Witnesses:** ETCSL `1.1.1`; `CBS 4561` (Penn Museum, Nippur).
  - **Dating:** Tradition ~2000 BCE; OB MS ~18th–17th c. BCE.
  - **Role in model:** Pre-human divine-only Dilmun; Enki's eight forbidden plants; the Sumerian `ti` ("rib" / "life") pun in the birth of **Ninti** (*Lady of the Rib* / *Lady of Life*).

- ***Eridu Genesis*** *(Sumerian Flood Story)* — `Source.eriduGenesis`
  - **Catalog & Witnesses:** ETCSL `1.7.4`; `CBS 10673` (Penn Museum, Nippur — bottom third of a 6-column tablet).
  - **Dating:** Tradition ~2000 BCE; OB MS ~1650–1600 BCE (ed. Jacobsen 1981).
  - **Role in model:** Assembly decree of the Flood (An and Enlil); Enki's reed-wall warning to Ziusudra; 7-day storm; Ziusudra granted immortality and admitted to Dilmun (Segment E).

- ***The Song of the Hoe*** *(Creation of the Pickaxe)* — `Source.songOfTheHoe`
  - **Catalog & Witnesses:** ETCSL `5.5.4`; principal witnesses include `CBS 8111`, `CBS 13122`, `CBS 13382`, `CBS 13864` (Penn Museum, Nippur) and `BM 80170` (British Museum).
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Alternative Sumerian human-origin mechanism (Enlil's pickaxe at *Uzumua*, humans sprouting from the earth), contrasted with womb-gestation in `SumerianStratum.origin_mechanisms_exclusive`.

- ***Enmerkar and the Lord of Aratta*** — `Source.enmerkar`
  - **Catalog & Witnesses:** ETCSL `1.8.2.3`, lines 136–155; `CBS 10435`, `CBS 10436`, `CBS 13644`, `CBS 14232`, `CBS 15110`.
  - **Dating:** Tradition ~2100–2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Primeval single tongue praising Enlil, followed by Enki altering human speech without a rebellious tower.
  - **Audit note:** Follows Kramer's past-tense estrangement reading; modern Sumerologists (Vanstiphout, Alster, Mittermayer) debate whether lines 147–155 describe past speech fragmentation or future speech unification under Enlil.

- ***Sumerian King List*** — `Source.sumerianKingList`
  - **Catalog & Witnesses:** ETCSL `2.1.1`; `WB 444` (Weld-Blundell Prism, Ashmolean Museum, ~1817–1800 BCE) and `WB 62` (Larsa tablet, Ashmolean Museum, ~2000 BCE).
  - **Dating:** Ur III / Isin–Larsa tradition (~2100–1800 BCE).
  - **Role in model:** Antediluvian longevity baseline (reigns measured in *sars* of 3,600 years; monotonic post-Flood decay); `WB 62` places **Enmeduranki** of Sippar as the 7th antediluvian king (paralleled with Enoch).

- ***Debate Between Sheep and Grain*** *(Lahar and Ashnan)* — `Source.sheepAndGrain`
  - **Catalog & Witnesses:** ETCSL `5.3.2`, lines 1–42; `CBS 14005`, `CBS 14078`, `CBS 6983 + 11085 + 15303`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Phase 1 wild/naked humans grazing on grass; Phase 2 divine intervention sending down Sheep (wool) and Grain (bread) so humanity can clothe itself and feed the gods.

- ***Inanna and Enki*** — `Source.inannaAndEnki`
  - **Catalog & Witnesses:** ETCSL `1.3.1`; `CBS 13571 + 13602 + 13617 + 13623 + 13629`, `CBS 15283`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Transfer of the *me* (decrees of kingship, priesthood, law, crafts, music) from Eridu to Uruk via Enki's drunken gift rather than illicit Watcher theft.

- ***Enlil and Ninlil*** — `Source.enlilAndNinlil`
  - **Catalog & Witnesses:** ETCSL `1.2.1`, lines 53–62; `CBS 9205`, `CBS 8176 + 8315 + 13853`, `CBS 10309 + 10412`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** The Assembly of Fifty Great Gods arrests chief executive Enlil in Nippur for sexual impurity and banishes him to Kur (rule of law over the chief executive).

- ***Enki and the World Order*** — `Source.enkiWorldOrder`
  - **Catalog & Witnesses:** ETCSL `1.1.3`; `CBS 4562`, `CBS 6888`, `CBS 6901`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Enki's allotment of lands, rivers, and crafts across Sumer, Akkad, Elam, Martu, Dilmun, Magan, and Meluhha.

- ***Inanna's Descent to the Netherworld*** — *Auxiliary reference* (`origins_formal.md` §1)
  - **Catalog & Witnesses:** ETCSL `1.4.1`; `CBS 9800`, `CBS 15212`, `Ni 368`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Cosmology of **Kur** (the dusty underworld beneath the earth).

---

## Stratum 1 — Old Babylonian (~1900–1600 BCE)

*Akkadian (Old Babylonian) compositions preserved on contemporary 19th–17th c. BCE tablets.*

- ***Atrahasis*** — `Source.atrahasis`
  - **Catalog & Witnesses:** Old Babylonian Sippar tablets, Ku-Aya (Ipiq-Aya) recension (reign of Ammi-saduqa, ~1646–1626 BCE): `BM 78941 + 78943` (Tablet I), `BM 78942 + 78971` (Tablets II–III), British Museum (ed. Lambert & Millard 1969, *CT* 46).
  - **Dating:** Composition ~18th–17th c. BCE; dated colophons ~1646–1626 BCE.
  - **Role in model:** Creation-time birth-brick (*libittu*), 10-month gestation, and marriage institutions (I 260–305); overpopulation noise (*rigmu*), three 1,200-year sabotaged culls (Namtar, Adad, blockade), Assembly Flood oath, Nintu's complicity confession (III iii–iv), lapis-lazuli fly necklace, and permanent post-Flood reproductive caps (III vi–vii).

- ***Old Babylonian Ark Tablet*** — `Source.arkTablet`
  - **Catalog & Witnesses:** `MS 3026` (Schøyen Collection, ed. Irving Finkel 2014).
  - **Dating:** ~1900–1750 BCE (Old Babylonian).
  - **Role in model:** Earliest Flood-vessel blueprint—a massive round reed-and-bitumen coracle (*quffa*), defeating Genesis's rectangular wooden barge geometry.

- ***Old Babylonian Epic of Gilgamesh*** — `Source.gilgameshOB`
  - **Catalog & Witnesses:**
    - **Pennsylvania Tablet:** `CBS 7771` (Penn Museum, ~18th c. BCE — Enkidu's wild-to-civilized transition via bread, beer, and garments).
    - **Yale Tablet:** `YBC 2178` (Yale Babylonian Collection, ~18th c. BCE).
    - **Sippar / Meissner–Millard Tablet:** `VAT 4105 + BM 96974`, col. iii 1–14 (Vorderasiatisches Museum, Berlin + British Museum, ~18th–17th c. BCE — Siduri's speech assigning mortality to humanity at creation).
  - **Dating:** ~18th–17th c. BCE (ed. A. R. George 2003).
  - **Role in model:** Sinless cultural transition (Enkidu); creation-assigned human mortality (Siduri's speech), conservatively extending Stratum 0 and defeating Fall-only mortality.

---

## Stratum 2 — Late Bronze Age (~1400–1100 BCE)

*Late Bronze / Middle Babylonian compositions from Amarna, Ugarit, and Kassite/Isin II Mesopotamia.*

### Modeled Sources

- ***Myth of Adapa*** *(Adapa and the South Wind)* — `Source.adapa`
  - **Catalog & Witnesses:** Amarna Tablet `EA 356` / `VAT 348` (Vorderasiatisches Museum, Berlin; excavated at Tell el-Amarna, Egypt).
  - **Dating:** ~1350 BCE (Amarna period, 14th c. BCE).
  - **Role in model:** Adapa refuses Anu's Bread and Water of Life by *obeying* his creator Enki's warning, defeating disobedience-only explanations for lost immortality.

- ***Ugaritic Baal Cycle*** — `Source.ugarit`
  - **Catalog & Witnesses:** `KTU 1.4 VI 46` (Ras Shamra / Ugarit, Syria; *CAT* 1.4 VI 46).
  - **Dating:** ~1400–1200 BCE (Late Bronze Age).
  - **Role in model:** Four-tier divine household (Senior Council / El & Athirat, **seventy sons of Athirat**, craftsman deity Kothar-wa-Khasis, messenger gods), establishing the pre-monotheistic council structure.

- ***Standard Babylonian Epic of Gilgamesh*** — `Source.gilgameshSB`
  - **Catalog & Witnesses:** 12-tablet Sin-lēqi-unninni recension:
    - **Tablet XI (Flood Tablet):** `K 3375` (Kuyunjik Collection, British Museum; Nineveh MS, 7th c. BCE).
    - **Tablet I (Gilgamesh's 2/3-divine lineage, I 48):** Reconstructed from Nineveh, Assur, and Babylonian MSS (ed. A. R. George 2003).
  - **Dating:** Composition ~12th–10th c. BCE (Middle Babylonian); principal Nineveh MSS 7th c. BCE.
  - **Role in model:** Gilgamesh's 2/3-divine, 1/3-human hybrid ratio (I 48); serpent stealing the rejuvenation plant (XI); Enki's dream/reed-wall defense and rebuke of Enlil (XI 180–198).

- ***Book of the Heavenly Cow*** *(Destruction of Mankind)* — `Source.heavenlyCow`
  - **Catalog & Witnesses:** New Kingdom Egyptian royal tombs of **Tutankhamun** (gilded shrine), **Seti I** (`KV 17`), **Ramesses II**, **Ramesses III**, and **Ramesses VI**.
  - **Dating:** ~1350–1290 BCE (18th–19th Dynasties, New Kingdom Egypt).
  - **Role in model:** Cross-regional attestation of the divine beer-intoxication motif (Re flooding the fields with 7,000 jars of red-dyed barley beer so Sekhmet passes out and humanity is spared from plague-cull), consistent with Stratum 0 (*Enki and Ninmah*, *Inanna and Enki*).

---

## Stratum 3 — Early 1st Millennium BCE (~8th–7th c. BCE)

*Iron Age Mesopotamian sage traditions and Archaic Greek epic.*

- ***Apkallu* Texts (*Erra Epic* & *Bīt Mēseri*)** — `Source.apkalluTexts`
  - **Catalog & Witnesses:**
    - ***Erra Epic* (*Erra and Išum*):** Tablet I 147 (banishment of the craftsmen/*ummânū* to the Apsû) & I 162 (the Seven Sages/*apkallū* of the Apsû); composed by Kabti-ilāni-Marduk (~8th c. BCE), preserved on Neo-Assyrian and Neo-Babylonian tablets.
    - ***Bīt Mēseri* ("House of Confinement"):** Neo-Assyrian protective ritual series listing the seven antediluvian *apkallu* sages (Library of Ashurbanipal, 7th c. BCE, plus later Babylonian/Seleucid copies).
  - **Dating:** ~8th–7th c. BCE.
  - **Role in model:** Antediluvian fish-sages sent to bring civilization and later banished to the Apsû; precedes and informs Stratum 5 Watcher traditions, but excluded from the Stratum 0–2 origin layer.

- **Hesiod (*Theogony* & *Works and Days*)** — `Source.hesiod`
  - **Catalog & Witnesses:** *Theogony* 507–616 (Prometheus, fire, binding) & *Works and Days* 42–105 (Golden Age, Pandora); transmitted via medieval Greek manuscript tradition (supported by Hellenistic/Roman papyri).
  - **Dating:** ~700 BCE (Archaic Greek).
  - **Role in model:** Structural parallels with Azazel/Prometheus (culture-bringer valence) and Eve/Pandora (paradise lost). *(Note: Aeschylus's *Prometheus Bound* [5th c. BCE] is referenced as a later classical parallel in `FloodWatchers.lean` §§10–11.)*

---

## Stratum 4 — Biblical / Pre-Exilic to Persian Era (~9th–5th c. BCE)

*Classical Hebrew Bible compositions (Torah final redaction ~6th–5th c. BCE; poetic/wisdom strata ~9th–5th c. BCE) and pre-Masoretic textual witnesses.*

- **Genesis** — `Source.genesis`
  - **Catalog & Witnesses:**
    - **Masoretic Text (MT):** Gen 1–11 (attested in Qumran fragments `4QGen` / `4Q1–12`; complete codices: Aleppo & Leningrad).
    - **Septuagint (LXX):** Old Greek translation (~3rd c. BCE), specifically Codex Alexandrinus for the Genesis 5 chronology variant (Methuselah surviving the Flood by 14 years).
  - **Dating:** Torah composition/redaction ~6th–5th c. BCE.
  - **Role in model:** Chronologies (Gen 5 & 11), plural council language ("Let us make man", Gen 1:26), dust-and-breath constitution (Gen 2:7), Eden & Tree of Life mortality (Gen 3:22), and Nephilim (Gen 6:1–4).

- **Numbers** — `Source.numbers`
  - **Catalog & Witnesses:** MT / LXX; Num 13:22, 13:32–33.
  - **Dating:** Torah composition/redaction ~6th–5th c. BCE.
  - **Role in model:** Post-Flood Nephilim / Anakim report (Num 13:33) and the Readings A/B resolution (`Nephilim`).

- **Deuteronomy 32:8 (Pre-Masoretic Reading)** — `Source.dssDeut32_8`
  - **Catalog & Witnesses:** **`4QDeut^j`** (`4Q37`, Qumran Cave 4) and the **Septuagint (LXX)** (*angelōn theou* / *huiōn theou*), preserving *"according to the number of the sons of God"* (*bĕnê ʾĕlōhîm*).
  - **Dating:** Archaic poetic stratum (Song of Moses, pre-exilic); manuscript witness `4QDeut^j` copied ~1st c. BCE–1st c. CE.
  - **Role in model:** Divine-council territorial allotment of nations; defeats the later MT scribal alteration *"sons of Israel"* (Stratum 5).
  - **Audit note (`4QDeut^j` vs. `4QDeut^q`):** `4QDeut^j` (`4Q37`) is the Qumran manuscript that preserves **Deut 32:8**. `4QDeut^q` (`4Q44`) does **not** preserve 32:8; it preserves **Deut 32:37–43**, providing a parallel pre-Masoretic divine-council reading at **Deut 32:43** (*"bow down to him, all you gods"*, matching LXX). Both are frequently cited together for Song of Moses textual criticism, but only `4QDeut^j` directly attests 32:8.

- **Job** — `Source.job`
  - **Catalog & Witnesses:** MT / LXX; Job 38:4–7.
  - **Dating:** Pre-exilic to Persian era (~6th–5th c. BCE).
  - **Role in model:** *"Morning stars"* and *"sons of God"* present at the foundation of the earth (heavenly beings created before humans).

- **Psalms** — `Source.psalms`
  - **Catalog & Witnesses:** MT / LXX; Ps 82, Ps 89, Ps 121.
  - **Dating:** Pre-exilic to Persian era (~9th–5th c. BCE).
  - **Role in model:** Divine council assembly and judgment of corrupt territorial deities (Ps 82, 89).

---

## Stratum 5 — Hellenistic / Qumran (~3rd–1st c. BCE)

*Second Temple Jewish apocalyptic/wisdom texts from Qumran, Hellenistic Daniel, Babylonian-Greek historiography, and later MT scribal variants.*

### Modeled Sources

- **Aramaic *1 Enoch* (*Book of the Watchers*)** — `Source.dssEnoch`
  - **Catalog & Witnesses:** Qumran Cave 4 Aramaic MSS **`4Q201–202`**, **`4Q204–212`** (*4QEn^a–g ar* & Astronomical Enoch; specifically the *Book of the Watchers* [1 Enoch 1–36] is preserved in `4Q201–202`, `4Q204–206`), supplemented by Greek (Codex Panopolitanus / Syncellus) and Ethiopic (Ge'ez) translations. *(Note: `4Q203` belongs to the Book of Giants, not 1 Enoch.)*
  - **Dating:** Composition ~3rd–2nd c. BCE; Qumran MSS ~2nd–1st c. BCE.
  - **Role in model:** Mount Hermon oath in the days of Jared (1 Enoch 6:6); Azazel & Semjaza teaching forbidden arts (7–8); bound Watchers (10); denied intercession (14–16); disembodied giant spirits (15:8–12).

- ***Book of Giants* & Related Qumran Texts** — `Source.dssGiants`
  - **Catalog & Witnesses:**
    - ***Book of Giants*:** `4Q203` (*4QEnGiants^a ar*), `4Q530–533` (names Gilgamesh as a giant in `4Q530`).
    - ***Genesis Apocryphon*:** `1QapGen` (`1Q20`, col. 2 — Noah's human paternity verified against Watcher parentage).
    - ***11QMelchizedek*:** `11Q13` (eschatological judgment of Belial and the spirits/divine council, citing Ps 82).
  - **Dating:** ~2nd–1st c. BCE.
  - **Role in model:** Watcher/giant continuity (Gilgamesh as giant), Noah's uncorrupted lineage, and post-Flood territorial spirits awaiting final judgment.

- ***Jubilees*** — `Source.dssJubilees`
  - **Catalog & Witnesses:** Qumran Cave 4 Hebrew MSS `4Q216–224` (`4QJub`), supplemented by Ethiopic (Ge'ez) and Latin translations.
  - **Dating:** Composition ~160–150 BCE.
  - **Role in model:** Day-1 creation of angels (Jub 2:2); faithful Watchers initially sent to instruct (Jub 4:15); Mastema's 1/10th rule for post-Flood evil spirits (Jub 10:8–9).

- **Daniel** — `Source.daniel`
  - **Catalog & Witnesses:** MT / Qumran (`4QDan`) / LXX–Theodotion; Dan 4 (*"watcher, a holy one"*) & Dan 10 (*"prince of the kingdom of Persia"*).
  - **Dating:** Final redaction ~165 BCE (Hellenistic / Maccabean crisis).
  - **Role in model:** Faithful Watchers commissioned by God (Dan 4) and active post-Flood territorial princes (Dan 10).

### Auxiliary References (Stratum 5)

- ***4QInstruction* (*Mûsār lĕ-Mēvîn*)** — *Auxiliary reference* (`FloodWatchers.lean` §9.4)
  - **Catalog & Witnesses:** `4Q417` frg. 1 col. i, lines 16–18 (Qumran Cave 4).
  - **Dating:** ~2nd c. BCE.
  - **Role in model:** Distinction between the *"spiritual people"* (in the likeness of the Holy Ones, discerning good and evil) and the *"spirit of flesh."*

- **Berossus, *Babyloniaca*** — *Auxiliary reference* (`FloodWatchers.lean` §11)
  - **Catalog & Witnesses:** Lost Greek work preserved in fragments via Alexander Polyhistor, Eusebius, and George Syncellus (*FGrH* 680).
  - **Dating:** ~290–278 BCE (early Seleucid Babylon).
  - **Role in model:** Referenced alongside `WB 62` for the antediluvian king list (**Enmeduranki / Euedoranchos** as 7th king) and the Oannes/*apkallu* sage tradition.

---

## Stratum 6 — 1st c. BCE – 2nd c. CE

*Early Roman period texts attesting the reception of earlier Watcher and Enochic traditions.*

- **New Testament (Jude & 2 Peter)** — `Source.newTestament`
  - **Catalog & Witnesses:** Greek New Testament (`P72`, Codex Sinaiticus, Codex Vaticanus, etc.); **Jude 6** (angels who left their proper estate, bound in chains), **Jude 14** (*"Enoch, the seventh from Adam"*), and **2 Peter 2:4** (angels cast into *Tartarus*).
  - **Dating:** ~60–120 CE.
  - **Role in model:** Reception of Watcher realm-boundary theology, Tartarus terminology, and Enoch's seventh-generation lineage.

---

## Stratum 7 — Late Antiquity (4th–5th c. CE)

*Late Antique patristic systematization of inherited guilt (*peccatum originale*).*

- **Augustine of Hippo & Council of Carthage** — `Source.augustine`
  - **Catalog & Witnesses:** Augustine, *Ad Simplicianum* (396 CE), *De peccatorum meritis et remissione* (411–412 CE), *De civitate Dei* XIII–XIV (413–426 CE), and Canons 1–3 of the **Council of Carthage (418 CE)**; exegetically anchored in the Old Latin (*Vetus Latina* / Vulgate) rendering of Paul's Greek *eph' hō* ("because") in Romans 5:12 as Latin *in quo* ("in whom [Adam] all sinned").
  - **Dating:** ~396–430 CE.
  - **Role in model:** Formalized as Stratum 7 (`OriginalSinModel`); defeated by Stratum 0 (*Enki and Ninmah* creation-time frailty and mortality, `HumanBaselines.stratum0_defeats_augustine_original_sin`).

---

## Abbreviations & Museum Sigla

| Siglum | Collection / Corpus |
|---|---|
| `BM` | British Museum, London |
| `CBS` | Catalogue of the Babylonian Section, University of Pennsylvania Museum (Philadelphia) |
| `EA` | El-Amarna Letters (Tell el-Amarna, Egypt) |
| `ETCSL` | Electronic Text Corpus of Sumerian Literature (University of Oxford) |
| `K` | Kuyunjik Collection (Library of Ashurbanipal, Nineveh), British Museum |
| `KTU` | *Keilalphabetische Texte aus Ugarit* (Ras Shamra, Syria) |
| `KV` | Valley of the Kings (Thebes, Egypt) |
| `LXX` | Septuagint (Old Greek translation of the Hebrew Bible) |
| `MS` | Manuscript (here `MS 3026`, Schøyen Collection, Oslo/London) |
| `MT` | Masoretic Text (traditional Hebrew Bible) |
| `N` / `Ni` | Nippur collections (Penn Museum, Philadelphia; Archaeological Museums, Istanbul) |
| `PT` | *Pyramid Texts* Utterance (Old Kingdom Saqqara, Sethe / Allen numbering) |
| `VAT` | Vorderasiatisches Museum, Berlin |
| `WB` | Weld-Blundell Collection, Ashmolean Museum, Oxford |
| `YBC` | Yale Babylonian Collection, New Haven |
| `1Q` / `4Q` / `11Q` | Dead Sea Scrolls, Qumran Caves 1, 4, and 11 |
