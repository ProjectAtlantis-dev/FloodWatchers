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
     (`0 < stratum later && stratum earlier < stratum later`) across Strata `1–7`, while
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
  | genesis
  | numbers
  | dssDeut32_8
  | job
  | psalms
  | dssEnoch
  | dssGiants
  | dssJubilees
  | daniel
  | masoreticRedaction
  | newTestament
  | parablesEnoch
  | apollodorus
  | augustine
  deriving Repr, DecidableEq

def stratum : Source → Int
  | .geologicRecord     => -2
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
  | .apkalluTexts       => 3
  | .hesiod             => 3
  | .genesis            => 4
  | .numbers            => 4
  | .dssDeut32_8        => 4
  | .job                => 4
  | .psalms             => 4
  | .dssEnoch           => 5
  | .dssGiants          => 5
  | .dssJubilees        => 5
  | .daniel             => 5
  | .masoreticRedaction => 5
  | .newTestament       => 6
  | .parablesEnoch      => 6
  | .apollodorus        => 6
  | .augustine          => 7

/-- Witness-defeat ordering applies strictly above Stratum 0 (`0 < stratum later`). -/
def witnessDefeats (earlier later : Source) : Bool :=
  0 < stratum later && stratum earlier < stratum later

/-! ## Part II: Genuine World Fluents & Stratum 0–2 Action Specs -/

inductive Fluent
  | earthWaterReady
  | aerobicAtmosphere
  | councilActive
  | enlilInKur             -- true while Enlil is banished to Kur; must be false at Flood/Anzu
  | enlilExecutiveActive   -- true once Enlil returns from Kur under council law
  | artifactBackedExec     -- Tablet of Destinies (Anzu): executive authority is artifact-backed
  | dilmunHealed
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
  | earthAndWater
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
  [ .earthAndWater, .greatOxidation, .preHumanCosmos, .dilmunPlantsRib
  , .enlilBanished, .enlilRestored, .anzuTabletOfDestinies
  , .watchersBearEarthLabor, .kalamboFalls
  , .bruniquelCave, .globalUnattributedInfra, .laborBreakingPoint
  , .humanCreationFeral, .earlyAfricanHomo, .archaicEurasians, .homoSapiens
  , .nazletKhater, .phase2Agriculture, .adapaMissedImmortality
  , .inannaMeToUruk, .enkiWorldOrderAllotment, .enmerkarDividedTongues
  , .drunkenWager, .scorpionMacehead
  , .overpopulationClamor, .threeSabotagedCulls, .flood
  , .postFloodEquilibrium, .postFloodKingshipEtana, .hammurabiDelegatedCode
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
    , preTrue := [.watchersExist], preFalse := []
    , addEffects := [], delEffects := [], label := label }
  | some f =>
    { src := src
    , preTrue := [f], preFalse := []
    , addEffects := [], delEffects := [], label := label }

def specOf : Event → ActionSpec
  | .earthAndWater =>
    { src := .geologicRecord
    , preTrue := [], preFalse := []
    , addEffects := [.earthWaterReady], delEffects := []
    , label := "[Obs -2] Earth & Liquid Surface Water" }
  | .greatOxidation =>
    { src := .geologicRecord
    , preTrue := [.earthWaterReady], preFalse := []
    , addEffects := [.aerobicAtmosphere], delEffects := []
    , label := "[Obs -2] Great Oxidation Event (oxidizing atmosphere)" }
  | .preHumanCosmos =>
    { src := .enkiAndNinmah
    , preTrue := [], preFalse := [.humansExist]
    , addEffects := [.councilActive, .enlilExecutiveActive], delEffects := []
    , label := "[Stratum 0 / Obs -1] Pre-Human Cosmos & Plural Council (Nun/Apsu, Dilmun, Kur, Assembly of 50)" }
  | .dilmunPlantsRib =>
    { src := .enkiAndNinhursag
    , preTrue := [.councilActive], preFalse := [.humansExist]
    , addEffects := [.dilmunHealed], delEffects := []
    , label := "[Stratum 0] Dilmun 8-Plants & Rib/Ninti (Enki & Ninhursag: pre-human)" }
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
    , preTrue := [.earthWaterReady, .councilActive], preFalse := [.humansExist]
    , addEffects := [.watchersExist, .watchersWorking, .divineFoodAndBeer], delEffects := []
    , label := "[Stratum 0] Watchers / dingir tur-tur Bear Earth Labor (parentage open)" }
  | .kalamboFalls =>
    infraSpec .geologicRecord none
      "[Obs -2] [Watcher-Default] Kalambo Falls (interlocking timber + Acheulean tools; zero human remains)"
  | .bruniquelCave =>
    infraSpec .geologicRecord none
      "[Obs -2] [Watcher-Default] Bruniquel Cave (~400 stalagmite rings; zero human remains)"
  | .globalUnattributedInfra =>
    infraSpec .geologicRecord none
      "[Obs -2] [Watcher-Default] 19 of 21 Global Infra Sites (zero direct human proof)"
  | .laborBreakingPoint =>
    { src := .enkiAndNinmah
    , preTrue := [.watchersWorking, .councilActive], preFalse := [.humansExist]
    , addEffects := [.appealToMaker], delEffects := []
    , label := "[Stratum 0] Ditch-Digging Breaking Point (peaceful appeal via Nammu; no armed siege)" }
  | .humanCreationFeral =>
    { src := .enkiAndNinmah
    , preTrue := [.aerobicAtmosphere, .councilActive, .appealToMaker]
    , preFalse := []
    , addEffects := [.humansExist, .wombGestated, .feralStage]
    , delEffects := [.watchersWorking]
    , label := "[Stratum 0 / Obs -1] Human Creation = Phase 1 Helpless Feral Rollout (7 wombs; Watchers relieved)" }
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
    , preTrue := [.agrarianReady, .templeProvisioning, .councilActive], preFalse := []
    , addEffects := [.urbanCivilization, .kingshipAndCrafts], delEffects := []
    , label := "[Stratum 0] Inanna & Enki: Drunken Gift of the Me (Eridu -> Uruk; kingship & crafts; defeats Watcher theft)" }
  | .enkiWorldOrderAllotment =>
    { src := .enkiWorldOrder
    , preTrue := [.earthWaterReady, .agrarianReady, .councilActive], preFalse := []
    , addEffects := [.territorialAllotment], delEffects := []
    , label := "[Stratum 0] Enki & the World Order: Allotment of Lands, Rivers & Crafts" }
  | .enmerkarDividedTongues =>
    { src := .enmerkar
    , preTrue := [.urbanCivilization, .territorialAllotment], preFalse := []
    , addEffects := [.dividedTongues], delEffects := []
    , label := "[Stratum 0] Enmerkar & Lord of Aratta: Enki Alters Primeval Single Speech (no Babel tower)" }
  | .drunkenWager =>
    { src := .enkiAndNinmah
    , preTrue := [.councilActive, .divineFoodAndBeer, .humansExist, .sheepAndWeaving, .kingshipAndCrafts]
    , preFalse := []
    , addEffects := [], delEffects := []
    , label := "[Stratum 0 / Obs -1] Drunken Wager (Enki & Ninmah): 6 Impaired Humans + Umul in Urban Society" }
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
    , addEffects := [.floodOccurred, .roundCoracleUsed, .ziusudraInDilmun], delEffects := [.templeProvisioning]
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
    1. Executing all 34 Stratum 0–2 events succeeds (`validTrace = true`).
    2. Only `earthAndWater` and `preHumanCosmos` have 0 causal parents.
    3. Final world reaches stable equilibrium (`¬ watchersWorking`, `¬ enlilInKur`,
       `enlilExecutiveActive`, `breedingCapped`, `roundCoracleUsed`, `codifiedCivilLaw`,
       `dividedTongues`, `gilgameshInKur`, `¬ overpopActive`). -/
