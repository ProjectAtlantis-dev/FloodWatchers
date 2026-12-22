# Primary Sources by Stratum (Asserted Witnesses)

This document catalogs the **asserted primary witnesses** organized by stratum as recorded in `solaris.db` (table `sources`, column `stratum`; edited as `SOURCES` in [db/seed.py](db/seed.py)). **Rejections are deliberately omitted:** this file includes only sources contributing positive assertions to the model, while all formally defeated/rejected sources and claims are tracked separately in [rejected.md](rejected.md).

## Scope & Methodological Notes

- **Assertions only:** Purely rejected witnesses (such as MT Deut 32:8 `mtDeut32_8`, *Parables of Enoch* `parablesEnoch`, and Pseudo-Apollodorus, which is not in the database) and rejected sub-claims from otherwise retained texts are excluded here; those in `solaris.db` are logged in [rejected.md](rejected.md). Augustine and the Qur'an are test fixtures only (see Stratum 7–8 below).
- **Composition date vs. manuscript date:** Textual strata (`-2` through `6`) are ordered by **composition / textual-era date**, not by the physical age of the surviving copy. Most Stratum 0 Sumerian compositions survive on Old Babylonian (19th–17th c. BCE) Nippur school tablets, and several Stratum 2 compositions survive primarily on 7th c. BCE Neo-Assyrian copies. Both dates are listed where they differ.
- **Modern scholarship read in full (local copies):** J. J. W. Lisman, *At the Beginning...* (Leiden, 2013), `texts/abu_salabikh/lisman_2013.txt`; J. J. W. Lisman, "The Barton Cylinder" (*JEOL* 46, 2016–2017), `texts/barton/lisman_2017.txt`; M. Krebernik & J. J. W. Lisman, "Ezinan's Seven Children" (*AoF* 51, 2024), `texts/abu_salabikh/ezinan_2024.txt`; Peeter Espak, *The God Enki in Sumerian Royal Ideology and Mythology* (Tartu, 2010, [repository](https://dspace.ut.ee/bitstream/handle/10062/15915/espak_peeter.pdf)), `texts/scholarship/espak_2010.txt` (PDF beside it). Espak's findings bear on the model: there is no detectable rivalry between the theologies of Enki and Enlil, and the Flood conflict is narrative, settled unanimously (pp. 224–225, 237); Espak (p. 95) says Early Dynastic sources seem to make the primordial Enki and Ninki the parents of Enki, but Lisman's edition of IAS 114 (i 12'–13') has Enki brought forth by An and the luxuriant earth (ki-dilmun), with Enki and Ninki as Enlil's parents only, so IAS 114 is followed here; Namma as Enki's mother (*Enki and Ninmah*) is later; the Sumerian evidence gives no reason to call Enki a water god or the Abzu a sweet-water ocean, and the Engur is ground- or marsh-water (p. 237); the crafting of mankind from clay is not found in Early Dynastic or Ur III texts, where creation is by copulation and the making of man belongs to Nintu/Ninhursag (p. 236).
- **Modeled vs. auxiliary sources:** Each entry gives its id in the `sources` table of `solaris.db`, or says *not in the database*; those entries rest on the publications and museum numbers they cite. Background texts the model does not use (*4QInstruction / 4Q417*) are marked **Auxiliary reference**. "Step" links go to the story in [origins_plain.md](origins_plain.md), and `table.id` names a row in `solaris.db`.

---

## Stratum -5 — Pre-Oxidation Anoxic Geologic Record (~4.54–2.45 Ga)

*Deep physical floor prior to the **Great Oxidation Event** stratum boundary (`~2.45–2.32 Ga`). Covers planetary accretion, volcanic outgassing, liquid surface waters (the primeval sea / **Nammu**) under an anoxic atmosphere with no substantial free oxygen, and early oceanic oxygenic cyanobacteria before O₂ accumulates in the air.*

- **Planetary Formation, Crustal Water & Anoxic Baselines** — `S43` `geologicPreOxidation`
  - **Primary Specimens & Physical Thresholds:**
    - **Canyon Diablo meteorite** (`Pb-Pb` isochron, Patterson 1956): **~4,540,000,000 yrs BP** (Earth formation).
    - **Jack Hills detrital zircon** (Western Australia, `U-Pb`, Wilde et al. 2001; Valley et al. 2014): **~4,374,000,000 yrs BP** (oldest terrestrial crust mineral). Heavy oxygen isotopes in Jack Hills zircons show that their parent rock had reacted with liquid water, so this is the evidence for surface water by ~4.4–4.3 Ga (step [`first_ocean`](origins_detailed.md#first_ocean)).
    - **First Emergent Continental Land** (Singhbhum Craton, India, alongside Pilbara & Kaapvaal cratons; Chowdhury et al., *PNAS* 2021): **~3,300,000,000–3,200,000,000 yrs BP** (first stable dry land rising above the primeval ocean, step [`ki`](origins_detailed.md#ki)).
    - **Anoxic Volcanic Outgassing & Primeval Sea (`Nammu`):** Earth forms hot, with no liquid water on its surface (step [`volcanic_outgassing`](origins_detailed.md#volcanic_outgassing)). Volcanoes release steam from its interior, which fills the sky with thick cloud; as the crust cools it falls as rain and gathers into the first ocean. There is no substantial free oxygen in the air. The thick cloud and long rains are the standard picture of a cooling, steam-filled sky, not something the rocks record directly.
    - **Cyanobacteria in Water:** Oxygenic photosynthesis produces O₂ inside oceanic sinks prior to atmospheric oxidation.
  - **Boundary Out (`Great Oxidation Event`, ~2.45–2.32 Ga):** Cyanobacterial O₂ overwhelms sinks and oxidizes Earth's atmosphere, crossing cleanly from `Stratum -5` (anoxic) to `Stratum -4` (post-oxidation, pre-human).

---

## Stratum -4 — Post-Oxidation, Pre-Human Geologic & Ecological Era (~2.45 Ga – Pre-Human)

*Post-GOE physical and biological floor strictly **after** Earth's Great Oxidation boundary and **before** human creation / *Homo sapiens* (`~2.45 Ga` onward, ending with human creation, step [`humans`](origins_detailed.md#humans), the boundary into `Stratum -3`). Establishes Earth's oxidizing atmosphere, post-GOE oxidative strain on pre-human/Dilmun dwellers (step [`enki_sickness`](origins_detailed.md#enki_sickness), step [`labor_breaking_point`](origins_detailed.md#labor_breaking_point)), and aerobic terrestrial vegetation.*

- **Great Oxidation Threshold** — `S44` `geologicPreHuman`
  - **Primary Threshold:**
    - **Great Oxidation Event Boundary** (~2.45–2.32 Ga): Atmospheric oxygen accumulation poisoning old anaerobic regimes, triggering non-aerobic Watcher/Dilmun oxidative distress (step [`enki_sickness`](origins_detailed.md#enki_sickness), step [`labor_breaking_point`](origins_detailed.md#labor_breaking_point)), and enabling complex aerobic land flora/fauna.
  - **Boundary Out (`Human Creation`, step [`humans`](origins_detailed.md#humans)):** Engineering O₂-powered humans to relieve Earth-bound Watchers transitions the world from `Stratum -4` (post-oxidation pre-human) into `Stratum -3` (human biological & archaeological record).

---

## Stratum -3 — Post-Human Geologic & Archaeological Record (Pre-Textual Floor)

*Post-creation biological, archaeological, and ancient DNA record (source `geologicHumanEra`, Stratum `-3`), strictly downstream of both the Great Oxidation Event and human creation, and preceding written strata (`Stratum -2` onward). Earth and human lineages precede writing (`node_dates`); who built the undocumented sites is left open (`v_possible_builders`).*

- **Radiometric Hominin Benchmarks** — `S45` `geologicHumanEra`
  - **Primary Specimens & Measurements:**
    - **Jebel Irhoud `Irhoud 1–11`** (Morocco, TL/ESR, Hublin et al. / Richter et al., *Nature* 2017): **~315,000 yrs BP** (earliest known anatomically modern *Homo sapiens*).
  - **Role in model:** Establishes that Earth precedes humans (`node_dates`: `great_oxidation` before `homo_record`) across the Stratum `-5` $\rightarrow$ `-4` $\rightarrow$ `-3` oxidation and creation boundaries (`315,000 < 4,374,000,000 < 4,540,000,000`), consistent with Stratum `-1` (`PT 571`) and Stratum `0` (topic `gods_before_humans`); establishes the taphonomic zero-expected-fossil bound for small populations (50–200; *not in the database*).
- **Pre-Literate Global Infrastructure, Hydraulic & Temple-Provisioning Archaeology** — `S45` `geologicHumanEra`
  - **Who built them (`v_possible_builders` in `solaris.db`):** Earthworks, mines, wells, dams and canals prove *that* something was built, not *who* built it. Of the 22 sites below marked "direct human evidence" or "builder unknown", **2** are tied directly to humans. The other **20** (including all **5** American sites older than 3000 BCE) and Kalambo Falls have no direct evidence of a builder. They are open to every workforce that existed by then, and since all 21 are later than the first humans, that means Watchers, humans or both. No builder is assumed. The open sites are rows of `unattributed_sites`.
  - **Primary Sites & Archives (22 Pre-Literate Sites, Kalambo Falls & Temple Archives):**
    - **Kalambo Falls** (Zambia, ~476,000 ± 23,000 BP; Barham et al., *Nature* 2023; pIRIR feldspar luminescence): Notched, interlocking logs with stone-tool cut marks and Acheulean tools. Later than early *Homo*, older than *Homo sapiens*. Preserved by waterlogged, oxygen-poor sediment. No builder remains; Watchers, humans or both could have built it (`v_possible_builders`). Counted separately from the 22 sites below.
    - **Bruniquel Cave** (France, ~176,500 ± 2,100 BP; Jaubert et al., *Nature* 2016; U-series): ~400 broken stalagmites arranged into ring structures 336 m deep inside a dark cave with controlled fire; zero builder skeleton inside the cave (builder unknown: `unattributed_sites.bruniquel`).
    - **Lion Cavern, Ngwenya** (Eswatini, ~48,000–43,000 BP / ~46,000 BCE): Intensive hematite/specularite ochre mining—earliest known systematic mining (builder unknown: `unattributed_sites.lion_cavern`).
    - **Nazlet Khater 4** (Nile Valley, Egypt, ~33,000 BP / ~31,000 BCE; Vermeersch et al.): Surface wadi trenches, vertical shafts, and underground chert-mining galleries directly associated with anatomically modern *Homo sapiens* skeleton `NK2` buried with a bifacial stone mining axe, matching ~38 ± 6 ka ESR date, and heavy-hauling cervical/hand bone pathology (**direct human evidence**).
    - **Quintana Roo Submerged Ochre Mines (`La Mina` / Sagitario, `Camilo Mina`, `Monkey Dust`)** (Quintana Roo, Mexico, ~12,000–10,000 cal BP / ~10,000–8,000 BCE; MacDonald et al., *Science Advances* 2020; CINDAQ / INAH): Submerged subterranean red-ochre cave mines with extraction pits, spoil piles, broken stalactite/stalagmite digging tools, stacked stone navigation cairns, and charcoal hearths (builder unknown: `unattributed_sites.quintana_roo` — Paleoindian skeletons occur in nearby cenotes such as Hoyo Negro, not inside the mining pits).
    - **San Ramón 15** (Taltal, Atacama coast, northern Chile, ~12,000 BP / ~10,000 BCE; Salazar et al.): Open-air iron-oxide/ochre mining trenches with stone hammers and shell shovels (builder unknown: `unattributed_sites.san_ramon_15`).
    - **Göbekli Tepe Rock-Cut Cisterns & Channels** (SE Anatolia, ~9000–8000 BCE): Bedrock rainwater-harvesting channels feeding >150 m³ of rock-cut cisterns (builder unknown: `unattributed_sites.gobekli_tepe`).
    - **Kissonerga-Mylouthkia** (Cyprus, ~8300–7000 BCE; Peltenburg et al.): Deep subterranean water wells hand-cut into chalky bedrock—oldest known water wells (builder unknown: `unattributed_sites.mylouthkia`).
    - **Jericho / Tell es-Sultan Rock-Cut Ditch** (Jordan Valley, ~8300–7800 BCE; Kenyon; Bar-Yosef 1986): Massive rock-cut perimeter ditch + wall/tower interpreted as a communal flash-flood/mudflow diversion channel (builder unknown: `unattributed_sites.jericho_ditch`).
    - **Kuk Swamp** (Western Highlands, Papua New Guinea, ~8000–7000 BCE; Denham et al., *Science* 2003, UNESCO site): Earliest known artificial agricultural wetland drainage channels on Earth (builder unknown: `unattributed_sites.kuk_swamp`).
    - **Wadi Abu Tulayha** (southern Jordan, ~7500–7000 BCE; Fujii): Stone masonry wadi check-dams / barrages for basin irrigation and livestock water reserves (builder unknown: `unattributed_sites.wadi_abu_tulayha`).
    - **Nabta Playa** (Nubian Desert, Egypt, ~7500 BCE): Deep desert water wells at a site used by Neolithic pastoralists (builder unknown: `unattributed_sites.nabta_playa`).
    - **Bashidang** (Hunan, China, ~7000–6000 BCE, Pengtoushan culture): Earliest Chinese settlement ring-ditch/moat draining water toward the river (builder unknown: `unattributed_sites.bashidang`).
    - **Atlit-Yam** (Carmel coast, Israel, ~6900–6300 BCE): Submerged Neolithic village with the oldest known stone-lined coastal water wells (builder unknown: `unattributed_sites.atlit_yam`).
    - **Keweenaw Peninsula / Old Copper Complex** (Michigan, North America, ~6500 BCE; **Isle Royale** pits ~4500 BCE): Prehistoric copper mining pits corroborated by lake-sediment heavy-metal spikes (builder unknown: `unattributed_sites.keweenaw`).
    - **Choga Mami & Tell es-Sawwan (Samarra Culture, ~6000–5500 BCE; Joan Oates):** Earliest excavated artificial arid-zone alluvial irrigation canals in Mesopotamia (builder unknown: `unattributed_sites.choga_mami`, perpetual alluvial dredging).
    - **Eridu Regional Canal Network** (southern Iraq, ~6th–1st millennium BCE; Jotheri et al., *Antiquity* 2025): >200 primary canals and >4,000 branch canals feeding ~700 farmsteads along the ancient Euphrates via natural levees and crevasse splays (builder unknown: `unattributed_sites.eridu_canals`, perpetual alluvial dredging).
    - **Zaña Valley / Nanchoc** (northern Peru, ~4700–3400 BCE; Dillehay et al.): Oldest known stone-lined irrigation canals in the Americas (builder unknown: `unattributed_sites.zana_valley`).
    - **Budj Bim** (Victoria, Australia, ~4600 BCE / ~6,600 BP, Gunditjmara): Basalt-lined aquaculture eel-trap channels, weirs, and ponds (builder unknown: `unattributed_sites.budj_bim`).
    - **Eridu Temple VII–VI** (southern Iraq, Ubaid period, ~4000–3500 BCE): earliest monumental elevated mudbrick temple platforms at Enki's traditional cult center.
    - **Jawa Dam & Reservoirs** (NE Jordan, ~3500–3000 BCE): Oldest known masonry dam, diversion canals, and stone-faced reservoirs (builder unknown: `unattributed_sites.jawa`).
    - **Watson Brake** (Ouachita Parish, Louisiana, North America, ~3500–2800 BCE): Earliest known earthwork mound complex in North America (11 mounds connected by ridges; builder unknown: `unattributed_sites.watson_brake`).
    - **Earliest Potter's Wheel & Wheeled Carts (~3500–3200 BCE):** Fast potter's wheel (~3500 BCE) and wheeled wagons (Uruk IV pictographs ~3200 BCE, Bronocice ~3500 BCE)—appearing **>2,000 years *after*** Samarra canal irrigation.
    - **Uruk Anu Ziggurat / White Temple** (Warka, Uruk period, ~3500–3100 BCE): pre-ziggurat stepped mudbrick temple platform.
    - **Uruk IV–III Proto-Cuneiform Accounting Tablets** (`ATU` / `MSVO` archives, ~3200–3000 BCE): administrative ration and offering records tracking barley, beer, sheep, and corvée labor around the temple.
    - **Liangzhu Hydraulic System** (Yangtze Delta, China, ~3100 BCE): Earliest state-scale hydraulic dam, levee, and urban canal complex (builder unknown: `unattributed_sites.liangzhu`, perpetual alluvial dredging).
    - **Scorpion Macehead** (Hierakonpolis, Egypt, ~3100 BCE, Ashmolean Museum): Predynastic royal relief depicting a human king holding a hoe opening an irrigation canal (**direct human evidence**).
  - **Role in model:** The 22 sites all begin before Stratum `-2` (Early Dynastic Sumer), the first written one. The 20 with no known builder, plus Kalambo Falls, are in `solaris.db` as data and stay out of the story. The Eridu and Uruk finds support early temple-provisioning institutions and say nothing about the gods themselves (the Eridu canals are `unattributed_sites.eridu_canals`; the temple finds are *not in the database*, see the site and tablet entries above).
- **Prehistoric Pigment & Early Bronze Iconography Horizon** — `S45` `geologicHumanEra`
  - **Primary Specimens & Artifacts:**
    - **Blombos Cave** (South Africa, ~73,000 BP / ~71,000 BCE; Henshilwood et al., *Nature* 2018): Earliest consensus abstract drawing (red ochre cross-hatched lines on silcrete, strictly predating the ~60,000 BP Out-of-Africa expansion).
    - **Leang Karampuang** (Sulawesi, Indonesia, ~51,200 BP / ~49,200 BCE; Oktaviana et al., *Nature* 2024): Earliest consensus figurative cave painting (red ochre, U-series dated).
    - **Hohlenstein-Stadel "Lion-Man"** (Germany, ~40,000 BP / ~38,000 BCE): Earliest consensus composite figurative ivory sculpture (*not in the database*; the art that is: set-aside step `early_symbolic_art`, see [rejected.md](rejected.md)).
    - **Chauvet Cave** (Ardèche, France, ~36,000 BP / ~34,000 BCE): Upper Paleolithic charcoal-black and ochre art (no blue pigment).
    - **Mühlheim-Dietesheim** (Hesse, Germany, Final Paleolithic / Magdalenian, ~13,000 BP / ~11,000 BCE): Microscopic natural **blue azurite** (`Cu₃(CO₃)₂(OH)₂`) pigment residue on a sandstone grinding palette—earliest known ground blue mineral pigment in Europe (exact application surface—e.g., body paint vs. hide/organic—remains open).
    - **Mehrgarh** (Balochistan, Pakistan, ~7000–6000 BCE): Earliest known traded Badakhshan lapis-lazuli beads; lapis reaches Mesopotamia (Tepe Gawra / Uruk) and Predynastic Egypt (Naqada II) by ~4000–3500 BCE.
    - **Pre-Sumer (>3000 BCE) Turquoise, Copper-Glazed Faience & Huaca Prieta Indigo:** Nishapur (Iran) & Sinai turquoise (~6000–3500 BCE), early copper-glazed blue/turquoise faience beads in Badarian/Naqada Egypt (~4400–3800 BCE) and Ubaid/Uruk Mesopotamia (~4000–3500 BCE), and **Huaca Prieta** (northern Peru, ~6,200 BP / ~4,200 BCE; Splitstoser et al., *Science Advances* 2016 — earliest known indigo-dyed blue cotton textile on Earth, strictly outside the Near Eastern horizon)—all passing the strict `> 3000` BCE pre-Sumer filter (*not in the database*; excluding later Egyptian Blue paint ~2550 BCE, Late Bronze cobalt glass ~1400 BCE, and Iron Age Celtic woad ~54 BCE).
    - **Tell Asmar (Eshnunna) Hoard** (~2750–2600 BCE, Oriental Institute / Iraq Museum): Human votive statues inlaid with **black bitumen hair/beards**.
    - **Egyptian Blue (`CaCuSi₄O₁₀`, 4th Dynasty Egypt ~2600–2500 BCE):** World's first synthetic pigment, engineered to imitate lapis lazuli on painted walls/statues.
    - **Royal Cemetery of Ur** (~2600–2500 BCE): **Great Lyre of Ur** (`BM 121198` / Penn `B17694`, lapis-lazuli divine bull beard) and **Standard of Ur** (`BM 121201`, lapis-lazuli background + black-haired/shaved Sumerians).
    - **Stonehenge & Preseli Quarries** (Wiltshire & Pembrokeshire, Britain, radiocarbon-dated, Parker Pearson et al.): **Preseli bluestone quarrying** at Carn Goedog / Craig Rhos-y-felin (~3400–3000 BCE; bluish-grey spotted dolerite/rhyolite—distinct from Sumerian vivid royal-blue lapis lazuli), **Stage 1** (~3000–2920 BCE: ditch, Aubrey Holes & Preseli bluestones), and **Stage 2** (~2620–2480 BCE: sarsen trilithons & bluestone circle).
    - **Neolithic Anatolia & Early Dynastic / Sargonic Horned-Crown Bridge:**
      - **Göbekli Tepe** (southeastern Anatolia, ~9600–8200 BCE): Monumental T-shaped anthropomorphic pillars carved with bulls, serpents, scorpions, and vultures at the Euphrates headwaters.
      - **Çatalhöyük** (central Anatolia, ~7400–6000 BCE): Plastered bull-horn shrines (*bucrania*) mounted in rows on walls (architectural, not yet worn as a crown).
      - **Early Dynastic III → Sargonic Horned Crowns:** Single-pair horned divine headdresses on ED III seals & the **Stele of the Vultures** (Louvre `AO 50`, ~2450 BCE), evolving into stacked multi-tiered council crowns on the **Adda Seal** (`BM 89115`, ~2300 BCE: Enki, Inanna, Shamash) and **Victory Stele of Naram-Sin** (Louvre `Sb 4`, ~2250 BCE) (*not in the database*; the museum numbers are the reference).
  - **Role in model:** Establishes that material vivid-blue lapis divine iconography, black-haired human depictions, Anatolian bull-horn ritual architecture, Early Dynastic/Sargonic horned-crown progression, and non-Near-Eastern megalithic societies (Stonehenge / Preseli bluestones) physically predate Stratum `0` Sumerian literature, while keeping Preseli bluish-grey dolerite formally distinct from Sumerian vivid royal-blue lapis and establishing Mesopotamia (`za-gìn`, ~2550 BCE) as the earliest documented divine-worship vivid blue ahead of later South Asian traditions (*Yajurveda* *Nīlagrīva*, ~900 BCE) (*not in the database*, except the earliest pictures, set-aside step `early_symbolic_art`, see [rejected.md](rejected.md); the rest is cited in the entries above).
- **Ancient DNA (aDNA) Out-of-Africa Bottleneck, Early *Homo*, Sahul & Pigmentation Benchmarks** — `S45` `geologicHumanEra`
  - **Primary Sequenced Specimens & Genomic Horizons:**
    - **Early African vs. Asian Genus *Homo* Fossils:** **Ledi-Geraru** (`LD 350-1`, Ethiopia, ~2.80 Ma; earliest genus *Homo*), **Drimolen** (`DNH 134`, South Africa, ~2.00 Ma; earliest *H. erectus*), **Dmanisi** (Georgia, ~1.85 Ma; earliest *Homo* outside Africa), and **Lantian** (China, ~1.63 Ma) (step [`homo_record`](origins_detailed.md#homo_record)).
    - **Recent Out-of-Africa Bottleneck & Shared Neanderthal Admixture Pulse** (~70,000–50,000 BP / ~58,000–50,000 BCE; Green et al., *Science* 2010): Majority (~95–98%) non-African ancestry branching from East African lineages (mtDNA L3 / Y-DNA CT) into an already-occupied Eurasia (archaic lineages ~600,000 BP), picking up a shared ~1–2% Neanderthal DNA pulse before Eurasian, Oceanian, and American populations diverged (step [`homo_record`](origins_detailed.md#homo_record), set-aside step `human_dispersal`, see [rejected.md](rejected.md)).
    - **Sahul / Australia Settlement** (**Madjedbebe** ~65,000–50,000 BP, conservative floor ~50,000 BP; **Lake Mungo** ~42,000 BP; Malaspinas et al., *Nature* 2016): Continuous ~50,000-year occupation nested inside the ~60,000 BP exit with ~3–6% regional Denisovan admixture (and independent `TYRP1` blond hair in Melanesia, Kenny et al., *Science* 2012) (set-aside step `human_dispersal`, see [rejected.md](rejected.md)).
    - **Siberia → Beringia → Americas aDNA Chain & White Sands Presence Floor:** **Mal'ta (`MA-1`)** (south-central Siberia, ~24,000 BP; Raghavan et al., *Nature* 2014 — Ancient North Eurasian donor, ~14–38% of Native American ancestry), **Beringian Split** (~25,000–20,000 BP), **White Sands National Park** (New Mexico, ~23,000–21,000 BP; Bennett et al., *Science* 2021; Pigati et al., *Science* 2023; Holliday et al., *Science Advances* 2025 — triple-verified bare human footprints proving direct physical human presence >9,000 years before Clovis, with no recovered aDNA), **Ust-Kyakhta-3 (`UKY`)** (Lake Baikal, ~14,000 BP), **Anzick-1** (Montana, ~12,800 BP; Rasmussen et al., *Nature* 2014 — Clovis infant directly ancestral to modern Central/South American Indigenous peoples), **Upward Sun River (`USR1`)** (Alaska, ~11,500 BP; Moreno-Mayar et al., *Nature* 2018 — Ancient Beringians), and **Kolyma1** (Duvanny Yar, NE Siberia, ~9,800 BP; Sikora et al., *Nature* 2019 — Ancient Paleosiberians), with Amazonian *"Population Y"* (Skoglund et al., *Nature* 2015) nested inside the Asian/OOA tree while leaving the presence of other unsampled pre-LGM human groups formally open (set-aside step `human_dispersal`, see [rejected.md](rejected.md) covers White Sands; the aDNA chain is *not in the database*).
    - **Afontova Gora 3** (south-central Siberia, Ancient North Eurasian, Mathieson et al. *Nature* 2018): ~17,000–16,000 BP (~15,000 BCE), earliest sequenced carrier of the derived `KITLG` (`rs12821256`) blond-hair allele.
    - **Villabruna 1** (Northern Italy, Epigravettian hunter-gatherer, Fu et al. *Nature* 2016): ~14,000 BP (~12,000 BCE), earliest directly sequenced carrier of the derived `HERC2` (`rs12913832`) blue-eye allele (subsequently widespread across Mesolithic Western Hunter-Gatherers such as Cheddar Man, Loschbour, and La Braña 1).
    - **Motala SHG** (Sweden, Scandinavian Hunter-Gatherers, ~8,000 BP / ~6,000 BCE): carries `HERC2` blue-eye, `KITLG` blond, and `MC1R` red-hair variants in Northern Europe.
    - **Khvalynsk / Steppe Maikop** (Volga – North Caucasus Steppe, ~4,500–3,500 BCE; Mathieson et al. 2018; Wang et al., *Nature Comm.* 2019): strictly pre-Sumer (`> 3000` BCE) North Caucasus–Steppe carriers of `HERC2`/`KITLG`/`MC1R` alleles.
    - **Yamnaya / Steppe Bronze Age Expansion** (~3000–2500 BCE): spreads `HERC2`/`KITLG`/`MC1R` across the North Caucasus–Steppe interface and into Central/Western Europe (contrasting with earlier dark-haired Caucasus Hunter-Gatherers at Kotias/Satsurblia, ~13,000–9,700 BP).
    - **Ramesses II (Cairo `CG 61078`, ~1213 BCE):** Forensically confirmed natural red hair via hair-shaft microscopy (pheomelanin verified beneath henna dye, Balout & Roubet 1985), predating the earliest written red-hair texts (Xenophanes frag. B16 ~530 BCE, Gen 25:25 / 1 Sam 16:12) by >650 years. *(Gebelein Man A `BM EA 32751` ~3400 BCE was retired to [rejected.md](rejected.md) due to unverified taphonomic sand-bleaching risk.)*
  - **Role in model:** Proves blue-eyed and non-black-haired populations (aDNA `HERC2`/`KITLG`/`MC1R` and forensically confirmed Ramesses II red hair) existed thousands of years before Sumerian writing, *sag-gíg-ga* (~2350 BCE), and the first written blond (~750 BCE) or red-hair (~530 BCE) texts; refutes any single-phenotype origin model while remaining consistent with Stratum `0`'s regional Near Eastern scope and agnostic on whether outsider contact coined *sag-gíg-ga* (*not in the database*; the specimens and studies are cited in the entries above).
- **First Inscriptional Attestation of Semites (~2600–2334 BCE, ED III → Old Akkadian):**
  - **Abu Salabikh & Kish (~2600–2500 BCE, Early Dynastic IIIa):** Earliest cuneiform appearance of East Semitic (Proto-Akkadian) personal names in colophons and northern Babylonian archives—strictly distinct from non-Semitic **Sumerian** (a linguistic isolate).
  - **Ebla Archives (`Tell Mardikh`, ~2400–2300 BCE, ED IIIb):** Earliest extensive continuous texts written in a Semitic language (**Eblaite**), feeding into imperial **Old Akkadian (~2334 BCE)** and later **Stratum 1** Old Babylonian & **Stratum 2** Northwest Semitic (Ugaritic).

---

## Stratum -2 — Early Dynastic Sumer (~2600–2400 BCE)

*Sumerian texts from Abu Salabikh and Nippur, centuries older than the Stratum 0 literary tablets (~2100–1900 BCE). They overrule later texts, Sumerian ones included.*

- ***Barton Cylinder*** — `S55` `bartonCylinder`
  - **Catalog & Witness:** clay cylinder `CBS 8383` (CDLI `P222183`), found at Nippur, probably near Ninurta's temple. Parts of 20 columns survive; no duplicate is known. The shorter `IAS 174` from Abu Salabikh, about 200 years older, shares only its opening.
  - **Edition used:** J. J. W. Lisman, *JEOL* 46 (2016–2017), pp. 145 ff.; earlier edition Alster & Westenholz, *Acta Sumerologica* 16 (1994).
  - **Dating:** late Early Dynastic or early Sargonic (~2400 BCE).
  - **Role in model:** oldest witness for the gods going without food, blamed on brackish water (`gods_food_failure`, step [`brackish_food_crisis`](origins_detailed.md#brackish_food_crisis)), and for Ninhursag leaving and being brought back (motif `goddess_leaves_and_returns`). The text is badly broken, and who spoiled the water is lost.

- ***IAS 114*** — `S58` `ias114`
  - **Catalog & Witness:** clay tablet from Abu Salabikh, written in the UD-GAL-NUN spelling. Its opening lines are lost.
  - **Edition used:** J. J. W. Lisman, *At the Beginning...* (Leiden dissertation, 2013), ch. 2.1.1a.
  - **Dating:** Early Dynastic IIIa (~2500 BCE).
  - **Role in model:** oldest witness for Enki's parents, An and Ki (`enki_parents`, step [`enki`](origins_detailed.md#enki)), and for Enlil's: Enki and Ninki, Lord and Lady Earth, an ancestor pair distinct from the god Enki, bring forth Enlil at the end of a line of seven (`enlil_parents`, step [`ki`](origins_detailed.md#ki)). Lisman (2013, ch. 3, Excursus 1) reads the list as tracing Enlil's descent from the earth, and finds no other third-millennium text that gives his origin. This overrules *Enki and Ninmah*, where Nammu bears all the senior gods.

- ***Ezinan's Seven Children*** — `S56` `ezinanChildren`
  - **Catalog & Witnesses:** about 15 fragmentary tablets from Abu Salabikh (`IAS 283–296`, `231`), from at least 4 copies; none known from elsewhere.
  - **Edition used:** M. Krebernik & J. J. W. Lisman, *Altorientalische Forschungen* 51 (2024), pp. 170–220 (first edition, open access).
  - **Dating:** Early Dynastic IIIa (~2600–2500 BCE).
  - **Role in model:** oldest witness to a time before grain, when the animals have nothing to eat (`land_before_grain`, step [`grain_to_sumer`](origins_detailed.md#grain_to_sumer)). The grain goddess bears seven children, a god taken to be Enki sets out to end the hunger, and one child visits An and comes back with something "brought from above". The plot is badly broken.

- ***Kesh Temple Hymn*** — `S57` `keshHymn`
  - **Catalog & Witnesses:** Early Dynastic copies from Abu Salabikh (Biggs 1971) and many Old Babylonian copies; the text changed little in between.
  - **Edition used:** ETCSL 4.80.2, which follows the Old Babylonian copies. The archaic copy writes the goddess of Kesh as `dtud` (Nintud), not Ninhursag.
  - **Dating:** Early Dynastic IIIa (~2600–2500 BCE).
  - **Role in model:** Nintud as the goddess who attends births (`goddess_of_birth`, step [`ninhursag`](origins_detailed.md#ninhursag)).

- ***Votive Statues of Mari*** — `S59` `mariStatues`
  - **Catalog & Witnesses:** Early Dynastic alabaster votive statues from the temple of Ishtar at Mari (Tell Hariri, Syria), excavated by André Parrot from 1933; best known is the official Ebih-Il (Louvre), with inlaid eyes of shell and lapis lazuli irises set in bitumen.
  - **Dating:** Early Dynastic III (~2500–2350 BCE; ~2400 BCE used here).
  - **Role in model:** First blue eyes in art (step [`mari_blue_eyes`](origins_detailed.md#mari_blue_eyes)). Lapis is also used for gods' beards and hair, so the color may mark the sacred rather than describe a living face.

- ***Instructions of Shuruppak*, early version** — *not in the database*
  - **Catalog & Witness:** Abu Salabikh tablet of about 171 lines, a third of them lost (Early Dynastic IIIa).
  - **Study used:** W. Sallaberger, "Updating Primeval Wisdom" (2018).
  - **Role in model:** none. The early version is practical advice from Shuruppak to an unnamed son, with no gods, no Ziusudra and no Flood; those came in with the Old Babylonian version (`./askDb dropped`).

- ***Ni 12501* (Captive Storm God and Cunning Fox)** — *not in the database*
  - **Catalog & Witness:** clay tablet `Ni 12501` (CDLI `P221771`), excavated at Nippur and housed in the Istanbul Archaeological Museums. Fragmentary; no duplicate is known.
  - **Edition used:** J. Matuszak, "Of Captive Storm Gods and Cunning Foxes: New Insights into Early Sumerian Mythology, with an Edition of Ni 12501," *Iraq* 86 (Cambridge University Press, 2025).
  - **Dating:** Early Dynastic IIIb (~2540–2350 BCE, c. 2400 BCE).
  - **Role in model:** none at present. Earliest known mythological tablet featuring Enlil convening the divine assembly, the storm god Iškur held captive in the netherworld (*Kur*) causing rivers and crops to fail, and a cunning talking fox volunteering to rescue him—an Early Dynastic parallel to the talking-fox motif later seen in *Enki and Ninhursag* (`early_goe_talking_mammals`).

---

## Stratum -1 — Old Kingdom Egypt (~2375–2184 BCE)

*Royal funerary inscriptions carved in limestone at Saqqara. Egypt grew up beside Sumer, so neither overrules the other.*

- ***Pyramid Texts*** — `S1` `pyramidTexts`
  - **Catalog & Witnesses:** Saqqara royal pyramids of **Unas** (~2375–2345 BCE), **Teti**, **Pepi I** (~2332–2283 BCE), **Merenre**, and **Pepi II** (~2278–2184 BCE); specifically **`PT 217`** (Unas), **`PT 486`** (§1040a–d, Pepi I), **`PT 527`** (§1248a–d, Pepi I), **`PT 571`** (§1466b–d, Pepi I), and **`PT 600`** (§1652a–1655b, Pepi II).
  - **Dating:** ~2375–2184 BCE (5th–6th Dynasties, Old Kingdom Egypt).
  - **Role in model:** Primordial abyssal waters (`Nun`), pre-human cosmos (sky & earth preceding humans in `PT 571`), plural divine council (Great Ennead in `PT 600`, `PT 217`), creation without divine slaughter (`PT 527`, `PT 600`), and baseline mortality with rare exemption (`PT 571`, `PT 217`).

---

## Stratum 0 — Sumerian (~2100–1900 BCE)

*Ur III / Isin–Larsa literary tradition, preserved primarily on Old Babylonian Nippur tablets (~18th–17th c. BCE). Standard composite corpus: Electronic Text Corpus of Sumerian Literature (ETCSL).*

- ***Enki and Ninmah*** — `S2` `enkiAndNinmah`
  - **Catalog & Witnesses:** ETCSL `1.1.2`; `CBS 2168 + 2202 + 11327 + 12738 + 13386 + N 1889`, `CBS 2210`, `BM 12845` (principal Nippur / OB witnesses).
  - **Dating:** Tradition ~2100–1900 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Junior gods' canal-labor crisis; peaceful mediation via Nammu in the Apsu; Apsu-clay creation by Nammu, Ninmah, and the seven birth-goddesses (*Šassūrātu*). The feast with the six impaired humans and Umul is for comparison only; no story step tells it.

- ***Enki and Ninhursag*** — `S3` `enkiAndNinhursag`
  - **Catalog & Witnesses:** ETCSL `1.1.1`; `CBS 4561` (Penn Museum, Nippur).
  - **Dating:** Tradition ~2000 BCE; OB MS ~18th–17th c. BCE.
  - **Role in model:** Pre-human divine-only Dilmun; Enki's eight forbidden plants; the Sumerian `ti` ("rib" / "life") pun in the birth of **Ninti** (*Lady of the Rib* / *Lady of Life*).

- ***Eridu Genesis*** *(Sumerian Flood Story)* — `S6` `eriduGenesis`
  - **Catalog & Witnesses:** ETCSL `1.7.4`; `CBS 10673` (Penn Museum, Nippur — bottom third of a 6-column tablet).
  - **Dating:** Tradition ~2000 BCE; OB MS ~1650–1600 BCE (ed. Jacobsen 1981).
  - **Role in model:** Assembly decree of the Flood (An and Enlil); Enki's reed-wall warning to Ziusudra; 7-day storm; Ziusudra granted immortality and admitted to Dilmun (Segment E). The text speaks of "the land" and does not say whether the Flood reached people elsewhere in the world.

- ***The Song of the Hoe*** *(Creation of the Pickaxe)* — `S4` `songOfTheHoe`
  - **Catalog & Witnesses:** ETCSL `5.5.4`; principal witnesses include `CBS 8111`, `CBS 13122`, `CBS 13382`, `CBS 13864` (Penn Museum, Nippur) and `BM 80170` (British Museum).
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Enlil has the first human placed in the brick mould at *Uzumua*, and people break through the soil. Read together with the womb account in *Enki and Ninmah*: the human is planted in the womb. (`node_inferences` row `humans` / `joining`, shown by `./askDb inferences`; step [`humans`](origins_detailed.md#humans).)

- ***Enmerkar and the Lord of Aratta*** — `S11` `enmerkar`
  - **Catalog & Witnesses:** ETCSL `1.8.2.3`, lines 134–155; `CBS 10435`, `CBS 10436`, `CBS 13644`, `CBS 14232`, `CBS 15110`.
  - **Dating:** Tradition ~2100–2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Enki placed the many languages in people's mouths and will make them one, without a rebellious tower. For comparison only; no story step tells it.
  - **Audit note:** Follows the ETCSL translation, where the single language is still to come, not Kramer's past-tense estrangement reading; modern Sumerologists (Vanstiphout, Alster, Mittermayer) debate whether lines 147–155 describe past speech fragmentation or future speech unification under Enlil.

- ***Sumerian King List*** — `S7` `sumerianKingList`
  - **Catalog & Witnesses:** ETCSL `2.1.1`; `WB 444` (Weld-Blundell Prism, Ashmolean Museum, ~1817–1800 BCE) and `WB 62` (Larsa tablet, Ashmolean Museum, ~2000 BCE).
  - **Dating:** Ur III / Isin–Larsa tradition (~2100–1800 BCE).
  - **Role in model:** Antediluvian longevity baseline (reigns measured in *sars* of 3,600 years; uneven post-Flood decline); `WB 444` places **Enmeduranki** of Sippar as the 7th antediluvian king (paralleled with Enoch; `WB 62` uses a longer 10-king variant).
  - **Oldest copy, without the Flood:** A tablet from the reign of Shulgi (~2100–2050 BCE; CDLI [P283804](https://cdli.mpiwg-berlin.mpg.de/artifacts/283804), ed. Steinkeller 2003) opens with kingship coming down from heaven and goes straight to Kish and its first king. Its first lines survive, and they have no kings before the Flood and no Flood. Y. S. Chen (*The Primeval Flood Catastrophe*, 2013; known here only from reviews) argues that the Flood as the end of the first age was an innovation that began around Ur-Ninurta of Isin (~1900 BCE). So the Flood may be a later addition to Sumerian tradition. This is silence, not contradiction: no older text we know of denies a Flood, and the story keeps it.

- ***Debate Between Sheep and Grain*** *(Lahar and Ashnan)* — `S5` `sheepAndGrain`
  - **Catalog & Witnesses:** ETCSL `5.3.2`, lines 1–42; `CBS 14005`, `CBS 14078`, `CBS 6983 + 11085 + 15303`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Wild, naked humans grazing on grass, then divine intervention sending down Sheep (wool) and Grain (bread) so humanity can clothe itself and feed the gods.

- ***Inanna and Enki*** — `S8` `inannaAndEnki`
  - **Catalog & Witnesses:** ETCSL `1.3.1`; `CBS 13571 + 13602 + 13617 + 13623 + 13629`, `CBS 15283`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Transfer of the *me* (decrees of kingship, priesthood, law, crafts, music) from Eridu to Uruk via Enki's drunken gift rather than illicit Watcher theft.

- ***The Death of Gilgamesh*** — `S12` `deathOfGilgamesh` in `db/seed.py`
  - **Catalog & Witnesses:** ETCSL `1.8.1.3`.
  - **Role in model:** The gods recall swearing, after Ziusudra, that no human would live forever again; Gilgamesh dies and becomes governor and judge in the underworld.

- ***Gilgamesh, Enkidu and the Nether World*** — `S13` `gilgameshNetherWorld`
  - **Catalog & Witnesses:** ETCSL `1.8.1.4`, lines 1–26.
  - **Role in model:** Heaven goes to An, earth to Enlil and the nether world to Ereshkigal (step [`realms_divided`](origins_detailed.md#realms_divided)).

- ***How Grain Came to Sumer*** — `S14` `grainToSumer`
  - **Catalog & Witnesses:** ETCSL `1.7.6`. The text breaks off after line 32.
  - **Role in model:** An brings grain down from heaven, Enlil locks it in the mountain, and Ninazu and Ninmada want to bring it to Sumer (set-aside step `grain_to_sumer`, see [rejected.md](rejected.md)).

- ***Ninurta's Exploits*** *(Lugal-e)* — `S15` `ninurtaExploits`
  - **Catalog & Witnesses:** ETCSL `1.6.2`, lines 334–346 and 390–410.
  - **Role in model:** A second Sumerian witness that the gods did forced labor with hoe and basket (step [`terraforming_infra`](origins_detailed.md#terraforming_infra)), and says outright that Ninmah was renamed Ninhursag.

- ***Enlil and Ninlil*** — `S9` `enlilAndNinlil`
  - **Catalog & Witnesses:** ETCSL `1.2.1`, lines 53–62; `CBS 9205`, `CBS 8176 + 8315 + 13853`, `CBS 10309 + 10412`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** The Assembly of Fifty Great Gods arrests chief executive Enlil in Nippur for sexual impurity and banishes him to Kur (rule of law over the chief executive). For comparison only; no story step tells it.

- ***Enki and the World Order*** — `S10` `enkiWorldOrder`
  - **Catalog & Witnesses:** ETCSL `1.1.3`; `CBS 4562`, `CBS 6888`, `CBS 6901`.
  - **Dating:** Tradition ~2000 BCE; OB MSS ~18th–17th c. BCE.
  - **Role in model:** Enki's allotment of lands, rivers, and crafts, told for Sumer, Meluhha and Dilmun.

---

- ***Royal Inscriptions of Shulgi and Shu-Sin, Kings of Ur*** — `S49` `kingsOfUr`
  - **Catalog & Witnesses:** RIME 3/2.1.2.54 ([P432214](https://cdli.earth/P432214)) and RIME 3/2.1.4.3 ([P432280](https://cdli.earth/P432280)), known mainly from later copies.
  - **Role in model:** The black-headed people under the kings of Ur (step [`ur_shepherd_kings`](origins_detailed.md#ur_shepherd_kings)).
  - **First mention of the black-headed people:** We searched CDLI's public download of transliterations (2026-12-20). No royal inscription older than the Ur III period uses the name. The oldest tablet found is an Ur III spell from Nippur ([P273900](https://cdli.earth/P273900)); we found no reliable published translation of it, so nothing in the story rests on it.

## Stratum 1 — Old Babylonian (~1900–1600 BCE)

*Akkadian (Old Babylonian) compositions preserved on contemporary 19th–17th c. BCE tablets.*

- ***Atrahasis*** — `S16` `atrahasis`
  - **Catalog & Witnesses:** Old Babylonian Sippar tablets, Ku-Aya (Ipiq-Aya) recension (reign of Ammi-saduqa, ~1646–1626 BCE): `BM 78941 + 78943` (Tablet I), `BM 78942 + 78971` (Tablets II–III), British Museum (ed. Lambert & Millard 1969, *CT* 46).
  - **Dating:** Composition ~18th–17th c. BCE; dated colophons ~1646–1626 BCE.
  - **Role in model:** Creation-time birth-brick (*libittu*), 10-month gestation, and marriage institutions (I 260–305); overpopulation noise (*rigmu*), three 1,200-year sabotaged culls (Namtar, Adad, blockade), Assembly Flood oath, Nintu's complicity confession (III iii–iv), lapis-lazuli fly necklace, and permanent post-Flood reproductive caps (III vi–vii).

- ***Old Babylonian Ark Tablet*** — `S18` `arkTablet`
  - **Catalog & Witnesses:** `MS 3026` (Schøyen Collection, ed. Irving Finkel 2014).
  - **Dating:** ~1900–1750 BCE (Old Babylonian).
  - **Role in model:** Earliest Flood-vessel blueprint—a massive round reed-and-bitumen coracle (*quffa*), defeating Genesis's rectangular wooden barge geometry.

- ***Sumerian Adapa*** — `S21` `adapaSumerian`
  - **Catalog & Witnesses:** Two Old Babylonian copies from Tell Haddad (ancient Meturan), ed. A. Cavigneaux, *ZA* 104 (2014) 1–41, in French.
  - **What we hold:** CDLI's composite text, [P480325](https://cdli.earth/P480325): the Sumerian, with an English translation credited to A. Annus, A. Cavigneaux and B. Özdemir. The tablets are broken in places.
  - **Role in model:** The oldest version of Adapa, so it decides his step and its place, after the Flood with Kish as the pillar of the land ([`adapa_obedience_mortality`](origins_detailed.md#adapa_obedience_mortality)). Its opening is the step [`world_restart`](origins_detailed.md#world_restart). The tablet does not name the man chosen as shepherd. It calls Adapa *abgal* (lines 119 and 134), the Sumerian word behind *apkallu*, the title of the seven sages, but it also has him addressed as a young man, fishing from a boat after the Flood, and it never counts him among the seven. Later texts add his name to the first of the seven, Uanna; whether "adapa" is a name or just means "wise" there is disputed.

- ***The Rulers of Lagash*** — `S20` `rulersOfLagash`
  - **Catalog & Witnesses:** ETCSL `2.1.2`.
  - **Dating:** Filed under Stratum 1 as an Old Babylonian school composition in Sumerian ("Written in the school", line 200).
  - **Role in model:** After the Flood and before kingship returns, people live long but do no work and go hungry, until they are given farming tools again (step [`post_flood_famine`](origins_detailed.md#post_flood_famine)).

- ***Old Babylonian Epic of Gilgamesh*** — `S17` `gilgameshOB`
  - **Catalog & Witnesses:**
    - **Pennsylvania Tablet:** `CBS 7771` (Penn Museum, ~18th c. BCE — Enkidu's wild-to-civilized transition via bread, beer, and garments).
    - **Yale Tablet:** `YBC 2178` (Yale Babylonian Collection, ~18th c. BCE).
    - **Sippar / Meissner–Millard Tablet:** `VAT 4105 + BM 96974`, col. iii 1–14 (Vorderasiatisches Museum, Berlin + British Museum, ~18th–17th c. BCE — Siduri's speech assigning mortality to humanity at creation).
  - **Dating:** ~18th–17th c. BCE (ed. A. R. George 2003).
  - **Role in model:** Sinless cultural transition (Enkidu); creation-assigned human mortality (Siduri's speech), conservatively extending Stratum 0 and defeating Fall-only mortality.

- ***Old Babylonian Etana Epic*** — `S19` `etanaOB`
  - **Catalog & Witnesses:** Old Babylonian tablets from Susa and the Morgan Library Collection (`MLC 1363`, ~18th–17th c. BCE; ed. Kinnier Wilson / Haul).
  - **Dating:** ~18th–17th c. BCE (Old Babylonian).
  - **Role in model:** Post-Flood delegation of kingship (scepter, crown, tiara) from the Anunnaki to human rulers (Etana of Kish, matching `WB 444`), and Etana's sky-ascent quest for the Plant of Birth to overcome childlessness (step [`post_flood_kingship`](origins_detailed.md#post_flood_kingship)).

- ***Old Babylonian Anzu Myth*** — *not in the database*
  - **Catalog & Witnesses:** Susa tablet (`MDP 18`) and Old Babylonian fragments (~18th–17th c. BCE; ed. Vogelzang / Annus).
  - **Dating:** ~18th–17th c. BCE (Old Babylonian).
  - **Role in model:** Shows executive authority inside the council is backed by a physical, transferable artifact—the **Tablet of Destinies** (*ṭuppi šīmāti*)—rather than innate omnipotence, with younger-god promotion (Ninurta/Ningirsu) upon recovering it (*not in the database*; see the tablets cited above).

- ***Code of Hammurabi* (Prologue & Epilogue)** — `S22` `hammurabiCode`
  - **Catalog & Witnesses:** Diorite stele, **Louvre `Sb 8`** (originally erected in Sippar/Babylon, excavated at Susa; ~1755–1750 BCE).
  - **Dating:** ~1755–1750 BCE (reign of Hammurabi of Babylon).
  - **Role in model:** Monumental dated witness to layered delegation of authority—Anu and Enlil grant regional mandate to Marduk and civil law (under Shamash) to Hammurabi to govern the **"black-headed people"** (*ṣalmāt qaqqadim* / Sumerian *sag-gíg-ga*, standard idiom for humankind) (step [`hammurabi_delegation`](origins_detailed.md#hammurabi_delegation)).

- ***Akrotiri Wall Paintings (Xeste 3, Thera)*** — `S51` `akrotiriFrescoes`
  - **Catalog & Witnesses:** Minoan/Cycladic frescoes excavated from Building *Xeste 3* at Akrotiri on Thera (Santorini), including the "Saffron Gatherers" youths and young women.
  - **Dating:** ~1650–1600 BCE (Late Cycladic I, sealed by the Minoan eruption of Thera).
  - **Role in model:** Earliest clear visual witness to naturalistic blond and red hair among humans outside Mesopotamia (step [`akrotiri_fair_hair`](origins_detailed.md#akrotiri_fair_hair)).

---

## Stratum 2 — Late Bronze Age (~1400–1100 BCE)

*Late Bronze / Middle Babylonian compositions from Amarna, Ugarit, and Kassite/Isin II Mesopotamia.*

### Modeled Sources

- ***Myth of Adapa*** *(Adapa and the South Wind)* — `S23` `adapa`
  - **Catalog & Witnesses:** Amarna Tablet `EA 356` / `VAT 348` (Vorderasiatisches Museum, Berlin; excavated at Tell el-Amarna, Egypt).
  - **Dating:** ~1350 BCE (Amarna period, 14th c. BCE).
  - **Role in model:** Adapa refuses Anu's Bread and Water of Life by *obeying* his creator Enki's warning, defeating disobedience-only explanations for lost immortality.

- ***Ugaritic Baal Cycle*** — `S24` `ugarit`
  - **Catalog & Witnesses:** `KTU 1.4 VI 46` (Ras Shamra / Ugarit, Syria; *CAT* 1.4 VI 46).
  - **Dating:** ~1400–1200 BCE (Late Bronze Age).
  - **Role in model:** Four-tier divine household (Senior Council / El & Athirat, **seventy sons of Athirat**, craftsman deity Kothar-wa-Khasis, messenger gods), establishing the pre-monotheistic council structure.

- ***Standard Babylonian Epic of Gilgamesh*** — `S25` `gilgameshSB`
  - **Catalog & Witnesses:** 12-tablet Sin-lēqi-unninni recension:
    - **Tablet XI (Flood Tablet):** `K 3375` (Kuyunjik Collection, British Museum; Nineveh MS, 7th c. BCE).
    - **Tablet I (Gilgamesh's 2/3-divine lineage, I 48):** Reconstructed from Nineveh, Assur, and Babylonian MSS (ed. A. R. George 2003).
  - **Dating:** Composition ~12th–10th c. BCE (Middle Babylonian); principal Nineveh MSS 7th c. BCE.
  - **Role in model:** Gilgamesh's 2/3-divine, 1/3-human hybrid ratio (I 48); serpent stealing the rejuvenation plant (XI); Enki's dream/reed-wall defense and rebuke of Enlil (XI 180–198). For comparison only; no story step tells it.

- ***Book of the Heavenly Cow*** *(Destruction of Mankind)* — *not in the database*
  - **Catalog & Witnesses:** New Kingdom Egyptian royal tombs of **Tutankhamun** (gilded shrine), **Seti I** (`KV 17`), **Ramesses II**, **Ramesses III**, and **Ramesses VI**.
  - **Dating:** ~1350–1290 BCE (18th–19th Dynasties, New Kingdom Egypt).
  - **Role in model:** Cross-regional attestation of the divine beer-intoxication motif (Re flooding the fields with 7,000 jars of red-dyed barley beer so Sekhmet passes out and humanity is spared from plague-cull), consistent with Stratum 0 (*Enki and Ninmah*, *Inanna and Enki*).

- ***New Kingdom Egyptian Tomb Art of Libyans*** — `S52` `egyptianLibyanArt`
  - **Catalog & Witnesses:** Painted wall reliefs and scenes from the **Tomb of Seti I** (`KV 17`, Valley of the Kings, ~1290–1279 BCE) and **Medinet Habu** (Ramesses III, ~1180 BCE) depicting the *Tjehenu* and *Libu* peoples.
  - **Dating:** ~1300–1200 BCE (19th–20th Dynasties, New Kingdom Egypt).
  - **Role in model:** Deliberate ethnic depictions of fair-skinned, blue-eyed, reddish-blond-haired peoples west of Egypt, outside the Mesopotamian world (step [`egyptian_libyan_fair_hair`](origins_detailed.md#egyptian_libyan_fair_hair)).

- **First Extrabiblical Attestation of Israelites (`Merneptah Stele`, ~1208 BCE)** — `S26` `merneptahStele` — *Archaeological/epigraphic benchmark (`Cairo CG 34025`)*
  - **Role in model:** Pharaoh Merneptah's Year 5 victory stele marks the earliest extrabiblical occurrence of **"Israel"** (*ysrỉꜣr*) with the hieroglyphic determinative for a *people/tribal group* in Canaan—establishing **Israelite** emergence strictly downstream of Sumerian (`Stratum 0`) and early East Semitic (`~2600–2400 BCE`) origins, yet still centuries prior to Iron Age monarchy (`Tel Dan`) and post-Exilic Judaism (`Stratum 4`).

---

## Stratum 3 — Early 1st Millennium BCE (~10th–7th c. BCE, Incl. Pre-Genesis Israelite Writings)

*Iron Age Mesopotamian sage traditions, Archaic Greek epic, and **early / pre-Genesis Israelite writings** (Archaic Biblical Hebrew poetry & 8th-c. pre-exilic prophets strictly predating Exilic/Persian `Genesis` final synthesis).*

- ***Apkallu* Texts (*Erra Epic* & *Bīt Mēseri*)** — `S27` `apkalluTexts`
  - **Catalog & Witnesses:**
    - ***Erra Epic* (*Erra and Išum*):** Tablet I 147 (banishment of the craftsmen/*ummânū* to the Apsû) & I 162 (the Seven Sages/*apkallū* of the Apsû); composed by Kabti-ilāni-Marduk (~8th c. BCE), preserved on Neo-Assyrian and Neo-Babylonian tablets.
    - ***Bīt Mēseri* ("House of Confinement"):** Neo-Assyrian protective ritual series listing the seven antediluvian *apkallu* sages (Library of Ashurbanipal, 7th c. BCE, plus later Babylonian/Seleucid copies). Tablet III 10–13 says the seven, "the pure carps, the carps from the sea", were "born in the river" (step [`fish_sages`](origins_detailed.md#fish_sages)); read in reproductions of the [Borger/Kvanvig translation](https://therealsamizdat.com/tag/enmenluanna) and of [Reiner 1961](https://therealsamizdat.com/tag/samal) ("grown" in the river), not in an edition.
  - **Dating:** ~8th–7th c. BCE.
  - **Role in model:** Antediluvian fish-sages sent to bring civilization. Marduk's speech (*Erra* I), has two parts. That he caused the Flood himself is a later rewrite and is rejected. That he sent the craftsmen back down to the Apsû is the first mention of it in any text we know, so it is kept (step [`apkallu_banished`](origins_detailed.md#apkallu_banished); read in B. R. Foster, *From Distant Days*, 1995, [online copy](https://www.gatewaystobabylon.com/myths/texts/classic/erraishum.htm)); precedes and informs Stratum 5 Watcher traditions, but excluded from the Stratum 0–2 origin layer.

- **Homer (*Iliad* & *Odyssey*)** — `S50` `homer`
  - **Catalog & Witnesses:** *Iliad* 1.197 (Achilles' fair hair), 2.642 (Meleager), 3.284 (fair-haired Menelaus); *Odyssey* 4.30 (Menelaus), 4.564 (Rhadamanthus), 13.399 (Odysseus); transmitted via Hellenistic/Roman papyri and the medieval Greek manuscript tradition.
  - **Dating:** ~8th c. BCE (Archaic Greek epic, predating Exilic/Persian `Genesis` final synthesis).
  - **Role in model:** Earliest surviving literary witness to fair-haired (*xanthos*) humans outside Mesopotamia, confirming the survival and growth of the wild line beyond the Land after the Flood (step [`homer_fair_hair`](origins_detailed.md#homer_fair_hair)).

- **Hesiod (*Theogony* & *Works and Days*)** — *not in the database*
  - **Catalog & Witnesses:** *Theogony* 507–616 (Prometheus, fire, binding) & *Works and Days* 42–105 (Golden Age, Pandora); transmitted via medieval Greek manuscript tradition (supported by Hellenistic/Roman papyri).
  - **Dating:** ~700 BCE (Archaic Greek).
  - **Role in model:** Structural parallels with Azazel/Prometheus (culture-bringer valence) and Eve/Pandora (paradise lost). *(Note: Aeschylus's *Prometheus Bound* [5th c. BCE] is a later classical parallel; *not in the database*.)*

- **Iron Age Israelite Monarchy & Pre-Exilic Yahwism (`Tel Dan Stele`, ~9th c. BCE)** — *Epigraphic horizon*
  - **Role in model:** Aramaic Tel Dan Stele attests both the royal kingdoms of *"Israel"* and the *"House of David"* (`bytdwd`). Epigraphically and archaeologically, First-Temple **Israelite Yahwism** still featured regional polytheism/henotheism (Yahweh alongside Asherah/Baal and divine-council plurality preserved in pre-exilic Psalms/`4QDeut^j`), distinct from post-Exilic **Judaism**.

- **Deuteronomy 32:8 (Archaic Song of Moses, Pre-Masoretic Reading)** — `S28` `dssDeut32_8`
  - **Catalog & Witnesses:** **`4QDeut^j`** (`4Q37`, Qumran Cave 4) and the **Septuagint (LXX)** (*angelōn theou* / *huiōn theou*), preserving *"according to the number of the sons of God"* (*bĕnê ʾĕlōhîm*).
  - **Dating:** Archaic Biblical Hebrew poetic stratum (~12th–8th c. BCE, predating Exilic/Persian `Genesis` synthesis); manuscript witness `4QDeut^j` copied ~1st c. BCE–1st c. CE.
  - **Role in model:** Divine-council territorial allotment of nations (`ʾElyôn` + *bĕnê ʾĕlōhîm*); defeats the later MT scribal alteration *"sons of Israel"* (Stratum 5) and precedes Stratum 4's unified *Genesis* redaction.
  - **Audit note (`4QDeut^j` vs. `4QDeut^q`):** `4QDeut^j` (`4Q37`) is the Qumran manuscript that preserves **Deut 32:8**. `4QDeut^q` (`4Q44`) does **not** preserve 32:8; it preserves **Deut 32:37–43**, providing a parallel pre-Masoretic divine-council reading at **Deut 32:43** (*"bow down to him, all you gods"*, matching LXX). Both are frequently cited together for Song of Moses textual criticism, but only `4QDeut^j` directly attests 32:8.

- **Archaic & Monarchic Psalms (`Ps 29`, `Ps 82`, `Ps 89`)** — `S28` `dssDeut32_8`
  - **Catalog & Witnesses:** MT / LXX; `Ps 29` (*bĕnê ʾēlîm* storm-theophany), `Ps 82` (divine council *ʿēdat-ʾēl* sentencing gods to die like mortals), & `Ps 89:6–8`.
  - **Dating:** Archaic / Pre-Exilic monarchic Israelite poetry (~10th–7th c. BCE, Ugaritic grammatical & council continuity).
  - **Role in model:** Preserves pre-Genesis West-Semitic divine council plurality and mortal-sentenced gods without `Genesis 2–3` Fall doctrine.

- **Pre-Genesis Northern / Pre-Exilic Prophets (*Amos*, *Hosea* & ABH Core)** — *not in the database*
  - **Catalog & Witnesses:** `Amos 9:7` (Exodus-initiated origin without Abraham/Eden preamble), `Hosea 12:3–4` (independent Jacob vs. Moses traditions), plus archaic poetic witnesses (*Exod 15*, *Judg 5*).
  - **Dating:** ~10th–8th c. BCE (predating Exilic/Persian `Genesis` final synthesis).
  - **Role in model:** Demonstrates that early pre-exilic Israelite tradition lacked the unified `Genesis 1–50` preamble later added in Stratum 4 (Case `37` in [rejected.md](rejected.md)).

---

## Stratum 4 — Genesis & Post-Genesis Exilic / Persian Era (~6th–5th c. BCE, Exile 597–539 BCE & Yehud Judaism)

*Biblical compositions shaped in or after the **Babylonian Exile** (`597–586–539 BCE`) and the **Persian province of *Yehud*** (`539–332 BCE`)—distinct from **pre-Genesis Archaic/Monarchic Israelite texts at Stratum 3**. Pivots on the Exile: Strata `0–2` depict built-in mortal frailty (*Enki & Ninmah*, Siduri) and obedient/sinless mortality without a moral "Fall," and Stratum `3` preserves archaic council plurality without `Gen 2–3`, whereas around the Exile—when Jerusalem and Solomon's Temple fell (`586 BCE`)—exilic **Ezekiel** (`28:11–19`) and the exilic/Persian final shaping of **Genesis** (`Gen 1–11` + `Gen 12–50` preamble) first crystallized **human fallenness / Eden expulsion** and the **Abrahamic boundary**. Under **Persian *Yehud*** (Second Temple rebuilt ~`516 BCE`, Torah canonization/public reading), ancient **Israelite religion** formally transitions into **Second Temple Judaism** (*Yehudim*): strict monotheism, eradication of consort/polytheistic cults, and Torah/Sabbath observance—before Hellenistic post-Alexander fragmentation at Stratum 5.*

- **2 Samuel 7 & Exilic/Post-Exilic Prophets (Davidic Restoration & Ezekiel 28)** — `S31` `prophetsExilic`
  - **Catalog & Witnesses:** `2 Samuel 7` (Nathan's oracle, late monarchic/exilic ~7th–6th c. BCE shaping), **Isaiah 9 & 11**, **Jeremiah 23:5–6**, **Ezekiel 28, 34, 37 & 40–48**, **Amos 9:11**, and **Zechariah**.
  - **Role in model:** First explicit exilic/post-exilic pairing of Sanctuary/Eden fallenness (`Ezek 28`) with earthly Davidic royal restoration (`586 BCE` aftermath); treated as later than Strata `0–2` creation/delegated-kingship baselines (Case `29` in [rejected.md](rejected.md)), while serving as the **first-occurrence restoration baseline** against subsequent post-Alexander Stratum `5–6` apocalyptic/messianic divergences (Case `30`).

- **Genesis** — `S29` `genesis`
  - **Catalog & Witnesses:**
    - **Masoretic Text (MT):** Gen 1–11 + Gen 12–50 (attested in Qumran fragments `4QGen` / `4Q1–12`; complete codices: Aleppo & Leningrad).
    - **Septuagint (LXX):** Old Greek translation (~3rd c. BCE), specifically Codex Alexandrinus for the Genesis 5 chronology variant (Methuselah surviving the Flood by 14 years).
  - **Dating:** Torah composition/redaction ~6th–5th c. BCE (exilic / immediate post-exilic synthesis following the Babylonian Exile `597–539 BCE`; zero contemporary Bronze Age inscriptions attest Abraham, and the *"Ur of the Chaldeans"* phrasing reflects 1st-millennium editorial updating).
  - **Role in model:** Chronologies (Gen 5 & 11), plural council language ("Let us make man", Gen 1:26), dust-and-breath constitution (Gen 2:7), temple-garden **Eden expulsion & human fallenness** (Gen 2–3, mirroring Judah's exile past the Temple's cherubim alongside contemporary exilic **Ezekiel 28**), Nephilim (Gen 6:1–4), and the **Abrahamic Stratum Boundary** (`Gen 11:27–12:1`: departing Ur for Canaan, splitting universal ANE-parallel Primeval History `Gen 1–11` from particular Abrahamic covenant history `Gen 12+`, including `Gen 17:19` Isaac lineage vs. Stratum 8 `Q 2:127`).

- **Numbers** — `S30` `numbers`
  - **Catalog & Witnesses:** MT / LXX; Num 13:22, 13:32–33.
  - **Dating:** Torah composition/redaction ~6th–5th c. BCE.
  - **Role in model:** Post-Flood Nephilim / Anakim report (Num 13:33) and the Readings A/B resolution (`Nephilim`).

- **1–2 Kings (Deuteronomistic History)** — `S46` `kingsDtr`
  - **Catalog & Witnesses:** MT / LXX; 1 Kings 6 & 8 (building of the Temple), 2 Kings 24–25 (rebellions and burning of Jerusalem).
  - **Dating:** Final form ~6th c. BCE.
  - **Role in model:** Solomon's First Temple, and Judah's rebellions against Babylon. For comparison only; no story step tells it.

- **Babylonian Chronicle of Nebuchadnezzar II** — `S47` `babylonianChronicle`
  - **Catalog & Witnesses:** British Museum **BM 21946** (Grayson, *ABC* 5), reverse 11–13.
  - **Dating:** Covers the years to 594 BCE; the capture of Jerusalem is dated to 597 BCE.
  - **Role in model:** Babylonian record of the capture of Jerusalem and the replacement of its king. For comparison only; no story step tells it.

- **Plato, *Timaeus* & *Critias*** — `S53` `plato`
  - **Catalog & Witnesses:** *Timaeus* 21e–25d; *Critias* 108e–121c (unfinished); medieval Greek manuscript tradition. Read in Benjamin Jowett's translation.
  - **Dating:** ~360 BCE.
  - **Role in model:** The only source for Atlantis (step `atlantis`, [set aside](rejected.md#set-aside)). Plato says Solon heard the story from Egyptian priests at Sais, but no Egyptian text has it, and most scholars think he made it up. His date, 9,000 years before his own time, is not used. No text links Atlantis to the fish-sages; that is our reading.

- **Job** — `S32` `job`
  - **Catalog & Witnesses:** MT / LXX; Job 1:6; 38:4–7.
  - **Dating:** Exilic / Persian-era prose framing (~6th–5th c. BCE).
  - **Role in model:** *"Morning stars"* and *"sons of God"* present at the foundation of the earth (heavenly beings created before humans).

---

## Stratum 5 — Hellenistic / Qumran (~3rd–1st c. BCE, Post-Alexander the Great)

*Opened by the conquests of **Alexander the Great** (`332–323 BCE`, conquering Judea/Levant in `332 BCE` and Babylon in `331 BCE`) and subsequent Ptolemaic/Seleucid Hellenistic rule. Merging Greek, Mesopotamian, and Judean scribal horizons catalyzed Second Temple apocalypticism, the Septuagint (`LXX` in Alexandria), Berossus's Greek-language `Babyloniaca` for the Seleucid court, and the Qumran Watcher/Giant/Daniel texts (`~3rd–1st c. BCE`, including MT scribal alterations at Stratum 5). Under Hellenistic pressure, exilic Davidic restoration hopes harden into diverse explicitly **messianic** expectations of an anointed Davidic deliverer inaugurating a new age.*

### Modeled Sources

- **Aramaic *1 Enoch* (*Book of the Watchers*)** — `S33` `dssEnoch`
  - **Catalog & Witnesses:** Qumran Cave 4 Aramaic MSS **`4Q201–202`**, **`4Q204–212`** (*4QEn^a–g ar* & Astronomical Enoch; specifically the *Book of the Watchers* [1 Enoch 1–36] is preserved in `4Q201–202`, `4Q204–206`), supplemented by Greek (Codex Panopolitanus / Syncellus) and Ethiopic (Ge'ez) translations. *(Note: `4Q203` belongs to the Book of Giants, not 1 Enoch.)*
  - **Dating:** Composition ~3rd–2nd c. BCE; Qumran MSS ~2nd–1st c. BCE.
  - **Role in model:** Mount Hermon oath in the days of Jared (1 Enoch 6:6); Azazel & Semjaza teaching forbidden arts (7–8); bound Watchers (10); denied intercession (14–16); disembodied giant spirits (15:8–12).
  - **Modern scholarship:** Amar Annus, "On the Origin of Watchers: A Comparative Study of the Antediluvian Wisdom in Mesopotamian and Jewish Traditions", *Journal for the Study of the Pseudepigrapha* 19.4 (2010), 277–320 ([record](https://orion-bibliography.huji.ac.il/node/50912), doi 10.1177/0951820710373978), argues that the Watchers and their giant children are the Mesopotamian *apkallu* (`apkalluTexts`) turned upside down. Known to us from its abstract and summaries, not read in full. In 1 Enoch itself the Watchers come down from heaven, not out of the sea.

- ***Book of Giants* & Related Qumran Texts** — `S34` `dssGiants`
  - **Catalog & Witnesses:**
    - ***Book of Giants*:** `4Q203` (*4QEnGiants^a ar*), `4Q530–533` (names Gilgamesh as a giant in `4Q530`).
    - ***Genesis Apocryphon*:** `1QapGen` (`1Q20`, col. 2 — Noah's human paternity verified against Watcher parentage).
    - ***11QMelchizedek*:** `11Q13` (eschatological judgment of Belial and the spirits/divine council, citing Ps 82).
  - **Dating:** ~2nd–1st c. BCE.
  - **Role in model:** Watcher/giant continuity (Gilgamesh as giant), Noah's uncorrupted lineage, and post-Flood territorial spirits awaiting final judgment.

- ***Jubilees*** — `S35` `dssJubilees`
  - **Catalog & Witnesses:** Qumran Cave 4 Hebrew MSS `4Q216–224` (`4QJub`), supplemented by Ethiopic (Ge'ez) and Latin translations.
  - **Dating:** Composition ~160–150 BCE.
  - **Role in model:** Day-1 creation of angels (Jub 2:2); faithful Watchers initially sent to instruct (Jub 4:15); Mastema's 1/10th rule for post-Flood evil spirits (Jub 10:8–9).

- **Daniel** — `S36` `daniel`
  - **Catalog & Witnesses:** MT / Qumran (`4QDan`) / LXX–Theodotion; Dan 4 (*"watcher, a holy one"*), Dan 7–11 (four-kingdom & Seleucid crisis anchored directly on **Alexander the Great** and his Diadochi successors), & Dan 10 (*"prince of the kingdom of Persia"*).
  - **Dating:** Final redaction ~165 BCE (Hellenistic / Maccabean crisis).
  - **Role in model:** Faithful Watchers commissioned by God (Dan 4) and active post-Flood territorial princes (Dan 10).

### Auxiliary References (Stratum 5)

- ***4QInstruction* (*Mûsār lĕ-Mēvîn*)** — *Auxiliary reference* (*not in the database*; see the catalog line below)
  - **Catalog & Witnesses:** `4Q417` frg. 1 col. i, lines 16–18 (Qumran Cave 4).
  - **Dating:** ~2nd c. BCE.
  - **Role in model:** Distinction between the *"spiritual people"* (in the likeness of the Holy Ones, discerning good and evil) and the *"spirit of flesh."*

- **Berossus, *Babyloniaca*** — `S54` `berossus`
  - **Catalog & Witnesses:** Lost Greek work preserved in fragments via Alexander Polyhistor, Eusebius, and George Syncellus (*FGrH* 680).
  - **Dating:** ~290–278 BCE (early Seleucid Babylon).
  - **Role in model:** Referenced alongside `WB 444` for the antediluvian king list (**Enmeduranki / Euedoranchos** as 7th king) and the Oannes/*apkallu* sage tradition. Oannes, who has a fish's body, teaches by day and goes back to the sea each night (step [`apkallu_sages`](origins_detailed.md#apkallu_sages)).

---

## Stratum 6 — 1st c. BCE – 2nd c. CE

*Early Roman period texts attesting the reception of earlier Watcher and Enochic traditions alongside varied Roman-era Second Temple **messianic** expectations of a Davidic deliverer and new age.*

- **Pauline Epistles (Romans & 1 Corinthians)** — `S39` `paulNT`
  - **Catalog & Witnesses:** Greek New Testament (`P46`, Codex Sinaiticus, Codex Vaticanus); Rom 5:12; 1 Cor 15:3–8, 21.
  - **Dating:** ~50–58 CE.
  - **Role in model:** Death through Adam; the death and burial of Jesus; the list of witnesses who saw him afterwards, Paul included; the general resurrection.

- **Matthew & Luke (Birth Narratives)** — `S40` `gospelMatthewLuke`
  - **Catalog & Witnesses:** Greek New Testament (Codex Sinaiticus, Codex Vaticanus); Matt 1:18; Luke 1:35.
  - **Dating:** ~80–90 CE.
  - **Role in model:** Birth of Jesus to a human mother by the Holy Spirit.

- **Revelation** — `S42` `revelationNT`
  - **Catalog & Witnesses:** Greek New Testament (`P47`, Codex Sinaiticus, Codex Alexandrinus); Rev 12:9; 20:2.
  - **Dating:** ~95 CE.
  - **Role in model:** The serpent of Eden identified with Satan, cast down from heaven.

- **Tacitus, *Annals*** — `S48` `tacitusAnnals`
  - **Catalog & Witnesses:** Annals 15.44, preserved in the Second Medicean manuscript (Laurentian Plut. 68.2, 11th c.).
  - **Dating:** ~116 CE.
  - **Role in model:** Roman, non-Christian record of the execution of Christus under Pontius Pilate.

- **New Testament (Jude & 2 Peter)** — `S41` `newTestament`
  - **Catalog & Witnesses:** Greek New Testament (`P72`, Codex Sinaiticus, Codex Vaticanus, etc.); **Jude 6** (angels who left their proper estate, bound in chains), **Jude 14** (*"Enoch, the seventh from Adam"*), and **2 Peter 2:4** (angels cast into *Tartarus*).
  - **Dating:** ~60–120 CE.
  - **Role in model:** Reception of Watcher realm-boundary theology, Tartarus terminology, and Enoch's seventh-generation lineage.

---

## Stratum 7–8 — Late Antiquity & Early Islamic Reception (~4th–7th c. CE, Test Fixtures Only)

*Stratum 7 (Augustine, ~396–430 CE) and Stratum 8 (Qur'an, ~610–632 CE) are not in the project data and are not logged in [rejected.md](rejected.md). `db/test_claims.py` inserts one claim from each temporarily (inherited guilt; the plank-and-nail Flood vessel of `Q` 54:13) to check that a late contradictory claim is defeated, and that the same source is not defeated when it agrees. Where Stratum 8 agrees with Strata `0–2`, it rejects inherited guilt [`Q` 2:37, 35:18] and keeps a freshwater Flood [`Q` 54:11].*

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
