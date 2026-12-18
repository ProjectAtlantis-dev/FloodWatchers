/-!
# FloodWatchers.lean — First-Principles Precondition/Effect World-State Engine

Models human-origins history as a **state-transition system** (STRIPS / Prolog fluents)
with zero raw-date edges and strict separation between:
  1. **Causal Dependencies (`preTrue` / `addEffects`):** Event `B` causally depends on `A`
     only when `A` establishes a world fluent required by `B`.
  2. **Epoch Constraints (`preFalse`):** Event `A` requires a fluent to still be `false`
     (e.g., `Dilmun 8-Plants` requires `humansExist = false`;
     `Enlil Banished` requires `enlilInKur = false`;
     `OverpopulationClamor` requires `breedingCapped = false`). Enforced during trace
     execution **without** falsely turning independent earlier events into causal parents.
  3. **Non-Monotonic State Transitions (`delEffects`):**
     - `enlilInKur` flips `true` at Enlil's banishment (*Enlil & Ninlil*) and `false` upon
       restoration (`enlilExecutiveActive` starts true on `preHumanCosmos`, flips false at
       banishment, and flips true upon restoration).
     - `watchersWorking` flips `true` at Watchers' Earth Labor and `false` at Human Creation.
     - `templeProvisioning` flips `true` at Phase 2, `false` during the Flood, and `true`
       again at `Unique Stable Equilibrium`.
     - `breedingCapped` flips `true` at `Unique Stable Equilibrium` (blocking any later
       uncapped overpopulation crisis).
  4. **Direct-Evidence Infra Rule:** Infrastructure with `directHuman = none` attaches to
     `preTrue := [.watchersExist]` and zero causal edges to or from human nodes.
  5. **Witness Stratification (`stratum ≥ 1` only):** Whenever two witnesses contradict
     (`discoverContradictions`), `resolveContradictions` always takes the earlier stratum
     (`0 < stratum later && stratum earlier < stratum later`) across Strata `1–8`, while
     keeping Stratum `≤ 0` checks strictly for logic and structural mutual exclusion.

Run with:
  lean FloodWatchers.lean
  lean --run FloodWatchers.lean            # ASCII Hasse dependency tree
  lean --run FloodWatchers.lean --plain    # origins_plain.md
  lean --run FloodWatchers.lean --rejected # rejected.md
-/

namespace FloodWatchers

/-! ## Part I: Sources & Witness Stratification (Stratum ≥ 1 Only) -/

inductive Source
  | geologicPreOxidation
  | geologicPreHuman
  | geologicRecord
  | pyramidTexts
  | enkiAndNinmah
  | enkiAndNinhursag
  | eriduGenesis
  | songOfTheHoe
  | sheepAndGrain
  | inannaAndEnki
  | enlilAndNinlil
  | enkiWorldOrder
  | enmerkar
  | sumerianKingList
  | atrahasis
  | arkTablet
  | gilgameshOB
  | etanaOB
  | anzuOB
  | hammurabiCode
  | adapa
  | ugarit
  | gilgameshSB
  | heavenlyCow
  | apkalluTexts
  | hesiod
  | dssDeut32_8
  | psalms
  | preGenesisIsraelite
  | genesis
  | numbers
  | job
  | prophetsExilic
  | dssEnoch
  | dssGiants
  | dssJubilees
  | daniel
  | masoreticRedaction
  | newTestament
  | parablesEnoch
  | apollodorus
  | augustine
  | quran
  deriving Repr, DecidableEq

def stratum : Source → Int
  | .geologicPreOxidation => -4
  | .geologicPreHuman     => -3
  | .geologicRecord       => -2
  | .pyramidTexts       => -1
  | .enkiAndNinmah      => 0
  | .enkiAndNinhursag   => 0
  | .eriduGenesis       => 0
  | .songOfTheHoe       => 0
  | .sheepAndGrain      => 0
  | .inannaAndEnki      => 0
  | .enlilAndNinlil     => 0
  | .enkiWorldOrder     => 0
  | .enmerkar           => 0
  | .sumerianKingList   => 0
  | .atrahasis          => 1
  | .arkTablet          => 1
  | .gilgameshOB        => 1
  | .etanaOB            => 1
  | .anzuOB             => 1
  | .hammurabiCode      => 1
  | .adapa              => 2
  | .ugarit             => 2
  | .gilgameshSB        => 2
  | .heavenlyCow        => 2
  | .apkalluTexts        => 3
  | .hesiod              => 3
  | .dssDeut32_8         => 3
  | .psalms              => 3
  | .preGenesisIsraelite => 3
  | .genesis             => 4
  | .numbers             => 4
  | .job                 => 4
  | .prophetsExilic      => 4
  | .dssEnoch           => 5
  | .dssGiants          => 5
  | .dssJubilees        => 5
  | .daniel             => 5
  | .masoreticRedaction => 5
  | .newTestament       => 6
  | .parablesEnoch      => 6
  | .apollodorus        => 6
  | .augustine          => 7
  | .quran              => 8

/-- Witness-defeat ordering applies strictly above Stratum 0 (`0 < stratum later`). -/
def witnessDefeats (earlier later : Source) : Bool :=
  0 < stratum later && stratum earlier < stratum later

/-! ## Part II: Genuine World Fluents & Stratum 0–2 Action Specs -/

inductive Fluent
  | volcanicVolatileDegassing -- volcanic outgassing under anoxic primordial atmosphere
  | earthWaterReady
  | oxygenicPhotosynthesis    -- cyanobacteria in liquid water generating free O2
  | aerobicAtmosphere
  | councilActive
  | enlilInKur             -- true while Enlil is banished to Kur; must be false at Flood/Anzu
  | enlilExecutiveActive   -- true once Enlil returns from Kur under council law
  | artifactBackedExec     -- Tablet of Destinies (Anzu): executive authority is artifact-backed
  | dilmunHealed
  | eightHealingGodsBorn   -- Ninhursag births 8 new healing deities (incl. Ninkasi, Ninti, Ensag) before Watchers complain
  | watchersExist
  | watchersWorking        -- true during Watchers canal toil, false once humans relieve them
  | appealToMaker          -- Nammu/junior Watchers appeal to Enki for substitute workers
  | humansExist
  | wombGestated           -- Enki & Ninmah / Atrahasis I womb gestation (excludes earth-sprouting)
  | feralStage
  | archaicAfricanHomo     -- early African Homo / H. erectus precursor
  | archaicEurasiansBuilt  -- parallel Eurasian archaic branch (NOT ancestor of Jebel Irhoud)
  | sapiensExist           -- anatomically modern Homo sapiens (Jebel Irhoud onward)
  | divineFoodAndBeer      -- pre-human sustenance & beer brewed/produced by Watchers before humans exist
  | humanBreadAndGrain     -- Phase 2 human grain agriculture & bread baking
  | sheepAndWeaving
  | templeProvisioning     -- true in Phase 2, disrupted during Flood, restored at Equilibrium
  | agrarianReady
  | kingshipAndCrafts      -- Inanna & Enki: me in Uruk
  | urbanCivilization
  | territorialAllotment   -- Enki & World Order: lands, rivers, & crafts allotted
  | dividedTongues         -- Enmerkar: primeval single tongue altered across allotted lands
  | breedingCapped         -- false at creation; set true by Unique Stable Equilibrium
  | overpopActive          -- true during clamor; cleared at Equilibrium
  | cullsFailed            -- true after 3 sabotaged culls; cleared at Equilibrium
  | floodOccurred
  | roundCoracleUsed       -- OB Ark Tablet: round reed-and-bitumen quffa
  | ziusudraInDilmun
  | delegatedLaw           -- post-Flood delegated kingship & law
  | postFloodKishKingship  -- SKL / Etana: kingship re-descends to Kish after Flood
  | codifiedCivilLaw       -- Code of Hammurabi Sb 8: layered civil law over salmat qaqqadim
  | hybridsExist           -- Gilgamesh (2/3-divine, First Dynasty of Uruk)
  | serpentPresent         -- Gilgamesh XI serpent stealing plant of youth
  | gilgameshInKur         -- Death of Bilgames: Gilgamesh dies and judges shades in Kur
  deriving Repr, DecidableEq

inductive Event
  | volcanicOutgassing
  | earthAndWater
  | cyanobacteriaInWater
  | greatOxidation
  | preHumanCosmos
  | dilmunPlantsRib
  | enlilBanished
  | enlilRestored
  | anzuTabletOfDestinies
  | watchersBearEarthLabor
  | kalamboFalls
  | bruniquelCave
  | globalUnattributedInfra
  | laborBreakingPoint
  | humanCreationFeral
  | songOfTheHoeEarthSprout  -- competing Stratum 0 mechanism (tested as mutually exclusive)
  | earlyAfricanHomo
  | archaicEurasians
  | homoSapiens
  | nazletKhater
  | phase2Agriculture
  | adapaMissedImmortality
  | inannaMeToUruk
  | enkiWorldOrderAllotment
  | enmerkarDividedTongues
  | drunkenWager
  | scorpionMacehead
  | overpopulationClamor
  | threeSabotagedCulls
  | flood
  | postFloodEquilibrium
  | postFloodKingshipEtana
  | hammurabiDelegatedCode
  | gilgamesh
  | serpentStealsPlant
  | deathOfBilgames
  deriving Repr, DecidableEq

/-- Canonical Stratum 0–2 timeline trace (excludes mutually exclusive `songOfTheHoeEarthSprout`,
    which is verified in the negative/exclusivity test suite). -/
def allEvents : List Event :=
  [ .volcanicOutgassing, .earthAndWater
  , .preHumanCosmos, .watchersBearEarthLabor
  , .enlilBanished, .enlilRestored, .anzuTabletOfDestinies
  , .cyanobacteriaInWater, .greatOxidation
  , .dilmunPlantsRib
  , .kalamboFalls, .bruniquelCave, .globalUnattributedInfra
  , .laborBreakingPoint
  , .humanCreationFeral, .earlyAfricanHomo, .archaicEurasians, .homoSapiens
  , .nazletKhater, .phase2Agriculture, .adapaMissedImmortality
  , .enkiWorldOrderAllotment, .drunkenWager
  , .overpopulationClamor, .threeSabotagedCulls, .flood
  , .postFloodEquilibrium, .postFloodKingshipEtana
  , .inannaMeToUruk, .enmerkarDividedTongues, .scorpionMacehead, .hammurabiDelegatedCode
  , .gilgamesh, .serpentStealsPlant, .deathOfBilgames
  ]

structure ActionSpec where
  src        : Source
  preTrue    : List Fluent   -- causal preconditions (must already be true)
  preFalse   : List Fluent   -- epoch constraints (must currently be false; NOT causal dependencies)
  addEffects : List Fluent   -- fluents flipped to true
  delEffects : List Fluent   -- fluents flipped to false
  label      : String
  deriving Repr, DecidableEq

def infraSpec (src : Source) (directHuman : Option Fluent) (label : String) : ActionSpec :=
  match directHuman with
  | none =>
    { src := src
    , preTrue := [.watchersExist, .aerobicAtmosphere], preFalse := []
    , addEffects := [], delEffects := [], label := label }
  | some f =>
    { src := src
    , preTrue := [f], preFalse := []
    , addEffects := [], delEffects := [], label := label }

def specOf : Event → ActionSpec
  | .volcanicOutgassing =>
    { src := .geologicPreOxidation
    , preTrue := [], preFalse := [.aerobicAtmosphere]
    , addEffects := [.volcanicVolatileDegassing], delEffects := []
    , label := "[Obs -4] Volcanic Outgassing (anoxic primordial atmosphere; no substantial O2)" }
  | .earthAndWater =>
    { src := .geologicPreOxidation
    , preTrue := [.volcanicVolatileDegassing], preFalse := [.aerobicAtmosphere]
    , addEffects := [.earthWaterReady], delEffects := []
    , label := "[Obs -4 / Stratum 0] Liquid Surface Water Condenses -> Primeval Sea / Nammu (still no substantial O2)" }
  | .cyanobacteriaInWater =>
    { src := .geologicPreOxidation
    , preTrue := [.earthWaterReady], preFalse := [.aerobicAtmosphere]
    , addEffects := [.oxygenicPhotosynthesis], delEffects := []
    , label := "[Obs -4] Cyanobacteria in Liquid Water Produce Oxygen (oxygenic photosynthesis)" }
  | .greatOxidation =>
    { src := .geologicPreHuman
    , preTrue := [.earthWaterReady, .oxygenicPhotosynthesis], preFalse := []
    , addEffects := [.aerobicAtmosphere], delEffects := []
    , label := "[Obs -4 -> -3 Boundary] Great Oxidation Event (opens Post-Oxidation Pre-Human Stratum -3)" }
  | .preHumanCosmos =>
    { src := .enkiAndNinmah
    , preTrue := [.earthWaterReady], preFalse := [.humansExist, .aerobicAtmosphere]
    , addEffects := [.councilActive, .enlilExecutiveActive], delEffects := []
    , label := "[Stratum 0 / Obs -1] Nammu Births Pre-Human Cosmos & Plural Council (pre-GOE: Abzu, Dilmun, Kur, Assembly of 50)" }
  | .dilmunPlantsRib =>
    { src := .enkiAndNinhursag
    , preTrue := [.aerobicAtmosphere, .councilActive], preFalse := [.humansExist]
    , addEffects := [.dilmunHealed, .eightHealingGodsBorn], delEffects := []
    , label := "[Stratum 0 / Obs -3] Dilmun 8-Plants & Rib/Ninti (Enki poisoned; healer births 8 new gods incl. Ninkasi/Ensag pre-human)" }
  | .enlilBanished =>
    { src := .enlilAndNinlil
    , preTrue := [.councilActive], preFalse := [.humansExist, .enlilInKur]
    , addEffects := [.enlilInKur], delEffects := [.enlilExecutiveActive]
    , label := "[Stratum 0] Assembly of 50 Arrests & Exiles Chief Executive Enlil to Kur (Enlil & Ninlil)" }
  | .enlilRestored =>
    { src := .enlilAndNinlil
    , preTrue := [.enlilInKur, .councilActive], preFalse := []
    , addEffects := [.enlilExecutiveActive], delEffects := [.enlilInKur]
    , label := "[Stratum 0] Enlil's Temporary Exile Ends; Executive Restored Under Council Law" }
  | .anzuTabletOfDestinies =>
    { src := .anzuOB
    , preTrue := [.councilActive, .enlilExecutiveActive], preFalse := []
    , addEffects := [.artifactBackedExec], delEffects := []
    , label := "[Stratum 1] Anzu & Tablet of Destinies (executive power is transferable artifact; Ninurta promoted)" }
  | .watchersBearEarthLabor =>
    { src := .enkiAndNinmah
    , preTrue := [.earthWaterReady, .councilActive], preFalse := [.humansExist, .aerobicAtmosphere]
    , addEffects := [.watchersExist, .watchersWorking, .divineFoodAndBeer], delEffects := []
    , label := "[Stratum 0 / Obs -4] Watchers / dingir tur-tur Bear Pre-GOE Earth Labor (parentage open)" }
  | .kalamboFalls =>
    { src := .geologicPreHuman
    , preTrue := [.watchersExist, .aerobicAtmosphere], preFalse := []
    , addEffects := [], delEffects := []
    , label := "[Obs -3] [Watcher-Default] Kalambo Falls (476 ka post-GOE timber + Acheulean tools; zero human remains)" }
  | .bruniquelCave =>
    infraSpec .geologicRecord none
      "[Obs -2] [Watcher-Default] Bruniquel Cave (~400 stalagmite rings; zero human remains)"
  | .globalUnattributedInfra =>
    infraSpec .geologicRecord none
      "[Obs -2] [Watcher-Default] 19 of 21 Global Infra Sites (zero direct human proof)"
  | .laborBreakingPoint =>
    { src := .enkiAndNinmah
    , preTrue := [.watchersWorking, .aerobicAtmosphere, .councilActive, .eightHealingGodsBorn], preFalse := [.humansExist]
    , addEffects := [.appealToMaker], delEffects := []
    , label := "[Stratum 0 / Obs -3] Oxidative Labor Breaking Point (8 healing gods already exist; post-GOE air + toil -> appeal via Nammu)" }
  | .humanCreationFeral =>
    { src := .enkiAndNinmah
    , preTrue := [.aerobicAtmosphere, .councilActive, .appealToMaker]
    , preFalse := []
    , addEffects := [.humansExist, .wombGestated, .feralStage]
    , delEffects := [.watchersWorking]
    , label := "[Stratum 0 -> Obs -2 Boundary] Human Creation = Phase 1 Helpless Feral Rollout (7 wombs; opens Human Stratum -2 & relieves Watchers)" }
  | .songOfTheHoeEarthSprout =>
    { src := .songOfTheHoe
    , preTrue := [.councilActive], preFalse := [.wombGestated]
    , addEffects := [.humansExist, .feralStage], delEffects := []
    , label := "[Stratum 0 Variant] Song of the Hoe (Enlil's pickaxe at Uzumua sprouting humans; excludes womb-gestation)" }
  | .earlyAfricanHomo =>
    { src := .geologicRecord
    , preTrue := [.feralStage], preFalse := []
    , addEffects := [.archaicAfricanHomo], delEffects := []
    , label := "[Obs -2] Early African Homo -> Homo erectus (feral biological precursor)" }
  | .archaicEurasians =>
    { src := .geologicRecord
    , preTrue := [.archaicAfricanHomo], preFalse := []
    , addEffects := [.archaicEurasiansBuilt], delEffects := []
    , label := "[Obs -2] Parallel Archaic Eurasians (out of Africa, non-ancestor of Jebel Irhoud)" }
  | .homoSapiens =>
    { src := .geologicRecord
    , preTrue := [.feralStage, .archaicAfricanHomo], preFalse := []
    , addEffects := [.sapiensExist], delEffects := []
    , label := "[Obs -2] Biological Homo sapiens (Jebel Irhoud) -> OOA -> Americas & aDNA" }
  | .nazletKhater =>
    infraSpec .geologicRecord (some .sapiensExist)
      "[Obs -2] Direct Human Proof: Nazlet Khater 4 (NK2 H. sapiens miner)"
  | .phase2Agriculture =>
    { src := .sheepAndGrain
    , preTrue := [.feralStage, .divineFoodAndBeer], preFalse := []
    , addEffects := [.agrarianReady, .humanBreadAndGrain, .sheepAndWeaving, .templeProvisioning], delEffects := []
    , label := "[Stratum 0] Phase 2 Transfer: Sheep (wool/weaving) & Grain (bread/beer knowledge -> humans)" }
  | .adapaMissedImmortality =>
    { src := .adapa
    , preTrue := [.agrarianReady, .humanBreadAndGrain, .templeProvisioning, .councilActive], preFalse := []
    , addEffects := [], delEffects := []
    , label := "[Stratum 2] Eridu & Adapa (baker/priest obeys Enki; missed immortality without disobedience)" }
  | .inannaMeToUruk =>
    { src := .inannaAndEnki
    , preTrue := [.agrarianReady, .templeProvisioning, .councilActive, .postFloodKishKingship], preFalse := []
    , addEffects := [.urbanCivilization, .kingshipAndCrafts], delEffects := []
    , label := "[Stratum 0] Inanna & Enki: Drunken Gift of the Me (Eridu -> post-Flood Uruk; kingship & crafts; defeats Watcher theft)" }
  | .enkiWorldOrderAllotment =>
    { src := .enkiWorldOrder
    , preTrue := [.earthWaterReady, .agrarianReady, .councilActive], preFalse := []
    , addEffects := [.territorialAllotment], delEffects := []
    , label := "[Stratum 0] Enki & the World Order: Allotment of Lands, Rivers & Crafts" }
  | .enmerkarDividedTongues =>
    { src := .enmerkar
    , preTrue := [.urbanCivilization, .territorialAllotment, .postFloodKishKingship], preFalse := []
    , addEffects := [.dividedTongues], delEffects := []
    , label := "[Stratum 0] Enmerkar & Lord of Aratta (Post-Flood Uruk I): Enki Alters Primeval Single Speech (no Babel tower)" }
  | .drunkenWager =>
    { src := .enkiAndNinmah
    , preTrue := [.councilActive, .divineFoodAndBeer, .humansExist, .sheepAndWeaving, .templeProvisioning]
    , preFalse := []
    , addEffects := [], delEffects := []
    , label := "[Stratum 0 / Obs -1] Drunken Wager (Enki & Ninmah): 6 Impaired Humans + Umul in Antediluvian Agrarian Society" }
  | .scorpionMacehead =>
    infraSpec .geologicRecord (some .kingshipAndCrafts)
      "[Obs -2] Direct Human Proof: Scorpion Macehead Canal (royal hydraulic state)"
  | .overpopulationClamor =>
    { src := .atrahasis
    , preTrue := [.humansExist, .templeProvisioning], preFalse := [.breedingCapped]
    , addEffects := [.overpopActive], delEffects := []
    , label := "[Stratum 1] Uncapped Self-Replication -> Overpopulation Clamor (rigmu)" }
  | .threeSabotagedCulls =>
    { src := .atrahasis
    , preTrue := [.overpopActive, .councilActive, .enlilExecutiveActive], preFalse := []
    , addEffects := [.cullsFailed], delEffects := []
    , label := "[Stratum 1] Three Sabotaged 1,200-yr Culls (Namtar, Adad, Blockade) -> Assembly Flood Oath" }
  | .flood =>
    { src := .eriduGenesis
    , preTrue := [.cullsFailed, .councilActive, .enlilExecutiveActive, .templeProvisioning]
    , preFalse := []
    , addEffects := [.floodOccurred, .roundCoracleUsed, .ziusudraInDilmun]
    , delEffects := [.templeProvisioning, .divineFoodAndBeer]
    , label := "[Stratum 0-1] Split Agency (Enki != Enlil) -> Round Coracle (MS 3026) -> 7-Day Storm & Halted Offerings" }
  | .postFloodEquilibrium =>
    { src := .atrahasis
    , preTrue := [.floodOccurred, .ziusudraInDilmun, .councilActive], preFalse := []
    , addEffects := [.breedingCapped, .delegatedLaw, .templeProvisioning]
    , delEffects := [.overpopActive, .cullsFailed, .watchersWorking]
    , label := "[Stratum 0-1] Unique Stable Equilibrium (fertility caps + lifespan decay + Dilmun quarantine)" }
  | .postFloodKingshipEtana =>
    { src := .etanaOB
    , preTrue := [.floodOccurred, .delegatedLaw, .councilActive], preFalse := []
    , addEffects := [.postFloodKishKingship], delEffects := []
    , label := "[Stratum 0-1] SKL & OB Etana: Post-Flood Kingship Descends to Kish + Plant of Birth Quest" }
  | .hammurabiDelegatedCode =>
    { src := .hammurabiCode
    , preTrue := [.delegatedLaw, .postFloodKishKingship, .urbanCivilization], preFalse := []
    , addEffects := [.codifiedCivilLaw], delEffects := []
    , label := "[Stratum 1] Code of Hammurabi (Sb 8): Layered Mandate over Black-Headed People (salmat qaqqadim)" }
  | .gilgamesh =>
    { src := .gilgameshOB
    , preTrue := [.urbanCivilization, .councilActive, .ziusudraInDilmun, .delegatedLaw], preFalse := []
    , addEffects := [.hybridsExist], delEffects := []
    , label := "[Stratum 0-1] Post-Flood Hybrids: 2/3-Divine Gilgamesh (Uruk I; <1 bp in 33+ gens; visits Ziusudra)" }
  | .serpentStealsPlant =>
    { src := .gilgameshSB
    , preTrue := [.hybridsExist, .ziusudraInDilmun], preFalse := []
    , addEffects := [.serpentPresent], delEffects := []
    , label := "[Stratum 2] Post-Flood Serpent & Plant of Youth (Gilgamesh XI)" }
  | .deathOfBilgames =>
    { src := .sumerianKingList
    , preTrue := [.hybridsExist, .enlilExecutiveActive], preFalse := []
    , addEffects := [.gilgameshInKur], delEffects := []
    , label := "[Stratum 0] Death of Bilgames (ETCSL 1.8.1.3): Enlil Rules Gilgamesh Mortal -> Judge in Kur" }