theorem test_canonical_trace_valid_and_stable :
    validTrace allEvents = true ∧
    walkedRoots (hasseCausalEdges allEvents) = [.earthAndWater, .preHumanCosmos] ∧
    (match runTrace [] allEvents with
     | some w =>
       !(holds w .watchersWorking) &&
       !(holds w .enlilInKur) &&
       holds w .enlilExecutiveActive &&
       holds w .artifactBackedExec &&
       holds w .humansExist &&
       holds w .dilmunHealed &&
       holds w .archaicEurasiansBuilt &&
       holds w .breedingCapped &&
       holds w .roundCoracleUsed &&
       holds w .dividedTongues &&
       holds w .codifiedCivilLaw &&
       holds w .gilgameshInKur &&
       !(holds w .overpopActive)
     | none => false) = true := by
  decide

/-- **Test 2 (Causal Isolation: Dilmun, Kalambo, Archaic Eurasians, Bilgames & Anzu):**
    - `dilmunPlantsRib` does not causally precede `humanCreationFeral` or `serpentStealsPlant`.
    - `kalamboFalls`, `bruniquelCave`, and `globalUnattributedInfra` depend ONLY on Watchers
      and have zero causal link with any human/hominid event.
    - `archaicEurasians` is parallel to (not ancestor of) Moroccan `homoSapiens`.
    - `flood` does not precede `anzuTabletOfDestinies`.
    - Stratum 0 `deathOfBilgames` does not causally depend on Stratum 2 `serpentStealsPlant`. -/
theorem test_causal_isolation_verified :
    causallyPrecedes allEvents .dilmunPlantsRib .humanCreationFeral = false ∧
    causallyPrecedes allEvents .dilmunPlantsRib .serpentStealsPlant = false ∧
    causallyPrecedes allEvents .watchersBearEarthLabor .kalamboFalls = true ∧
    causallyPrecedes allEvents .kalamboFalls .humanCreationFeral = false ∧
    causallyPrecedes allEvents .humanCreationFeral .kalamboFalls = false ∧
    causallyPrecedes allEvents .earlyAfricanHomo .kalamboFalls = false ∧
    causallyPrecedes allEvents .kalamboFalls .homoSapiens = false ∧
    causallyPrecedes allEvents .archaicEurasians .homoSapiens = false ∧
    causallyPrecedes allEvents .flood .anzuTabletOfDestinies = false ∧
    causallyPrecedes allEvents .serpentStealsPlant .deathOfBilgames = false := by
  decide

/-- **Test 3 (Walked Stratum 0–2 Causal Paths):**
    - `enlilBanished -> enlilRestored -> (anzuTabletOfDestinies, threeSabotagedCulls) -> flood`
    - `inannaMeToUruk` & `enkiWorldOrderAllotment -> enmerkarDividedTongues`
    - `postFloodEquilibrium -> postFloodKingshipEtana -> hammurabiDelegatedCode`
    - `flood -> postFloodEquilibrium -> gilgamesh -> (serpentStealsPlant, deathOfBilgames)` -/