/-! ## Part III: State-Machine Trace Simulator & Exact Causal Provenance Walker -/

abbrev World := List (Fluent × Event)

def holds (w : World) (f : Fluent) : Bool :=
  w.any fun p => p.1 == f

def producerOf (w : World) (f : Fluent) : Option Event :=
  (w.find? fun p => p.1 == f).map (·.2)

def canFire (w : World) (ev : Event) : Bool :=
  let s := specOf ev
  s.preTrue.all (holds w) && s.preFalse.all (fun f => !(holds w f))

def applyEvent (w : World) (ev : Event) : World :=
  let s := specOf ev
  let cleared := s.delEffects ++ s.addEffects
  let w' := w.filter fun p => !(cleared.contains p.1)
  w' ++ s.addEffects.map (fun f => (f, ev))

def runTraceWithDeps (w : World) (edges : List (Event × Event)) : List Event → Option (World × List (Event × Event))
  | [] => some (w, edges.eraseDups)
  | e :: es =>
    if canFire w e then
      let newEdges := (specOf e).preTrue.filterMap fun f =>
        (producerOf w f).map fun prod => (prod, e)
      runTraceWithDeps (applyEvent w e) (edges ++ newEdges) es
    else none

def runTrace (w : World) (trace : List Event) : Option World :=
  (runTraceWithDeps w [] trace).map (·.1)

def validTrace (trace : List Event) : Bool :=
  (runTraceWithDeps [] [] trace).isSome

def traceCausalEdges (trace : List Event) : List (Event × Event) :=
  match runTraceWithDeps [] [] trace with
  | some (_, es) => es
  | none => []

def reachStep (adj : List (Event × Event)) : Nat → List Event → List Event → List Event
  | 0, _, acc => acc
  | _ + 1, [], acc => acc
  | fuel + 1, frontier, acc =>
    let next := (frontier.flatMap fun u =>
      (adj.filter fun p => p.1 == u).map (·.2)).filter fun v => !acc.contains v
    let dedup := next.eraseDups
    reachStep adj fuel dedup (acc ++ dedup)

def buildCausalTable (trace : List Event) : List (Event × List Event) :=
  let adj := traceCausalEdges trace
  trace.map fun u =>
    let first := (adj.filter fun p => p.1 == u).map (·.2) |>.eraseDups
    (u, reachStep adj trace.length first first)

def causallyPrecedes (trace : List Event) (u v : Event) : Bool :=
  match (buildCausalTable trace).find? (·.1 == u) with
  | some (_, rs) => rs.contains v
  | none => false

def hasseCausalEdges (trace : List Event) : List (Event × Event) :=
  let table := buildCausalTable trace
  let reaches (u v : Event) : Bool :=
    match table.find? (·.1 == u) with
    | some (_, rs) => rs.contains v
    | none => false
  trace.flatMap fun u =>
    trace.filterMap fun v =>
      if u != v && reaches u v &&
         !(trace.any fun m => m != u && m != v && reaches u m && reaches m v)
      then some (u, v)
      else none

def hasseParents (hasse : List (Event × Event)) (v : Event) : List Event :=
  hasse.filterMap fun p => if p.2 == v then some p.1 else none

def walkedRoots (hasse : List (Event × Event)) : List Event :=
  allEvents.filter fun v => (hasseParents hasse v).isEmpty

def primaryParent (hasse : List (Event × Event)) (v : Event) : Option Event :=
  (hasseParents hasse v).reverse.head?

def extraParents (hasse : List (Event × Event)) (v : Event) : List Event :=
  match primaryParent hasse v with
  | none => []
  | some p => (hasseParents hasse v).filter fun x => x != p

def walkedChildren (hasse : List (Event × Event)) (u : Event) : List Event :=
  allEvents.filter fun v => primaryParent hasse v == some u

/-! ## Part IV: Positive & Adversarial Test Suite (Full Stratum 0–2 Coverage) -/

/-- **Test 1 (Canonical Stratum 0–2 Trace, Exact Roots, & Final World State):**
    1. Executing all 35 Stratum 0–2 events succeeds (`validTrace = true`).
    2. Single unified root: only `volcanicOutgassing` (`-> earthAndWater` / Nammu) has 0 causal parents,
       uniting geology and the Sumerian cosmos under one tree.
    3. Final world reaches stable equilibrium (`¬ watchersWorking`, `¬ enlilInKur`,
       `enlilExecutiveActive`, `breedingCapped`, `roundCoracleUsed`, `codifiedCivilLaw`,
       `dividedTongues`, `gilgameshInKur`, `¬ overpopActive`). -/
theorem test_canonical_trace_valid_and_stable :
    validTrace allEvents = true ∧
    walkedRoots (hasseCausalEdges allEvents) = [.volcanicOutgassing] ∧
    (match runTrace [] allEvents with
     | some w =>
       !(holds w .watchersWorking) &&
       !(holds w .enlilInKur) &&
       holds w .enlilExecutiveActive &&
       holds w .artifactBackedExec &&
       holds w .humansExist &&
       holds w .dilmunHealed &&
       holds w .eightHealingGodsBorn &&
       holds w .archaicEurasiansBuilt &&
       holds w .breedingCapped &&
       holds w .roundCoracleUsed &&
       holds w .dividedTongues &&
       holds w .codifiedCivilLaw &&
       holds w .gilgameshInKur &&
       !(holds w .overpopActive)
     | none => false) = true := by
  decide

/-- **Test 2 (Mechanism Isolation & Strict Pre-Complaint Ordering of Dilmun Healing):**
    - `dilmunPlantsRib` births 8 new gods (`eightHealingGodsBorn`) BEFORE `laborBreakingPoint` (the complaining starts),
      while setting ZERO human (`humansExist = false`), Eve-rib (`wombGestated = false`), or serpent (`serpentPresent = false`) flags.
    - `kalamboFalls`, `bruniquelCave`, and `globalUnattributedInfra` depend ONLY on Watchers
      and have zero causal link with any human/hominid event.
    - `archaicEurasians` is parallel to (not ancestor of) Moroccan `homoSapiens`.
    - `flood` does not precede `anzuTabletOfDestinies`.
    - Stratum 0 `deathOfBilgames` does not causally depend on Stratum 2 `serpentStealsPlant`. -/
theorem test_causal_isolation_verified :
    causallyPrecedes allEvents .dilmunPlantsRib .laborBreakingPoint = true ∧
    (match runTrace [] [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .cyanobacteriaInWater, .greatOxidation, .dilmunPlantsRib] with
     | some wDilmun =>
       holds wDilmun .dilmunHealed &&
       holds wDilmun .eightHealingGodsBorn &&
       !(holds wDilmun .humansExist) &&
       !(holds wDilmun .wombGestated) &&
       !(holds wDilmun .serpentPresent)
     | none => false) = true ∧
    causallyPrecedes allEvents .watchersBearEarthLabor .kalamboFalls = true ∧
    causallyPrecedes allEvents .kalamboFalls .humanCreationFeral = false ∧
    causallyPrecedes allEvents .humanCreationFeral .kalamboFalls = false ∧
    causallyPrecedes allEvents .earlyAfricanHomo .kalamboFalls = false ∧
    causallyPrecedes allEvents .kalamboFalls .homoSapiens = false ∧
    causallyPrecedes allEvents .archaicEurasians .homoSapiens = false ∧
    causallyPrecedes allEvents .flood .anzuTabletOfDestinies = false ∧
    causallyPrecedes allEvents .cyanobacteriaInWater .watchersBearEarthLabor = false ∧
    causallyPrecedes allEvents .flood .inannaMeToUruk = true ∧
    causallyPrecedes allEvents .flood .enmerkarDividedTongues = true ∧
    causallyPrecedes allEvents .serpentStealsPlant .deathOfBilgames = false := by
  decide

/-- **Test 3 (Walked Stratum 0–2 Causal Paths):**
    - `enlilBanished -> enlilRestored -> (anzuTabletOfDestinies, threeSabotagedCulls) -> flood`
    - `phase2Agriculture -> drunkenWager` (inside antediluvian agrarian court society before Flood)
    - `postFloodEquilibrium -> postFloodKingshipEtana -> inannaMeToUruk -> enmerkarDividedTongues`
    - `postFloodEquilibrium -> postFloodKingshipEtana -> inannaMeToUruk -> hammurabiDelegatedCode`
    - `flood -> postFloodEquilibrium -> gilgamesh -> (serpentStealsPlant, deathOfBilgames)` -/
theorem test_walked_causal_paths :
    causallyPrecedes allEvents .volcanicOutgassing .earthAndWater = true ∧
    causallyPrecedes allEvents .earthAndWater .cyanobacteriaInWater = true ∧
    causallyPrecedes allEvents .cyanobacteriaInWater .greatOxidation = true ∧
    causallyPrecedes allEvents .greatOxidation .dilmunPlantsRib = true ∧
    causallyPrecedes allEvents .dilmunPlantsRib .laborBreakingPoint = true ∧
    causallyPrecedes allEvents .greatOxidation .laborBreakingPoint = true ∧
    causallyPrecedes allEvents .earthAndWater .laborBreakingPoint = true ∧
    causallyPrecedes allEvents .greatOxidation .humanCreationFeral = true ∧
    causallyPrecedes allEvents .earthAndWater .humanCreationFeral = true ∧
    causallyPrecedes allEvents .enlilBanished .enlilRestored = true ∧
    causallyPrecedes allEvents .enlilRestored .anzuTabletOfDestinies = true ∧
    causallyPrecedes allEvents .enlilRestored .threeSabotagedCulls = true ∧
    causallyPrecedes allEvents .phase2Agriculture .drunkenWager = true ∧
    causallyPrecedes allEvents .postFloodKingshipEtana .inannaMeToUruk = true ∧
    causallyPrecedes allEvents .inannaMeToUruk .enmerkarDividedTongues = true ∧
    causallyPrecedes allEvents .enkiWorldOrderAllotment .enmerkarDividedTongues = true ∧
    causallyPrecedes allEvents .postFloodEquilibrium .postFloodKingshipEtana = true ∧
    causallyPrecedes allEvents .postFloodKingshipEtana .hammurabiDelegatedCode = true ∧
    causallyPrecedes allEvents .gilgamesh .serpentStealsPlant = true ∧
    causallyPrecedes allEvents .gilgamesh .deathOfBilgames = true := by
  decide

def swapToAfter (target anchor : Event) (xs : List Event) : List Event :=
  let withoutTarget := xs.filter (· != target)
  withoutTarget.flatMap fun e => if e == anchor then [e, target] else [e]

def swapToBefore (target anchor : Event) (xs : List Event) : List Event :=
  let withoutTarget := xs.filter (· != target)
  withoutTarget.flatMap fun e => if e == anchor then [target, e] else [e]

/-- **Test 4 (Adversarial State-Machine Bug Traps):**
    Every historical or structural inversion fails `validTrace` (`= false`):
    1. Permanent Enlil banishment (removing `enlilRestored`) -> breaks Anzu, Culls, Flood.
    2. Mixing `Song of the Hoe` earth-sprouting alongside `Enki & Ninmah` womb-gestation -> fails.
    3. Ordering Phase 2 (`phase2Agriculture`), `inannaMeToUruk`, or `enmerkarDividedTongues` before
       their true predecessors (`humanCreationFeral`, `postFloodKingshipEtana`, `flood`) -> fails.
    4. `enmerkarDividedTongues` before `enkiWorldOrderAllotment` or `hammurabiDelegatedCode` before Kish -> fails.
    5. `deathOfBilgames` before `gilgamesh` -> fails.
    6. `dilmunPlantsRib` (healer creating 8 new gods) after `laborBreakingPoint`, `humanCreationFeral`, or `serpentStealsPlant` -> fails.
    7. `drunkenWager` before `phase2Agriculture` or during/after `flood` (`divineFoodAndBeer` lost) -> fails.
    8. `gilgamesh` before `flood` or second clamor post-Equilibrium -> fails. -/
theorem test_adversarial_traces_rejected :
    validTrace (swapToBefore .earthAndWater .volcanicOutgassing allEvents) = false ∧
    validTrace (swapToAfter .volcanicOutgassing .greatOxidation allEvents) = false ∧
    validTrace (swapToAfter .earthAndWater .greatOxidation allEvents) = false ∧
    validTrace (swapToBefore .cyanobacteriaInWater .earthAndWater allEvents) = false ∧
    validTrace (swapToAfter .cyanobacteriaInWater .greatOxidation allEvents) = false ∧
    validTrace (swapToBefore .greatOxidation .cyanobacteriaInWater allEvents) = false ∧
    validTrace (swapToBefore .preHumanCosmos .earthAndWater allEvents) = false ∧
    validTrace (swapToAfter .preHumanCosmos .greatOxidation allEvents) = false ∧
    validTrace (swapToAfter .watchersBearEarthLabor .greatOxidation allEvents) = false ∧
    validTrace (swapToBefore .dilmunPlantsRib .greatOxidation allEvents) = false ∧
    validTrace (swapToBefore .laborBreakingPoint .greatOxidation allEvents) = false ∧
    validTrace (allEvents.filter (· != .enlilRestored)) = false ∧
    validTrace (swapToAfter .songOfTheHoeEarthSprout .humanCreationFeral (allEvents ++ [.songOfTheHoeEarthSprout])) = false ∧
    validTrace (swapToBefore .phase2Agriculture .humanCreationFeral allEvents) = false ∧
    validTrace (swapToBefore .inannaMeToUruk .humanCreationFeral allEvents) = false ∧
    validTrace (swapToBefore .inannaMeToUruk .postFloodKingshipEtana allEvents) = false ∧
    validTrace (swapToBefore .enmerkarDividedTongues .flood allEvents) = false ∧
    validTrace (swapToBefore .enmerkarDividedTongues .enkiWorldOrderAllotment allEvents) = false ∧
    validTrace (swapToBefore .hammurabiDelegatedCode .postFloodKingshipEtana allEvents) = false ∧
    validTrace (swapToBefore .deathOfBilgames .gilgamesh allEvents) = false ∧
    validTrace (swapToAfter .dilmunPlantsRib .laborBreakingPoint allEvents) = false ∧
    validTrace (swapToAfter .dilmunPlantsRib .humanCreationFeral allEvents) = false ∧
    validTrace (swapToAfter .dilmunPlantsRib .serpentStealsPlant allEvents) = false ∧
    validTrace (swapToBefore .drunkenWager .phase2Agriculture allEvents) = false ∧
    validTrace (swapToAfter .drunkenWager .flood allEvents) = false ∧
    validTrace (swapToBefore .gilgamesh .flood allEvents) = false ∧
    validTrace (allEvents ++ [.overpopulationClamor]) = false := by
  decide

/-- Conservative Stratum 0 -> Stratum 1 extension predicate (`Atrahasis` I birth-brick/marriage
    adds detail consistent with `Enki & Ninmah` womb gestation rather than conflicting with it). -/
def conservativeBirthBrickConsistent (hasWombGestation hasMarriageBirthBrick : Bool) : Bool :=
  !hasMarriageBirthBrick || hasWombGestation

/-- **Test 5 (Stratum 0–2 Witness Stratification, Conservative Extension, & Schedule Flexibility):** -/
theorem test_stratum0_to_2_witness_checks :
    stratum .geologicPreOxidation = -4 ∧
    stratum .geologicPreHuman = -3 ∧
    stratum .geologicRecord = -2 ∧
    stratum .pyramidTexts = -1 ∧
    stratum .geologicPreOxidation < stratum .geologicPreHuman ∧
    stratum .geologicPreHuman < stratum .geologicRecord ∧
    witnessDefeats .geologicPreOxidation .geologicPreHuman = false ∧
    witnessDefeats .geologicPreHuman .geologicRecord = false ∧
    witnessDefeats .geologicRecord .pyramidTexts = false ∧
    witnessDefeats .pyramidTexts .enkiAndNinmah = false ∧
    witnessDefeats .enkiAndNinmah .atrahasis = true ∧
    witnessDefeats .pyramidTexts .atrahasis = true ∧
    witnessDefeats .atrahasis .gilgameshSB = true ∧
    witnessDefeats .enkiWorldOrder .ugarit = true ∧
    witnessDefeats .enkiAndNinmah .heavenlyCow = true ∧
    conservativeBirthBrickConsistent true true = true ∧
    conservativeBirthBrickConsistent false true = false ∧
    validTrace (swapToAfter .kalamboFalls .humanCreationFeral allEvents) = true ∧
    validTrace (swapToBefore .kalamboFalls .humanCreationFeral allEvents) = true ∧
    validTrace (swapToAfter .anzuTabletOfDestinies .flood allEvents) = true ∧
    validTrace (swapToAfter .adapaMissedImmortality .inannaMeToUruk allEvents) = true := by
  decide

/-! ### Test 6: Dilmun Transfer & Earth Oxidation Tests (Derived from Shared Mechanics) -/

inductive CosmicEnv | earth | dilmun
  deriving Repr, DecidableEq

structure AgentEnvState where
  divineParts          : Nat
  humanParts           : Nat
  aerobicEarthBiology  : Bool
  forcedEarthLabor     : Bool
  assemblyDecreeExempt : Bool
  loc                  : CosmicEnv
  deriving Repr, DecidableEq

/-- Uniform domain-relocation mechanic (zero actor-name lookup):
    permanent residency in non-aging Dilmun is allowed when either the being
    does not rely on Earth's aerobic biology and is not locked to Earth labor,
    or holds an explicit Assembly quarantine decree. -/
def relocateToDilmun (a : AgentEnvState) : Option AgentEnvState :=
  if (!a.aerobicEarthBiology && !a.forcedEarthLabor) || a.assemblyDecreeExempt then
    some { a with loc := .dilmun }
  else
    none

def suffersOxidation (w : World) (a : AgentEnvState) : Bool :=
  holds w .aerobicAtmosphere && a.loc == .earth

/-- Dilmun residents / Watchers lack aerobic Earth biology, so working on oxidized
    Earth inflicts acute oxidative distress and forces Dilmun withdrawal once relieved. -/
def suffersAerobicWorkDistress (w : World) (a : AgentEnvState) : Bool :=
  suffersOxidation w a && !a.aerobicEarthBiology

/-- Humans are engineered with aerobic biology to run on oxygenated Earth air
    and take over surface work, even though Earth O2 still brings chronic aging. -/
def suitedForAerobicEarthLabor (w : World) (a : AgentEnvState) : Bool :=
  suffersOxidation w a && a.aerobicEarthBiology

/-- Leaving Earth's oxidizing environment removes Earth oxidative senescence/death,
    not all mortality (e.g., Enki still suffers life-threatening ailments inside Dilmun). -/
def subjectToEarthDeath (w : World) (a : AgentEnvState) : Bool :=
  suffersOxidation w a

def stillMortalNonOxidative (_a : AgentEnvState) : Bool := true

/-- Earth (including terrestrial human homes like Gen 2–3's Tigris–Euphrates Eden)
    is humanity's natural habitat; Dilmun was NOT built as a human home. -/
def isHumanHome : CosmicEnv → Bool
  | .earth  => true
  | .dilmun => false

/-- World-state epoch strata partitioned purely by physical/causal thresholds
    (including the Flood simply as a stratum boundary). -/
inductive EpochStratum
  | preOxidation
  | postOxidationPreHuman
  | preFloodHuman
  | floodStratum
  | postFloodStratum
  deriving Repr, DecidableEq

def worldEpochStratum (w : World) : EpochStratum :=
  if !(holds w .aerobicAtmosphere) then .preOxidation
  else if !(holds w .humansExist) then .postOxidationPreHuman
  else if !(holds w .floodOccurred) then .preFloodHuman
  else if !(holds w .postFloodKishKingship) then .floodStratum
  else .postFloodStratum

/-- Unified classification output inferred purely from observable textual evidence,
    active world epoch, and textual stratum (`watcher` includes gods/Watchers). -/
inductive AgentClass | watcher | hybrid | human | stratumConflict
  deriving Repr, DecidableEq

/-- Observable textual evidence ONLY (zero pre-baked `humanParts` or `aerobicBiology` answers). -/
structure TextualEvidence where
  actorName               : String
  firstWitnessStratum     : Int
  introducedBy            : Fluent
  actedBeforeHumans       : Bool   -- text observes actor active prior to `humanCreationFeral`
  requiresElevationToLive : Bool   -- newly granted "life like a god" / Dilmun, missed life, or Earth mortality
  dualDivineMortalText    : Bool   -- text explicitly asserts BOTH divine and human parentage
  deriving Repr, DecidableEq

/-- Uniform inference engine run across ALL corpus actors given `(textStratum, w)`:
    derives biological/ontological status without any actor-name check or one-off Ziusudra hack. -/
def inferActorInStratum (textStratum : Int) (w : World) (e : TextualEvidence) : Option AgentClass :=
  if textStratum < e.firstWitnessStratum || !(holds w e.introducedBy) then
    none
  else if e.actedBeforeHumans then
    if e.requiresElevationToLive || e.dualDivineMortalText then
      some .stratumConflict
    else
      some .watcher
  else if e.dualDivineMortalText then
    if 8 ≤ textStratum then
      some .stratumConflict
    else if !(holds w .hybridsExist) && !(holds w .floodOccurred) && textStratum < 4 then
      some .stratumConflict
    else
      some .hybrid
  else if e.requiresElevationToLive then
    -- Mortal post-creation being needing elevation for Dilmun (e.g. Ziusudra) or dying on Earth
    -- must lack free non-aerobic Dilmun self-entry (`aerobicEarthBiology := true`).
    let unexempted : AgentEnvState := ⟨0, 1, true, false, false, .earth⟩
    if (relocateToDilmun unexempted).isNone then some .human else some .stratumConflict
  else
    some .stratumConflict

def allCorpusActors : List TextualEvidence :=
  [ ⟨"An & Enlil",                  0, .councilActive,         true,  false, false⟩
  , ⟨"Enki (Abzu / Dilmun)",        0, .councilActive,         true,  false, false⟩
  , ⟨"Ninhursag / Ninmah",          0, .councilActive,         true,  false, false⟩
  , ⟨"Nammu (Primeval Sea)",        0, .councilActive,         true,  false, false⟩
  , ⟨"Watchers (dingir tur-tur)",   0, .watchersExist,         true,  false, false⟩
  , ⟨"Eight Healing Deities",       0, .eightHealingGodsBorn,  true,  false, false⟩
  , ⟨"Phase 1 Feral Humans",        0, .feralStage,            false, true,  false⟩
  , ⟨"Adapa (Eridu)",               2, .humanBreadAndGrain,    false, true,  false⟩
  , ⟨"Ziusudra (Shuruppak)",        0, .ziusudraInDilmun,       false, true,  false⟩
  , ⟨"Etana (Kish)",                1, .postFloodKishKingship, false, true,  false⟩
  , ⟨"Enkidu (Uruk steppes)",       1, .hybridsExist,          false, true,  false⟩
  , ⟨"Gilgamesh (2/3 divine)",      0, .hybridsExist,          false, true,  true ⟩
  , ⟨"Pre-Flood Nephilim (Gen 6)",  4, .feralStage,            false, true,  true ⟩
  ]

def actorsOfClassInStratum (textStratum : Int) (w : World) (c : AgentClass) (xs : List TextualEvidence) : List String :=
  xs.filterMap fun e =>
    if inferActorInStratum textStratum w e == some c then some e.actorName else none

theorem test_dilmun_transfer_and_oxidation :
    (match runTrace [] [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .cyanobacteriaInWater, .greatOxidation] with
     | some wBefore =>
       let watcherWhileDigging : AgentEnvState :=
         { divineParts := 1, humanParts := 0
         , aerobicEarthBiology := false
         , forcedEarthLabor := holds wBefore .watchersWorking
         , assemblyDecreeExempt := false
         , loc := .earth }
       (relocateToDilmun watcherWhileDigging).isNone &&
       suffersOxidation wBefore watcherWhileDigging &&
       suffersAerobicWorkDistress wBefore watcherWhileDigging &&
       !(suitedForAerobicEarthLabor wBefore watcherWhileDigging)
     | none => false) = true ∧
    (match runTrace [] allEvents with
     | some wAfter =>
       let watcherRelieved : AgentEnvState :=
         { divineParts := 1, humanParts := 0
         , aerobicEarthBiology := false
         , forcedEarthLabor := holds wAfter .watchersWorking
         , assemblyDecreeExempt := false
         , loc := .earth }
       let ordinaryHuman : AgentEnvState :=
         { divineParts := 0, humanParts := 1
         , aerobicEarthBiology := true
         , forcedEarthLabor := false
         , assemblyDecreeExempt := false
         , loc := .earth }
       let gilgameshHybrid : AgentEnvState :=
         { divineParts := 2, humanParts := 1
         , aerobicEarthBiology := true
         , forcedEarthLabor := false
         , assemblyDecreeExempt := false
         , loc := .earth }
       let ziusudraExempt : AgentEnvState :=
         { divineParts := 0, humanParts := 1
         , aerobicEarthBiology := true
         , forcedEarthLabor := false
         , assemblyDecreeExempt := holds wAfter .ziusudraInDilmun
         , loc := .earth }
       (match relocateToDilmun watcherRelieved with
        | some moved =>
          !(subjectToEarthDeath wAfter moved) &&
          !(suffersAerobicWorkDistress wAfter moved) &&
          stillMortalNonOxidative moved
        | none => false) &&
       (relocateToDilmun ordinaryHuman).isNone &&
       suitedForAerobicEarthLabor wAfter ordinaryHuman &&
       !(suffersAerobicWorkDistress wAfter ordinaryHuman) &&
       subjectToEarthDeath wAfter ordinaryHuman &&
       (relocateToDilmun gilgameshHybrid).isNone &&
       suitedForAerobicEarthLabor wAfter gilgameshHybrid &&
       subjectToEarthDeath wAfter gilgameshHybrid &&
       (match relocateToDilmun ziusudraExempt with
        | some moved =>
          !(subjectToEarthDeath wAfter moved) &&
          !(suffersAerobicWorkDistress wAfter moved) &&
          stillMortalNonOxidative moved
        | none => false) &&
       isHumanHome .earth &&
       !(isHumanHome .dilmun)
     | none => false) = true := by
  decide

theorem test_uniform_stratum_actor_inference :
    (match runTrace [] [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .cyanobacteriaInWater, .greatOxidation, .dilmunPlantsRib],
           runTrace [] (allEvents.takeWhile (· != .phase2Agriculture)),
           runTrace [] (allEvents.takeWhile (· != .postFloodEquilibrium)),
           runTrace [] allEvents with
     | some wPreHuman, some wPhase1, some wAtFlood, some wFinal =>
       -- 1. Flood is simply an epoch stratum boundary between preFloodHuman and postFloodStratum
       worldEpochStratum wPreHuman == .postOxidationPreHuman &&
       worldEpochStratum wPhase1 == .preFloodHuman &&
       worldEpochStratum wAtFlood == .floodStratum &&
       worldEpochStratum wFinal == .postFloodStratum &&
       -- 2. At Stratum 1–2 origin baseline, uniform inference classifies across every epoch stratum:
       (actorsOfClassInStratum 2 wPreHuman .watcher allCorpusActors).length == 6 &&
       (actorsOfClassInStratum 2 wPreHuman .human allCorpusActors).isEmpty &&
       actorsOfClassInStratum 2 wPhase1 .human allCorpusActors == ["Phase 1 Feral Humans"] &&
       -- 3. At the Flood stratum (`wAtFlood`), Ziusudra infers `.human` via the uniform rule (`0` hacks);
       --    neither Gilgamesh nor Gen 6 Nephilim exist under Stratum 1–2
       actorsOfClassInStratum 2 wAtFlood .human allCorpusActors ==
         ["Phase 1 Feral Humans", "Adapa (Eridu)", "Ziusudra (Shuruppak)"] &&
       (actorsOfClassInStratum 2 wAtFlood .hybrid allCorpusActors).isEmpty &&
       -- 4. Post-Flood Stratum (`wFinal`) under Stratum 1–2: all 12 Stratum 0–2 actors classify cleanly
       (actorsOfClassInStratum 2 wFinal .watcher allCorpusActors).length == 6 &&
       actorsOfClassInStratum 2 wFinal .human allCorpusActors ==
         ["Phase 1 Feral Humans", "Adapa (Eridu)", "Ziusudra (Shuruppak)", "Etana (Kish)", "Enkidu (Uruk steppes)"] &&
       actorsOfClassInStratum 2 wFinal .hybrid allCorpusActors == ["Gilgamesh (2/3 divine)"] &&
       -- 5. Running the EXACT same actor list through Stratum 4 (`Gen 6`) vs Stratum 8 (`Qur'an`):
       --    Stratum 4 introduces pre-Flood Nephilim hybrids; Stratum 8 triggers conflict on divine-human hybrids
       actorsOfClassInStratum 4 wPhase1 .hybrid allCorpusActors == ["Pre-Flood Nephilim (Gen 6)"] &&
       actorsOfClassInStratum 8 wFinal .stratumConflict allCorpusActors ==
         ["Gilgamesh (2/3 divine)", "Pre-Flood Nephilim (Gen 6)"] &&
       -- 6. Paradoxical observations hit `.stratumConflict` instead of silent misclassification
       inferActorInStratum 2 wFinal ⟨"Paradox Pre-Human Needing Life Grant", 0, .councilActive, true, true, false⟩ == some .stratumConflict &&
       inferActorInStratum 2 wFinal ⟨"Paradox Free-Living Post-Human Without Mortality", 0, .humansExist, false, false, false⟩ == some .stratumConflict
     | _, _, _, _ => false) = true := by
  decide

/-! ### Test 7: Taphonomic Zero-Fossil Bound & 33-Gen Outbreeding Dilution Tests -/

def expectedRecoveredFossils (pop rarityDenom : Nat) : Nat :=
  pop / rarityDenom

def humanGenomeBp : Nat := 3000000000

def outbredExpectedBp (initialBp generations : Nat) : Nat :=
  initialBp / (2 ^ generations)

theorem test_taphonomic_and_outbreeding_tests :
    expectedRecoveredFossils 50 10000 = 0 ∧
    expectedRecoveredFossils 70 10000 = 0 ∧
    expectedRecoveredFossils 200 10000 = 0 ∧
    outbredExpectedBp humanGenomeBp 33 = 0 := by
  decide

/-! ### Test 8: 21-Site Infrastructure Catalog & Engineering Skill Tests (Stratum -2..0) -/

inductive SiteBuilder | attestedHuman | watcherDefault
  deriving Repr, DecidableEq

structure InfraSiteRecord where
  name                 : String
  region               : String
  isAmericas           : Bool
  hasDirectHumanProof  : Bool
  deriving Repr, DecidableEq

def inferSiteBuilder (r : InfraSiteRecord) : SiteBuilder :=
  if r.hasDirectHumanProof then .attestedHuman else .watcherDefault

def prehistoricInfraCatalog : List InfraSiteRecord :=
  [ ⟨"Lion Cavern (Ngwenya)",      "Eswatini",         false, false⟩
  , ⟨"Nazlet Khater 4 (NK2)",      "Egypt (Nile)",     false, true⟩
  , ⟨"Quintana Roo Mines (La Mina)", "Americas (Mex.)", true,  false⟩
  , ⟨"San Ramón 15 (Taltal)",      "Americas (Chile)", true,  false⟩
  , ⟨"Göbekli Tepe Cisterns",      "SE Anatolia",      false, false⟩
  , ⟨"Kissonerga-Mylouthkia",      "Cyprus",           false, false⟩
  , ⟨"Jericho Rock-Cut Ditch",     "Jordan Valley",    false, false⟩
  , ⟨"Kuk Swamp Drainage",         "Papua New Guinea", false, false⟩
  , ⟨"Wadi Abu Tulayha Barrages",  "Southern Jordan",  false, false⟩
  , ⟨"Nabta Playa Desert Wells",   "Egypt (Nubia)",    false, false⟩
  , ⟨"Bashidang Ring-Ditch",       "Hunan, China",     false, false⟩
  , ⟨"Atlit-Yam Stone Wells",      "Carmel, Israel",   false, false⟩
  , ⟨"Keweenaw Old Copper Pits",   "Americas (Mich.)", true,  false⟩
  , ⟨"Choga Mami Canals",          "Central Iraq",     false, false⟩
  , ⟨"Eridu Canal Network",        "Southern Iraq",    false, false⟩
  , ⟨"Zaña Valley / Nanchoc",      "Americas (Peru)",  true,  false⟩
  , ⟨"Budj Bim Eel Channels",      "Victoria, Aus.",   false, false⟩
  , ⟨"Jawa Dam & Reservoirs",      "NE Jordan",        false, false⟩
  , ⟨"Watson Brake Mounds",        "Americas (La.)",   true,  false⟩
  , ⟨"Liangzhu Hydraulic System",  "Yangtze, China",   false, false⟩
  , ⟨"Scorpion Macehead Canal",    "Hierakonpolis",    false, true⟩
  ]

structure SkillEvidence where
  builtViableBatch  : Bool
  appealedForWorker : Bool
  lacksBasicCrafts  : Bool
  failedUmulRescue  : Bool
  biologicalParent  : Bool
  deriving Repr, DecidableEq

def inferMasterEngineer (s : SkillEvidence) : Bool :=
  s.builtViableBatch && !s.appealedForWorker && !s.lacksBasicCrafts

def inferInfallibleBuilder (s : SkillEvidence) : Bool :=
  !s.failedUmulRescue

theorem test_infra_catalog_and_engineering_skill :
    prehistoricInfraCatalog.length = 21 ∧
    (prehistoricInfraCatalog.filter (fun s => inferSiteBuilder s == .attestedHuman)).length = 2 ∧
    (prehistoricInfraCatalog.filter (fun s => inferSiteBuilder s == .watcherDefault)).length = 19 ∧
    (prehistoricInfraCatalog.filter (fun s => s.isAmericas)).length = 5 ∧
    prehistoricInfraCatalog.all (fun s => !s.isAmericas || inferSiteBuilder s == .watcherDefault) = true ∧
    inferMasterEngineer ⟨true, false, false, false, false⟩ = true ∧
    inferMasterEngineer ⟨false, true, false, false, true⟩ = false ∧
    inferMasterEngineer ⟨false, true, false, false, false⟩ = false ∧
    inferMasterEngineer ⟨false, false, true, false, false⟩ = false ∧
    inferInfallibleBuilder ⟨true, false, false, true, false⟩ = false := by
  decide

/-! ### Test 9: Watcher Lifecycle, Pre-GOE Tolerance, Persistence & Two-Workforce Stress Tests -/

def pantrySupplied (w : World) : Bool :=
  holds w .watchersWorking || holds w .templeProvisioning || holds w .divineFoodAndBeer

theorem test_watcher_adversarial_and_lifecycle_suite :
    -- 1. Watchers cannot follow humans or skip Earth water / pre-human cosmos
    validTrace (swapToAfter .watchersBearEarthLabor .humanCreationFeral allEvents) = false ∧
    validTrace (swapToBefore .watchersBearEarthLabor .earthAndWater allEvents) = false ∧
    validTrace (swapToBefore .watchersBearEarthLabor .preHumanCosmos allEvents) = false ∧
    -- 2. Watcher-default infra cannot precede Watchers appearing
    validTrace (swapToBefore .kalamboFalls .watchersBearEarthLabor allEvents) = false ∧
    validTrace (swapToBefore .globalUnattributedInfra .watchersBearEarthLabor allEvents) = false ∧
    -- 3. Cannot create humans without Watchers' appeal (`laborBreakingPoint`)
    validTrace (allEvents.filter (· != .laborBreakingPoint)) = false ∧
    -- 4. Pre-GOE Earth: Watchers do NOT require `greatOxidation`, whereas post-GOE oxidative suffering & Dilmun healing (8 new gods) strictly precede the labor breaking point
    causallyPrecedes allEvents .greatOxidation .watchersBearEarthLabor = false ∧
    causallyPrecedes allEvents .greatOxidation .laborBreakingPoint = true ∧
    causallyPrecedes allEvents .dilmunPlantsRib .laborBreakingPoint = true ∧
    validTrace (swapToBefore .laborBreakingPoint .greatOxidation allEvents) = false ∧
    validTrace (swapToBefore .laborBreakingPoint .dilmunPlantsRib allEvents) = false ∧
    validTrace (swapToAfter .greatOxidation .humanCreationFeral allEvents) = false ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor] = true ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .kalamboFalls] = false ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .cyanobacteriaInWater, .greatOxidation, .preHumanCosmos] = false ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .cyanobacteriaInWater, .greatOxidation, .watchersBearEarthLabor] = false ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .cyanobacteriaInWater, .greatOxidation, .kalamboFalls] = true ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .laborBreakingPoint] = false ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .laborBreakingPoint, .humanCreationFeral] = false ∧
    -- 5. Before `greatOxidation`, Earth has liquid water with NO substantial O2 (`!(holds wPreGOE .aerobicAtmosphere)`) and zero oxidative work distress
    (match runTrace [] [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor] with
     | some wPreGOE =>
       holds wPreGOE .earthWaterReady && !(holds wPreGOE .aerobicAtmosphere) &&
       suffersOxidation wPreGOE ⟨1, 0, false, holds wPreGOE .watchersWorking, false, .earth⟩ = false &&
       suffersAerobicWorkDistress wPreGOE ⟨1, 0, false, holds wPreGOE .watchersWorking, false, .earth⟩ = false
     | none => false) = true ∧
    -- 6. Persisting Watchers support unattributed infra across Paleolithic AND Post-Flood eras
    validTrace (swapToAfter .bruniquelCave .humanCreationFeral allEvents) = true ∧
    validTrace (swapToAfter .globalUnattributedInfra .postFloodEquilibrium allEvents) = true ∧
    -- 7. Watchers stay alive (`watchersExist = true`), permanently relieved (`watchersWorking = false`),
    --    and transition from self-sustaining pre-human economy -> Phase 1 relief -> Flood starvation -> Equilibrium
    (match runTrace [] [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor],
           runTrace [] [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .cyanobacteriaInWater, .greatOxidation, .dilmunPlantsRib, .laborBreakingPoint, .humanCreationFeral],
           runTrace [] (allEvents.takeWhile (· != .postFloodEquilibrium)),
           runTrace [] allEvents with
     | some wPreHuman, some wPhase1, some wDuringFlood, some wEquilibrium =>
       holds wPreHuman .watchersExist && holds wPreHuman .watchersWorking &&
       holds wPreHuman .divineFoodAndBeer && !(holds wPreHuman .humansExist) &&
       !(holds wPreHuman .templeProvisioning) && pantrySupplied wPreHuman &&
       holds wPhase1 .watchersExist && !(holds wPhase1 .watchersWorking) &&
       !(holds wPhase1 .templeProvisioning) && pantrySupplied wPhase1 &&
       holds wDuringFlood .watchersExist && !(holds wDuringFlood .watchersWorking) &&
       !(holds wDuringFlood .templeProvisioning) && !(pantrySupplied wDuringFlood) &&
       holds wEquilibrium .watchersExist && !(holds wEquilibrium .watchersWorking) &&
       holds wEquilibrium .templeProvisioning && pantrySupplied wEquilibrium
     | _, _, _, _ => false) = true ∧
    -- 8. Phase 2 (`Sheep & Grain`) requires pre-existing Watcher food/beer knowledge to transfer to humans
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .songOfTheHoeEarthSprout, .phase2Agriculture] = false ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .songOfTheHoeEarthSprout, .phase2Agriculture] = true := by
  decide