theorem test_walked_causal_paths :
    causallyPrecedes allEvents .enlilBanished .enlilRestored = true ∧
    causallyPrecedes allEvents .enlilRestored .anzuTabletOfDestinies = true ∧
    causallyPrecedes allEvents .enlilRestored .threeSabotagedCulls = true ∧
    causallyPrecedes allEvents .inannaMeToUruk .enmerkarDividedTongues = true ∧
    causallyPrecedes allEvents .enkiWorldOrderAllotment .enmerkarDividedTongues = true ∧
    causallyPrecedes allEvents .inannaMeToUruk .drunkenWager = true ∧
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
    3. Ordering Phase 2 (`phase2Agriculture` or `inannaMeToUruk`) before `humanCreationFeral` -> fails
       from real `feralStage` dependencies without baking Phase 2 fluents into `humanCreationFeral.preFalse`.
    4. `enmerkarDividedTongues` before `enkiWorldOrderAllotment` or `hammurabiDelegatedCode` before Kish -> fails.
    5. `deathOfBilgames` before `gilgamesh` -> fails.
    6. `dilmunPlantsRib` after `humanCreationFeral` or `serpentStealsPlant` -> fails from `humansExist` alone.
    7. `drunkenWager` before `inannaMeToUruk`, `gilgamesh` before `flood`, or second clamor post-Equilibrium -> fails. -/
theorem test_adversarial_traces_rejected :
    validTrace (allEvents.filter (· != .enlilRestored)) = false ∧
    validTrace (swapToAfter .songOfTheHoeEarthSprout .humanCreationFeral (allEvents ++ [.songOfTheHoeEarthSprout])) = false ∧
    validTrace (swapToBefore .phase2Agriculture .humanCreationFeral allEvents) = false ∧
    validTrace (swapToBefore .inannaMeToUruk .humanCreationFeral allEvents) = false ∧
    validTrace (swapToBefore .enmerkarDividedTongues .enkiWorldOrderAllotment allEvents) = false ∧
    validTrace (swapToBefore .hammurabiDelegatedCode .postFloodKingshipEtana allEvents) = false ∧
    validTrace (swapToBefore .deathOfBilgames .gilgamesh allEvents) = false ∧
    validTrace (swapToAfter .dilmunPlantsRib .humanCreationFeral allEvents) = false ∧
    validTrace (swapToAfter .dilmunPlantsRib .serpentStealsPlant allEvents) = false ∧
    validTrace (swapToBefore .drunkenWager .inannaMeToUruk allEvents) = false ∧
    validTrace (swapToBefore .gilgamesh .flood allEvents) = false ∧
    validTrace (allEvents ++ [.overpopulationClamor]) = false := by
  decide

/-- Conservative Stratum 0 -> Stratum 1 extension predicate (`Atrahasis` I birth-brick/marriage
    adds detail consistent with `Enki & Ninmah` womb gestation rather than conflicting with it). -/
def conservativeBirthBrickConsistent (hasWombGestation hasMarriageBirthBrick : Bool) : Bool :=
  !hasMarriageBirthBrick || hasWombGestation

/-- **Test 5 (Stratum 0–2 Witness Stratification, Conservative Extension, & Schedule Flexibility):** -/
theorem test_stratum0_to_2_witness_checks :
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

theorem test_dilmun_transfer_and_oxidation :
    (match runTrace [] [.earthAndWater, .greatOxidation, .preHumanCosmos, .watchersBearEarthLabor] with
     | some wBefore =>
       let watcherWhileDigging : AgentEnvState :=
         { divineParts := 1, humanParts := 0
         , aerobicEarthBiology := false
         , forcedEarthLabor := holds wBefore .watchersWorking
         , assemblyDecreeExempt := false
         , loc := .earth }
       (relocateToDilmun watcherWhileDigging).isNone &&
       suffersOxidation wBefore watcherWhileDigging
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
        | some moved => !(suffersOxidation wAfter moved)
        | none => false) &&
       (relocateToDilmun ordinaryHuman).isNone &&
       suffersOxidation wAfter ordinaryHuman &&
       (relocateToDilmun gilgameshHybrid).isNone &&
       suffersOxidation wAfter gilgameshHybrid &&
       (match relocateToDilmun ziusudraExempt with
        | some moved => !(suffersOxidation wAfter moved)
        | none => false)
     | none => false) = true := by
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
    -- 4. Pre-GOE Earth: Watchers & Watcher infra fire WITHOUT `aerobicAtmosphere`, whereas humans fail
    validTrace [.earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .kalamboFalls] = true ∧
    validTrace [.earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .laborBreakingPoint, .humanCreationFeral] = false ∧
    -- 5. Before `greatOxidation`, Watchers on Earth suffer zero O2 oxidation
    (match runTrace [] [.earthAndWater, .preHumanCosmos, .watchersBearEarthLabor] with
     | some wPreGOE =>
       suffersOxidation wPreGOE ⟨1, 0, false, holds wPreGOE .watchersWorking, false, .earth⟩ = false
     | none => false) = true ∧
    -- 6. Persisting Watchers support unattributed infra across Paleolithic AND Post-Flood eras
    validTrace (swapToAfter .bruniquelCave .humanCreationFeral allEvents) = true ∧
    validTrace (swapToAfter .globalUnattributedInfra .postFloodEquilibrium allEvents) = true ∧
    -- 7. Watchers stay alive (`watchersExist = true`), permanently relieved (`watchersWorking = false`),
    --    and transition from self-sustaining pre-human economy -> Phase 1 relief -> Flood starvation -> Equilibrium
    (match runTrace [] [.earthAndWater, .preHumanCosmos, .watchersBearEarthLabor],
           runTrace [] [.earthAndWater, .greatOxidation, .preHumanCosmos, .watchersBearEarthLabor, .laborBreakingPoint, .humanCreationFeral],
           runTrace [] (allEvents.takeWhile (· != .postFloodEquilibrium)),
           runTrace [] allEvents with
     | some wPreHuman, some wPhase1, some wDuringFlood, some wEquilibrium =>
       holds wPreHuman .watchersExist && holds wPreHuman .watchersWorking &&
       holds wPreHuman .divineFoodAndBeer && !(holds wPreHuman .humansExist) &&
       !(holds wPreHuman .templeProvisioning) &&
       holds wPhase1 .watchersExist && !(holds wPhase1 .watchersWorking) && !(holds wPhase1 .templeProvisioning) &&
       holds wDuringFlood .watchersExist && !(holds wDuringFlood .watchersWorking) && !(holds wDuringFlood .templeProvisioning) &&
       holds wEquilibrium .watchersExist && !(holds wEquilibrium .watchersWorking) && holds wEquilibrium .templeProvisioning
     | _, _, _, _ => false) = true ∧
    -- 8. Phase 2 (`Sheep & Grain`) requires pre-existing Watcher food/beer knowledge to transfer to humans
    validTrace [.earthAndWater, .preHumanCosmos, .songOfTheHoeEarthSprout, .phase2Agriculture] = false ∧
    validTrace [.earthAndWater, .preHumanCosmos, .watchersBearEarthLabor, .songOfTheHoeEarthSprout, .phase2Agriculture] = true := by
  decide