/-! ### Test 10: Sumerian Creation vs. Mutations Ordering (*Enki & Ninmah* + *Sheep & Grain* + *Inanna & Enki*) -/

theorem test_creation_vs_mutations_ordering :
    -- 1. Mutations (`drunkenWager`) CANNOT precede viable worker creation (`humanCreationFeral`)
    validTrace (swapToBefore .drunkenWager .humanCreationFeral allEvents) = false ∧
    -- 2. Mutations CANNOT happen right at Day-1 feral rollout before Phase 2 (`sheepAndWeaving` & `templeProvisioning`)
    validTrace (swapToBefore .drunkenWager .phase2Agriculture allEvents) = false ∧
    -- 3. Mutations happen BEFORE the Flood (`divineFoodAndBeer` lost at Flood), not afterward
    validTrace (swapToAfter .drunkenWager .flood allEvents) = false ∧
    -- 4. Causal DAG strictly resolves the order: humans made -> Phase 2 -> mutations -> Flood -> post-Flood Uruk & Enmerkar
    causallyPrecedes allEvents .humanCreationFeral .drunkenWager = true ∧
    causallyPrecedes allEvents .phase2Agriculture .drunkenWager = true ∧
    causallyPrecedes allEvents .drunkenWager .humanCreationFeral = false ∧
    causallyPrecedes allEvents .flood .inannaMeToUruk = true ∧
    causallyPrecedes allEvents .inannaMeToUruk .enmerkarDividedTongues = true ∧
    -- 5. Mutations do NOT cause `feralStage` or `overpopulationClamor`
    causallyPrecedes allEvents .drunkenWager .overpopulationClamor = false ∧
    -- 6. Valid whether `drunkenWager` sits immediately after `phase2Agriculture` or after `enkiWorldOrderAllotment`
    validTrace (swapToAfter .drunkenWager .phase2Agriculture allEvents) = true := by
  decide

/-! ### Test 11: Strata 1–7 Structural Puzzles (Ark Shape, Ugarit 4->2 Collapse, Gen 3/Numbers/Deut 32:8/1 Enoch) -/

inductive HullShape | roundCoracle | rectangularBarge
  deriving Repr, DecidableEq

inductive FloodWaterMode | freshwaterRainAndDikes | freshwaterRainAndSprings | marineSeaInundation
  deriving Repr, DecidableEq

/-- Structural seam in Genesis 11:27–12:1 separating universal ANE primeval origins
    (`Gen 1–11`) from particular Abrahamic covenant history (`Gen 12+`). -/
inductive GenesisHorizon | primevalUniversal | abrahamicCovenant
  deriving Repr, DecidableEq

/-- Historical–linguistic sequence separating non-Semitic Sumerian origins from later
    East Semitic attestation, Bronze/Iron Age Israelites, and post-Exilic Persian Judaism. -/
inductive EthnoReligiousHorizon
  | sumerianIsolate     -- ~3200–1900 BCE (Uruk IV through Ur III/OB; non-Semitic isolate)
  | eastSemiticEarly    -- ~2600–2334 BCE (Abu Salabikh / Kish names, Ebla ~2400 BCE, Old Akkadian)
  | israeliteIdentity   -- ~1208 BCE onward (Merneptah Stele; 9th c. BCE Tel Dan House of David)
  | persianYehudJudaism -- ~539–332 BCE onward (Persian Yehud / Second Temple Torah Judaism)
  deriving Repr, DecidableEq

def horizonOrder : EthnoReligiousHorizon → Nat
  | .sumerianIsolate     => 0
  | .eastSemiticEarly    => 1
  | .israeliteIdentity   => 2
  | .persianYehudJudaism => 3

/-- Distinguishes pre-Genesis archaic & monarchic Israelite witnesses (`Stratum 3`)
    from Exilic/Persian Genesis final synthesis and post-Genesis Torah redaction (`Stratum 4`). -/
inductive IsraeliteWritingPhase
  | archaicPreGenesis            -- Stratum 3 (~10th–7th c. BCE): Deut 32:8, Ps 29/82/89, Amos, Hosea
  | exilicPersianGenesisAndPost  -- Stratum 4 (~6th–5th c. BCE): Genesis 1–50, Ezekiel 28/34/37, Num, Job, Yehud Torah
  deriving Repr, DecidableEq

inductive DeutFormula | sonsOfGod | sonsOfIsrael
  deriving Repr, DecidableEq

inductive UgaritTier | highCouncil | rulingSons | artisanDeity | messenger
  deriving Repr, DecidableEq

inductive BinaryTier | supremeGod | angelOrDemon
  deriving Repr, DecidableEq

/-- Pigeonhole check: compressing 4 distinct divine tiers into 2 always collides two distinct tiers. -/
def ugaritHasCollision (f : UgaritTier → BinaryTier) : Bool :=
  let tiers := [UgaritTier.highCouncil, .rulingSons, .artisanDeity, .messenger]
  tiers.any fun a => tiers.any fun b => a != b && f a == f b

def nephiPuzzleConsistent (gen7_23 noNephilOnArk num13_33 onlyPreFlood : Bool) : Bool :=
  !(gen7_23 && noNephilOnArk && num13_33 && onlyPreFlood)

def edenSinPuzzleConsistent (gen3SinInEden watchersOnlyFromJared strictAzazelAllSin : Bool) : Bool :=
  !(gen3SinInEden && watchersOnlyFromJared && strictAzazelAllSin)

def agencyConsistent (makerEqFloodSender : Bool) (maker floodSender : Nat) : Bool :=
  if makerEqFloodSender then maker == floodSender else maker != floodSender

theorem test_strata1_to_7_structural_puzzles :
    (HullShape.roundCoracle != HullShape.rectangularBarge) = true ∧
    (FloodWaterMode.freshwaterRainAndDikes != FloodWaterMode.marineSeaInundation) = true ∧
    (FloodWaterMode.freshwaterRainAndSprings != FloodWaterMode.marineSeaInundation) = true ∧
    (GenesisHorizon.primevalUniversal != GenesisHorizon.abrahamicCovenant) = true ∧
    (IsraeliteWritingPhase.archaicPreGenesis != IsraeliteWritingPhase.exilicPersianGenesisAndPost) = true ∧
    (horizonOrder .sumerianIsolate < horizonOrder .eastSemiticEarly &&
     horizonOrder .eastSemiticEarly < horizonOrder .israeliteIdentity &&
     horizonOrder .israeliteIdentity < horizonOrder .persianYehudJudaism) = true ∧
    (DeutFormula.sonsOfGod != DeutFormula.sonsOfIsrael) = true ∧
    (ugaritHasCollision (fun t => match t with
      | .highCouncil => .supremeGod
      | _ => .angelOrDemon)) = true ∧
    (ugaritHasCollision (fun t => match t with
      | .highCouncil | .messenger => .supremeGod
      | .rulingSons | .artisanDeity => .angelOrDemon)) = true ∧
    nephiPuzzleConsistent true true true true = false ∧
    nephiPuzzleConsistent true true true false = true ∧
    edenSinPuzzleConsistent true true true = false ∧
    edenSinPuzzleConsistent true true false = true ∧
    (agencyConsistent false 0 1 && !(agencyConsistent true 0 1)) = true := by
  decide

/-! ### Test 12: Automated Contradiction Engine & Rejection Registry ("Always Take Earlier") -/

/-- Neutral witness assertion: each source states a stance on a shared topic without
    hardcoding who wins or loses. -/
structure WitnessAssertion where
  caseId   : Nat
  topic    : String
  title    : String
  src      : Source
  stance   : String
  detail   : String
  deriving Repr, DecidableEq

/-- Unordered pairs `(a, b)` in a list (prevents symmetric `(a,b)` + `(b,a)` double-counting). -/
def unorderedPairs : List α → List (α × α)
  | []      => []
  | x :: xs => xs.map (fun y => (x, y)) ++ unorderedPairs xs

/-- A contradiction exists whenever two distinct assertions share `topic` with conflicting `stance`. -/
def discoverContradictions (xs : List WitnessAssertion) : List (WitnessAssertion × WitnessAssertion) :=
  (unorderedPairs xs).filter fun (a, b) => a.topic == b.topic && a.stance != b.stance

structure ResolvedRejection where
  topic    : String
  winner   : WitnessAssertion
  rejected : WitnessAssertion
  deriving Repr, DecidableEq

/-- **Always take earlier:** whenever a contradiction crosses witness strata (`0 < stratum later`
    and `stratum earlier < stratum later`), accept `earlier` and reject `later`. -/
def resolveContradictions (xs : List WitnessAssertion) : List ResolvedRejection :=
  (discoverContradictions xs).filterMap fun (a, b) =>
    if witnessDefeats a.src b.src then
      some ⟨a.topic, a, b⟩
    else if witnessDefeats b.src a.src then
      some ⟨a.topic, b, a⟩
    else
      none

/-- Peer / pre-witness contradictions (`stratum ≤ 0` or equal strata) that cannot be settled
    by witness age alone (e.g., Stratum 0 *Enki & Ninmah* vs. *Song of the Hoe*). -/
def discoverPeerConflicts (xs : List WitnessAssertion) : List (WitnessAssertion × WitnessAssertion) :=
  (discoverContradictions xs).filter fun (a, b) =>
    !(witnessDefeats a.src b.src) && !(witnessDefeats b.src a.src)

/-- Same-stratum contradictions strictly above Stratum 0 (should stay empty in a clean model). -/
def unresolvedPositiveTies (xs : List WitnessAssertion) : List (WitnessAssertion × WitnessAssertion) :=
  (discoverPeerConflicts xs).filter fun (a, b) => 0 < stratum a.src || 0 < stratum b.src

def witnessAssertions : List WitnessAssertion :=
  [ -- Stratum 0 Peer Mechanism Conflict (womb gestation vs earth-sprouting)
    ⟨0, "human_creation_mechanism", "Human Origin Mechanism", .enkiAndNinmah, "wombGestated", "7 womb-goddesses gestate Day-1 fertile humans (*Enki & Ninmah* 25–49)"⟩
  , ⟨0, "human_creation_mechanism", "Human Origin Mechanism", .songOfTheHoe,  "earthSprouted", "Enlil's pickaxe sprouts humans at Uzumua (*Song of the Hoe*)"⟩
  -- Case 1: Armed Strike vs Peaceful Appeal (Stratum 0 vs Stratum 1)
  , ⟨1, "labor_petition_mode", "Igigi Armed Strike & Night Siege (*Atrahasis* I)", .enkiAndNinmah, "peacefulAppeal", "Junior gods weep and Nammu carries plea peacefully to Enki (`¬ ArmedSiegeOfEkur`)"⟩
  , ⟨1, "labor_petition_mode", "Igigi Armed Strike & Night Siege (*Atrahasis* I)", .atrahasis,     "armedNightSiege", "Igigi burn tools and mount armed night siege of Ekur (`ArmedSiegeOfEkur`)"⟩
  -- Case 2: Slain Rebel God Wê-ila vs Non-Slaughter Creation (Stratum -1 vs Stratum 1)
  , ⟨2, "deity_slain_at_creation", "Slaughter of Rebel God *Wê-ila* (*Atrahasis* I)", .pyramidTexts, "noDeitySlain", "Creation proceeds from Nun/Atum/Great Ennead without divine slaughter (`¬ GodSlainForCreation`)"⟩
  , ⟨2, "deity_slain_at_creation", "Slaughter of Rebel God *Wê-ila* (*Atrahasis* I)", .atrahasis,    "weIlaSlain",   "Rebel god *Wê-ila* slain and mixed into clay (`GodSlainForCreation`)"⟩
  -- Case 3: Solo-Enlil Cover-up vs Assembly Oath & Nintu Complicity (Stratum 1 vs Stratum 2)
  , ⟨3, "flood_assembly_complicity", "Solo-Enlil Flood Scapegoat Cover-Up (*Gilgamesh* SB XI)", .atrahasis,   "assemblyComplicity", "Full Assembly swore Flood oath & Nintu admits complicity (`MotherGoddessAdmitsComplicity`)"⟩
  , ⟨3, "flood_assembly_complicity", "Solo-Enlil Flood Scapegoat Cover-Up (*Gilgamesh* SB XI)", .gilgameshSB, "soloEnlilBlame",     "Pins Flood solely on Enlil without deliberation (`¬ MotherGoddessAdmitsComplicity`)"⟩
  -- Case 4: Divine Labor Crisis vs Garden Stewardship (Stratum 0 vs Stratum 4)
  , ⟨4, "creation_purpose", "Erasure of Divine Labor Crisis (Genesis 1–2)", .enkiAndNinmah, "juniorGodLaborRelief", "Humans built to relieve Watchers' canal toil (`JuniorGodsRelievedByHumans`)"⟩
  , ⟨4, "creation_purpose", "Erasure of Divine Labor Crisis (Genesis 1–2)", .genesis,       "gardenStewardsOnly",   "Humans placed as garden stewards with zero Watcher labor relief (`¬ JuniorGodsRelievedByHumans`)"⟩
  -- Case 5: Created Very Good vs Drunken Impaired Prototypes (Stratum 0 vs Stratum 4)
  , ⟨5, "creation_perfection", "Creation Pronounced 'Very Good' (Genesis 1:31)", .enkiAndNinmah, "impairedPrototypes", "Drunken Enki & Ninmah mold 6 impaired + Umul (`∃ h, ImpairedAtCreation h`)"⟩
  , ⟨5, "creation_perfection", "Creation Pronounced 'Very Good' (Genesis 1:31)", .genesis,       "allVeryGood",        "All human creation declared 'very good' (`∀ h, ¬ ImpairedAtCreation h`)"⟩
  -- Case 6: Language Split Mechanism (Stratum 0 vs Stratum 4)
  , ⟨6, "speech_fragmentation_trigger", "Tower of Babel Language Split (Genesis 11:1–9)", .enmerkar, "enkiAltersDirectly", "Enki alters primeval single speech without tower (`¬ TriggeredByTowerRebellion`)"⟩
  , ⟨6, "speech_fragmentation_trigger", "Tower of Babel Language Split (Genesis 11:1–9)", .genesis,  "babelTowerRebellion",  "Sky-tower rebellion triggers divided tongues (`TriggeredByTowerRebellion`)"⟩
  -- Case 7: Flood Vessel Geometry (Stratum 1 vs Stratum 4)
  , ⟨7, "flood_ark_geometry", "Rectangular Wooden Barge Ark (Genesis 6:14–16)", .arkTablet, "roundCoracle",     "Massive round reed-and-bitumen *quffa* coracle (`MS 3026`)"⟩
  , ⟨7, "flood_ark_geometry", "Rectangular Wooden Barge Ark (Genesis 6:14–16)", .genesis,   "rectangularBarge", "300×50×30 cubit rectangular wooden box"⟩
  -- Case 8: Split Maker vs Merged Creator/Flood-Sender (Stratum 0 vs Stratum 4)
  , ⟨8, "maker_vs_flood_sender", "Merged Maker = Flood-Sender Deity (Genesis 6:6–7)", .eriduGenesis, "splitDeities", "Enki makes/warns while Enlil/Assembly decrees Flood (`m ≠ f`)"⟩
  , ⟨8, "maker_vs_flood_sender", "Merged Maker = Flood-Sender Deity (Genesis 6:6–7)", .genesis,      "singleDeity",  "Same single deity builds humanity, regrets, and sends Flood (`m = f`)"⟩
  -- Case 9: Post-Flood Fertility Caps vs Unconditional Rainbow Vow (Stratum 1 vs Stratum 4)
  , ⟨9, "post_flood_settlement", "Unconditional Post-Flood Rainbow Covenant (Genesis 9:11–17)", .atrahasis, "fertilityCapsInstalled", "Nintu's necklace + permanent barrenness/Pāšittu/celibacy caps"⟩
  , ⟨9, "post_flood_settlement", "Unconditional Post-Flood Rainbow Covenant (Genesis 9:11–17)", .genesis,   "unconditionalNoCaps",    "Unconditional rainbow vow never to Flood again without breeding caps"⟩
  -- Case 10: Sinless Clothing/Culture vs Sin-Gated Clothing (Stratum 1 vs Stratum 4)
  , ⟨10, "clothing_culture_trigger", "Sin-Gated Clothing & Civilization (Genesis 3:7)", .gilgameshOB, "sinlessInitiation", "Enkidu transitions from wild to bread/beer/clothes without moral sin (`∃ h, Separated ∧ ¬ Sin`)"⟩
  , ⟨10, "clothing_culture_trigger", "Sin-Gated Clothing & Civilization (Genesis 3:7)", .genesis,     "sinGatedClothing",  "Awareness of nakedness and clothing follow Eden transgression (`∀ h, Separated → Sin`)"⟩
  -- Case 11: Obedient Loss of Immortality vs Disobedience-Only Loss (Stratum 2 vs Stratum 4)
  , ⟨11, "lost_immortality_path", "Disobedience as Sole Path to Lost Immortality (Genesis 3)", .adapa,   "obeyingCreatorLost", "Adapa loses Bread & Water of Life by obeying Enki (`∃ h, Lost ∧ ¬ Disobeyed`)"⟩
  , ⟨11, "lost_immortality_path", "Disobedience as Sole Path to Lost Immortality (Genesis 3)", .genesis, "disobedienceOnly",   "Immortality missed strictly by disobeying command (`∀ h, Lost → Disobeyed`)"⟩
  -- Case 12: Divine Beer Intoxication vs Sober-Only Deity (Stratum 0 vs Stratum 4)
  , ⟨12, "divine_beer_intoxication", "Sober-Only Deity Sanitization / Shifting Drunkenness (Genesis)", .enkiAndNinmah, "godsDrunkOnBeer",   "Enki & Ninmah/Inanna get drunk on beer and alter fate (`DeityIntoxicatedByBeer`)"⟩
  , ⟨12, "divine_beer_intoxication", "Sober-Only Deity Sanitization / Shifting Drunkenness (Genesis)", .genesis,       "soberOnlyDeityRule", "Erases divine intoxication and shifts post-Flood drunkenness onto Noah"⟩
  -- Case 13: Plural Council vs Lone Creator Redaction (Stratum -1 vs Stratum 5)
  , ⟨13, "divine_council_plurality", "Lone-Creator Erasure of Plural Council (Masoretic)", .pyramidTexts,       "pluralEnneadCouncil", "Great Ennead / plural council presides at creation (`DivineCouncilPresent`)"⟩
  , ⟨13, "divine_council_plurality", "Lone-Creator Erasure of Plural Council (Masoretic)", .masoreticRedaction, "loneCreatorMonism",   "Collapses council plurality to lone creator (`¬ DivineCouncilPresent`)"⟩
  -- Case 14: Pre-Masoretic Deut 32:8 vs MT Alteration (Stratum 4 vs Stratum 5)
  , ⟨14, "deut32_8_allotment", "MT Deut 32:8 'Sons of Israel' Alteration (Masoretic)", .dssDeut32_8,        "sonsOfGod",    "`4QDeut^j`/LXX: allotted by number of the sons of God (`bĕnê ʾĕlōhîm`)"⟩
  , ⟨14, "deut32_8_allotment", "MT Deut 32:8 'Sons of Israel' Alteration (Masoretic)", .masoreticRedaction, "sonsOfIsrael", "MT alteration: allotted by number of the sons of Israel"⟩
  -- Case 15: Lawful Me Gift vs Illicit Watcher Theft (Stratum 0 vs Stratum 5)
  , ⟨15, "civilization_transfer_legality", "Illicit Watcher Theft of Civilization (*1 Enoch* 7–8)", .inannaAndEnki, "lawfulEnkiGift",     "Enki drunkenly gifts *me* to Inanna for Uruk (`¬ IllicitRebelTransfer`)"⟩
  , ⟨15, "civilization_transfer_legality", "Illicit Watcher Theft of Civilization (*1 Enoch* 7–8)", .dssEnoch,      "illicitRebelTheft",  "Civilization leaked by rebellious Watchers (`IllicitRebelTransfer`)"⟩
  -- Case 16: Enlil Banishable vs Executive Abyss Immunity (Stratum 0 vs Stratum 5)
  , ⟨16, "executive_abyss_accountability", "Executive Immunity from Abyss Banishment (*1 Enoch*)", .enlilAndNinlil, "execBanishedToKur", "Assembly of 50 arrests and banishes Enlil to Kur (`∃ d, ChiefExec d ∧ Banished`)"⟩
  , ⟨16, "executive_abyss_accountability", "Executive Immunity from Abyss Banishment (*1 Enoch*)", .dssEnoch,       "execImmune",        "Only subordinate Watchers bound in abyss (`∀ d, ChiefExec d → ¬ Banished`)"⟩
  -- Case 17: Day-1 Fertility vs Post-Fall Fertility (*Jubilees* 3) (Stratum 0 vs Stratum 5)
  , ⟨17, "fertility_onset", "Post-Fall-Only Human Fertility (*Jubilees* 3 / *4QJub*)", .enkiAndNinmah, "day1Fertile",    "Nammu + 7 birth-goddesses build Day-1 fertile humans (`Day1Fertile`)"⟩
  , ⟨17, "fertility_onset", "Post-Fall-Only Human Fertility (*Jubilees* 3 / *4QJub*)", .dssJubilees,   "postFallOnly",   "Procreation delayed strictly until post-Eden expulsion (`¬ Day1Fertile`)"⟩
  -- Case 18: Creation-Time Birth Institutions vs Post-Fall Origin (Stratum 1 vs Stratum 5)
  , ⟨18, "childbirth_institutions", "Post-Fall Origin of Childbirth & Marriage (*Jubilees* 3)", .atrahasis,   "creationBirthBrick", "9-day birth-brick, 10-mo gestation & marriage set at creation (`¬ PostFallCurse`)"⟩
  , ⟨18, "childbirth_institutions", "Post-Fall Origin of Childbirth & Marriage (*Jubilees* 3)", .dssJubilees, "postFallOrigin",     "Treats childbirth and family norms as post-Fall origin (`ChildbirthIsPostFallCurse`)"⟩
  -- Case 19: Heroic Hybrid Lineage vs Cursed Mutants (Stratum 1 vs Stratum 5)
  , ⟨19, "hybrid_moral_valence", "Demonized Nephilim / `4Q530` Hybrids (*1 Enoch* / Giants)", .gilgameshOB, "heroicMortalHybrid", "2/3-divine Gilgamesh is renowned mortal hero, not demon (`¬ CursedAbomination`)"⟩
  , ⟨19, "hybrid_moral_valence", "Demonized Nephilim / `4Q530` Hybrids (*1 Enoch* / Giants)", .dssEnoch,    "cursedDemonMutants", "Writes hybrids (`4Q530` Gilgamesh included) off as cursed cannibal demons"⟩
  -- Case 20: Overpopulation Flood Trigger vs Watcher Corruption Trigger (Stratum 1 vs Stratum 5)
  , ⟨20, "flood_trigger_cause", "Watcher/Nephilim Corruption Flood Trigger (*1 Enoch* 10)", .atrahasis, "overpopulationRigmu", "Uncapped human growth (*rigmu*) after 3 sabotaged culls triggers Flood"⟩
  , ⟨20, "flood_trigger_cause", "Watcher/Nephilim Corruption Flood Trigger (*1 Enoch* 10)", .dssEnoch,  "watcherCorruption",   "Rewrites Flood solely as moral purge of Watcher/Nephilim corruption"⟩
  -- Case 21: Heroic Prometheus Valence vs Condemned Azazel (Stratum 3 vs Stratum 5)
  , ⟨21, "culture_bringer_valence", "Condemned Culture-Bringer Valence (*1 Enoch* 8–10 Azazel)", .hesiod,   "heroicBenefactor", "Prometheus defying sky-god to bring fire/tech is heroic (`∀ x, Tech → Heroic`)"⟩
  , ⟨21, "culture_bringer_valence", "Condemned Culture-Bringer Valence (*1 Enoch* 8–10 Azazel)", .dssEnoch, "condemnedCorruptor", "Azazel cursed as source of all sin for forbidden arts (`∃ x, Tech ∧ ¬ Heroic`)"⟩
  -- Case 22: Commissioned Apkallu vs Uncommissioned Rebels (Stratum 3 vs Stratum 5)
  , ⟨22, "sage_initial_commission", "Uncommissioned Rebel Watchers (*1 Enoch* 6 vs. *Apkallu*)", .apkalluTexts, "commissionedFirst", "Erra/Bit Meseri: Apkallu sages originally commissioned by Enki before overstepping"⟩
  , ⟨22, "sage_initial_commission", "Uncommissioned Rebel Watchers (*1 Enoch* 6 vs. *Apkallu*)", .dssEnoch,     "uncommissionedRebels", "Erases prior commission so Watchers are rogue rebels ab initio"⟩
  -- Case 23: Gen 3 Eden Sin vs Strict All-Sin-From-Azazel (Stratum 4 vs Stratum 5)
  , ⟨23, "origin_of_sin_jared_gap", "Strict All-Sin-from-Azazel (*1 Enoch* 10:8 vs. Gen 3)", .genesis,  "edenBeforeJared",    "Sin enters in Eden generations before Jared's days (`Gen3_SinInEden`)"⟩
  , ⟨23, "origin_of_sin_jared_gap", "Strict All-Sin-from-Azazel (*1 Enoch* 10:8 vs. Gen 3)", .dssEnoch, "strictAzazelAllSin", "All sin ascribed strictly to Watchers descending in Jared's days (`StrictAzazelAllSin`)"⟩
  -- Case 24: Numbers 13:33 Post-Flood Nephilim vs Pre-Flood-Only (Stratum 4 vs Stratum 5)
  , ⟨24, "nephilim_post_flood", "Strictly Pre-Flood-Only Nephilim (*1 Enoch* vs. Num 13:33)", .numbers,  "canaanPostFlood", "Numbers 13:33 literal Anakim/Nephilim report post-Flood (`Num13_33`)"⟩
  , ⟨24, "nephilim_post_flood", "Strictly Pre-Flood-Only Nephilim (*1 Enoch* vs. Num 13:33)", .dssEnoch, "onlyPreFlood",    "Under Gen 7:23 & NoNephilOnArk, limits Nephilim strictly pre-Flood (`OnlyPreFlood`)"⟩
  -- Case 25: Descent in Jared's Days vs Gadreel in Eden (Stratum 5 vs Stratum 6)
  , ⟨25, "watcher_in_eden", "Gadreel in Eden (*Parables of Enoch* 69:6)", .dssEnoch,      "jaredDescentOnly", "Watchers descend on Mt Hermon only in Jared's days (`¬ WatcherInEden`)"⟩
  , ⟨25, "watcher_in_eden", "Gadreel in Eden (*Parables of Enoch* 69:6)", .parablesEnoch, "gadreelInEden",    "Claims Watcher Gadreel misled Eve in Eden (`WatcherInEden`)"⟩
  -- Case 26: Uncorrupted Ark Survivor vs Deucalion Son of Prometheus (Stratum 4 vs Stratum 6)
  , ⟨26, "ark_lineage_purity", "Rebel-Titan Son on Ark (Pseudo-Apollodorus *Bibl.* 1.7.2)", .genesis,     "uncorruptedNoah",   "Ark survivor lineage purged of rebel corruption (`¬ RebelLineageOnArk`)"⟩
  , ⟨26, "ark_lineage_purity", "Rebel-Titan Son on Ark (Pseudo-Apollodorus *Bibl.* 1.7.2)", .apollodorus, "deucalionTitanSon", "Makes Flood survivor Deucalion son of rebel Titan Prometheus (`RebelLineageOnArk`)"⟩
  -- Case 27: Creation Mortality vs Created Immortal Until Fall (Stratum 1 vs Stratum 7)
  , ⟨27, "baseline_mortality", "Humans Created Immortal Until Fall (Late Antiquity)", .gilgameshOB, "siduriBaselineMortal", "Siduri: gods fixed mortality for humanity at creation (`MortalityAssignedAtInit`)"⟩
  , ⟨27, "baseline_mortality", "Humans Created Immortal Until Fall (Late Antiquity)", .augustine,   "immortalUntilFall",    "Claims humans were created immortal until one ancestral sin (`¬ MortalityAssignedAtInit`)"⟩
  -- Case 28: Built-In Frailty Without Original Sin vs Peccatum Originale (Stratum 0 vs Stratum 7)
  , ⟨28, "inherited_guilt_original_sin", "Original Sin *Peccatum Originale* (Augustine)", .enkiAndNinmah, "builtInNoGuilt", "Physical frailty & mortality built into creation with no inherited guilt"⟩
  , ⟨28, "inherited_guilt_original_sin", "Original Sin *Peccatum Originale* (Augustine)", .augustine,     "inheritedGuilt", "Biologically inherited guilt & frailty from one Fall (*in quo*)"⟩
  -- Case 29: Settled Creation Mortality / Delegated Kingship vs Exilic Fallenness-Restoration Premise (Stratum 1 vs Stratum 4)
  , ⟨29, "fall_restoration_premise", "Exilic Fallenness-Expulsion Premise (Babylonian Exile ~597–539 BCE)", .hammurabiCode, "settledCreationKingship", "Delegated post-Flood kingship and baseline mortality proceed without cosmic Fall-expulsion premise (`¬ CosmicFallRestorationPremise`)"⟩
  , ⟨29, "fall_restoration_premise", "Exilic Fallenness-Expulsion Premise (Babylonian Exile ~597–539 BCE)", .prophetsExilic, "exilicFallExpulsion", "Exilic prophecy (*Ezek* 28) & Genesis 2–3 frame human history around fallenness/expulsion requiring restorative reversal (`CosmicFallRestorationPremise`)"⟩
  -- Case 30: First-Occurrence Davidic Earthly Restoration vs Hellenistic Apocalyptic Watcher Escalation (Stratum 4 vs Stratum 5)
  , ⟨30, "restoration_apocalyptic_shift", "Hellenistic Apocalyptic Watcher Escalation of Davidic Restoration (*1 Enoch*)", .prophetsExilic, "earthlyDavidicRestoration", "First restoration framing (*2 Sam 7*, *Isa 9/11*, *Jer 23*, *Ezek 34/37*, *Amos 9:11*, *Zech*): earthly righteous Davidic ruler restores Israel without Watcher-war apocalypse"⟩
  , ⟨30, "restoration_apocalyptic_shift", "Hellenistic Apocalyptic Watcher Escalation of Davidic Restoration (*1 Enoch*)", .dssEnoch,       "apocalypticWatcherWar",     "Post-Alexander Hellenistic escalation shifts restoration/deliverance into cosmic Watcher imprisonment and demonic conflict"⟩
  -- Case 31: Subordinate Clay Workers Relieving Watchers vs Angels Ordered to Prostrate to Adam (Stratum 0 vs Stratum 8)
  , ⟨31, "angels_bow_to_adam", "Command for Angels to Bow to Clay Adam (*Qur'an* 2:34 / 18:50)", .enkiAndNinmah, "workersRelieveWatchers", "Clay humans built specifically to bear Earth labor and relieve Watchers; Watchers do not bow to human workers"⟩
  , ⟨31, "angels_bow_to_adam", "Command for Angels to Bow to Clay Adam (*Qur'an* 2:34 / 18:50)", .quran,         "angelsProstrateToAdam",  "Commands angels (with jinn Iblīs refusing out of pride over clay) to prostrate to Adam (*Q* 2:34, 18:50)"⟩
  -- Case 32: Enki's Lawful *Me* Gift vs Angels Hārūt & Mārūt Teaching *Siḥr* Trial in Babylon (Stratum 0 vs Stratum 8)
  , ⟨32, "forbidden_arts_babylon_trial", "Hārūt & Mārūt Testing Humans in Babylon (*Qur'an* 2:102)", .inannaAndEnki, "lawfulEnkiGift",         "Civilizational arts (*me*) transfer lawfully from Eridu to Uruk (`Inanna & Enki`); no angelic Babylon magic-test"⟩
  , ⟨32, "forbidden_arts_babylon_trial", "Hārūt & Mārūt Testing Humans in Babylon (*Qur'an* 2:102)", .quran,         "harutMarutBabylonTrial", "Two angels in Babylon (*Hārūt & Mārūt*) impart occult/discord lore explicitly as a warning trial *fitnah* (*Q* 2:102)"⟩
  -- Case 33: Round *Quffa* Coracle & Preserved Household vs Nailed Planks, *Tannūr*, Mount Jūdī & Drowned Son (Stratum 1 vs Stratum 8)
  , ⟨33, "flood_vessel_and_household", "Nailed Planks, *Tannūr*, Mount Jūdī & Drowned Son (*Qur'an* 11:40–44 / 54:13)", .arkTablet, "roundCoracleNoDrownedSon", "Massive round reed-and-bitumen *quffa* (`MS 3026`); hero's household boards without an unbelieving fourth son drowning"⟩
  , ⟨33, "flood_vessel_and_household", "Nailed Planks, *Tannūr*, Mount Jūdī & Drowned Son (*Qur'an* 11:40–44 / 54:13)", .quran,     "nailedPlanksAndDrownedSon", "Boat of planks and nails (*dhāt alwāḥ wa-dusur*, *Q* 54:13), triggered at boiling *tannūr*, lands on Mount Jūdī with drowned son (*Q* 11:40–44)"⟩
  -- Case 34: Non-Demonized 2/3-Divine Hybrids vs Categorical Denial of Divine Begetting (Stratum 1 vs Stratum 8)
  , ⟨34, "divine_human_hybrid_possibility", "Categorical Denial of Divine-Human Parentage (*Qur'an* 112:3 / 19:35)", .gilgameshOB, "heroicMortalHybrid", "Records 2/3-divine mortal hybrid Gilgamesh of Uruk (`∃ x, DivineHumanHybrid x`)"⟩
  , ⟨34, "divine_human_hybrid_possibility", "Categorical Denial of Divine-Human Parentage (*Qur'an* 112:3 / 19:35)", .quran,       "zeroDivineBegetting", "Denies categorically that God begets or shares divine-mortal offspring (`∀ x, ¬ DivineHumanHybrid x`, *Q* 112:3, 19:35, 4:171)"⟩
  -- Case 35: Earthly Serpent Beast vs Proud Fiery Jinn Iblīs Tempting in Eden (Stratum 4 vs Stratum 8)
  , ⟨35, "iblis_in_eden_tempter", "Fiery Jinn Iblīs as Eden Adversary (*Qur'an* 7:12–22 / 18:50)", .genesis, "serpentCraftyBeast",    "Eden tempter is an earthy beast of the field/serpent (`Gen` 3:1), not a fiery jinn refusing prostration"⟩
  , ⟨35, "iblis_in_eden_tempter", "Fiery Jinn Iblīs as Eden Adversary (*Qur'an* 7:12–22 / 18:50)", .quran,   "iblisFieryJinnRefusal", "Reframes Eden tempter as fiery jinn *Iblīs* seeking respite after refusing to bow to clay Adam (*Q* 7:12–22, 18:50)"⟩
  -- Case 36: Abrahamic Boundary Heritage — Isaac/Canaan Covenant Line vs Meccan Kaʿbah Co-Built with Ishmael (Stratum 4 vs Stratum 8)
  , ⟨36, "abrahamic_covenant_sanctuary", "Abrahamic Meccan Kaʿbah Sanctuary (*Qur'an* 2:127 vs. *Gen* 17:19)", .genesis, "canaanIsaacCovenant", "Abrahamic departure (`Gen` 11:27–12:1, `Ur -> Canaan`) establishes formal covenant through Isaac in Canaan (`Gen` 17:19)"⟩
  , ⟨36, "abrahamic_covenant_sanctuary", "Abrahamic Meccan Kaʿbah Sanctuary (*Qur'an* 2:127 vs. *Gen* 17:19)", .quran,   "abrahamIshmaelKaaba", "Transfers Abraham's central sanctuary building to Mecca alongside Ishmael raising the Kaʿbah foundations (*Q* 2:127)"⟩
  -- Case 37: Pre-Genesis Archaic/Prophetic Israelite Origins vs Exilic/Persian Genesis Unified Preamble (Stratum 3 vs Stratum 4)
  , ⟨37, "genesis_secondary_preamble", "Exilic/Persian *Genesis* 1–50 Preamble Over Pre-Genesis Israelite Origins", .preGenesisIsraelite, "independentExodusAndCouncil", "Pre-Genesis witnesses (*Amos* 9:7 Exodus-start, *Hos* 12, *Deut* 32:8 *bĕnê ʾĕlōhîm*, *Ps* 29/82 council) preserve archaic council & independent Exodus/Jacob traditions without Exilic *Gen* 2–3 Fall preamble"⟩
  , ⟨37, "genesis_secondary_preamble", "Exilic/Persian *Genesis* 1–50 Preamble Over Pre-Genesis Israelite Origins", .genesis,             "unifiedGenesisPreamble",      "Exilic/Persian Torah synthesis prefixes *Genesis* 1–50 (combining Gen 1–11 Eden Fall + Abraham -> Exodus) retroactively onto Israelite history"⟩
  ]