/-! ### Test 10: Sumerian Creation vs. Mutations Ordering (*Enki & Ninmah* + *Sheep & Grain* + *Inanna & Enki*) -/

theorem test_creation_vs_mutations_ordering :
    -- 1. Mutations (`drunkenWager`) CANNOT precede viable worker creation (`humanCreationFeral`)
    validTrace (swapToBefore .drunkenWager .humanCreationFeral allEvents) = false ∧
    -- 2. Mutations CANNOT happen right at Day-1 feral rollout before Phase 2 human grain/sheep/weaving (`sheepAndWeaving`)
    validTrace (swapToBefore .drunkenWager .phase2Agriculture allEvents) = false ∧
    -- 3. Mutations CANNOT precede Uruk urban court offices (`inannaMeToUruk`)
    validTrace (swapToBefore .drunkenWager .inannaMeToUruk allEvents) = false ∧
    -- 4. Causal DAG strictly resolves the order: humans made -> Phase 2 -> Uruk court -> mutations
    causallyPrecedes allEvents .humanCreationFeral .drunkenWager = true ∧
    causallyPrecedes allEvents .phase2Agriculture .drunkenWager = true ∧
    causallyPrecedes allEvents .inannaMeToUruk .drunkenWager = true ∧
    causallyPrecedes allEvents .drunkenWager .humanCreationFeral = false ∧
    -- 5. Mutations do NOT cause `feralStage` or `overpopulationClamor`
    causallyPrecedes allEvents .drunkenWager .overpopulationClamor = false ∧
    -- 6. Valid whether `drunkenWager` sits before `overpopulationClamor` or immediately after `inannaMeToUruk`
    validTrace (swapToAfter .drunkenWager .inannaMeToUruk allEvents) = true := by
  decide

/-! ### Test 11: Strata 1–7 Structural Puzzles (Ark Shape, Ugarit 4->2 Collapse, Gen 3/Numbers/Deut 32:8/1 Enoch) -/

inductive HullShape | roundCoracle | rectangularBarge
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
  ]

theorem test_strata1_to_7_defeat_registry :
    (discoverContradictions witnessAssertions).length = 29 ∧
    (resolveContradictions witnessAssertions).length = 28 ∧
    (unresolvedPositiveTies witnessAssertions).length = 0 ∧
    (discoverPeerConflicts witnessAssertions).length = 1 ∧
    (resolveContradictions witnessAssertions).all (fun r =>
      0 < stratum r.rejected.src &&
      stratum r.winner.src < stratum r.rejected.src &&
      witnessDefeats r.winner.src r.rejected.src &&
      !(witnessDefeats r.rejected.src r.winner.src)) = true := by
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
  | .geologicRecord   => "Geologic & Archaeological Record (Obs -2)"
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
  | .apkalluTexts     => "Apkallu / Erra Epic & Bit Meseri (Stratum 3)"
  | .hesiod           => "Hesiod Theogony & Works and Days (Stratum 3)"
  | .genesis          => "Genesis (Stratum 4)"
  | .numbers          => "Numbers (Stratum 4)"
  | .dssDeut32_8      => "4QDeut^j / LXX Deut 32:8 (Stratum 4)"
  | .job              => "Job 38 (Stratum 4)"
  | .psalms           => "Psalms 82 / 89 (Stratum 4)"
  | .dssEnoch         => "Qumran Aramaic 1 Enoch (Stratum 5)"
  | .dssGiants        => "Qumran Book of Giants 4Q530 (Stratum 5)"
  | .dssJubilees      => "Qumran Jubilees 4QJub (Stratum 5)"
  | .daniel           => "Daniel (Stratum 5)"
  | .masoreticRedaction => "Masoretic Redaction (Stratum 5)"
  | .newTestament     => "New Testament Jude / 2 Peter (Stratum 6)"
  | .parablesEnoch    => "Parables of Enoch 69:6 (Stratum 6)"
  | .apollodorus      => "Pseudo-Apollodorus Bibliotheca (Stratum 6)"
  | .augustine        => "Augustine (Stratum 7)"