theorem test_strata1_to_8_defeat_registry :
    (discoverContradictions witnessAssertions).length = 38 ∧
    (resolveContradictions witnessAssertions).length = 37 ∧
    (unresolvedPositiveTies witnessAssertions).length = 0 ∧
    (discoverPeerConflicts witnessAssertions).length = 1 ∧
    (resolveContradictions witnessAssertions).all (fun r =>
      0 < stratum r.rejected.src &&
      stratum r.winner.src < stratum r.rejected.src &&
      witnessDefeats r.winner.src r.rejected.src &&
      !(witnessDefeats r.rejected.src r.winner.src)) = true := by
  decide

/-! ### Test 13: Sumerian & Egyptian Visual Markers (Lapis-Blue & *me-lám* Light vs. *sag-gíg-ga*) -/

structure VisualMarkerProfile where
  src                 : Source
  detachableMelammu   : Bool  -- bright luminous radiance (*me-lám* / *melammu*)
  lapisBlueRegaliaHair : Bool -- lapis-lazuli hair/beard/regalia (*za-gìn* / Egyptian *ḫsbḏ*)
  blackHeadedMortal   : Bool  -- *sag-gíg-ga* / *ṣalmāt qaqqadim* contrast class
  deriving Repr, DecidableEq

def visualWitnesses : List VisualMarkerProfile :=
  [ ⟨.enkiWorldOrder, true,  true,  false⟩  -- Stratum 0 Sumer: deities/royals carry *me-lám* + lapis-blue (*za-gìn*)
  , ⟨.atrahasis,      true,  true,  false⟩  -- Stratum 1: Nintu's lapis-lazuli fly necklace + radiant regalia
  , ⟨.heavenlyCow,    true,  true,  false⟩  -- Stratum 2 Egypt: gods have hair of genuine lapis lazuli
  , ⟨.hammurabiCode,  true,  false, true ⟩  -- Stratum 1: royal mandate & radiance over black-headed mortals (*ṣalmāt qaqqadim*)
  ]

/-- Contrasting blue/radiant divine markers with "black-headed" mortals confirms the epithet
    splits visual classes (non-universal across beings) without eliminating shared physicality. -/
def isContrastiveMarkerClass (xs : List VisualMarkerProfile) : Bool :=
  xs.any (fun p => p.detachableMelammu && p.lapisBlueRegaliaHair && !p.blackHeadedMortal) &&
  xs.any (fun p => p.blackHeadedMortal)

theorem test_divine_visual_markers :
    isContrastiveMarkerClass visualWitnesses = true ∧
    (stratum .enkiWorldOrder < stratum .heavenlyCow) = true ∧
    (witnessDefeats .enkiWorldOrder .heavenlyCow && witnessDefeats .atrahasis .heavenlyCow) = true := by
  decide

/-! ### Test 14: Eight Post-Oxidation Deities (`ETCSL 1.1.1`) vs. Open Ecological Hypothesis -/

inductive DomainZone | dilmunThreshold | surfaceEcology | chthonicKur | timeCycle
  deriving Repr, DecidableEq

structure PostOxidationDeityRole where
  deity                     : String
  bodyPart                  : String
  attestedFate              : String  -- directly attested in ETCSL c.1.1.1 (+ An = Anum Nazi/Nanshe link)
  zone                      : DomainZone
  possibleTakeHypothesis    : String  -- speculative reading ("possible take"), NOT textually asserted
  o2ToleranceOpen           : Bool    -- texts never state respiratory O2 immunity directly
  isEcologicalTakeProven    : Bool    -- explicitly false: unverified interpretive hypothesis
  deriving Repr, DecidableEq

def postOxidationEightDeities : List PostOxidationDeityRole :=
  [ ⟨"Abu",        "head",         "king of the grasses/plants",              .surfaceEcology,  "tends green oxygen-producing flora",                      true, false⟩
  , ⟨"Ninsikila",  "hair/locks",   "lord of Magan (Oman/overseas)",           .surfaceEcology,  "guards atmospheric / ozone shield (possible take)",       true, false⟩
  , ⟨"Ninkiriutu", "nose",         "marries Ninazu (healing & underworld)",   .chthonicKur,     "governs respiration, first and last breath",              true, false⟩
  , ⟨"Ninkasi",    "mouth",        "satisfies the heart (goddess of beer)",   .surfaceEcology,  "preserves anaerobic fermentation in new air",             true, false⟩
  , ⟨"Nazi",       "throat (zi)",  "marries Nindara (Nanshe: justice/dreams)", .surfaceEcology, "keeps witness/judgment & passes story via dreams",        true, false⟩
  , ⟨"Azimua",     "arm (a)",      "marries Ningishzida (Kur & growth)",      .chthonicKur,     "governs bodily strength and aging",                       true, false⟩
  , ⟨"Ninti",      "ribs (ti)",    "lady of the month (rib / makes live)",    .timeCycle,       "sets lifespan measure: time, lunar cycles, birth",        true, false⟩
  , ⟨"Ensag",      "sides (zag)",  "lord of Dilmun",                          .dilmunThreshold, "holds door between Dilmun refuge and oxidized Earth",     true, false⟩
  ]

theorem test_eight_post_oxidation_deities_house_ready :
    postOxidationEightDeities.length = 8 ∧
    (postOxidationEightDeities.filter (fun d => d.zone == .dilmunThreshold)).length = 1 ∧
    (postOxidationEightDeities.filter (fun d => d.zone == .surfaceEcology || d.zone == .chthonicKur)).length = 6 ∧
    postOxidationEightDeities.all (fun d => d.o2ToleranceOpen && !d.isEcologicalTakeProven) = true ∧
    -- Regardless of whether the 8 tolerate O2 or fit the ecological "house-ready" take, they precede complaints & humans
    causallyPrecedes allEvents .dilmunPlantsRib .laborBreakingPoint = true ∧
    causallyPrecedes allEvents .dilmunPlantsRib .humanCreationFeral = true ∧
    validTrace [.volcanicOutgassing, .earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .cyanobacteriaInWater, .greatOxidation, .laborBreakingPoint, .humanCreationFeral] = false := by
  decide

/-! ## Executable Causal Tree Printer -/

partial def renderNode (hasse : List (Event × Event)) (ev : Event) (pref : String) (isLast : Bool) : IO Unit := do
  let s := specOf ev
  let branch := if isLast then "└─ " else "├─ "
  IO.println s!"{pref}{branch}{s.label}"
  let cont := if isLast then "   " else "│  "
  let extras := extraParents hasse ev
  if !extras.isEmpty then
    let names := String.intercalate ", " (extras.map fun e => (specOf e).label)
    IO.println s!"{pref}{cont}   ↳ [also requires: {names}]"
  let kids := walkedChildren hasse ev
  let nextPref := pref ++ cont
  let rec go : List Event → IO Unit
    | [] => pure ()
    | [last] => renderNode hasse last nextPref true
    | k :: ks => do
      renderNode hasse k nextPref false
      go ks
  go kids

def printCausalTree : IO Unit := do
  let hasse := hasseCausalEdges allEvents
  IO.println "ORIGIN CAUSAL DEPENDENCY TREE (FloodWatchers — Stratum 0-2 Complete)"
  let roots := walkedRoots hasse
  let rec go : List Event → IO Unit
    | [] => pure ()
    | [last] => renderNode hasse last "" true
    | r :: rs => do
      renderNode hasse r "" false
      go rs
  go roots

def sourceLabel : Source → String
  | .geologicPreOxidation => "Pre-Oxidation Anoxic Geologic Record (Obs -4)"
  | .geologicPreHuman     => "Post-Oxidation, Pre-Human Geologic & Ecological Era (Obs -3)"
  | .geologicRecord       => "Post-Human Geologic & Archaeological Record (Obs -2)"
  | .pyramidTexts     => "Pyramid Texts (Obs -1)"
  | .enkiAndNinmah    => "Enki & Ninmah (Stratum 0)"
  | .enkiAndNinhursag => "Enki & Ninhursag (Stratum 0)"
  | .eriduGenesis     => "Eridu Genesis (Stratum 0)"
  | .songOfTheHoe     => "Song of the Hoe (Stratum 0)"
  | .sheepAndGrain    => "Debate Between Sheep & Grain (Stratum 0)"
  | .inannaAndEnki    => "Inanna & Enki (Stratum 0)"
  | .enlilAndNinlil   => "Enlil & Ninlil (Stratum 0)"
  | .enkiWorldOrder   => "Enki & the World Order (Stratum 0)"
  | .enmerkar         => "Enmerkar & the Lord of Aratta (Stratum 0)"
  | .sumerianKingList => "Sumerian King List / Bilgames (Stratum 0)"
  | .atrahasis        => "Atrahasis (Stratum 1)"
  | .arkTablet        => "OB Ark Tablet MS 3026 (Stratum 1)"
  | .gilgameshOB      => "Old Babylonian Gilgamesh (Stratum 1)"
  | .etanaOB          => "Old Babylonian Etana (Stratum 1)"
  | .anzuOB           => "Old Babylonian Anzu (Stratum 1)"
  | .hammurabiCode    => "Code of Hammurabi Sb 8 (Stratum 1)"
  | .adapa            => "Adapa (Stratum 2)"
  | .ugarit           => "Ugarit Council Texts (Stratum 2)"
  | .gilgameshSB      => "Standard Babylonian Gilgamesh (Stratum 2)"
  | .heavenlyCow      => "Book of the Heavenly Cow (Stratum 2)"
  | .apkalluTexts        => "Apkallu / Erra Epic & Bit Meseri (Stratum 3)"
  | .hesiod              => "Hesiod Theogony & Works and Days (Stratum 3)"
  | .dssDeut32_8         => "4QDeut^j / LXX Deut 32:8 (Stratum 3)"
  | .psalms              => "Archaic/Monarchic Psalms 29 / 82 / 89 (Stratum 3)"
  | .preGenesisIsraelite => "Pre-Genesis Israelite Texts: Amos / Hosea / ABH (Stratum 3)"
  | .genesis             => "Genesis (Stratum 4)"
  | .numbers             => "Numbers (Stratum 4)"
  | .job                 => "Job 38 (Stratum 4)"
  | .prophetsExilic      => "Exilic & Post-Exilic Prophets / 2 Sam 7 (Stratum 4)"
  | .dssEnoch         => "Qumran Aramaic 1 Enoch (Stratum 5)"
  | .dssGiants        => "Qumran Book of Giants 4Q530 (Stratum 5)"
  | .dssJubilees      => "Qumran Jubilees 4QJub (Stratum 5)"
  | .daniel           => "Daniel (Stratum 5)"
  | .masoreticRedaction => "Masoretic Redaction (Stratum 5)"
  | .newTestament     => "New Testament Jude / 2 Peter (Stratum 6)"
  | .parablesEnoch    => "Parables of Enoch 69:6 (Stratum 6)"
  | .apollodorus      => "Pseudo-Apollodorus Bibliotheca (Stratum 6)"
  | .augustine        => "Augustine (Stratum 7)"
  | .quran            => "Qur'an (Stratum 8)"

def fluentPhrase : Fluent → String
  | .volcanicVolatileDegassing => "volcanic outgassing has supplied surface volatiles"
  | .earthWaterReady       => "Earth has liquid surface water"
  | .oxygenicPhotosynthesis => "cyanobacteria in water are producing oxygen"
  | .aerobicAtmosphere     => "oxidizing atmosphere exists"
  | .councilActive         => "pre-human cosmic council (Assembly of 50) is active"
  | .enlilInKur            => "Enlil is banished in Kur"
  | .enlilExecutiveActive  => "Enlil exercises restored executive authority"
  | .artifactBackedExec    => "executive authority is backed by the Tablet of Destinies"
  | .dilmunHealed          => "Enki is healed by Ninhursag/Ninti in Dilmun"
  | .eightHealingGodsBorn  => "Ninhursag births eight new healing deities (incl. Ninkasi and Ensag)"
  | .watchersExist         => "Watchers (dingir tur-tur) are present"
  | .watchersWorking       => "Watchers are actively bearing Earth canal labor"
  | .appealToMaker         => "Watchers peacefully appeal via Nammu to Enki"
  | .humansExist           => "humans exist"
  | .wombGestated          => "humans are womb-gestated (7 birth-goddesses)"
  | .feralStage            => "humans are in the initial helpless feral stage"
  | .archaicAfricanHomo    => "early African Homo / H. erectus precursor exists"
  | .archaicEurasiansBuilt => "parallel Archaic Eurasians branch exists"
  | .sapiensExist          => "biological Homo sapiens exists"
  | .divineFoodAndBeer     => "pre-human Watchers produce food and beer"
  | .humanBreadAndGrain    => "human grain agriculture and bread baking exist"
  | .sheepAndWeaving       => "sheep, wool, and weaving exist"
  | .templeProvisioning    => "civilized temple provisioning is running"
  | .agrarianReady         => "Phase 2 agrarian civilization is established"
  | .kingshipAndCrafts     => "institutional decrees (me: kingship & crafts) are in Uruk"
  | .urbanCivilization     => "urban state society (Eridu -> Uruk) is running"
  | .territorialAllotment  => "lands, rivers, and crafts are allotted"
  | .dividedTongues        => "regional tongues are diversified"
  | .breedingCapped        => "human fertility caps and lifespan limits are active"
  | .overpopActive         => "uncapped human overpopulation clamor (rigmu) is active"
  | .cullsFailed           => "three culls have failed and Flood oath is sworn"
  | .floodOccurred         => "Flood and halted offerings have occurred"
  | .roundCoracleUsed      => "round reed-and-bitumen coracle was used"
  | .ziusudraInDilmun      => "Flood survivor Ziusudra is settled in Dilmun"
  | .delegatedLaw          => "post-Flood delegated kingship and law are established"
  | .postFloodKishKingship => "post-Flood kingship has descended to Kish"
  | .codifiedCivilLaw      => "written civil law over black-headed people is enacted"
  | .hybridsExist          => "post-Flood divine-human hybrids (Gilgamesh) exist"
  | .serpentPresent        => "post-Flood serpent is present (after Flood)"
  | .gilgameshInKur        => "Gilgamesh has died and judges in Kur"

def plainTitle : Event → String
  | .volcanicOutgassing      => "Volcanic Activity Outgasses Earth Under an Anoxic Atmosphere"
  | .earthAndWater           => "Liquid Surface Water & Primeval Sea / Nammu (No Substantial Free Oxygen)"
  | .cyanobacteriaInWater    => "Cyanobacteria in Water Produce Oxygen"
  | .greatOxidation          => "Great Oxidation Event: Stratum Boundary (-4 Anoxic -> -3 Post-Oxidation Pre-Human)"
  | .preHumanCosmos          => "Pre-Human Cosmos, Dilmun, Kur & the Plural Council"
  | .dilmunPlantsRib         => "Dilmun Eight Plants & Enki Healed: Ninhursag Creates Eight New Gods (Pre-Complaint, No Serpent)"
  | .enlilBanished           => "Council Law: Enlil Arrested & Banished to Kur"
  | .enlilRestored           => "Enlil Restored Under Council Law"
  | .anzuTabletOfDestinies   => "Anzu & the Tablet of Destinies (Transferable Executive Office)"
  | .watchersBearEarthLabor  => "Watchers (dingir tur-tur) Bear Earth Canal Labor"
  | .kalamboFalls            => "Watcher-Default Site: Kalambo Falls"
  | .bruniquelCave           => "Watcher-Default Site: Bruniquel Cave"
  | .globalUnattributedInfra => "Watcher-Default Sites: 19 of 21 Global Infrastructure Projects"
  | .laborBreakingPoint      => "Oxidative Labor Breaking Point & Peaceful Appeal via Nammu"
  | .humanCreationFeral      => "Phase 1 Human Rollout: Helpless Feral Workers (7 Wombs) Relieve Watchers"
  | .songOfTheHoeEarthSprout => "Competing Stratum 0 Variant: Song of the Hoe Earth-Sprouting"
  | .earlyAfricanHomo        => "Deep-Time Precursor: Early African Homo -> Homo erectus"
  | .archaicEurasians        => "Parallel Branch: Archaic Eurasians"
  | .homoSapiens             => "Biological Homo sapiens (Jebel Irhoud -> Out of Africa -> Americas & aDNA)"
  | .nazletKhater            => "Direct Paleolithic Human Proof: Nazlet Khater 4 (NK2)"
  | .phase2Agriculture       => "Phase 2 Knowledge Transfer: Sheep & Grain to Humans"
  | .adapaMissedImmortality  => "Eridu & Adapa: Obeying Enki Without Rebel Disobedience"
  | .inannaMeToUruk          => "Inanna & Enki: Lawful Gift of the Me from Eridu to Uruk"
  | .enkiWorldOrderAllotment => "Enki & the World Order: Allotment of Lands, Rivers & Crafts"
  | .enmerkarDividedTongues  => "Enmerkar & the Lord of Aratta: Diversification of Single Speech"
  | .drunkenWager            => "Enki & Ninmah's Drunken Wager Inside Running Urban Society"
  | .scorpionMacehead        => "Direct Hydraulic-State Human Proof: Scorpion Macehead Canal"
  | .overpopulationClamor    => "Uncapped Self-Replication -> Overpopulation Clamor (rigmu)"
  | .threeSabotagedCulls     => "Three Sabotaged 1,200-Year Culls -> Assembly Flood Oath"
  | .flood                   => "Split Agency, Round Coracle & 7-Day Flood Crisis"
  | .postFloodEquilibrium    => "The Unique Stable Post-Flood Equilibrium"
  | .postFloodKingshipEtana  => "Post-Flood Kingship Descends to Kish & Etana's Birth-Plant Quest"
  | .hammurabiDelegatedCode  => "Code of Hammurabi: Layered Mandate over the Black-Headed People"
  | .gilgamesh               => "Post-Flood Hybrids: 2/3-Divine Gilgamesh of Uruk I"
  | .serpentStealsPlant      => "First Appearance of the Serpent: Post-Flood Plant of Youth Stolen"
  | .deathOfBilgames         => "Death of Bilgames: Enlil Rules Gilgamesh Mortal -> Judge in Kur"

def plainProse : Event → String
  | .volcanicOutgassing =>
    "Before *Nammu*'s primeval waters or any gods exist, volcanic activity releases steam and volatiles onto the barren crustal rock (*Kur* / primordial landmass baseline) under an anoxic atmosphere with no substantial free oxygen."
  | .earthAndWater =>
    "Volcanic steam condenses into Earth's liquid surface ocean—corresponding directly to **Nammu**, the Sumerian Primeval Sea (*\"the mother who gave birth to heaven, earth, and the great gods\"*, *Enki and Ninmah* / ~4.54–4.374 Ga zircon crust baseline)—still without substantial atmospheric oxygen, birthing *Abzu* (Enki's submerged anoxic freshwater sanctuary), the divine council, and aquatic cyanobacteria."
  | .cyanobacteriaInWater =>
    "Inside *Nammu*'s liquid waters, early oxygenic cyanobacteria generate free oxygen (saturating marine sinks before venting into the air)—establishing the biological analog behind *ETCSL 1.1.1*'s unexpected sprouted flora that transforms the primeval environment."
  | .greatOxidation =>
    "Free oxygen from *Nammu*'s cyanobacteria floods the atmosphere, crossing the physical **stratum boundary** from the anoxic pre-oxidation world (Stratum -4) into the post-oxidation pre-human world (Stratum -3). Because this new reactive gas poisons non-aerobic life, it explains why Sumerian tradition anchors **Enki** inside his submerged freshwater **Abzu/Engur** (avoiding surface O₂ contact), keeps **Dilmun** as a non-oxidizing refuge, injures Enki when eating unfamiliar surface flora (*dilmunPlantsRib`), and later forces O₂-distressed Watchers to seek oxygen-adapted human workers."
  | .preHumanCosmos =>
    "Born directly out of *Nammu*'s anoxic primeval waters (alongside Egyptian *Nun*) strictly **before** Earth's air oxidizes, the old gods' pre-human cosmos comprises **Enki** submerged in his freshwater **Abzu**, **Dilmun** (a non-oxidizing refuge from Earth's oxidation where occupants avoid oxygen-driven aging while remaining mortal to acute harm), **Kur** (the underworld), and the plural **Assembly of Fifty**. Governance is institutional from the start."
  | .dilmunPlantsRib =>
    "Mirroring the Great Oxidation poisoning the old anaerobic world, Ninhursag plants Enki's own seed into watery Dilmun soil, sprouting eight previously unknown plants that Enki eats without having decreed their destinies. Struck with eight acute sicknesses (head, hair, nose, mouth, throat, arm, rib *ti*, and side)—confirming pre-human gods remain vulnerable to acute harm even outside chronic Earth aging—Enki is cured when the healer **Ninhursag** births **eight new deities** strictly **before** Watchers complain and before humans exist: **Abu** (*king of the grasses*), **Ninsikila** (*lord of Magan*), **Ninkiriutu/Ningiriutud** (*marries Ninazu*), **Ninkasi** (*beer / satisfies the heart*), **Nazi** (*marries Nindara*, widely identified with dream-and-justice goddess **Nanshe**), **Azimua** (*marries Ninĝišzida*), **Ninti** (*\"Lady of the Rib\" / \"lady of the month\"*), and **Ensag** (*lord of Dilmun*). Only Ensag stays assigned strictly to Dilmun, while whether these eight tolerate Earth's oxygen or specifically make the post-oxidation surface livable before humans stays open."
  | .enlilBanished =>
    "Chief executive Enlil is himself bound by council law: in the Assembly of Fifty (Enki & Ninhursag presiding), he is arrested and temporarily banished to Kur."
  | .enlilRestored =>
    "Enlil's exile ends and his executive authority is restored under council law. Only after this restoration can executive-backed culls, the Flood oath, or the Anzu crisis take place."
  | .anzuTabletOfDestinies =>
    "Anzu steals the Tablet of Destinies, proving that Enlil's executive authority is a transferable institutional artifact rather than innate omnipotence, and promoting Ninurta. Because those conditions already hold both before and after the Flood, its timing relative to the Flood stays open."
  | .watchersBearEarthLabor =>
    "Non-human junior gods—the Watchers (*dingir tur-tur*)—dig canals and sustain the divine economy on the watery Earth before humans exist, producing food and beer for themselves and the gods without needing Earth's oxygen event. Prior to atmospheric oxidation, working on watered Earth brings no oxidative stress; whether they were biological offspring of senior gods or subordinate rank stays open."
  | .kalamboFalls =>
    "Kalambo Falls (476 ka; interlocking structural timber and Acheulean tools) has zero human remains. Without direct human evidence, it stays on the Watcher branch with no link to human creation or African hominids."
  | .bruniquelCave =>
    "Bruniquel Cave (176.5 ka; ~400 stalagmite ring structures 336 m underground) lacks direct human evidence and sits on persisting Watchers."
  | .globalUnattributedInfra =>
    "Spanning ~40 ka through ~3.1 ka BCE (including five pre-3000 BCE American sites), nineteen of twenty-one catalogued rock-cut mines, cisterns, wells, mounds, and early canals lack direct human proof and fall back to free Watchers—because although Watchers retired from compulsory labor to Dilmun, nothing eliminated them or barred intermittent visits back to Earth."
  | .laborBreakingPoint =>
    "Even after Ninhursag has healed Enki and created eight new gods, those deities remain Dilmun-type gods rather than O₂-adapted laborers; because the people of Dilmun cannot endure oxygenated Earth air without suffering, forced Earth canal labor after the Great Oxidation reaches a physical breaking point. Rather than staging an armed siege, the Watchers petition peacefully through Nammu to Enki for oxygen-tolerant substitute laborers."
  | .humanCreationFeral =>
    "Creating oxygen-powered humans is the direct logical consequence of Dilmun inhabitants suffering under oxygenated Earth air: Enki, Nammu, and seven birth-goddesses build the initial human cohort through womb-gestation suited to Earth's aerobic atmosphere, taking over Earth work so Watchers can withdraw to Dilmun's non-oxidizing refuge (while Watchers' existing Earth sustenance remains intact until humans farm). Because human biology depends on oxidizing Earth and is barred from Dilmun refuge, humans remain bound to Earth aging and mortality, rolling out naked, helpless, feral, and fertile from Day 1 and breeding forward because no text records their extermination."
  | .songOfTheHoeEarthSprout =>
    "An alternative Sumerian tradition (*Song of the Hoe*) instead portrays humans sprouting from the earth at Uzumua via Enlil's pickaxe, rather than being gestated in wombs."
  | .earlyAfricanHomo =>
    "Within the biological branch of fertile feral humanity sit the deep-time African *Homo* and *Homo erectus* precursors, downstream of initial human creation rather than mixed into Watcher infrastructure."
  | .archaicEurasians =>
    "Archaic Eurasians branch out of Africa as a parallel lineage rather than an ancestor of Moroccan *Homo sapiens* (Jebel Irhoud)."
  | .homoSapiens =>
    "Anatomically modern *Homo sapiens* (Jebel Irhoud through Out-of-Africa dispersal, Sahul, the Americas, symbolic art, and ancient DNA diversity) unfolds along the human biological line."
  | .nazletKhater =>
    "The NK2 skeleton at Nazlet Khater 4 gives direct skeletal proof of a *Homo sapiens* miner, attributing that mine to humans rather than Watchers."
  | .phase2Agriculture =>
    "Watchers already grew food and brewed beer for themselves before humans existed; rather than destroying or replacing feral humanity, the gods transfer pre-existing Sheep (wool and weaving) and Grain (farming, bread, and beer) knowledge down to surviving humans so humans can clothe themselves and provision temples."
  | .adapaMissedImmortality =>
    "At Eridu—grounded on Phase 2 bread, beer, and temple priesthood—Adapa obeys Enki's warning and misses immortality without rebellious disobedience."
  | .inannaMeToUruk =>
    "After kingship first re-descends to post-Flood Kish, civilizational decrees (*me*: kingship, priesthood, and crafts) transfer openly from Eridu to Uruk when a drunken Enki gifts them to Inanna—matching the post-Flood Kish-to-Uruk transition while refuting illicit Watcher tech theft."
  | .enkiWorldOrderAllotment =>
    "Once Earth water, Phase 2 agriculture, and council order are in place, Enki allots distinct lands, rivers, pastures, and crafts across the human world."
  | .enmerkarDividedTongues =>
    "Strictly after the Flood bottleneck—under post-Flood Uruk (Enmerkar) and Enki's territorial allotments—Enki alters humanity's single primeval speech into diverse tongues so linguistic diversity actually persists onward, without any rebellious Tower of Babel."
  | .drunkenWager =>
    "Watchers already brewed beer pre-humanly, but only once human weaving and antediluvian temple/court society exist (before the Flood) does Enki and Ninmah's drunken wager occur: Ninmah forms six impaired humans whom Enki places in existing civic roles, while Enki forms decrepit Umul whom Ninmah cannot heal—proving Ninmah was non-infallible (drunk or sober) and grounding disability and frailty inside creation without prior sin."
  | .scorpionMacehead =>
    "Dated around ~3100 BCE in Predynastic Egypt, the Scorpion Macehead canal depicts royal hydraulic construction tied directly to post-Flood urban kingship rather than Watcher default."
  | .overpopulationClamor =>
    "Because Day-1 fertility had no built-in cap—and Umul-style aging could not halt net population growth—uncapped human numbers expand until their clamor overwhelms the council."
  | .threeSabotagedCulls =>
    "With Enlil restored as chief executive under council order, Enlil attempts three 1,200-year culls (plague, drought, and sea blockade); Enki sabotages each one until the Assembly swears a collective Flood oath."
  | .flood =>
    "Split agency inside the council (Enki ≠ Enlil) lets Enki bypass the Flood oath via a reed wall, warning Ziusudra to build a round reed-and-bitumen coracle. Across Strata 0–2 (*Eridu Genesis*, *Atrahasis*, *Gilgamesh* XI), the deluge itself is strictly **freshwater**—torrential sky rain (*Adad*) plus breached Euphrates/Tigris irrigation levees (*Ninurta* & *Erragal*), matching the alluvial river-silt deposits at Ur and Shuruppak. Within the Mesopotamian alluvial horizon, the 7-day storm floods Earth crops and halts Sumerian temple offerings while Watchers remain off canal duty—plunging the gods into hunger without erasing earlier global dispersals in Sahul or the Americas."
  | .postFloodEquilibrium =>
    "Neither Enki nor Enlil is executed; instead the council sets the only stable equilibrium: Watchers stay retired from compulsory labor (using Dilmun as their non-oxidizing refuge while free to visit Earth), human offerings resume, **An and Enlil** formally grant surviving mortal human Ziusudra \"life like a god\" and settle him inside Dilmun's refuge, and Mesopotamian/post-Flood humanity continues under fertility caps and lifespan decay."
  | .postFloodKingshipEtana =>
    "Kingship descends anew from heaven to Kish (*Sumerian King List* and *Etana*), renewing post-Flood political order alongside Etana's quest for the plant of birth."
  | .hammurabiDelegatedCode =>
    "Hammurabi's Code frames civil authority as a layered royal mandate under Anu, Enlil, and Marduk over the black-headed people, linking Uruk institutions and post-Flood Kish succession."
  | .gilgamesh =>
    "In post-Flood Uruk, 2/3-divine Gilgamesh shows non-demonized post-Flood divine-human hybrids whose divine genetic share dilutes below one base pair after 33+ generations of outbreeding. Even 2/3 divine ancestry does not grant the Watcher ability to stay in Dilmun and escape Earth oxidation: Gilgamesh visits quarantined Ziusudra temporarily and must return to oxidizing Earth."
  | .serpentStealsPlant =>
    "Strictly after the Flood—and completely separate from pre-human Dilmun—the serpent first enters the story, stealing the retrieved plant of youth while Gilgamesh bathes."
  | .deathOfBilgames =>
    "Enlil rules that even 2/3-divine Gilgamesh must die and become judge of shades in Kur, sealing the post-Flood boundary between mortals and immortals."