def fluentPhrase : Fluent → String
  | .earthWaterReady       => "Earth has liquid surface water"
  | .aerobicAtmosphere     => "oxidizing atmosphere exists"
  | .councilActive         => "pre-human cosmic council (Assembly of 50) is active"
  | .enlilInKur            => "Enlil is banished in Kur"
  | .enlilExecutiveActive  => "Enlil exercises restored executive authority"
  | .artifactBackedExec    => "executive authority is backed by the Tablet of Destinies"
  | .dilmunHealed          => "Enki is healed by Ninti in Dilmun"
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
  | .earthAndWater           => "Earth Forms Liquid Surface Water"
  | .greatOxidation          => "Great Oxidation Event Establishes Aerobic Atmosphere"
  | .preHumanCosmos          => "Pre-Human Cosmos, Dilmun, Kur & the Plural Council"
  | .dilmunPlantsRib         => "Dilmun Eight Plants & Rib/Ninti Healing (Pre-Human, No Serpent)"
  | .enlilBanished           => "Council Law: Enlil Arrested & Banished to Kur"
  | .enlilRestored           => "Enlil Restored Under Council Law"
  | .anzuTabletOfDestinies   => "Anzu & the Tablet of Destinies (Transferable Executive Office)"
  | .watchersBearEarthLabor  => "Watchers (dingir tur-tur) Bear Earth Canal Labor"
  | .kalamboFalls            => "Watcher-Default Site: Kalambo Falls"
  | .bruniquelCave           => "Watcher-Default Site: Bruniquel Cave"
  | .globalUnattributedInfra => "Watcher-Default Sites: 19 of 21 Global Infrastructure Projects"
  | .laborBreakingPoint      => "Ditch-Digging Breaking Point & Peaceful Appeal via Nammu"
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
  | .earthAndWater =>
    "Earth establishes liquid surface water (geologic baseline, 4.54–4.374 Ga), forming the non-negotiable physical prerequisite for surface work and biology."
  | .greatOxidation =>
    "The Great Oxidation Event fills the atmosphere with free oxygen, establishing the aerobic floor needed before complex human biology can operate."
  | .preHumanCosmos =>
    "Before any humans appear, the cosmos already contains the primordial waters (Nun / Apsu), Dilmun, Kur, and a plural governing council (the Assembly of Fifty). Governance is institutional rather than solitary."
  | .dilmunPlantsRib =>
    "In pre-human Dilmun, Enki eats eight plants grown by Ninhursag and suffers eight ailments—including his rib (ti)—which Ninhursag heals by birthing Ninti (Lady of the Rib / Lady who makes live). No humans and no serpent exist here."
  | .enlilBanished =>
    "Chief executive Enlil is himself bound by council law: in the Assembly of Fifty (Enki & Ninhursag presiding), he is arrested and temporarily banished to Kur."
  | .enlilRestored =>
    "Enlil's exile ends and his executive authority is restored under council law. Only after this restoration can executive-backed culls, the Flood oath, or the Anzu crisis take place."
  | .anzuTabletOfDestinies =>
    "Anzu steals the Tablet of Destinies, proving that Enlil's executive authority is a transferable institutional artifact rather than omnipotence, and promoting Ninurta. Because its prerequisites are active both pre- and post-Flood, the model leaves its exact placement relative to the Flood open."
  | .watchersBearEarthLabor =>
    "Non-human junior gods—the Watchers (dingir tur-tur)—dig canals and sustain the divine economy on the watery Earth, producing food and beer for themselves and the gods before humans exist. Crucially, unlike mortals, Watchers retain the ability to transfer to non-aging Dilmun and escape Earth oxidation, while whether dingir tur-tur were biological offspring of senior gods or subordinate rank stays strictly open at Stratum 0."
  | .kalamboFalls =>
    "Kalambo Falls (476 ka; interlocking structural timber and Acheulean tools) has zero human remains. Under the direct-evidence rule, it sits strictly on the Watcher branch with zero causal connection to human creation or African hominids—preventing raw dates from chaining Watcher timber into the human lineage."
  | .bruniquelCave =>
    "Bruniquel Cave (176.5 ka; ~400 stalagmite ring structures 336 m underground) lacks direct human evidence and sits on persisting Watchers."
  | .globalUnattributedInfra =>
    "Nineteen of twenty-one catalogued global rock-cut mines, cisterns, wells, mounds, and early canals (including five pre-3000 BCE American sites) lack direct human proof and default to persisting Watchers—who were never killed off or removed."
  | .laborBreakingPoint =>
    "Forty-year-scale canal toil reaches a breaking point. Rather than staging an armed siege (later Stratum 1 Atrahasis imagery defeated by Stratum 0 Enki & Ninmah), the Watchers petition peacefully through Nammu to Enki for substitute laborers."
  | .humanCreationFeral =>
    "Enki, Nammu, and seven birth-goddesses build the initial human cohort via womb-gestation, relieving the Watchers from canal labor so Watchers can withdraw to Dilmun and escape Earth oxidation. Built atop Earth's oxidizing atmosphere, humans lack free Dilmun transfer and remain bound to oxidizing Earth. Humanity rolls out naked, helpless, feral, and fertile from Day 1—surviving and breeding forward because no text records their extermination."
  | .songOfTheHoeEarthSprout =>
    "The Song of the Hoe describes humans sprouting from the earth at Uzumua via Enlil's pickaxe. Because it conflicts with Enki & Ninmah and Atrahasis womb-gestation, the engine marks it mutually exclusive with wombGestated rather than silently mixing mechanisms."
  | .earlyAfricanHomo =>
    "On the biological branch of fertile feral humanity sit the deep-time African Homo and Homo erectus precursors, modeled downstream of feral creation without letting raw dates invert Watcher infrastructure."
  | .archaicEurasians =>
    "Archaic Eurasians branch out of Africa as a parallel lineage rather than an ancestor of Moroccan Homo sapiens (Jebel Irhoud)."
  | .homoSapiens =>
    "Anatomically modern Homo sapiens (Jebel Irhoud through Out-of-Africa dispersal, Sahul, the Americas, symbolic art, and ancient DNA diversity) unfolds downstream of the feral biological branch."
  | .nazletKhater =>
    "The NK2 skeleton at Nazlet Khater 4 provides direct fossil proof of a Homo sapiens miner, tying this mine directly to the human branch rather than Watcher default."
  | .phase2Agriculture =>
    "Watchers already grew food and brewed beer for themselves before humans existed; rather than destroying or replacing feral humanity, the gods transfer pre-existing Sheep (wool and weaving) and Grain (farming, bread, and beer) knowledge down to surviving humans, inaugurating human temple provisioning without any sin-gated Fall."
  | .adapaMissedImmortality =>
    "At Eridu—grounded on Phase 2 bread, beer, and urban temple priesthood—Adapa obeys Enki's warning and misses immortality without rebellious disobedience. This sits downstream of Phase 2 without forcing a rigid sequence against Uruk or Anzu."
  | .inannaMeToUruk =>
    "Civilizational decrees (me: kingship, priesthood, and crafts) transfer openly from Eridu to Uruk via a drunken Enki gifting them to Inanna—establishing legitimate institutional transmission and defeating later Watchers-theft polemics."
  | .enkiWorldOrderAllotment =>
    "Once Earth water, Phase 2 agriculture, and council order are in place, Enki allots distinct lands, rivers, pastures, and crafts across the human world."
  | .enmerkarDividedTongues =>
    "Working downstream of urban Uruk and Enki's territorial allotments, Enki alters humanity's single primeval speech into diverse tongues—without any rebel Tower of Babel episode."
  | .drunkenWager =>
    "Watchers already brewed beer pre-humanly, but only once human sheep/weaving and Uruk kingship/court offices exist does Enki and Ninmah's drunken wager occur inside running urban society: Ninmah forms six impaired humans whom Enki places in existing civic roles, while Enki forms decrepit Umul whom Ninmah cannot heal—proving Ninmah was non-infallible (drunk or sober) and grounding frailty and disability inside creation without sin."
  | .scorpionMacehead =>
    "The Scorpion Macehead canal depicts royal hydraulic construction and ties directly to Uruk-level human kingship rather than Watcher default."
  | .overpopulationClamor =>
    "Because Day-1 fertility had no built-in cap—and Umul-style aging could not halt net population growth—uncapped human numbers expand until their clamor (rigmu) overwhelms the council."
  | .threeSabotagedCulls =>
    "With Enlil restored as executive under council order, Enlil attempts three 1,200-year culls (Namtar plague, Adad drought, and sea blockade); Enki sabotages each one until the Assembly swears a collective Flood oath."
  | .flood =>
    "Split agency inside the council (Enki ≠ Enlil) lets Enki bypass the Flood oath via a reed wall, instructing Ziusudra/Atrahasis to build a round reed-and-bitumen coracle (OB Ark Tablet MS 3026). The 7-day storm halts temple offerings and plunges the gods into hunger—proving the two-workforce deadlock where humans are structurally needed unless Watchers return to hard labor."
  | .postFloodEquilibrium =>
    "Neither Enki nor Enlil is executed; instead the council installs the unique stable equilibrium: Watchers remain retired, temple provisioning resumes, Ziusudra is settled in Dilmun quarantine, and humanity continues under permanent fertility caps and lifespan decay—closing off any repeat of uncapped pre-Flood clamor."
  | .postFloodKingshipEtana =>
    "Kingship descends anew from heaven to Kish (Sumerian King List and OB Etana), renewing post-Flood political order alongside Etana's quest for the plant of birth."
  | .hammurabiDelegatedCode =>
    "Hammurabi's Code (Sb 8) explicitly frames civil authority as a layered royal mandate under Enlil, Anu, and Marduk over the black-headed people (salmat qaqqadim), linking Uruk institutions and post-Flood Kish succession."
  | .gilgamesh =>
    "In post-Flood Uruk I, 2/3-divine Gilgamesh demonstrates benign post-Flood divine-human hybrids whose divine genetic signal dilutes below one base pair after 33+ generations of outbreeding, directly defeating later Stratum 5 Enochic Nephilim demonization. Crucially, even 2/3 divine ancestry does not grant the Watcher ability to stay in Dilmun or escape Earth oxidation: Gilgamesh visits quarantined Ziusudra temporarily but returns bound to oxidizing Earth."
  | .serpentStealsPlant =>
    "Only here—strictly after the Flood and separated by multiple eras from pre-human Dilmun—does the serpent first enter the story (Gilgamesh XI), stealing the retrieved plant of youth while Gilgamesh bathes."
  | .deathOfBilgames =>
    "Enlil rules that even 2/3-divine Gilgamesh must die and take office as judge of shades in Kur (Death of Bilgames, ETCSL 1.8.1.3), sealing the post-Flood boundary between mortals and immortals."