def renderWalkedEntry (hasse : List (Event × Event)) (idx : Nat) (_depth : Nat) (ev : Event) : IO Unit := do
  let extras := extraParents hasse ev
  let joinNote :=
    if extras.isEmpty then ""
    else s!" *(Also requires: {String.intercalate ", " (extras.map plainTitle)}.)*"
  IO.println s!"**{idx}. {plainTitle ev}**"
  IO.println ""
  IO.println s!"{plainProse ev}{joinNote}"
  IO.println ""

partial def printWalkedSubtree (hasse : List (Event × Event)) (counter : Nat) (depth : Nat) (ev : Event) : IO Nat := do
  renderWalkedEntry hasse counter depth ev
  let kids := walkedChildren hasse ev
  let mut c := counter + 1
  for k in kids do
    c ← printWalkedSubtree hasse c (depth + 1) k
  pure c

def printPlainMarkdown : IO Unit := do
  let hasse := hasseCausalEdges allEvents
  let roots := walkedRoots hasse
  let rejections := resolveContradictions witnessAssertions
  IO.println "# The Origin (Plain-English Narrative)"
  IO.println ""
  IO.println s!"Walked directly in dependency order from [FloodWatchers.lean](FloodWatchers.lean). The structural dependency graph lives in [origins.md](origins.md), and all `{rejections.length}` contradicted later rewrites (resolved by always keeping the earlier witness) are logged in [rejected.md](rejected.md)."
  IO.println ""
  let mut counter := 1
  for r in roots do
    IO.println "---"
    IO.println ""
    IO.println s!"## {plainTitle r}"
    IO.println ""
    counter ← printWalkedSubtree hasse counter 0 r
  IO.println "---"
  IO.println ""
  IO.println "## Open & Parallel Details"
  IO.println ""
  IO.println s!"- **Alternative human-creation account (*Song of the Hoe*):** {plainProse .songOfTheHoeEarthSprout}"
  IO.println s!"- **Watcher–Human–Hybrid boundary & Dilmun vs. Eden:** Dilmun was **not** a human home (unlike Stratum 4's terrestrial Eden along the Tigris and Euphrates in *Genesis* 2:10–15). Instead, Dilmun serves as a non-oxidizing refuge from Earth's oxidation where relieved Watchers (and exceptionally decreed Ziusudra) escape Earth's oxidative aging and Earth death while remaining mortal to acute non-oxidative harm; Watchers leave zero expected body fossils and keep unattributed pre-literate infrastructure (`19` of `21` cataloged sites), while humans and non-exempt `2/3`-divine hybrids remain bound to oxidizing Earth and go to Kur."
  IO.println "- **Divine & royal visual markers (blue lapis & bright lights):** Across Sumer and New Kingdom Egypt, gods (and later delegated royalty) are visibly marked by detachable bright radiance (*me-lám* / *melammu*) and lapis-lazuli blue hair, beards, or regalia (*za-gìn*, matching Nintu's lapis fly necklace and Egyptian deities' lapis hair)—explicitly contrasting them with ordinary \"black-headed\" mortals (*sag-gíg-ga* / *ṣalmāt qaqqadim*)."
  IO.println "- **Possible take (unverified hypothesis on the 8 healing deities, `ETCSL 1.1.1`):** Neither their respiratory O₂ tolerance nor a unified ecological mandate is directly proven in the tablets. As an open interpretive take (one possible reading alongside standard Sumerological etiological/trade-map readings), if the old gods belonged to the pre-oxidation world, the eight post-sickness deities could represent operationalized roles making the oxidized surface livable before humans appear: *Abu* (green O₂-producing plants), *Ninsikila* (Magan / atmospheric shield take), *Ninkiriutu* (respiration / first & last breath with *Ninazu*), *Ninkasi* (anaerobic fermentation preserved inside brewing), *Nazi/Nanshe* (preserving truth and transmitting memory/judgment via dreams), *Azimua* (bodily strength & aging with *Ninĝišzida*), *Ninti* (time/lunar cycles/birth), and *Ensag* (holding the Dilmun–Earth door)."
  IO.println "- **Flood hydrology progression (freshwater maintained as long as possible -> late marine sea shift):** Strata 0–2 (*Eridu Genesis*, *Atrahasis*, *Gilgamesh* XI) and excavated flood silts at Ur and Shuruppak describe a strictly **freshwater** deluge of rainfall (*Adad*) and breached river/canal dikes (*Ninurta* / *Erragal*; Enki's sea-bolt `šigar naḫbalu tiāmtim` governs the pre-Flood famine blockade, not the Flood waters). At Stratum 4 (*Genesis* 7–8, Noah), *Apollodorus* 1.7.2 (Stratum 6, Zeus's rain), and even Stratum 8 (*Qur'an* 54:11, sky rain plus earth springs *ʿuyūn*), Near Eastern flood witnesses still depict **freshwater** rain and subterranean springs (noting *tĕhôm*'s linguistic tie to *tâmtu*/*Tiāmat*, while salinity is never stated and terrestrial growth returns immediately in `Gen 8:11`). The clear textual switch to an explicit **saltwater/marine sea** flood only arrives in classical Roman/Mediterranean retellings such as Ovid's *Metamorphoses* I (Stratum 6), where Neptune/Poseidon directly drives ocean waves over the continents to turn land into a shoreless sea."
  IO.println "- **Historical sequence — Sumerian isolate -> Semites -> Israelites (pre-Genesis vs. post-Genesis) -> Judaism:** Sumerian (Stratum 0, linguistic isolate) strictly precedes **Semitic** attestation, which first appears in cuneiform as East Semitic personal names at **Abu Salabikh & Kish (~2600–2500 BCE)** and continuous **Eblaite texts (~2400 BCE)** before imperial **Old Akkadian (~2334 BCE)** and Stratum 1–2 Akkadian/Ugaritic. **Israelites** first appear outside the Bible on Egypt's **Merneptah Stele (`Cairo CG 34025`, ~1208 BCE, Stratum 2)** as a Canaanite hill-country people, followed by Iron Age monarchies attested on the Aramaic **Tel Dan Stele (~9th c. BCE, \"House of David\", Stratum 3)**. Within biblical texts themselves, early **pre-Genesis Israelite writings (`Stratum 3`, ~10th–7th c. BCE)**—archaic poetry (*Deut* 32:8 *bĕnê ʾĕlōhîm*, *Ps* 29/82/89 council plurality) and 8th-c. northern prophets (*Amos* 9:7 Exodus-start, *Hos* 12 independent Jacob/Moses strands)—preserve pre-exilic Yahwism prior to the Exilic/Persian **Genesis & post-Genesis Torah synthesis (`Stratum 4`, ~6th–5th c. BCE; Case 37 in [rejected.md](rejected.md))**. **Judaism** (Second Temple, Torah-centered *Yehudim* monotheism eliminating consort/polytheistic cults) emerges during the **Persian *Yehud* period (`539–332 BCE`, Stratum 4, Second Temple ~516 BCE)—before Hellenistic Stratum 5 splits."
  IO.println "- **Abrahamic boundary (`Genesis 11:27–12:1`, Universal Primeval -> Particular Covenant):** Inside the biblical corpus, Abraham's departure from Mesopotamia (\"Ur of the Chaldeans\" -> Harran -> Canaan) marks the structural seam separating **universal primeval history** (*Gen* 1–11, sharing creation, Flood, and Babel motifs directly with Strata 0–2) from **particular Abrahamic covenant history** (*Gen* 12+, establishing the chosen family line before the Davidic promise and later diverged across Judaism, Christianity, and Islam—including Stratum 8 *Q* 2:127's Kaʿbah foundation, logged against Stratum 4 *Gen* 17:19 in Case 36). Epistemically, zero pre-Stratum-4 Middle Bronze inscription attests Abraham (even the \"Chaldeans\" gloss reflects 1st-millennium editing), so literary attestation remains anchored at Stratum 4."
  IO.println "- **Babylonian Exile origin of human fallenness (`597–539 BCE`, Stratum 4):** Strata 0–2 contain zero doctrine of a moral \"Fall\" (built-in frailty in *Enki & Ninmah*, creation-assigned mortality in *Gilgamesh* OB Siduri, sinless transition in *Enkidu*, and obedient loss of immortality in *Adapa*). The theological concept of **human fallenness and paradise expulsion** first crystallizes in Stratum 4 around the **Babylonian Exile** (`597–586–539 BCE`): writing in Babylon, **Ezekiel 28** links Eden—the holy mountain/sanctuary—with prideful expulsion past a guardian cherub, and the exilic/Persian shaping of **Genesis 2–3** portrays Eden explicitly as a terrestrial **human home** (*Gen* 2:15, unlike pre-human Dilmun) whose forced loss mirrors Judah's deportation from Solomon's cherub-guarded Temple onto cursed soil—later escalated into Watcher-contamination / post-Fall fertility curses in Stratum 5 (*1 Enoch*, *Jubilees*), hereditary Original Sin in Stratum 7 (Augustine), and forgiven Adamic descent (*Q* 2:37) with fiery *Iblīs* in Stratum 8."
  IO.println "- **Restoration counterpart — first-occurrence rule vs. later escalation (`Strata 4–6`):** Following the model's earlier-witness discipline, Strata `0–2` (built-in mortal frailty and settled post-Flood delegated kingship) defeat any cosmic Fall-reversal premise (`rejected.md` Case 29). Tracking the restoration idea itself at its **first historical appearance**, **2 Samuel 7** (Nathan's oracle, ~7th–6th c. BCE shaping) and post-`586 BCE` exilic/post-exilic prophecy (**Isaiah** 9 & 11, **Jeremiah** 23:5–6, **Ezekiel** 34 & 37 alongside 40–48, **Amos** 9:11, **Zechariah**) focus strictly on an earthly future Davidic king restoring Israel and justice; subsequent post-Alexander Second Temple expansions across **Strata 5–6** (~3rd c. BCE–1st c. CE) into diverse **messianic** / apocalyptic Watcher-war scenarios that conflict with earlier baselines are flagged as suspect and logged in [rejected.md](rejected.md) (Case 30)."
  IO.println "- **Hellenistic Second Temple watershed (Alexander the Great, `332–323 BCE`):** Between Stratum 4 (pre-exilic / Persian-era biblical texts) and Stratum 5 (Qumran / Second Temple literature), **Alexander the Great** conquered Judea, Egypt, and Babylon (`332–331 BCE`), launching the Hellenistic Ptolemaic and Seleucid world that deeply reshaped Second Temple thought—catalyzing Greek–Mesopotamian–Judean fusion in *1 Enoch*'s Watchers (*Prometheus*/Titan rebellion motifs merged with *Apkallu* sages), the *Book of Giants* (`4Q530` naming Gilgamesh), *Jubilees*, *Daniel* (explicitly structured around Alexander and the Seleucid/Ptolemaic successor kingdoms), the *LXX* in Alexandria, Berossus writing Babylonian lore in Greek, and Hellenistic-era *Tartarus* imagery in Stratum 6 (*2 Peter* 2:4)."
  IO.println "- **Islamic reception (`Stratum 8`, *Qur'an* ~610–632 CE):** In Late Antique Arabia/Near East, Stratum 8 converges with Strata 0–2 against Augustine's hereditary guilt (*Q* 2:37 immediate forgiveness & 35:18 non-transferable guilt) and retains freshwater rain/springs in the Flood (*Q* 54:11); however, its diverging structural claims (angels ordered to prostrate to clay Adam, proud fiery jinn *Iblīs*, *Hārūt & Mārūt* in Babylon, nailed-plank ark / boiling *tannūr* / Mount Jūdī / drowned son, and categorical denial of divine-mortal hybrids) arrive after Strata 0–7 and are rejected in [rejected.md](rejected.md) (Cases 31–35)."
  IO.println s!"- **Contradictions resolved:** `{rejections.length}` later claims contradicting earlier strata were automatically rejected in favor of earlier witnesses (see [rejected.md](rejected.md))."

def printRejectedMarkdown : IO Unit := do
  let rejections := resolveContradictions witnessAssertions
  let peers := discoverPeerConflicts witnessAssertions
  IO.println "# Rejected Claims (Traversed from FloodWatchers Rules)"
  IO.println ""
  IO.println s!"Auto-generated by running the automated contradiction resolver (`discoverContradictions` / `resolveContradictions`) in [FloodWatchers.lean](file:///Users/reinman/work/solaris/FloodWatchers.lean). Rule: **where we find contradictions, we always take the earlier witness** (`0 < stratum later && stratum earlier < stratum later`). Discovered `{rejections.length}` resolved witness defeats across Strata `1–8` (zero unresolved ties above Stratum `0`) plus `{peers.length}` Stratum `0` peer conflict."
  IO.println ""
  for st in [1, 2, 3, 4, 5, 6, 7, 8] do
    let group := rejections.filter (fun r => stratum r.rejected.src == st)
    IO.println s!"## Stratum {st}"
    IO.println ""
    if st == 3 then
      IO.println "*Early 1st millennium BCE horizon (**Stratum 3**, ~`10th–7th c. BCE`): *Apkallu* sages, Hesiod, and **pre-Genesis archaic/monarchic Israelite writings** (*Deut* 32:8 *bĕnê ʾĕlōhîm*, *Ps* 29/82/89, *Amos*, *Hosea*) preceding the Exilic/Persian *Genesis* preamble.*"
      IO.println ""
    if st == 4 then
      IO.println "*Exilic & Persian **Genesis / Post-Genesis Torah & Yehud Judaism** horizon (`~6th–5th c. BCE`, Babylonian Exile `597–539 BCE` -> Persian *Yehud*): final *Genesis* 1–50 preamble (Case 37 against Stratum 3 pre-Genesis witnesses), the **Abrahamic boundary** (`Gen` 11:27–12:1), first emergence of **human fallenness / Eden expulsion** (*Ezek* 28, *Gen* 2–3), and **Davidic restoration** (*2 Sam* 7, *Isa* 9/11, *Jer* 23:5–6, *Ezek* 34/37, *Amos* 9:11, *Zech*)—all strictly post-dating Strata 0–2.*"
      IO.println ""
    if st == 5 then
      IO.println "*Post-**Alexander the Great** (`332–323 BCE`) Hellenistic Second Temple horizon (Ptolemaic/Seleucid fusion of Greek, Mesopotamian, and Judean scribal traditions, alongside diverse explicitly **messianic** Davidic expectations across Stratum 5–6).*"
      IO.println ""
    if st == 8 then
      IO.println "*Early Islamic horizon (**Qur'an**, ~`610–632 CE`): converges with earlier Strata `0–2` against Augustine's inherited guilt (`Q` 2:37, 35:18) and preserves freshwater Flood rain/springs (`Q` 54:11), while later divergences from Strata `0–7` are automatically defeated below.*"
      IO.println ""
    if group.isEmpty then
      IO.println s!"*No entries rejected at Stratum {st}.*"
      IO.println ""
    else
      for r in group do
        IO.println s!"### {r.rejected.caseId}. {r.rejected.title}"
        IO.println s!"- **Accepted (earlier):** {sourceLabel r.winner.src} — `{r.winner.stance}` ({r.winner.detail})"
        IO.println s!"- **Rejected (later):** {sourceLabel r.rejected.src} — `{r.rejected.stance}` ({r.rejected.detail})"
        IO.println s!"- **Resolution:** `witnessDefeats` (`stratum {stratum r.winner.src} < stratum {stratum r.rejected.src}`)"
        IO.println ""
  IO.println "## Pre-Witness / Same-Stratum Peer Conflicts (Stratum ≤ 0)"
  IO.println ""
  for (p1, p2) in peers do
    IO.println s!"- **`{p1.topic}`:** {sourceLabel p1.src} (`{p1.stance}`) vs. {sourceLabel p2.src} (`{p2.stance}`) — equal Stratum `0` peers never defeat each other by witness age; resolved structurally (`wombGestated` excludes `songOfTheHoeEarthSprout`)."

end FloodWatchers

def main (args : List String) : IO Unit := do
  if args.contains "--plain" then
    FloodWatchers.printPlainMarkdown
  else if args.contains "--rejected" then
    FloodWatchers.printRejectedMarkdown
  else
    FloodWatchers.printCausalTree