def renderWalkedEntry (hasse : List (Event × Event)) (idx : Nat) (depth : Nat) (ev : Event) : IO Unit := do
  let s := specOf ev
  let parents := hasseParents hasse ev
  let reqStr :=
    if parents.isEmpty then
      "None (Root node in walked Hasse DAG)"
    else
      String.intercalate "; " (parents.map plainTitle)
  let epochStr :=
    if s.preFalse.isEmpty then ""
    else s!" | **Must still be false (epoch guard, not causal parent):** {String.intercalate "; " (s.preFalse.map fluentPhrase)}"
  let resetStr :=
    if s.delEffects.isEmpty then ""
    else s!" | **Flips false:** {String.intercalate "; " (s.delEffects.map fluentPhrase)}"
  IO.println s!"**{idx}. {plainTitle ev}** *[{sourceLabel s.src} | Hasse depth {depth}]*"
  IO.println ""
  IO.println s!"{plainProse ev}"
  IO.println ""
  IO.println s!"- *Walked prerequisites:* {reqStr}{epochStr}{resetStr}"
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
  let isOk := validTrace allEvents
  IO.println "# The Origin (Plain-English Narrative — Traversed from FloodWatchers Rules)"
  IO.println ""
  IO.println s!"Auto-generated by traversing the verified STRIPS state-machine and runtime-provenance Hasse DAG in [FloodWatchers.lean](file:///Users/reinman/work/solaris/FloodWatchers.lean) (`validTrace = {isOk}`, `{allEvents.length}` canonical Stratum 0–2 events, `{hasse.length}` direct Hasse causal edges, `{roots.length}` walked roots)."
  IO.println ""
  IO.println "> **Traversal invariants enforced by the rules:**"
  IO.println "> 1. **Zero raw-date edges:** Dependencies arise only when an earlier event sets a world fluent required by a later event."
  IO.println "> 2. **Witness defeat applies strictly above Stratum 0:** Stratum `-2`, `-1`, and `0` records are checked for consistency and causal dependency rather than textual defeat."
  IO.println "> 3. **Epoch guards ≠ causal parents:** Required absences (`preFalse`) prevent invalid orderings (such as Dilmun after humans or serpents, or a second clamor after fertility caps) without drawing false causal arrows."
  IO.println "> 4. **Infrastructure without direct human proof defaults to Watchers:** Sites with `directHuman = none` attach strictly to Watchers with zero human causal edges."
  IO.println ""
  IO.println "---"
  IO.println ""
  IO.println "## Walked Dependency Narrative (Pre-Order Hasse Traversal)"
  IO.println ""
  let mut counter := 1
  for r in roots do
    IO.println s!"### Root Branch: {plainTitle r}"
    IO.println ""
    counter ← printWalkedSubtree hasse counter 0 r
    IO.println ""
  IO.println "---"
  IO.println ""
  IO.println "## Exclusive Variants, Open Questions & Verified Stratum 0–2 Checks"
  IO.println ""
  IO.println "- **Dilmun Transfer & Earth Oxidation Test Outcomes (`test_dilmun_transfer_and_oxidation`):**"
  IO.println "  - **Watcher during Earth canal toil:** `relocateToDilmun` blocked while `watchersWorking = true` -> exposed to Earth oxidation."
  IO.println "  - **Watcher after human labor relief (`watchersWorking = false`):** `relocateToDilmun` succeeds -> transfers to non-aging Dilmun and escapes Earth O₂ senescence (while retaining `watchersExist = true` for unattributed infra)."
  IO.println "  - **Pure Human (`humanParts = 1`, `assemblyDecreeExempt = false`):** `relocateToDilmun` rejected -> remains bound to oxidizing Earth (with only quarantined Ziusudra moving to Dilmun via formal Assembly decree)."
  IO.println "  - **2/3-Divine Hybrid (`Gilgamesh`, `divineParts = 2`, `humanParts = 1`, `assemblyDecreeExempt = false`):** `relocateToDilmun` rejected despite `2/3` divine ancestry and visiting Ziusudra -> ages in oxidizing Earth, dilutes `< 1` bp in `33+` generations, and dies to Kur."
  IO.println s!"- **Taphonomic & Genetic Dilution Tests (`test_taphonomic_and_outbreeding_tests`):** `50`/`70`/`200` Watchers at `10,000:1` yield `{expectedRecoveredFossils 50 10000}` expected body fossils; `{outbredExpectedBp humanGenomeBp 33}` expected autosomal bp survive after `33` outbred generations."
  IO.println s!"- **21-Site Infra Catalog & Engineering-Skill Tests (`test_infra_catalog_and_engineering_skill`):** `prehistoricInfraCatalog` (`{prehistoricInfraCatalog.length}` sites) resolves to `{(prehistoricInfraCatalog.filter (fun s => inferSiteBuilder s == .attestedHuman)).length}` human-proof sites (`Nazlet Khater 4`, `Scorpion Macehead Canal`) and `{(prehistoricInfraCatalog.filter (fun s => inferSiteBuilder s == .watcherDefault)).length}` Watcher-default sites (all `{(prehistoricInfraCatalog.filter (fun s => s.isAmericas)).length}` American sites included); engineering-skill checks derive Enki as master, Ninmah as non-infallible, and junior Watchers/feral humans as non-master regardless of whether `dingir tur-tur` parentage is biological or rank-based."
  IO.println s!"- **Sumerian Creation vs. Mutations Order (`test_creation_vs_mutations_ordering`):** Even though *Enki & Ninmah* narrates lines 24–49 (worker creation) straight into lines 50–141 (beer feast, 6 impaired forms + Umul), traversal rejects placing mutations before `humanCreationFeral` (`false`), during `feralStage` before `phase2Agriculture` (`false`), or before `inannaMeToUruk` (`false`), forcing `humanCreationFeral -> phase2Agriculture -> inannaMeToUruk -> drunkenWager` while `drunkenWager -> overpopulationClamor = {causallyPrecedes allEvents .drunkenWager .overpopulationClamor}`."
  IO.println s!"- **Mutually Exclusive Stratum 0 Mechanism ({plainTitle .songOfTheHoeEarthSprout}):** {plainProse .songOfTheHoeEarthSprout}"
  IO.println s!"- **Causal Isolation Confirmed by Traversal:**"
  IO.println s!"  - `dilmunPlantsRib -> humanCreationFeral`: `{causallyPrecedes allEvents .dilmunPlantsRib .humanCreationFeral}` and `dilmunPlantsRib -> serpentStealsPlant`: `{causallyPrecedes allEvents .dilmunPlantsRib .serpentStealsPlant}` (pre-human Dilmun stays isolated from humans and from the post-Flood serpent via `humansExist = false` alone)."
  IO.println s!"  - `kalamboFalls` vs. human lineage (`kalamboFalls -> humanCreationFeral` = `{causallyPrecedes allEvents .kalamboFalls .humanCreationFeral}`, `humanCreationFeral -> kalamboFalls` = `{causallyPrecedes allEvents .humanCreationFeral .kalamboFalls}`, `earlyAfricanHomo -> kalamboFalls` = `{causallyPrecedes allEvents .earlyAfricanHomo .kalamboFalls}`, `kalamboFalls -> homoSapiens` = `{causallyPrecedes allEvents .kalamboFalls .homoSapiens}`)."
  IO.println s!"  - `archaicEurasians -> homoSapiens`: `{causallyPrecedes allEvents .archaicEurasians .homoSapiens}` (parallel branch, not ancestor of Jebel Irhoud)."
  IO.println s!"  - `flood -> anzuTabletOfDestinies`: `{causallyPrecedes allEvents .flood .anzuTabletOfDestinies}` | `serpentStealsPlant -> deathOfBilgames`: `{causallyPrecedes allEvents .serpentStealsPlant .deathOfBilgames}` (Stratum 0 `Bilgames` mortality does not depend on Stratum 2 `Gilgamesh XI` serpent)."
  IO.println "- **Witness Stratification Checks (`witnessDefeats`, active only for `0 < stratum later`):**"
  IO.println s!"  - `geologicRecord -> pyramidTexts`: `{witnessDefeats .geologicRecord .pyramidTexts}` | `pyramidTexts -> enkiAndNinmah`: `{witnessDefeats .pyramidTexts .enkiAndNinmah}` (no defeat below Stratum 1)."
  IO.println s!"  - `enkiAndNinmah -> atrahasis`: `{witnessDefeats .enkiAndNinmah .atrahasis}` (peaceful Nammu appeal defeats armed siege rewrite)."
  IO.println s!"  - `pyramidTexts -> atrahasis`: `{witnessDefeats .pyramidTexts .atrahasis}` (earliest attested divine-creation stratum prior to *Wê-ila* slaughter motif)."
  IO.println s!"  - `atrahasis -> gilgameshSB`: `{witnessDefeats .atrahasis .gilgameshSB}` (collective council oath and Nintu complicity defeat Stratum 2 solo-Enlil blame shift)."
  IO.println s!"  - `enkiWorldOrder -> ugarit`: `{witnessDefeats .enkiWorldOrder .ugarit}` | `enkiAndNinmah -> heavenlyCow`: `{witnessDefeats .enkiAndNinmah .heavenlyCow}`."
  let rejections := resolveContradictions witnessAssertions
  let peers := discoverPeerConflicts witnessAssertions
  IO.println s!"- **Contradiction Resolution Rule:** Whenever two witnesses contradict (`a.topic == b.topic && a.stance != b.stance`), **we always take the earlier stratum** (`0 < stratum later && stratum earlier < stratum later`). Discovered `{rejections.length}` defeated later claims and `{peers.length}` non-defeated Stratum `≤ 0` peer clash (`(unresolvedPositiveTies witnessAssertions).length = 0`)."
  IO.println ""
  IO.println "---"
  IO.println ""
  IO.println "## Contradictions & Rejected Claims (Traversed from `FloodWatchers` — Always Taking Earlier)"
  IO.println ""
  IO.println "| # | Topic / Rejected Later Claim | Accepted Earlier Witness | Rejected Later Witness | Contradiction Summary |"
  IO.println "|---|---|---|---|---|"
  for r in rejections do
    IO.println s!"| {r.rejected.caseId} | {r.rejected.title} | {sourceLabel r.winner.src} (`{stratum r.winner.src}`) | {sourceLabel r.rejected.src} (`{stratum r.rejected.src}`) | **{r.winner.stance}** defeats **{r.rejected.stance}** — {r.rejected.detail} |"
  IO.println ""
  for (p1, p2) in peers do
    IO.println s!"- **Peer / Pre-Witness Mutual Exclusion (`{p1.topic}`):** {sourceLabel p1.src} (`{p1.stance}`) vs. {sourceLabel p2.src} (`{p2.stance}`) — equal/non-positive strata do not trigger witness defeat (`stratum ≤ 0`); resolved structurally via mutually exclusive fluency (`wombGestated`)."

def printRejectedMarkdown : IO Unit := do
  let rejections := resolveContradictions witnessAssertions
  let peers := discoverPeerConflicts witnessAssertions
  IO.println "# Rejected Claims (Traversed from FloodWatchers Rules)"
  IO.println ""
  IO.println s!"Auto-generated by running the automated contradiction resolver (`discoverContradictions` / `resolveContradictions`) in [FloodWatchers.lean](file:///Users/reinman/work/solaris/FloodWatchers.lean). Rule: **where we find contradictions, we always take the earlier witness** (`0 < stratum later && stratum earlier < stratum later`). Discovered `{rejections.length}` resolved witness defeats across Strata `1–7` (zero unresolved ties above Stratum `0`) plus `{peers.length}` Stratum `0` peer conflict."
  IO.println ""
  for st in [1, 2, 3, 4, 5, 6, 7] do
    let group := rejections.filter (fun r => stratum r.rejected.src == st)
    IO.println s!"## Stratum {st}"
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
