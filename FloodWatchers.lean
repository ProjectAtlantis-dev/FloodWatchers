/-!
# Genesis, Eden, Flood, Numbers, Daniel, Jubilees and 1 Enoch in Lean 4

These are formalizations of claims about the passages, not of the passages themselves.
Each interpretation is stated as a set of premises, and Lean checks what follows from them.

1. `Chronology`: Genesis 5 & 11 ages (MT vs. LXX), the Flood, and Genesis 6:3 (120 years).
2. `Nephilim`: the Numbers 13:33 puzzle as a contradiction, plus models of the readings
   that resolve it.
3. `Creation`: "Let us make man" (Gen 1:26) versus "God created" (Gen 1:27).
4. `RealmAndBoundary`: heaven/earth boundaries, Eden's cherubim (Gen 3:24), faithful Watchers
   (Daniel 4), and fallen Watchers (1 Enoch 6–15, Jude 6, 2 Peter 2:4).
5. `OriginOfSin`: reconciling Eden (Gen 3) against Azazel / the Watchers (1 Enoch 10:8, 69:6).
6. `FloodAndSpirits`: reconciling total flesh destruction (Gen 7:23) and bound Watchers
   (1 Enoch 10) with post-flood evil (Gen 8:21, 1 Enoch 15, Jubilees 10).
7. `ForbiddenKnowledge`: the Hermon oath, Watcher-taught arts (1 Enoch 7–8), and the
   denied intercession of Enoch (1 Enoch 14–16).
8. `TextualPrecedence`: chronological weighting ("earlier text always outweighs later text")
   resolving conflicts across Torah, Psalms/Job, 1 Enoch, Jubilees, and the Dead Sea Scrolls.
9. `HumanCreation`: Genesis 1 vs. Genesis 2 ordering, dust-and-breath vs. Watcher spirit
   (1 Enoch 15:4–7), Tree of Life mortality (Gen 3:22), and Qumran (`4QJub`, `4Q417`).
10. `GreekMythos`: structural comparison of Prometheus vs. Azazel (forbidden *techne* &
    binding/Tartarus), Pandora vs. Eden/Eve, and Deucalion's Flood vs. Noah's Ark.
11. `MesopotamianParallels`: *Apkallu* sages vs. Watchers, Enmeduranki vs. Enoch (7th),
    *Atrahasis* human creation & Flood vs. Genesis, and *Gilgamesh* XI's serpent & plant of youth.
12. `RedactionAndCensorship`: *lectio difficilior* ("later texts default-assumed to clean up
    or censor uncomfortable earlier logic"), unifying Deut 32:8, Ark lineage, Flood warner,
    and Prometheus/Azazel.
13. `ClayAndCommitteeBlood`: Stratum 1 *Atrahasis* I / *Enuma Elish* VI creation recipe
    (clay + slain rebel committee member `We-ilu` / `Kingu`), deriving mortality, enduring
    spirit (*eṭemmu*), rebellious intelligence (*ṭēmu*), and Watcher–human compatibility.
14. `SumerianStratum`: Stratum 0 Sumerian texts (*Enki and Ninmah*, *Enki and Ninhursag*,
    *Eridu Genesis*, *Song of the Hoe*), comparing the earliest divine-labor & Dilmun/Ninti
    traditions against *Atrahasis* and Genesis.
15. `EarlyBronzeStrata`: Stratum 1 first-principles rules from Ugarit (4-tier → 2-tier
    pantheon collapse), *Gilgamesh* (2/3-divine hybrid ratio), Finkel's Ark Tablet, and
    Maker ≠ Flood-Sender agency.
16. `HumanBaselines`: formalizes the "earliest uncontradicted text = baseline" rule and
    encodes the four Stratum 0–1 human baselines (*Gilgamesh* Enkidu, *Adapa*, *Kur*,
    and *Sumerian King List* lifespan decay).
17. `PreHumanEpoch`: strictly Stratum 0 epoch that entirely precedes humanity (`∀ x, ¬ Human x`),
    containing Apsu, Dilmun, the Assembly of 50, senior/junior gods, womb-goddesses, and
    the canal-digging crisis that triggers human creation.

The file uses only Lean core (no Mathlib). Check it with `lean FloodWatchers.lean`.
-/

/-! ## 1. Chronology of Genesis 5 -/

namespace Chronology

structure Patriarch where
  name      : String
  ageAtNext : Nat   -- age when the next man in the line was born
  lifespan  : Nat
  deriving Repr, Inhabited

/-- Genesis 5:3–32. For Noah, `ageAtNext` is 500 (Gen 5:32). -/
def line : List Patriarch := [
  ⟨"Adam",       130, 930⟩,
  ⟨"Seth",       105, 912⟩,
  ⟨"Enosh",       90, 905⟩,
  ⟨"Kenan",       70, 910⟩,
  ⟨"Mahalalel",   65, 895⟩,
  ⟨"Jared",      162, 962⟩,
  ⟨"Enoch",       65, 365⟩,
  ⟨"Methuselah", 187, 969⟩,
  ⟨"Lamech",     182, 777⟩,
  ⟨"Noah",       500, 950⟩ ]

/-- Year of birth of the `n`-th patriarch, counted from creation (Anno Mundi). -/
def birthYear (n : Nat) : Nat :=
  (line.take n).foldl (fun acc p => acc + p.ageAtNext) 0

def deathYear (n : Nat) : Nat := birthYear n + (line[n]!).lifespan

/-- Gen 7:6: Noah was 600 when the flood came. -/
def floodYear : Nat := birthYear 9 + 600

/-- Traditional dating of the flood: AM 1656. -/
theorem flood_in_1656 : floodYear = 1656 := rfl

/-- Methuselah dies in the year of the flood. -/
theorem methuselah_dies_in_flood_year : deathYear 7 = floodYear := rfl

/-- Lamech, Noah's father, dies five years before the flood. -/
theorem lamech_dies_five_years_before : floodYear - deathYear 8 = 5 := rfl

/-- Jude 14: "Enoch, the seventh from Adam" (counting Adam as first). -/
theorem enoch_seventh_from_adam : (line[6]!).name = "Enoch" := rfl

/-- 1 Enoch 6:6: the Watchers *descend* "in the days of Jared".
    Humans already existed when they descended, since Jared is born in AM 460
    (even though Watchers precede humans in *creation*; see `Creation.watchers_precede_humans`). -/
theorem humans_exist_before_watchers : 0 < birthYear 5 := by decide

/-- Adam is still alive when Jared is born. -/
theorem adam_alive_at_jareds_birth : birthYear 5 < deathYear 0 := by decide

/-- Enoch is taken (AM 987) 57 years after Adam's death (AM 930) and 669 years before the flood. -/
theorem enoch_taken_between_adam_and_flood :
    deathYear 0 < deathYear 6 ∧ deathYear 6 < floodYear := by decide

/-- Jared's life overlaps both Adam and Enoch. -/
theorem jared_overlaps_adam_and_enoch :
    birthYear 5 < deathYear 0 ∧ birthYear 6 < deathYear 5 := by decide

/-- Genesis 11:10–26 post-flood patriarch lifespans (Masoretic text). -/
def postFloodLine : List Patriarch := [
  ⟨"Shem",       100, 600⟩,
  ⟨"Arpachshad",  35, 438⟩,
  ⟨"Shelah",      30, 433⟩,
  ⟨"Eber",        34, 464⟩,
  ⟨"Peleg",       30, 239⟩,
  ⟨"Reu",         32, 239⟩,
  ⟨"Serug",       30, 230⟩,
  ⟨"Nahor",       29, 148⟩,
  ⟨"Terah",       70, 205⟩ ]

/-- Gen 6:3 ("his days shall be 120 years") cannot be a strict post-flood lifespan cap
    without contradicting Genesis 11 (e.g. Shem lives 600 years). -/
theorem gen6_3_not_lifespan_cap :
    ∃ p, p ∈ postFloodLine ∧ p.lifespan > 120 :=
  ⟨⟨"Shem", 100, 600⟩, List.Mem.head _, by decide⟩

/-- Septuagint (LXX, Codex Alexandrinus) Genesis 5 ages, where Methuselah begets Lamech at 167. -/
def lineLXX : List Patriarch := [
  ⟨"Adam",       230, 930⟩,
  ⟨"Seth",       205, 912⟩,
  ⟨"Enosh",      190, 905⟩,
  ⟨"Kenan",      170, 910⟩,
  ⟨"Mahalalel",  165, 895⟩,
  ⟨"Jared",      162, 962⟩,
  ⟨"Enoch",      165, 365⟩,
  ⟨"Methuselah", 167, 969⟩,
  ⟨"Lamech",     188, 753⟩,
  ⟨"Noah",       500, 950⟩ ]

def birthYearLXX (n : Nat) : Nat :=
  (lineLXX.take n).foldl (fun acc p => acc + p.ageAtNext) 0

def deathYearLXX (n : Nat) : Nat := birthYearLXX n + (lineLXX[n]!).lifespan

def floodYearLXX : Nat := birthYearLXX 9 + 600

/-- Famous LXX textual puzzle: Methuselah dies 14 years *after* the LXX flood (AM 2256 vs 2242). -/
theorem lxx_methuselah_survives_flood_by_14 : deathYearLXX 7 - floodYearLXX = 14 := rfl

end Chronology


/-! ## 2. The Nephilim puzzle (Genesis 6–7 and Numbers 13:33) -/

namespace Nephilim

/-- What a reading of the texts must say about who is who. -/
structure Reading where
  Entity      : Type
  Nephil      : Entity → Prop
  OnArk       : Entity → Prop
  BeforeFlood : Entity → Prop   -- alive when the flood came
  AfterFlood  : Entity → Prop   -- alive after the flood

/-- Gen 7:23: of those alive when the flood came, only those on the ark remained. -/
def Gen7_23 (r : Reading) : Prop :=
  ∀ x, r.BeforeFlood x → r.AfterFlood x → r.OnArk x

/-- Gen 7:13: only Noah's family boarded, and none of them was a Nephil. -/
def NoNephilOnArk (r : Reading) : Prop :=
  ∀ x, r.Nephil x → ¬ r.OnArk x

/-- The Enochic view: the Nephilim were only the pre-flood offspring of the Watchers. -/
def OnlyPreFlood (r : Reading) : Prop :=
  ∀ x, r.Nephil x → r.BeforeFlood x

/-- Num 13:33 taken as a true report: Nephilim live in Canaan after the flood. -/
def Num13_33 (r : Reading) : Prop :=
  ∃ x, r.Nephil x ∧ r.AfterFlood x

/-- **The puzzle.** These four premises cannot all be true together. -/
theorem puzzle (r : Reading)
    (h1 : Gen7_23 r) (h2 : NoNephilOnArk r) (h3 : OnlyPreFlood r) :
    ¬ Num13_33 r := by
  intro h
  unfold Num13_33 at h
  cases h with
  | intro x hx => exact h2 x hx.1 (h1 x (h3 x hx.1) hx.2)

/-- A small cast of characters, so each reading can be given a concrete model. -/
inductive Cast
  | noah     -- on the ark
  | giant    -- a pre-flood Nephil
  | ahiman   -- a son of Anak at Hebron (Num 13:22)
  deriving DecidableEq

/-- **Reading A: the spies exaggerated** (Num 13:32 calls it a "bad report").
    Genesis and Enoch hold, so Num 13:33 is false as a statement of fact. -/
def spiesExaggerated : Reading where
  Entity      := Cast
  Nephil      := fun (x : Cast) => x = Cast.giant
  OnArk       := fun (x : Cast) => x = Cast.noah
  BeforeFlood := fun (x : Cast) => x = Cast.noah ∨ x = Cast.giant
  AfterFlood  := fun (x : Cast) => x = Cast.noah ∨ x = Cast.ahiman

theorem spiesExaggerated_consistent :
    Gen7_23 spiesExaggerated ∧ NoNephilOnArk spiesExaggerated ∧
    OnlyPreFlood spiesExaggerated := by
  refine ⟨?_, ?_, ?_⟩
  · intro (x : Cast) (hb : x = Cast.noah ∨ x = Cast.giant)
      (ha : x = Cast.noah ∨ x = Cast.ahiman)
    show x = Cast.noah
    cases hb with
    | inl h => exact h
    | inr h =>
      subst h
      exact ha.elim id (fun h' => nomatch h')
  · intro (x : Cast) (hn : x = Cast.giant) (ho : x = Cast.noah)
    exact nomatch hn.symm.trans ho
  · intro (x : Cast) (hn : x = Cast.giant)
    exact Or.inr hn

/-- In this reading the report in Num 13:33 cannot be literally true. -/
theorem spies_report_false : ¬ Num13_33 spiesExaggerated :=
  puzzle spiesExaggerated
    spiesExaggerated_consistent.1
    spiesExaggerated_consistent.2.1
    spiesExaggerated_consistent.2.2

/-- **Reading B: "and also afterward"** (Gen 6:4), or the Sethite/rulers readings,
    where "Nephilim" names a kind of mighty man who can appear at any time.
    `OnlyPreFlood` is dropped, and Num 13:33 can be true. -/
def alsoAfterward : Reading where
  Entity      := Cast
  Nephil      := fun (x : Cast) => x = Cast.giant ∨ x = Cast.ahiman
  OnArk       := fun (x : Cast) => x = Cast.noah
  BeforeFlood := fun (x : Cast) => x = Cast.noah ∨ x = Cast.giant
  AfterFlood  := fun (x : Cast) => x = Cast.noah ∨ x = Cast.ahiman

theorem alsoAfterward_consistent :
    Gen7_23 alsoAfterward ∧ NoNephilOnArk alsoAfterward ∧ Num13_33 alsoAfterward := by
  refine ⟨?_, ?_, ?_⟩
  · intro (x : Cast) (hb : x = Cast.noah ∨ x = Cast.giant)
      (ha : x = Cast.noah ∨ x = Cast.ahiman)
    show x = Cast.noah
    cases hb with
    | inl h => exact h
    | inr h =>
      subst h
      exact ha.elim id (fun h' => nomatch h')
  · intro (x : Cast) (hn : x = Cast.giant ∨ x = Cast.ahiman) (ho : x = Cast.noah)
    subst ho
    exact hn.elim (fun h => nomatch h) (fun h => nomatch h)
  · show ∃ x : Cast, (x = Cast.giant ∨ x = Cast.ahiman) ∧ (x = Cast.noah ∨ x = Cast.ahiman)
    exact ⟨Cast.ahiman, Or.inr rfl, Or.inr rfl⟩

/-- Reading B does break the Enochic premise. -/
theorem alsoAfterward_not_enochic : ¬ OnlyPreFlood alsoAfterward := by
  intro h
  have h' : Cast.ahiman = Cast.noah ∨ Cast.ahiman = Cast.giant := h Cast.ahiman (Or.inr rfl)
  exact h'.elim (fun e => nomatch e) (fun e => nomatch e)

end Nephilim


/-! ## 3. "Let us make man" (Gen 1:26) and "God created" (Gen 1:27) -/

namespace Creation

structure Scene where
  Entity    : Type
  Divine    : Entity → Prop   -- who counts as God in this reading
  Angel     : Entity → Prop   -- heavenly beings, the Watchers among them
  Addressed : Entity → Prop   -- included in the "us" of 1:26
  Creates   : Entity → Prop   -- who performs the act of 1:27

/-- Gen 1:27: whoever creates is God. Readings differ only on who "God" covers. -/
def Gen1_27 (s : Scene) : Prop := ∀ x, s.Creates x ↔ s.Divine x

/-- 1 Enoch 15: the Watchers are created beings, not God. -/
def AngelsNotDivine (s : Scene) : Prop := ∀ x, s.Angel x → ¬ s.Divine x

/-- In every reading that keeps these two premises, no Watcher is a creator. -/
theorem watchers_not_creators (s : Scene) (h1 : Gen1_27 s) (h2 : AngelsNotDivine s) :
    ∀ x, s.Angel x → ¬ s.Creates x :=
  fun x ha hc => h2 x ha ((h1 x).mp hc)

/-- **Divine-council reading**: God speaks to the heavenly court. -/
inductive Court | god | michael | gabriel | watcher

def divineCouncil : Scene where
  Entity    := Court
  Divine    := fun (x : Court) => x = Court.god
  Angel     := fun (x : Court) => x ≠ Court.god
  Addressed := fun _ => True
  Creates   := fun (x : Court) => x = Court.god

/-- The Watcher is among the "us" being addressed, but does not create. -/
theorem council_watcher_addressed_not_creator :
    divineCouncil.Addressed Court.watcher ∧ ¬ divineCouncil.Creates Court.watcher :=
  ⟨trivial, fun (h : Court.watcher = Court.god) => nomatch h⟩

/-- **Trinitarian reading**: the "us" is Father, Son and Spirit, and all three create. -/
inductive Person | father | son | spirit

def trinity : Scene where
  Entity    := Person
  Divine    := fun _ => True
  Angel     := fun _ => False
  Addressed := fun _ => True
  Creates   := fun _ => True

theorem trinity_gen1_27 : Gen1_27 trinity := fun _ => Iff.rfl

theorem council_gen1_27 : Gen1_27 divineCouncil := fun _ => Iff.rfl

/-- Ordering of creation across Genesis 1, Job 38:4–7, and Jubilees 2:2.
    `none` denotes uncreated / eternal (God); `some d` denotes created on Day `d`. -/
structure CreationOrder where
  Entity    : Type
  Divine    : Entity → Prop
  Watcher   : Entity → Prop
  Human     : Entity → Prop
  CreatedOn : Entity → Option Nat

/-- God is uncreated. -/
def DivineUncreated (o : CreationOrder) : Prop :=
  ∀ x, o.Divine x → o.CreatedOn x = none

/-- Job 38:7 & Jubilees 2:2: Watchers / heavenly beings are created on Day 1
    (before the foundation of the earth). -/
def WatchersDay1 (o : CreationOrder) : Prop :=
  ∀ x, o.Watcher x → o.CreatedOn x = some 1

/-- Genesis 1:26–31 & Jubilees 2:14: Humans are created on Day 6. -/
def HumansDay6 (o : CreationOrder) : Prop :=
  ∀ x, o.Human x → o.CreatedOn x = some 6

/-- A created being `a` precedes a created being `b` in creation order. -/
def Precedes (o : CreationOrder) (a b : o.Entity) : Prop :=
  ∃ da db, o.CreatedOn a = some da ∧ o.CreatedOn b = some db ∧ da < db

/-- **Watchers precede humans** in creation order (Day 1 < Day 6). -/
theorem watchers_precede_humans (o : CreationOrder)
    (hw : WatchersDay1 o) (hh : HumansDay6 o) :
    ∀ w h, o.Watcher w → o.Human h → Precedes o w h := by
  intro w h hwatcher hhuman
  exact ⟨1, 6, hw w hwatcher, hh h hhuman, by decide⟩

/-- Because Watchers are created (`some 1`) and God is uncreated (`none`),
    Watchers are strictly not divine—consistent with 1 Enoch 15. -/
theorem created_watchers_not_divine (o : CreationOrder)
    (hd : DivineUncreated o) (hw : WatchersDay1 o) :
    ∀ x, o.Watcher x → ¬ o.Divine x := by
  intro x hwatcher hdiv
  have h1 : o.CreatedOn x = some 1 := hw x hwatcher
  have h2 : o.CreatedOn x = none := hd x hdiv
  exact nomatch h1.symm.trans h2

/-- Reconciling Job 38:7 / Jubilees 2:2 (Watchers created before humans) with
    1 Enoch 6:6 (Watchers descend in the days of Jared, AM 460):
    creation order (Day 1 < Day 6) and earthly descent (AM 0 < AM 460) both hold. -/
theorem watchers_created_before_humans_descend_after (o : CreationOrder)
    (hw : WatchersDay1 o) (hh : HumansDay6 o) :
    (∀ w h, o.Watcher w → o.Human h → Precedes o w h) ∧
    0 < Chronology.birthYear 5 :=
  ⟨watchers_precede_humans o hw hh, Chronology.humans_exist_before_watchers⟩

inductive CreationCast | god | watcher | adam
  deriving DecidableEq

def genesisJubileesOrder : CreationOrder where
  Entity    := CreationCast
  Divine    := fun x => x = CreationCast.god
  Watcher   := fun x => x = CreationCast.watcher
  Human     := fun x => x = CreationCast.adam
  CreatedOn := fun x => match x with
    | CreationCast.god     => none
    | CreationCast.watcher => some 1
    | CreationCast.adam    => some 6

theorem genesisJubileesOrder_valid :
    DivineUncreated genesisJubileesOrder ∧
    WatchersDay1 genesisJubileesOrder ∧
    HumansDay6 genesisJubileesOrder ∧
    Precedes genesisJubileesOrder CreationCast.watcher CreationCast.adam := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro (x : CreationCast) (h : x = CreationCast.god)
    subst h; rfl
  · intro (x : CreationCast) (h : x = CreationCast.watcher)
    subst h; rfl
  · intro (x : CreationCast) (h : x = CreationCast.adam)
    subst h; rfl
  · exact ⟨1, 6, rfl, rfl, by decide⟩

end Creation


/-! ## 4. Realm boundaries: Eden's Cherubim, Daniel's Watchers, and the Fallen Watchers -/

namespace RealmAndBoundary

inductive Realm
  | heaven
  | earth
  deriving DecidableEq, Repr

/-- Cosmic geography and legal status of beings across Genesis 3, Daniel 4, 1 Enoch, and Jude 6. -/
structure World where
  Entity         : Type
  Watcher        : Entity → Prop   -- heavenly sentinel ('ir / egregoros)
  Human          : Entity → Prop
  ProperRealm    : Entity → Realm
  SentByGod      : Entity → Prop   -- commissioned for an earthly task (Dan 4, Jub 4:15, Gen 3:24)
  MatedWithFlesh : Entity → Prop   -- crossed the heaven/earth boundary (Gen 6:2, 1 Enoch 6–7)
  LeftEstate     : Entity → Prop   -- Jude 6: abandoned proper domain
  Bound          : Entity → Prop   -- 1 Enoch 10, Jude 6, 2 Pet 2:4: confined until judgment

/-- 1 Enoch 15:3–7: Watchers belong to heaven; humans belong to earth. -/
def ProperDomains (w : World) : Prop :=
  (∀ x, w.Watcher x → w.ProperRealm x = Realm.heaven) ∧
  (∀ x, w.Human x → w.ProperRealm x = Realm.earth)

/-- Jude 6 & 1 Enoch 15: a Watcher who takes human wives has abandoned his proper estate. -/
def MatingLeavesEstate (w : World) : Prop :=
  ∀ x, w.Watcher x → w.MatedWithFlesh x → w.LeftEstate x

/-- 1 Enoch 10:4–12, Jude 6, 2 Pet 2:4: Watchers who leave their estate are bound until judgment. -/
def TransgressorsBound (w : World) : Prop :=
  ∀ x, w.Watcher x → w.LeftEstate x → w.Bound x

/-- Faithful Watchers (those who keep their estate) are not bound. -/
def FaithfulUnbound (w : World) : Prop :=
  ∀ x, w.Watcher x → ¬ w.LeftEstate x → ¬ w.Bound x

/-- Daniel 4 & Jubilees 4:15: being sent to earth by God does not by itself violate one's estate,
    provided the Watcher does not cross into fleshly union. -/
def CommissionPreservesEstate (w : World) : Prop :=
  ∀ x, w.SentByGod x → ¬ w.MatedWithFlesh x → ¬ w.LeftEstate x

/-- Any Watcher who mates with human flesh is bound. -/
theorem mating_watchers_bound (w : World)
    (hm : MatingLeavesEstate w) (hb : TransgressorsBound w) :
    ∀ x, w.Watcher x → w.MatedWithFlesh x → w.Bound x :=
  fun x hw hmate => hb x hw (hm x hw hmate)

/-- A Watcher sent by God (as in Daniel 4 or Gen 3:24's Eden guardians) who does not transgress
    remains unbound—reconciling Daniel 4's holy Watchers with 1 Enoch's fallen Watchers. -/
theorem faithful_sent_watcher_unbound (w : World)
    (hc : CommissionPreservesEstate w) (hf : FaithfulUnbound w) :
    ∀ x, w.Watcher x → w.SentByGod x → ¬ w.MatedWithFlesh x → ¬ w.Bound x :=
  fun x hw hsent hnomate => hf x hw (hc x hsent hnomate)

/-- Concrete cast reconciling Gen 3:24, Daniel 4, and 1 Enoch 6–15. -/
inductive Being
  | edenCherub     -- Gen 3:24: guards the boundary to the Tree of Life
  | danielWatcher  -- Dan 4:13,17: "a watcher, a holy one" who decrees judgment
  | semjaza        -- 1 Enoch 6:3: leader of the Hermon oath
  | azazel         -- 1 Enoch 8:1, 10:4: bound by Raphael in Dudael
  | adam           -- Gen 2–3: earthly human
  deriving DecidableEq

def reconciledWorld : World where
  Entity         := Being
  Watcher        := fun x => x = Being.edenCherub ∨ x = Being.danielWatcher ∨
                             x = Being.semjaza ∨ x = Being.azazel
  Human          := fun x => x = Being.adam
  ProperRealm    := fun x => match x with
                    | Being.adam => Realm.earth
                    | _          => Realm.heaven
  SentByGod      := fun x => x = Being.edenCherub ∨ x = Being.danielWatcher
  MatedWithFlesh := fun x => x = Being.semjaza ∨ x = Being.azazel
  LeftEstate     := fun x => x = Being.semjaza ∨ x = Being.azazel
  Bound          := fun x => x = Being.semjaza ∨ x = Being.azazel

theorem reconciledWorld_satisfies_all :
    ProperDomains reconciledWorld ∧
    MatingLeavesEstate reconciledWorld ∧
    TransgressorsBound reconciledWorld ∧
    FaithfulUnbound reconciledWorld ∧
    CommissionPreservesEstate reconciledWorld := by
  refine ⟨⟨?_, ?_⟩, ?_, ?_, ?_, ?_⟩
  · intro (x : Being) hw
    cases x with
    | edenCherub    => rfl
    | danielWatcher => rfl
    | semjaza       => rfl
    | azazel        => rfl
    | adam          =>
      cases hw with
      | inl h => exact nomatch h
      | inr hw =>
        cases hw with
        | inl h => exact nomatch h
        | inr hw =>
          cases hw with
          | inl h => exact nomatch h
          | inr h => exact nomatch h
  · intro (x : Being) hh
    cases x with
    | adam          => rfl
    | edenCherub    => exact nomatch hh
    | danielWatcher => exact nomatch hh
    | semjaza       => exact nomatch hh
    | azazel        => exact nomatch hh
  · intro x _ hm
    exact hm
  · intro x _ hl
    exact hl
  · intro x _ hnl hb
    exact hnl hb
  · intro (x : Being) hs _ hl
    cases x with
    | edenCherub    => cases hl with | inl h => exact nomatch h | inr h => exact nomatch h
    | danielWatcher => cases hl with | inl h => exact nomatch h | inr h => exact nomatch h
    | semjaza       => cases hs with | inl h => exact nomatch h | inr h => exact nomatch h
    | azazel        => cases hs with | inl h => exact nomatch h | inr h => exact nomatch h
    | adam          => cases hs with | inl h => exact nomatch h | inr h => exact nomatch h

end RealmAndBoundary


/-! ## 5. Origin of Sin: Reconciling Eden (Gen 3) with the Watchers (1 Enoch 10:8, 69:6) -/

namespace OriginOfSin

inductive Era
  | eden        -- AM 0: Adam & Eve in the garden (Gen 3)
  | jaredDays   -- AM 460+: descent of the Watchers (1 Enoch 6:6)
  | flood       -- AM 1656: judgment of the pre-flood world (Gen 7)
  deriving DecidableEq, Repr

/-- Chronological ordering of eras. -/
def earlier : Era → Era → Prop
  | Era.eden,      Era.jaredDays => True
  | Era.eden,      Era.flood     => True
  | Era.jaredDays, Era.flood     => True
  | _,             _             => False

structure FallModel where
  SinAt               : Era → Prop   -- moral transgression exists in this era
  CosmicCorruptionAt  : Era → Prop   -- forbidden arts / violence / hybrid corruption
  WatcherActiveAt     : Era → Prop   -- rebellious Watchers operating in this era

/-- Gen 3: sin enters humanity in Eden. -/
def Gen3_SinInEden (m : FallModel) : Prop := m.SinAt Era.eden

/-- 1 Enoch 6:6: Watchers descend in the days of Jared (not earlier). -/
def WatchersOnlyFromJared (m : FallModel) : Prop :=
  ¬ m.WatcherActiveAt Era.eden ∧ m.WatcherActiveAt Era.jaredDays

/-- Strict literal reading of 1 Enoch 10:8 ("to Azazel ascribe all sin"):
    sin exists in an era only if rebellious Watchers are active then. -/
def StrictAzazelAllSin (m : FallModel) : Prop :=
  ∀ e, m.SinAt e → m.WatcherActiveAt e

/-- **The Eden vs. Azazel puzzle.**
    Gen 3 (sin in Eden), 1 Enoch 6:6 (Watchers only from Jared's days), and a strict literal
    reading of 1 Enoch 10:8 (all sin requires active Watchers) cannot all hold together. -/
theorem eden_vs_strict_azazel (m : FallModel)
    (hEden : Gen3_SinInEden m)
    (hJared : WatchersOnlyFromJared m) :
    ¬ StrictAzazelAllSin m := by
  intro hStrict
  exact hJared.1 (hStrict Era.eden hEden)

/-- Softened reading of 1 Enoch 10:8: Azazel/Watchers account for the *cosmic/technological
    corruption* that triggers the Flood, while Eden accounts for the first human sin. -/
def WatchersCauseCosmicCorruption (m : FallModel) : Prop :=
  ∀ e, m.CosmicCorruptionAt e → m.WatcherActiveAt e

/-- **Reconciliation A (Compound / Two-Stage Fall):**
    Eden introduces human sin in AM 0; Watchers descend in Jared's days and introduce cosmic
    corruption. Keeps Gen 3 and 1 Enoch 6:6 by narrowing 1 Enoch 10:8 to cosmic corruption. -/
def compoundFall : FallModel where
  SinAt              := fun _ => True
  CosmicCorruptionAt := fun e => e = Era.jaredDays ∨ e = Era.flood
  WatcherActiveAt    := fun e => e = Era.jaredDays ∨ e = Era.flood

theorem compoundFall_consistent :
    Gen3_SinInEden compoundFall ∧
    WatchersOnlyFromJared compoundFall ∧
    WatchersCauseCosmicCorruption compoundFall ∧
    ¬ StrictAzazelAllSin compoundFall := by
  refine ⟨trivial, ⟨?_, Or.inl rfl⟩, ?_, ?_⟩
  · intro h
    cases h with
    | inl e => exact nomatch e
    | inr e => exact nomatch e
  · intro e hc
    exact hc
  · exact eden_vs_strict_azazel compoundFall trivial
      ⟨fun h => h.elim (fun e => nomatch e) (fun e => nomatch e), Or.inl rfl⟩

/-- **Reconciliation B (1 Enoch 69:6 — Gadreel in Eden):**
    A rebellious Watcher was already active in Eden to lead Eve astray. Keeps Gen 3 and
    `StrictAzazelAllSin`, at the cost of dropping `WatchersOnlyFromJared`. -/
def gadreelInEden : FallModel where
  SinAt              := fun _ => True
  CosmicCorruptionAt := fun e => e = Era.jaredDays ∨ e = Era.flood
  WatcherActiveAt    := fun _ => True

theorem gadreelInEden_consistent :
    Gen3_SinInEden gadreelInEden ∧
    StrictAzazelAllSin gadreelInEden ∧
    ¬ WatchersOnlyFromJared gadreelInEden := by
  refine ⟨trivial, fun _ _ => trivial, ?_⟩
  intro h
  exact h.1 trivial

end OriginOfSin


/-! ## 6. The Flood & Post-Flood Evil (Gen 6–8, 1 Enoch 10 & 15, Jubilees 10) -/

namespace FloodAndSpirits

/-- Entities and mechanisms that could carry evil across the Flood boundary. -/
structure FloodModel where
  Entity          : Type
  Flesh           : Entity → Prop
  Spirit          : Entity → Prop   -- disembodied spirit (e.g. from dead giants, 1 Enoch 15:8)
  FallenWatcher   : Entity → Prop
  OnArk           : Entity → Prop
  SurvivesFlood   : Entity → Prop
  BoundAtFlood    : Entity → Prop
  EvilInclination : Entity → Prop   -- Gen 8:21: human heart inclined to evil
  ActiveEvilAfter : Entity → Prop   -- actively causes/manifests evil after the Flood

/-- Gen 7:23: all flesh not on the Ark perishes in the Flood. -/
def Gen7_23_FleshWiped (m : FloodModel) : Prop :=
  ∀ x, m.Flesh x → ¬ m.OnArk x → ¬ m.SurvivesFlood x

/-- 1 Enoch 10: all fallen Watchers are bound at/before the Flood and cannot act freely after. -/
def Enoch10_WatchersBound (m : FloodModel) : Prop :=
  ∀ x, m.FallenWatcher x → m.BoundAtFlood x ∧ ¬ m.ActiveEvilAfter x

/-- Post-flood evil still exists (Gen 8:21, Gen 9, Jubilees 10). -/
def PostFloodEvilExists (m : FloodModel) : Prop :=
  ∃ x, m.ActiveEvilAfter x

/-- Naive "total cleansing" assumption: the Ark is sinless, no disembodied spirits act, and
    only surviving non-ark flesh or unbound Watchers could produce evil. -/
def NaiveTotalCleansing (m : FloodModel) : Prop :=
  ∀ x, m.ActiveEvilAfter x →
    (m.Flesh x ∧ ¬ m.OnArk x ∧ m.SurvivesFlood x) ∨ m.FallenWatcher x

/-- **The Flood Cleansing puzzle.**
    Under Gen 7:23 and 1 Enoch 10, `NaiveTotalCleansing` rules out any post-flood evil.
    Therefore, to reconcile Gen 7:23 + 1 Enoch 10 + post-flood evil, at least one channel must
    remain open: human hearts on the Ark (Gen 8:21), disembodied giant spirits (1 Enoch 15),
    or both. -/
theorem flood_cleansing_puzzle (m : FloodModel)
    (hFlesh : Gen7_23_FleshWiped m)
    (hBound : Enoch10_WatchersBound m)
    (hNaive : NaiveTotalCleansing m) :
    ¬ PostFloodEvilExists m := by
  intro ⟨x, hx⟩
  cases hNaive x hx with
  | inl hf => exact hFlesh x hf.1 hf.2.1 hf.2.2
  | inr hw => exact (hBound x hw).2 hx

inductive Actor
  | noahHousehold   -- human flesh on the Ark (Gen 8:21)
  | giantBody       -- pre-flood Nephil flesh (perishes in Flood)
  | giantSpirit     -- disembodied spirit of slain giant (1 Enoch 15:8–12, Jub 10)
  | semjaza         -- fallen Watcher (bound under earth, 1 Enoch 10:11)
  deriving DecidableEq

/-- **Unified Reconciliation (Gen 7:23 + Gen 8:21 + 1 Enoch 10 & 15 + Jubilees 10):**
    All outside flesh perishes, fallen Watchers are bound, yet post-flood evil persists via
    both Noah's household's human heart (Gen 8:21) and disembodied giant spirits (1 Enoch 15). -/
def unifiedFlood : FloodModel where
  Entity          := Actor
  Flesh           := fun x => x = Actor.noahHousehold ∨ x = Actor.giantBody
  Spirit          := fun x => x = Actor.giantSpirit
  FallenWatcher   := fun x => x = Actor.semjaza
  OnArk           := fun x => x = Actor.noahHousehold
  SurvivesFlood   := fun x => x = Actor.noahHousehold ∨ x = Actor.giantSpirit ∨ x = Actor.semjaza
  BoundAtFlood    := fun x => x = Actor.semjaza
  EvilInclination := fun x => x = Actor.noahHousehold
  ActiveEvilAfter := fun x => x = Actor.noahHousehold ∨ x = Actor.giantSpirit

theorem unifiedFlood_consistent :
    Gen7_23_FleshWiped unifiedFlood ∧
    Enoch10_WatchersBound unifiedFlood ∧
    PostFloodEvilExists unifiedFlood := by
  refine ⟨?_, ?_, ?_⟩
  · intro (x : Actor) hf hnoark hsurv
    cases x with
    | noahHousehold => exact hnoark rfl
    | giantBody     =>
      cases hsurv with
      | inl h => exact nomatch h
      | inr hsurv =>
        cases hsurv with
        | inl h => exact nomatch h
        | inr h => exact nomatch h
    | giantSpirit   => cases hf with | inl h => exact nomatch h | inr h => exact nomatch h
    | semjaza       => cases hf with | inl h => exact nomatch h | inr h => exact nomatch h
  · intro (x : Actor) (hw : x = Actor.semjaza)
    subst hw
    refine ⟨rfl, ?_⟩
    intro (h : Actor.semjaza = Actor.noahHousehold ∨ Actor.semjaza = Actor.giantSpirit)
    cases h with
    | inl e => exact nomatch e
    | inr e => exact nomatch e
  · exact ⟨Actor.giantSpirit, Or.inr rfl⟩

/-- **Jubilees 10:8–9 (Mastema's 1/10th rule):**
    Of `10 * k` evil spirits descended from the Watchers, 9 parts are bound and 1 part remains
    active on earth under Mastema. -/
def boundSpirits (k : Nat) : Nat := 9 * k
def activeSpirits (k : Nat) : Nat := k

theorem jubilees10_partition (k : Nat) :
    boundSpirits k + activeSpirits k = 10 * k := by
  unfold boundSpirits activeSpirits
  exact (Nat.succ_mul 9 k).symm

theorem jubilees10_remnant_persists (k : Nat) (hk : 0 < k) :
    0 < activeSpirits k := hk

end FloodAndSpirits


/-! ## 7. Forbidden Knowledge & Denied Intercession (1 Enoch 7–8, 14–16) -/

namespace ForbiddenKnowledge

inductive Art
  | metallurgyAndWeapons  -- Azazel (1 Enoch 8:1)
  | cosmeticsAndJewelry   -- Azazel (1 Enoch 8:1)
  | enchantmentsAndRoots  -- Semjaza (1 Enoch 8:3)
  | astrologyAndSigns     -- Baraqel, Kokabel, et al. (1 Enoch 8:3)
  deriving DecidableEq, Repr

inductive Leader
  | semjaza
  | azazel
  | baraqel
  | kokabel
  deriving DecidableEq, Repr

/-- Who taught which forbidden art (1 Enoch 8:1–3). -/
def teaches : Leader → Art → Prop
  | Leader.azazel,  Art.metallurgyAndWeapons => True
  | Leader.azazel,  Art.cosmeticsAndJewelry  => True
  | Leader.semjaza, Art.enchantmentsAndRoots => True
  | Leader.baraqel, Art.astrologyAndSigns    => True
  | Leader.kokabel, Art.astrologyAndSigns    => True
  | _,              _                        => False

/-- 1 Enoch 14–16: role inversion and denied intercession.
    Normally angels intercede for humans; here Enoch (human) petitions for the Watchers,
    but their petition for forgiveness / re-ascent to heaven is permanently denied. -/
structure PetitionScene where
  Agent          : Type
  Watcher        : Agent → Prop
  Human          : Agent → Prop
  SworeHermonOath : Agent → Prop   -- 1 Enoch 6:4–6
  TaughtForbidden : Agent → Prop   -- 1 Enoch 7–8
  PetitionedFor  : Agent → Prop    -- Enoch wrote a petition on their behalf (1 Enoch 13:4)
  AscendsAgain   : Agent → Prop    -- permitted to return to heaven (1 Enoch 14:5)

/-- 1 Enoch 14:5: Watchers who swore the Hermon oath and taught forbidden secrets
    cannot ascend to heaven again, even if interceded for. -/
def Enoch14_5_NoAscent (s : PetitionScene) : Prop :=
  ∀ x, s.Watcher x → s.SworeHermonOath x → ¬ s.AscendsAgain x

/-- Even when Enoch petitions for a fallen Watcher, re-ascent remains denied. -/
theorem petition_does_not_restore_ascent (s : PetitionScene)
    (hNoAscent : Enoch14_5_NoAscent s) :
    ∀ x, s.Watcher x → s.SworeHermonOath x → s.PetitionedFor x → ¬ s.AscendsAgain x :=
  fun x hw ho _ => hNoAscent x hw ho

def enoch14Scene : PetitionScene where
  Agent           := Leader
  Watcher         := fun _ => True
  Human           := fun _ => False
  SworeHermonOath := fun _ => True
  TaughtForbidden := fun l => ∃ a, teaches l a
  PetitionedFor   := fun _ => True
  AscendsAgain    := fun _ => False

theorem enoch14Scene_valid :
    Enoch14_5_NoAscent enoch14Scene ∧
    (∀ l : Leader, enoch14Scene.TaughtForbidden l) := by
  refine ⟨fun _ _ _ h => h, ?_⟩
  intro l
  cases l with
  | semjaza => exact ⟨Art.enchantmentsAndRoots, trivial⟩
  | azazel  => exact ⟨Art.metallurgyAndWeapons, trivial⟩
  | baraqel => exact ⟨Art.astrologyAndSigns, trivial⟩
  | kokabel => exact ⟨Art.astrologyAndSigns, trivial⟩

end ForbiddenKnowledge


/-! ## 8. Textual Precedence: Earlier Texts Always Outweigh Later Texts
    Standardized strictly by **composition / textual-era date** (Stratum 0 → Stratum 6):
    0: Sumerian (Ur III / Isin-Larsa, ~2100–1900 BCE)
    1: Old Babylonian (~1900–1600 BCE)
    2: Late Bronze Age (~1400–1100 BCE)
    3: Early 1st Millennium BCE (~800–600 BCE)
    4: Pre-Exilic / Persian-Era Biblical (~9th–5th c. BCE) & pre-Masoretic textual witnesses
    5: Hellenistic / Qumran Second Temple (~3rd–2nd c. BCE) & later MT scribal variants
    6: 1st c. BCE – 2nd c. CE (Parables of Enoch, New Testament, Pseudo-Apollodorus) -/

namespace TextualPrecedence

/-- Strata ordered from physical/geological record (-2) through North African Old Kingdom (-1)
    and earliest Mesopotamian texts (0) to latest (6).
    Lower stratum number = earlier/more primary witness = higher precedence when two claims conflict. -/
inductive Source
  | geologicRecord   -- Stratum -2: Physical/radiometric record (Canyon Diablo 4.54 Ga, Jack Hills 4.374 Ga, Jebel Irhoud 315 ka)
  | pyramidTexts     -- Stratum -1: Old Kingdom Egypt (Saqqara: Unas ~2375 BCE, Teti, Pepi I–II ~2184 BCE; PT 217, 486, 527, 571, 600)
  | enkiAndNinmah    -- Stratum 0: Sumerian, ETCSL 1.1.2 (~2100–1900 BCE: junior gods' labor, Apsu clay)
  | enkiAndNinhursag -- Stratum 0: Sumerian, ETCSL 1.1.1 (~2000 BCE: Dilmun paradise, 8 plants, Ninti)
  | eriduGenesis     -- Stratum 0: Sumerian, ETCSL 1.7.4 / CBS 10673 (trad. ~2000 BCE; OB MS ~1600 BCE)
  | songOfTheHoe     -- Stratum 0: Sumerian, ETCSL 5.5.4 (~2000 BCE: Uzumua, earth-sprouting humans)
  | enmerkar         -- Stratum 0: Sumerian, ETCSL 1.8.2.3 lines 136–155 (~2100 BCE; Kramer reading contested)
  | sumerianKingList -- Stratum 0: Sumerian, ETCSL 2.1.1 / WB 444 & WB 62 (~2100–1800 BCE)
  | sheepAndGrain    -- Stratum 0: Sumerian, ETCSL 5.3.2 lines 1–42 (~2000 BCE: Lahar & Ashnan)
  | inannaAndEnki    -- Stratum 0: Sumerian, ETCSL 1.3.1 (~2000 BCE: drunken Enki gifts the me to Uruk)
  | enlilAndNinlil   -- Stratum 0: Sumerian, ETCSL 1.2.1 lines 53–62 (~2000 BCE: Assembly of 50 banishes Enlil)
  | enkiWorldOrder   -- Stratum 0: Sumerian, ETCSL 1.1.3 (~2000 BCE: Enki allots lands, rivers, crafts)
  | atrahasis        -- Stratum 1: Old Babylonian Sippar tablets (~1650–1600 BCE, Lambert & Millard)
  | arkTablet        -- Stratum 1: Old Babylonian Ark Tablet, MS 3026 (~1900–1750 BCE, ed. Finkel 2014)
  | gilgameshOB      -- Stratum 1: Old Babylonian Gilgamesh (Penn CBS 7771, Yale YBC 2178, Sippar VAT 4105 + BM 96974, ~18th–17th c. BCE)
  | etanaOB          -- Stratum 1: Old Babylonian Etana Epic (MLC 1363 / Susa tablets, ~18th–17th c. BCE: post-Flood kingship & Plant of Birth)
  | anzuOB           -- Stratum 1: Old Babylonian Anzu Myth (Susa MDP 18 / OB fragments, ~18th–17th c. BCE: Tablet of Destinies)
  | hammurabiCode    -- Stratum 1: Code of Hammurabi Prologue & Epilogue (Louvre Stele Sb 8, ~1755–1750 BCE: delegated law for ṣalmāt qaqqadim)
  | adapa            -- Stratum 2: Late Bronze Age, Amarna EA 356 (~1350 BCE: Bread & Water of Life)
  | ugarit           -- Stratum 2: Late Bronze Age Ugaritic tablets, KTU 1.4 VI 46 (~1400–1200 BCE)
  | gilgameshSB      -- Stratum 2: Standard Babylonian Gilgamesh Tablet XI (~12th–10th c. BCE; Nineveh MS 7th c. BCE)
  | heavenlyCow      -- Stratum 2: New Kingdom Egypt, Book of the Heavenly Cow (~1350–1290 BCE: Sekhmet, 7,000 jars of red beer)
  | apkalluTexts     -- Stratum 3: 1st-millennium Mesopotamian Erra Epic & Bīt Mēseri (~8th–7th c. BCE)
  | hesiod           -- Stratum 3: Archaic Greek (~700 BCE: Theogony 507–616, Works & Days 42–105)
  | genesis          -- Stratum 4: Classical/Persian-era Torah composition (~6th–5th c. BCE; attested at Qumran 4QGen)
  | numbers          -- Stratum 4: Classical/Persian-era Torah composition (~6th–5th c. BCE)
  | dssDeut32_8      -- Stratum 4: Pre-Masoretic Deut 32:8 reading ("sons of God", 4QDeut^j / LXX; cf. 4QDeut^q at 32:43)
  | job              -- Stratum 4: Pre-exilic / Persian-era Job (Job 38:7)
  | psalms           -- Stratum 4: Pre-exilic / Persian-era Psalms (Ps 82, Ps 89, Ps 121)
  | dssEnoch         -- Stratum 5: Hellenistic Aramaic 1 Enoch / Book of the Watchers (4Q201–202, 4Q204–212, ~3rd–2nd c. BCE)
  | dssGiants        -- Stratum 5: Qumran Book of Giants (4Q203, 4Q530–533), 1QapGen, 11Q13 (~2nd–1st c. BCE)
  | dssJubilees      -- Stratum 5: Hellenistic Jubilees (4Q216–224 / 4QJub, ~160–150 BCE)
  | daniel           -- Stratum 5: Hellenistic Daniel (Daniel 4 & 10, ~165 BCE)
  | deuteronomy      -- Stratum 5: Later Masoretic Text scribal variant of Deut 32:8 ("sons of Israel")
  | enochParables    -- Stratum 6: Parables of Enoch (1 Enoch 37–71, ~1st c. BCE–1st c. CE, absent from Qumran)
  | newTestament     -- Stratum 6: New Testament (Jude 6, 2 Peter 2:4, ~60–120 CE)
  | apollodorus      -- Stratum 6: Pseudo-Apollodorus, Bibliotheca 1.7.2 (~1st–2nd c. CE: Deucalion's Ark)
  | augustine        -- Stratum 7: Late Antiquity Latin North Africa (Augustine ~396–430 CE, Council of Carthage 418 CE: peccatum originale)
  deriving DecidableEq, Repr

def stratum : Source → Int
  | Source.geologicRecord   => -2
  | Source.pyramidTexts     => -1
  | Source.enkiAndNinmah    => 0
  | Source.enkiAndNinhursag => 0
  | Source.eriduGenesis     => 0
  | Source.songOfTheHoe     => 0
  | Source.enmerkar         => 0
  | Source.sumerianKingList => 0
  | Source.sheepAndGrain    => 0
  | Source.inannaAndEnki    => 0
  | Source.enlilAndNinlil   => 0
  | Source.enkiWorldOrder   => 0
  | Source.atrahasis        => 1
  | Source.arkTablet        => 1
  | Source.gilgameshOB      => 1
  | Source.etanaOB          => 1
  | Source.anzuOB           => 1
  | Source.hammurabiCode    => 1
  | Source.adapa            => 2
  | Source.ugarit           => 2
  | Source.gilgameshSB      => 2
  | Source.heavenlyCow      => 2
  | Source.apkalluTexts     => 3
  | Source.hesiod           => 3
  | Source.genesis          => 4
  | Source.numbers          => 4
  | Source.dssDeut32_8      => 4
  | Source.job              => 4
  | Source.psalms           => 4
  | Source.dssEnoch         => 5
  | Source.dssGiants        => 5
  | Source.dssJubilees      => 5
  | Source.daniel           => 5
  | Source.deuteronomy      => 5
  | Source.enochParables    => 6
  | Source.newTestament     => 6
  | Source.apollodorus      => 6
  | Source.augustine        => 7

/-- Core witness-precedence rule: an earlier witness strictly outweighs a later text
    **from Stratum 1 onward** (`0 < stratum later`), where scribal redaction and
    sanitization operate. Prior to Stratum 0 (`stratum ≤ 0`), physical observations (`-2`),
    Old Kingdom Egypt (`-1`), and the Stratum `0` baseline are checked for logical
    consistency and concrete causal dependency rather than witness-defeat ordering. -/
abbrev Outweighs (earlier later : Source) : Prop :=
  stratum earlier < stratum later ∧ 0 < stratum later

/-- A textual claim over a family of models `W`, tagged with its source. -/
structure Claim (W : Type u) where
  source : Source
  holds  : W → Prop

/-- Two claims conflict over `W` if no model can satisfy both simultaneously. -/
def Conflicts {W : Type u} (c1 c2 : Claim W) : Prop :=
  ∀ w, ¬ (c1.holds w ∧ c2.holds w)

/-- `c1` defeats `c2` when they conflict and `c1` outweighs `c2` under witness precedence. -/
def Defeats {W : Type u} (c1 c2 : Claim W) : Prop :=
  Conflicts c1 c2 ∧ Outweighs c1.source c2.source

/-- Precedence is asymmetric: if `c1` defeats `c2`, `c2` cannot defeat `c1`. -/
theorem defeats_asymmetric {W : Type u} (c1 c2 : Claim W) (h : Defeats c1 c2) :
    ¬ Defeats c2 c1 := by
  intro hrev
  exact Int.lt_asymm h.2.1 hrev.2.1

/-- **No witness ordering prior to Stratum 0:**
    No source with `stratum ≤ 0` (`-2` physical record, `-1` Old Kingdom Egypt, `0` Sumerian
    baseline) is defeated by witness ordering; prior to Stratum 1 we check logical
    consistency (`Conflicts`) and concrete causal dependencies. -/
theorem no_witness_ordering_before_stratum0 (a b : Source) (hb : stratum b ≤ 0) :
    ¬ Outweighs a b := by
  intro ⟨_, hPos⟩
  omega

/-! ### Resolution 1: Genesis 3 (Stratum 4) defeats Qumran Enoch (Stratum 5) under Strict Azazel -/

/-- Under consistent composition-era dating (`genesis` Stratum 4 < `dssEnoch` Stratum 5),
    when `WatchersOnlyFromJared` holds, `Gen3_SinInEden` outweighs a strict reading of
    1 Enoch 10:8 (`StrictAzazelAllSin`).
    (To preserve both, `OriginOfSin.compoundFall` narrows 1 Enoch 10:8 to cosmic corruption.) -/
def strictAzazelClaim : Claim { m : OriginOfSin.FallModel // OriginOfSin.WatchersOnlyFromJared m } where
  source := Source.dssEnoch
  holds  := fun m => OriginOfSin.StrictAzazelAllSin m.val

def gen3Claim : Claim { m : OriginOfSin.FallModel // OriginOfSin.WatchersOnlyFromJared m } where
  source := Source.genesis
  holds  := fun m => OriginOfSin.Gen3_SinInEden m.val

theorem gen3_defeats_strict_azazel : Defeats gen3Claim strictAzazelClaim := by
  refine ⟨?_, by decide⟩
  intro ⟨m, hJared⟩ ⟨hEden, hStrict⟩
  exact OriginOfSin.eden_vs_strict_azazel m hEden hJared hStrict

/-! ### Resolution 2: Qumran Enoch 6:6 (Stratum 5) defeats Parables 69:6 Gadreel-in-Eden (Stratum 6) -/

def jaredDescentClaim : Claim OriginOfSin.FallModel where
  source := Source.dssEnoch
  holds  := OriginOfSin.WatchersOnlyFromJared

def gadreelInEdenClaim : Claim OriginOfSin.FallModel where
  source := Source.enochParables
  holds  := fun m => m.WatcherActiveAt OriginOfSin.Era.eden

theorem dssEnoch_defeats_gadreel_in_eden :
    Defeats jaredDescentClaim gadreelInEdenClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨hJared, hGadreel⟩
  exact hJared.1 hGadreel

/-! ### Resolution 3: Numbers 13:33 (Stratum 4) defeats Qumran Enoch `OnlyPreFlood` (Stratum 5) -/

def dssOnlyPreFlood :
    Claim { r : Nephilim.Reading // Nephilim.Gen7_23 r ∧ Nephilim.NoNephilOnArk r } where
  source := Source.dssEnoch
  holds  := fun r => Nephilim.OnlyPreFlood r.val

def biblePostFloodGiants :
    Claim { r : Nephilim.Reading // Nephilim.Gen7_23 r ∧ Nephilim.NoNephilOnArk r } where
  source := Source.numbers
  holds  := fun r => Nephilim.Num13_33 r.val

theorem numbers_defeats_dss_only_preflood :
    Defeats biblePostFloodGiants dssOnlyPreFlood := by
  refine ⟨?_, by decide⟩
  intro ⟨r, hGen, hNoArk⟩ ⟨hPost, hOnlyPre⟩
  exact Nephilim.puzzle r hGen hNoArk hOnlyPre hPost

/-! ### Resolution 4: 4QDeut^j (Stratum 4) defeats MT Deut 32:8 (Stratum 5) & reconciles with 4QEn -/

/-- Textual variant of Deuteronomy 32:8: who are the nations numbered after? -/
inductive Deut32_8_Reading
  | sonsOfGod     -- 4QDeut^j / LXX (cf. 4QDeut^q at 32:43): benei elohim (heavenly council)
  | sonsOfIsrael  -- Masoretic Text: benei yisrael
  deriving DecidableEq, Repr

def dssDeut32Claim : Claim Deut32_8_Reading where
  source := Source.dssDeut32_8
  holds  := fun r => r = Deut32_8_Reading.sonsOfGod

def mtDeut32Claim : Claim Deut32_8_Reading where
  source := Source.deuteronomy
  holds  := fun r => r = Deut32_8_Reading.sonsOfIsrael

/-- Under DSS > Bible precedence, 4QDeut^j ("sons of God") defeats MT ("sons of Israel"). -/
theorem dssDeut32_defeats_mt : Defeats dssDeut32Claim mtDeut32Claim := by
  refine ⟨?_, by decide⟩
  intro r ⟨hDss, hMt⟩
  exact nomatch hDss.symm.trans hMt

/-- Heavenly beings after the Flood: distinguishes Hermon Watchers from Territorial Princes. -/
structure CouncilWorld where
  Being             : Type
  HermonWatcher     : Being → Prop   -- 4QEn / Gen 6:2: mated with human flesh
  TerritorialPrince : Being → Prop   -- 4QDeut^j (Deut 32:8) / Ps 82 / Dan 10: allotted nations
  Corrupt           : Being → Prop
  BoundAtFlood      : Being → Prop
  ActiveAfterFlood  : Being → Prop

/-- 4QDeut^j + Psalm 82: at least one corrupt territorial prince is active after the Flood. -/
def DSSDeut32_ActivePrinces (w : CouncilWorld) : Prop :=
  ∃ x, w.TerritorialPrince x ∧ w.Corrupt x ∧ w.ActiveAfterFlood x

/-- Overly broad reading of 1 Enoch 10: *every* corrupt heavenly being is bound at the Flood. -/
def BroadEnoch10_AllCorruptBound (w : CouncilWorld) : Prop :=
  ∀ x, (w.HermonWatcher x ∨ w.TerritorialPrince x) → w.Corrupt x →
    w.BoundAtFlood x ∧ ¬ w.ActiveAfterFlood x

/-- Narrowed reading of 1 Enoch 10: only *Hermon Watchers* are bound at the Flood;
    Territorial Princes remain active until final judgment (11Q13 / Ps 82). -/
def NarrowEnoch10_HermonBound (w : CouncilWorld) : Prop :=
  ∀ x, w.HermonWatcher x → w.Corrupt x → w.BoundAtFlood x ∧ ¬ w.ActiveAfterFlood x

/-- Both `dssEnoch` and `dssJubilees` are Stratum 5 peers, so neither outweighs the other;
    meanwhile `dssDeut32_8` (Stratum 4) outweighs `dssEnoch` (Stratum 5), reinforcing that
    1 Enoch 10 must be narrowed so territorial princes remain active. -/
theorem dss_enoch_jubilees_peers_and_deut32_earlier :
    ¬ Outweighs Source.dssEnoch Source.dssJubilees ∧
    ¬ Outweighs Source.dssJubilees Source.dssEnoch ∧
    Outweighs Source.dssDeut32_8 Source.dssEnoch := by
  exact ⟨by decide, by decide, by decide⟩

inductive CouncilMember
  | semjaza         -- Hermon Watcher: bound at the Flood (4QEn)
  | princeOfPersia  -- Territorial Prince: active post-flood (4QDeut^j / Dan 10 / 11Q13)
  deriving DecidableEq

/-- Reconciled model satisfying both Stratum 1 Qumran witnesses (`4QDeut^j` and narrowed `4QEn`). -/
def splitCouncilWorld : CouncilWorld where
  Being             := CouncilMember
  HermonWatcher     := fun x => x = CouncilMember.semjaza
  TerritorialPrince := fun x => x = CouncilMember.princeOfPersia
  Corrupt           := fun _ => True
  BoundAtFlood      := fun x => x = CouncilMember.semjaza
  ActiveAfterFlood  := fun x => x = CouncilMember.princeOfPersia

theorem splitCouncilWorld_consistent :
    DSSDeut32_ActivePrinces splitCouncilWorld ∧
    NarrowEnoch10_HermonBound splitCouncilWorld := by
  refine ⟨⟨CouncilMember.princeOfPersia, rfl, trivial, rfl⟩, ?_⟩
  intro (x : CouncilMember) (hw : x = CouncilMember.semjaza) _
  subst hw
  exact ⟨rfl, fun (h : CouncilMember.semjaza = CouncilMember.princeOfPersia) => nomatch h⟩

end TextualPrecedence


/-! ## 9. Creation of Humans (Gen 1–2, 1 Enoch 15, Jubilees 3 / 4QJub, 4Q417) -/

namespace HumanCreation

/-! ### 9.1 Genesis 1 vs. Genesis 2: Sequence of Creation -/

/-- An ordering of creation events with strict asymmetry. -/
structure CreationSequence where
  Event  : Type
  Before : Event → Event → Prop
  asymm  : ∀ a b, Before a b → ¬ Before b a
  animals : Event
  man     : Event
  woman   : Event

/-- Gen 1:24–27 (strict sequential reading): animals are made before man. -/
def Gen1_AnimalsBeforeMan (s : CreationSequence) : Prop :=
  s.Before s.animals s.man

/-- Gen 2:7, 19 (strict sequential reading): man is formed before animals. -/
def Gen2_ManBeforeAnimals (s : CreationSequence) : Prop :=
  s.Before s.man s.animals

/-- **The Gen 1 vs. Gen 2 sequence puzzle.**
    If `animals` refers to the exact same single creation event in both chapters,
    strict sequential readings of Gen 1 and Gen 2 cannot both hold. -/
theorem gen1_vs_gen2_contradiction (s : CreationSequence)
    (h1 : Gen1_AnimalsBeforeMan s) : ¬ Gen2_ManBeforeAnimals s :=
  s.asymm s.animals s.man h1

/-- **Zoom-in / Local-Eden reconciliation:**
    Gen 1 describes the global Day 6 creation of animals before man; Gen 2 zooms into Eden
    where animals are brought to (or locally formed for) Adam before Eve is built from his side. -/
inductive Day6Event
  | globalAnimals       -- Gen 1:24–25
  | adamFormed          -- Gen 1:27 / Gen 2:7
  | edenAnimalsBrought  -- Gen 2:19
  | eveBuilt            -- Gen 2:22
  deriving DecidableEq, Repr

def day6Rank : Day6Event → Nat
  | Day6Event.globalAnimals      => 1
  | Day6Event.adamFormed         => 2
  | Day6Event.edenAnimalsBrought => 3
  | Day6Event.eveBuilt           => 4

theorem zoomIn_reconciliation :
    day6Rank Day6Event.globalAnimals < day6Rank Day6Event.adamFormed ∧
    day6Rank Day6Event.adamFormed < day6Rank Day6Event.edenAnimalsBrought ∧
    day6Rank Day6Event.edenAnimalsBrought < day6Rank Day6Event.eveBuilt := by
  decide

/-! ### 9.2 Human Constitution (Dust + Breath) vs. Watchers (Spirit Only) -/

inductive Constitution
  | dustAndBreath  -- Gen 2:7: earthly flesh animated by breath of life
  | spiritOnly     -- 1 Enoch 15:4–7: heavenly immortal spirit
  deriving DecidableEq, Repr

structure Anthropology where
  Entity            : Type
  Human             : Entity → Prop
  Watcher           : Entity → Prop
  NatureOf          : Entity → Constitution
  Mortal            : Entity → Prop
  PermittedMarriage : Entity → Prop

/-- Gen 2:7 & 3:19: humans are dust-and-breath and mortal. -/
def Gen2_7_HumanConstitution (a : Anthropology) : Prop :=
  ∀ x, a.Human x → a.NatureOf x = Constitution.dustAndBreath ∧ a.Mortal x

/-- 1 Enoch 15:4–6: Watchers are spiritual and immortal. -/
def Enoch15_WatcherConstitution (a : Anthropology) : Prop :=
  ∀ x, a.Watcher x → a.NatureOf x = Constitution.spiritOnly ∧ ¬ a.Mortal x

/-- 1 Enoch 15:6–7: marriage and reproduction are granted to mortals to preserve their line,
    not to immortal spirits. -/
def Enoch15_MarriageForMortalsOnly (a : Anthropology) : Prop :=
  ∀ x, a.PermittedMarriage x ↔ a.Mortal x

/-- From human vs. Watcher constitution, marriage is permitted for humans and forbidden to Watchers. -/
theorem marriage_for_humans_not_watchers (a : Anthropology)
    (hh : Gen2_7_HumanConstitution a)
    (hw : Enoch15_WatcherConstitution a)
    (hm : Enoch15_MarriageForMortalsOnly a) :
    (∀ x, a.Human x → a.PermittedMarriage x) ∧
    (∀ x, a.Watcher x → ¬ a.PermittedMarriage x) := by
  refine ⟨?_, ?_⟩
  · intro x hx
    exact (hm x).mpr (hh x hx).2
  · intro x hx hmar
    exact (hw x hx).2 ((hm x).mp hmar)

/-! ### 9.3 Mortality & the Tree of Life (Gen 2:7, Gen 3:22) -/

structure EdenLife where
  InherentlyImmortal : Prop
  HasTreeAccess      : Prop
  LivesForever       : Prop

/-- Gen 3:22: barring access to the Tree of Life prevents a human from living forever. -/
def Gen3_22_BarredFromTree (e : EdenLife) : Prop :=
  ¬ e.HasTreeAccess → ¬ e.LivesForever

/-- Definition of inherent immortality: an inherently immortal being lives forever regardless of tree access. -/
def InherentImmortalityRule (e : EdenLife) : Prop :=
  e.InherentlyImmortal → e.LivesForever

/-- **Conditional immortality theorem:**
    Because expulsion from the Tree of Life (Gen 3:22–24) suffices to prevent Adam from living
    forever, Adam was not created inherently immortal—immortality was conditional on the Tree. -/
theorem gen3_22_rules_out_inherent_immortality (e : EdenLife)
    (hExpelled : ¬ e.HasTreeAccess)
    (hBarred   : Gen3_22_BarredFromTree e)
    (hInherent : InherentImmortalityRule e) :
    ¬ e.InherentlyImmortal :=
  fun hImm => hBarred hExpelled (hInherent hImm)

def conditionalImmortalityModel : EdenLife where
  InherentlyImmortal := False
  HasTreeAccess      := False
  LivesForever       := False

theorem conditionalImmortalityModel_valid :
    ¬ conditionalImmortalityModel.HasTreeAccess ∧
    Gen3_22_BarredFromTree conditionalImmortalityModel ∧
    InherentImmortalityRule conditionalImmortalityModel :=
  ⟨fun h => h, fun _ h => h, fun h => h⟩

/-! ### 9.4 Dead Sea Scrolls: 4QJub (Jubilees 3) & 4QInstruction (4Q417) -/

/-- Jubilees 3:9 (4QJub, Stratum 5): days after creation before entering Eden. -/
def adamEdenEntryDay : Nat := 40
def eveEdenEntryDay  : Nat := 80

theorem jubilees3_eden_entry :
    adamEdenEntryDay < eveEdenEntryDay ∧ eveEdenEntryDay = 2 * adamEdenEntryDay := by
  decide

/-- 4QInstruction (4Q417 1 i 16–18, Qumran): distinguishes two human types—
    the "spiritual people" (`am ruah`, patterned after the likeness of the Holy Ones, Gen 1:27)
    and the "spirit of flesh" (`ruah basar`, lacking discernment of good and evil). -/
inductive QumranHumanType
  | spiritualPeople  -- 'am ruah: likeness of the Holy Ones, discerns good and evil
  | spiritOfFlesh    -- ruah basar: fails to distinguish good and evil
  deriving DecidableEq, Repr

def discernsGoodAndEvil : QumranHumanType → Prop
  | QumranHumanType.spiritualPeople => True
  | QumranHumanType.spiritOfFlesh   => False

def patternedAfterHolyOnes : QumranHumanType → Prop
  | QumranHumanType.spiritualPeople => True
  | QumranHumanType.spiritOfFlesh   => False

/-- In 4Q417, bearing the likeness of the Holy Ones coincides with discerning good and evil. -/
theorem qumran4Q417_likeness_iff_discernment (t : QumranHumanType) :
    patternedAfterHolyOnes t ↔ discernsGoodAndEvil t := by
  cases t with
  | spiritualPeople => exact Iff.rfl
  | spiritOfFlesh   => exact Iff.rfl

end HumanCreation


/-! ## 10. Greek Mythos Integration: Prometheus, Pandora, Tartarus & Deucalion vs. Eden/Watchers -/

namespace GreekMythos

/-! ### 10.1 Prometheus vs. Azazel: Shared Structure, Opposite Moral Valence -/

/-- Structural archetype shared by Hesiod/Aeschylus (Prometheus) and 1 Enoch 7–10 (Azazel):
    a pre-human immortal defies the supreme deity, gives forbidden crafts/knowledge to mortals,
    and is bound in chains in a wilderness/abyss (Caucasus/Tartarus vs. Dudael). -/
structure RebelBenefactorMyth where
  Figure             : Type
  PreHumanImmortal   : Figure → Prop
  DefiesSupremeDeity : Figure → Prop
  GivesForbiddenTech : Figure → Prop   -- fire/metallurgy/astronomy/writing
  BoundInChains      : Figure → Prop   -- Caucasus / Tartarus (2 Pet 2:4) / Dudael (1 Enoch 10:4)
  JudgedHeroic       : Figure → Prop   -- moral valence assigned by the text

/-- The shared structural pattern independent of moral judgment. -/
def MatchesPrometheusPattern (m : RebelBenefactorMyth) (x : m.Figure) : Prop :=
  m.PreHumanImmortal x ∧
  m.DefiesSupremeDeity x ∧
  m.GivesForbiddenTech x ∧
  m.BoundInChains x

inductive MythFigure
  | prometheus  -- Hesiod (Theogony, Works & Days) / Aeschylus (Prometheus Bound)
  | azazel      -- 1 Enoch 8:1, 10:4–5 (Qumran 4QEn)
  deriving DecidableEq, Repr

/-- Combined comparative model containing both Prometheus and Azazel. -/
def comparativeMyth : RebelBenefactorMyth where
  Figure             := MythFigure
  PreHumanImmortal   := fun _ => True
  DefiesSupremeDeity := fun _ => True
  GivesForbiddenTech := fun _ => True
  BoundInChains      := fun _ => True
  JudgedHeroic       := fun x => x = MythFigure.prometheus

/-- Both Prometheus and Azazel satisfy the exact same structural archetype... -/
theorem prometheus_and_azazel_same_pattern :
    MatchesPrometheusPattern comparativeMyth MythFigure.prometheus ∧
    MatchesPrometheusPattern comparativeMyth MythFigure.azazel :=
  ⟨⟨trivial, trivial, trivial, trivial⟩, ⟨trivial, trivial, trivial, trivial⟩⟩

/-- ...but the Greek and Enochic traditions assign them opposite moral valences. -/
theorem prometheus_and_azazel_opposite_valence :
    comparativeMyth.JudgedHeroic MythFigure.prometheus ∧
    ¬ comparativeMyth.JudgedHeroic MythFigure.azazel :=
  ⟨rfl, fun (h : MythFigure.azazel = MythFigure.prometheus) => nomatch h⟩

/-! ### 10.2 Eden/Eve vs. Golden Age/Pandora (Hesiod, Works and Days 42–105) -/

structure ParadiseLost where
  EffortlessBefore   : Prop   -- Eden / Hesiod's Golden Age
  ForbiddenTrigger   : Prop   -- Tree of Knowledge / Pandora's jar (pithos)
  ToilAndEvilAfter   : Prop   -- Gen 3:16–19 / Works & Days 90–104
  DeityDesignedTrap  : Prop   -- Zeus intentionally crafts Pandora as punishment vs. Gen 1:31 "very good"

def SharesFallStructure (p : ParadiseLost) : Prop :=
  p.EffortlessBefore ∧ p.ForbiddenTrigger ∧ p.ToilAndEvilAfter

def edenAccount : ParadiseLost where
  EffortlessBefore  := True
  ForbiddenTrigger  := True
  ToilAndEvilAfter  := True
  DeityDesignedTrap := False

def pandoraAccount : ParadiseLost where
  EffortlessBefore  := True
  ForbiddenTrigger  := True
  ToilAndEvilAfter  := True
  DeityDesignedTrap := True

/-- Eden and Pandora share the paradise-lost structure, but disagree on whether the
    supreme deity intentionally designed the first woman as a trap. -/
theorem eden_vs_pandora :
    SharesFallStructure edenAccount ∧
    SharesFallStructure pandoraAccount ∧
    ¬ edenAccount.DeityDesignedTrap ∧
    pandoraAccount.DeityDesignedTrap :=
  ⟨⟨trivial, trivial, trivial⟩, ⟨trivial, trivial, trivial⟩, fun h => h, trivial⟩

/-! ### 10.3 Noah's Ark vs. Deucalion's Ark (Apollodorus, Bibliotheca 1.7.2) -/

/-- Comparing flood survivors: Noah (purely human, warned by God/Uriel) vs.
    Deucalion (son of the rebel Titan Prometheus, warned by Prometheus). -/
structure FloodSurvivor where
  Name             : String
  OnArk            : Prop
  RebelOffspring   : Prop   -- child of a rebellious immortal (Watcher / Titan)
  WarnedByRebel    : Prop

/-- The Genesis / 1QapGen / Enoch purity rule (`Nephilim.NoNephilOnArk`):
    no offspring of a rebellious immortal survives on the Ark. -/
def NoRebelOffspringOnArk (s : FloodSurvivor) : Prop :=
  s.OnArk → ¬ s.RebelOffspring

def noahSurvivor : FloodSurvivor where
  Name           := "Noah"
  OnArk          := True
  RebelOffspring := False   -- Gen 6:9 & 1QapGen 2: certified human
  WarnedByRebel  := False   -- warned by God (Gen 6:13) / Uriel (1 Enoch 10:1)

def deucalionSurvivor : FloodSurvivor where
  Name           := "Deucalion"
  OnArk          := True
  RebelOffspring := True    -- son of Prometheus
  WarnedByRebel  := True    -- warned by Prometheus

/-- Noah satisfies the Enoch/Genesis purity rule; Deucalion violates it. -/
theorem noah_satisfies_deucalion_violates :
    NoRebelOffspringOnArk noahSurvivor ∧ ¬ NoRebelOffspringOnArk deucalionSurvivor :=
  ⟨fun _ h => h, fun h => h trivial trivial⟩

/-- Because Pseudo-Apollodorus (*Bibliotheca* 1.7.2, 1st–2nd c. CE, Stratum 6) is *later* than
    both Genesis (Stratum 4) and Qumran Enoch (Stratum 5)—and Hesiod's *Theogony*/*Works & Days*
    do not contain Deucalion's Flood—the earlier Noah-purity rule outweighs Apollodorus's
    Deucalion-on-Ark account whenever both are applied to the same survivor. -/
def deucalionRebelOnArkClaim : TextualPrecedence.Claim FloodSurvivor where
  source := TextualPrecedence.Source.apollodorus
  holds  := fun s => s.OnArk ∧ s.RebelOffspring

def genesisNoRebelOnArkClaim : TextualPrecedence.Claim FloodSurvivor where
  source := TextualPrecedence.Source.genesis
  holds  := NoRebelOffspringOnArk

/-- Canonical earliest defeat of Pseudo-Apollodorus's Deucalion-on-Ark claim (Stratum 4 < Stratum 6).
    (The later Stratum 5 duplicate `dss_noah_purity_defeats_apollodorus_deucalion` is retired and
     recorded in `RejectedClaims.supersededDuplicates`.) -/
theorem genesis_noah_purity_defeats_apollodorus_deucalion :
    TextualPrecedence.Defeats genesisNoRebelOnArkClaim deucalionRebelOnArkClaim := by
  refine ⟨?_, by decide⟩
  intro s ⟨hPurity, ⟨hArk, hRebel⟩⟩
  exact hPurity hArk hRebel

end GreekMythos


/-! ## 11. Mesopotamian Parallels: Apkallu, Atrahasis & Gilgamesh vs. Watchers, Eden & Flood -/

namespace MesopotamianParallels

/-- Chronological precedence across the ancient Mediterranean / ANE strata:
    Old Babylonian (1) < Archaic Greek / Hesiod (3) < Torah (4) < Qumran Enoch (5). -/
theorem ancient_strata_chain :
    TextualPrecedence.Outweighs TextualPrecedence.Source.atrahasis TextualPrecedence.Source.hesiod ∧
    TextualPrecedence.Outweighs TextualPrecedence.Source.hesiod TextualPrecedence.Source.genesis ∧
    TextualPrecedence.Outweighs TextualPrecedence.Source.genesis TextualPrecedence.Source.dssEnoch := by
  decide

/-! ### 11.1 The Seven Antediluvian Apkallu vs. Watchers & Enmeduranki vs. Enoch -/

/-- Structural comparison of pre-flood culture-bringers across Mesopotamia, Greece, and 1 Enoch. -/
structure CultureBringer where
  Tradition               : String
  PreFlood                : Prop
  BringsCivilizationArts  : Prop
  BanishedToAbyssOrChains : Prop   -- Apsu (Apkallu) / Caucasus-Tartarus (Prometheus) / Dudael (Azazel)
  OriginallyCommissioned  : Prop   -- Apkallu sent by Enki; Watchers in Jub 4:15; Prometheus rebels

def apkallu : CultureBringer where
  Tradition               := "Mesopotamian Apkallu (Bit Meseri / Erra)"
  PreFlood                := True
  BringsCivilizationArts  := True
  BanishedToAbyssOrChains := True   -- banished to the subterranean Apsu
  OriginallyCommissioned  := True   -- sent by Enki/Ea before crossing boundaries

def prometheusBringer : CultureBringer where
  Tradition               := "Greek Prometheus (Hesiod / Aeschylus)"
  PreFlood                := True   -- before Deucalion's Flood
  BringsCivilizationArts  := True
  BanishedToAbyssOrChains := True   -- chained in Caucasus; Titans in Tartarus
  OriginallyCommissioned  := False  -- acts in defiance of Zeus

def watcherBringer : CultureBringer where
  Tradition               := "Enochic Watchers (4QEn / Jubilees)"
  PreFlood                := True
  BringsCivilizationArts  := True
  BanishedToAbyssOrChains := True   -- bound in Dudael / under earth
  OriginallyCommissioned  := True   -- Jubilees 4:15: originally sent to instruct humanity

/-- All three ancient traditions share the pre-flood culture-bringer + abyss/chains banishment motif. -/
theorem three_traditions_shared_core :
    (apkallu.PreFlood ∧ apkallu.BringsCivilizationArts ∧ apkallu.BanishedToAbyssOrChains) ∧
    (prometheusBringer.PreFlood ∧ prometheusBringer.BringsCivilizationArts ∧ prometheusBringer.BanishedToAbyssOrChains) ∧
    (watcherBringer.PreFlood ∧ watcherBringer.BringsCivilizationArts ∧ watcherBringer.BanishedToAbyssOrChains) :=
  ⟨⟨trivial, trivial, trivial⟩, ⟨trivial, trivial, trivial⟩, ⟨trivial, trivial, trivial⟩⟩

/-- Sumerian King List (WB 62 / Berossus): Enmeduranki of Sippar is the 7th pre-flood king
    taken into the divine assembly to learn secrets—paralleling Enoch, 7th from Adam. -/
def enmedurankiPosition : Nat := 7
def enochPosition       : Nat := 7  -- 1-indexed (line[6] in Chronology.enoch_seventh_from_adam)

theorem enmeduranki_and_enoch_both_seventh :
    enmedurankiPosition = enochPosition ∧ (Chronology.line[6]!).name = "Enoch" :=
  ⟨rfl, Chronology.enoch_seventh_from_adam⟩

/-! ### 11.2 Human Creation: Atrahasis (Clay + Slain God's Blood) vs. Genesis 2:7 (Dust + Breath) -/

structure HumanOriginMyth where
  UsesEarthOrClay        : Prop
  UsesDivineElement      : Prop   -- blood of We-ilu (Atrahasis) vs. breath of life (Gen 2:7)
  ContainsRebelGodBlood  : Prop
  CreatedToRelieveLabor  : Prop   -- Atrahasis: relieve the Igigi gods from digging canals

def atrahasisHuman : HumanOriginMyth where
  UsesEarthOrClay       := True
  UsesDivineElement     := True
  ContainsRebelGodBlood := True
  CreatedToRelieveLabor := True

def genesisHuman : HumanOriginMyth where
  UsesEarthOrClay       := True
  UsesDivineElement     := True
  ContainsRebelGodBlood := False
  CreatedToRelieveLabor := False

/-- Both Atrahasis and Genesis form humans from earth + a divine element,
    but disagree on rebel-god blood and whether humans were made to relieve divine labor. -/
theorem atrahasis_vs_genesis_human :
    (atrahasisHuman.UsesEarthOrClay ∧ atrahasisHuman.UsesDivineElement) ∧
    (genesisHuman.UsesEarthOrClay ∧ genesisHuman.UsesDivineElement) ∧
    (atrahasisHuman.ContainsRebelGodBlood ∧ ¬ genesisHuman.ContainsRebelGodBlood) ∧
    (atrahasisHuman.CreatedToRelieveLabor ∧ ¬ genesisHuman.CreatedToRelieveLabor) :=
  ⟨⟨trivial, trivial⟩, ⟨trivial, trivial⟩, ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩⟩

/-! ### 11.3 Flood Trigger & Dissenting Warner: Atrahasis & Deucalion vs. Genesis & 1 Enoch -/

structure FloodTradition where
  TriggeredByNoiseOrOverpop : Prop   -- Atrahasis: Enlil's disturbed sleep
  TriggeredByMoralViolence  : Prop   -- Gen 6:11 / 1 Enoch 10
  WarningDefiesSupremeDeity : Prop   -- Enki defies Enlil; Prometheus defies Zeus

def atrahasisFlood : FloodTradition where
  TriggeredByNoiseOrOverpop := True
  TriggeredByMoralViolence  := False
  WarningDefiesSupremeDeity := True   -- Enki speaks to the reed wall against Enlil's oath

def deucalionFlood : FloodTradition where
  TriggeredByNoiseOrOverpop := False
  TriggeredByMoralViolence  := True   -- Bronze-Age human wickedness
  WarningDefiesSupremeDeity := True   -- Prometheus warns Deucalion against Zeus

def genesisEnochFlood : FloodTradition where
  TriggeredByNoiseOrOverpop := False
  TriggeredByMoralViolence  := True
  WarningDefiesSupremeDeity := False  -- God Himself / Uriel warns Noah

/-- Atrahasis and Deucalion both feature a dissenting immortal warning the flood hero against
    the supreme deity's plan; Genesis/1 Enoch reverses this so the supreme deity warns Noah. -/
theorem flood_warner_divergence :
    atrahasisFlood.WarningDefiesSupremeDeity ∧
    deucalionFlood.WarningDefiesSupremeDeity ∧
    ¬ genesisEnochFlood.WarningDefiesSupremeDeity :=
  ⟨trivial, trivial, fun h => h⟩

/-- Negative-direction check: because Pseudo-Apollodorus (Stratum 6) is later than Genesis (Stratum 4),
    Apollodorus's Prometheus-warns-Deucalion account does *not* outweigh Genesis.
    (The positive Stratum 1 duplicate `atrahasis_defeats_genesis_warner` is retired in favor of the
     earliest Stratum 0 proof `EarlyBronzeStrata.split_agency_defeats_merged_agency`, recorded in
     `RejectedClaims.supersededDuplicates`.) -/
def genesisWarnerClaim : TextualPrecedence.Claim FloodTradition where
  source := TextualPrecedence.Source.genesis
  holds  := fun f => ¬ f.WarningDefiesSupremeDeity

def deucalionWarnerClaim : TextualPrecedence.Claim FloodTradition where
  source := TextualPrecedence.Source.apollodorus
  holds  := fun f => f.WarningDefiesSupremeDeity

theorem apollodorus_deucalion_does_not_defeat_genesis_warner :
    ¬ TextualPrecedence.Defeats deucalionWarnerClaim genesisWarnerClaim := by
  intro hDef
  exact Int.not_lt.mpr (by decide : (4 : Int) ≤ 6) hDef.2.1

/-! ### 11.4 Eden's Serpent & Tree of Life vs. Gilgamesh XI's Serpent & Plant of Youth -/

structure LostImmortalityPlant where
  PlantGrantsLifeOrYouth : Prop   -- Tree of Life (Gen 3:22) / Plant of Rejuvenation (SB Gilg XI)
  SerpentCausesLoss      : Prop   -- Serpent deceives Eve / Serpent steals plant while Gilgamesh bathes
  HumanRemainsMortal     : Prop

def gilgameshXI : LostImmortalityPlant where
  PlantGrantsLifeOrYouth := True
  SerpentCausesLoss      := True
  HumanRemainsMortal     := True

def genesisEdenPlant : LostImmortalityPlant where
  PlantGrantsLifeOrYouth := True
  SerpentCausesLoss      := True
  HumanRemainsMortal     := True

/-- Both Standard Babylonian Gilgamesh XI (Stratum 2) and Genesis 3 (Stratum 4) share the
    lost life/rejuvenation plant + serpent motif, with SB Gilgamesh XI preceding Genesis. -/
theorem gilgamesh_and_eden_shared_serpent_plant :
    (gilgameshXI.PlantGrantsLifeOrYouth ∧ gilgameshXI.SerpentCausesLoss ∧ gilgameshXI.HumanRemainsMortal) ∧
    (genesisEdenPlant.PlantGrantsLifeOrYouth ∧ genesisEdenPlant.SerpentCausesLoss ∧ genesisEdenPlant.HumanRemainsMortal) ∧
    TextualPrecedence.Outweighs TextualPrecedence.Source.gilgameshSB TextualPrecedence.Source.genesis :=
  ⟨⟨trivial, trivial, trivial⟩, ⟨trivial, trivial, trivial⟩, by decide⟩

end MesopotamianParallels


/-! ## 12. Redaction & Censorship (*Lectio Difficilior*): Later Texts Clean Up Uncomfortable Logic -/

namespace RedactionAndCensorship

open TextualPrecedence

/-- A redaction / sanitization event: an earlier, theologically uncomfortable claim is replaced
    by a conflicting, later, "cleaned-up" (sanitized) claim. -/
structure Sanitization {W : Type u} (earlier later : Claim W) where
  conflicts     : Conflicts earlier later
  earlierFirst  : Outweighs earlier.source later.source
  uncomfortable : Prop   -- why the earlier reading is awkward for later orthodoxy
  hasDiscomfort : uncomfortable
  cleanedUp     : Prop   -- how the later text smooths over or censors it
  isCleanedUp   : cleanedUp

/-- **Default redaction rule (*lectio difficilior potior*):**
    Whenever a later text sanitizes an uncomfortable earlier claim, the earlier claim
    automatically defeats the later sanitization (and never vice versa). -/
theorem earlier_defeats_sanitization {W : Type u} {earlier later : Claim W}
    (s : Sanitization earlier later) :
    Defeats earlier later ∧ ¬ Defeats later earlier :=
  ⟨⟨s.conflicts, s.earlierFirst⟩, defeats_asymmetric earlier later ⟨s.conflicts, s.earlierFirst⟩⟩

/-! ### Core Stratum 3–4 sanitization cases in this section
    (Four earlier Stratum 1 duplicates formerly listed here—`floodWarner_sanitization`,
     `humanLabor_sanitization`, `breeding_sanitization`, and `pluralCreation_sanitization`—have been
     consolidated onto their canonical earliest-stratum proofs in `NorthAfricaStratum`,
     `SumerianStratum`, and `EarlyBronzeStrata`, and are logged in
     `RejectedClaims.supersededDuplicates`. See `RejectedClaims.all_canonical_sanitizations_defeated`
     for the full cross-stratum suite.) -/

/-- Case 1: Deut 32:8 — `4QDeut^j` (Stratum 4, "sons of God") sanitized in MT (Stratum 5) to "sons of Israel". -/
def deut32_sanitization : Sanitization dssDeut32Claim mtDeut32Claim where
  conflicts     := dssDeut32_defeats_mt.1
  earlierFirst  := dssDeut32_defeats_mt.2
  uncomfortable := True  -- implies heavenly council ruling nations under Elyon
  hasDiscomfort := trivial
  cleanedUp     := True  -- replaces "sons of God" with "sons of Israel"
  isCleanedUp   := trivial

/-- Case 2 (Valence angle): Culture-Bringer Valence — Hesiod's heroic Prometheus (Stratum 3)
    sanitized in Qumran Enoch (Stratum 5) into condemned Azazel to protect the supreme deity's justice.
    (Kept distinct from Case 3's commission angle and Stratum 0's `inanna_me_defeats_enoch_illicit_tech`
     transfer-mechanism angle.) -/
def prometheusHeroicClaim : Claim GreekMythos.RebelBenefactorMyth where
  source := Source.hesiod
  holds  := fun m => ∀ x, m.GivesForbiddenTech x → m.JudgedHeroic x

def azazelCondemnedClaim : Claim GreekMythos.RebelBenefactorMyth where
  source := Source.dssEnoch
  holds  := fun m => ∃ x, m.GivesForbiddenTech x ∧ ¬ m.JudgedHeroic x

def cultureBringer_sanitization :
    Sanitization prometheusHeroicClaim azazelCondemnedClaim where
  conflicts     := fun m ⟨hHeroic, ⟨x, hTech, hNotHeroic⟩⟩ => hNotHeroic (hHeroic x hTech)
  earlierFirst  := by decide
  uncomfortable := True  -- casts the rebel who defied the sky-god as humanity's hero
  hasDiscomfort := trivial
  cleanedUp     := True  -- reframes the forbidden-tech bringer as a corruptor (1 Enoch 8–10)
  isCleanedUp   := trivial

/-- Case 3 (Commission angle): Original Commission — 1st-millennium Mesopotamian Apkallu
    (*Erra* / *Bīt Mēseri*, Stratum 3: sent by Enki to instruct humanity before overstepping)
    sanitized in 1 Enoch 6 (Stratum 5) into uncommissioned rebels. -/
def apkalluCommissionedClaim : Claim MesopotamianParallels.CultureBringer where
  source := Source.apkalluTexts
  holds  := fun c => c.OriginallyCommissioned

def enochUncommissionedClaim : Claim MesopotamianParallels.CultureBringer where
  source := Source.dssEnoch
  holds  := fun c => ¬ c.OriginallyCommissioned

def apkalluCommission_sanitization :
    Sanitization apkalluCommissionedClaim enochUncommissionedClaim where
  conflicts     := fun _ ⟨hComm, hNotComm⟩ => hNotComm hComm
  earlierFirst  := by decide
  uncomfortable := True  -- implies heavenly instructors were legitimately commissioned before falling
  hasDiscomfort := trivial
  cleanedUp     := True  -- 1 Enoch 6 erases their original commission so they are rebels from the start
  isCleanedUp   := trivial

/-- **Section verdict:** all three core sanitization cases defined in this section are defeated.
    (See `RejectedClaims.all_canonical_sanitizations_defeated` for the unified cross-stratum suite.) -/
theorem core_sanitizations_defeated :
    Defeats dssDeut32Claim mtDeut32Claim ∧
    Defeats prometheusHeroicClaim azazelCondemnedClaim ∧
    Defeats apkalluCommissionedClaim enochUncommissionedClaim :=
  ⟨(earlier_defeats_sanitization deut32_sanitization).1,
   (earlier_defeats_sanitization cultureBringer_sanitization).1,
   (earlier_defeats_sanitization apkalluCommission_sanitization).1⟩

end RedactionAndCensorship


/-! ## 13. Clay Mixed with a Committee Member (Atrahasis I & Enuma Elish VI) -/

namespace ClayAndCommitteeBlood

/-- First-principles composition model: instead of hardcoding derived traits,
    entities are built from components, and traits are deduced from what an entity
    is composed of and what properties its components hold. -/
structure CompositionWorld where
  Entity          : Type
  CommitteeMember : Entity → Prop
  EarthlyMatter   : Entity → Prop
  Rebelled        : Entity → Prop
  HasIntellect    : Entity → Prop   -- ṭēmu (planning / agency)
  HasSpirit       : Entity → Prop   -- eṭemmu (enduring spirit / heartbeat)
  Mortal          : Entity → Prop
  ComposedOf      : Entity → Entity → Prop   -- `ComposedOf x c`: `x` is formed using `c`
  Compatible      : Entity → Entity → Prop   -- can interbreed / share biological lineage

/-- General composition laws (not tied to any specific myth): -/
structure CompositionLaws (w : CompositionWorld) : Prop where
  /-- Anything composed of earthly matter is mortal. -/
  earthly_yields_mortal :
    ∀ x c, w.ComposedOf x c → w.EarthlyMatter c → w.Mortal x
  /-- Anything composed of a donor's flesh inherits the donor's spirit. -/
  inherits_spirit :
    ∀ x d, w.ComposedOf x d → w.HasSpirit d → w.HasSpirit x
  /-- Anything composed of a donor's flesh inherits the donor's intellect (ṭēmu). -/
  inherits_intellect :
    ∀ x d, w.ComposedOf x d → w.HasIntellect d → w.HasIntellect x
  /-- Anything composed of a rebellious donor inherits the propensity to rebel. -/
  inherits_rebellion :
    ∀ x d, w.ComposedOf x d → w.Rebelled d → w.Rebelled x
  /-- Sharing a committee-member component makes an entity compatible with committee members. -/
  shared_committee_compat :
    ∀ x d m, w.ComposedOf x d → w.CommitteeMember d → w.CommitteeMember m → w.Compatible x m

/-- **General deduction (no hardcoded derivatives):**
    In *any* world obeying `CompositionLaws`, if `human` is formed from `clay` (`EarthlyMatter`)
    and `donor` (a rebellious `CommitteeMember` with `HasSpirit` and `HasIntellect`),
    then `human` is automatically mortal, has spirit, has intellect, is rebellious,
    and is compatible with every member of the Committee. -/
theorem hybrid_traits_deduced (w : CompositionWorld) (laws : CompositionLaws w)
    (human clay donor : w.Entity)
    (hClay   : w.ComposedOf human clay ∧ w.EarthlyMatter clay)
    (hDonor  : w.ComposedOf human donor ∧ w.CommitteeMember donor ∧
               w.HasSpirit donor ∧ w.HasIntellect donor ∧ w.Rebelled donor) :
    w.Mortal human ∧
    w.HasSpirit human ∧
    w.HasIntellect human ∧
    w.Rebelled human ∧
    (∀ m, w.CommitteeMember m → w.Compatible human m) :=
  ⟨laws.earthly_yields_mortal human clay hClay.1 hClay.2,
   laws.inherits_spirit human donor hDonor.1 hDonor.2.2.1,
   laws.inherits_intellect human donor hDonor.1 hDonor.2.2.2.1,
   laws.inherits_rebellion human donor hDonor.1 hDonor.2.2.2.2,
   fun m hm => laws.shared_committee_compat human donor m hDonor.1 hDonor.2.1 hm⟩

/-- **Why We-ilu was killed (Atrahasis I 208–226):**
    A candidate donor for animating clay must simultaneously be (1) a rebel (solving the
    assembly's need for a scapegoat/penalty for the Igigi strike) and (2) possess `ṭēmu`
    (intellect/planning) and `eṭemmu` (spirit) so the resulting human can actually work. -/
def ValidDonorForPrototype (w : CompositionWorld) (d : w.Entity) : Prop :=
  w.CommitteeMember d ∧ w.Rebelled d ∧ w.HasIntellect d ∧ w.HasSpirit d

/-- Any valid donor used with clay yields a working, intelligent, committee-compatible human. -/
theorem valid_donor_yields_compatible_human (w : CompositionWorld) (laws : CompositionLaws w)
    (human clay donor : w.Entity)
    (hClay : w.ComposedOf human clay ∧ w.EarthlyMatter clay)
    (hMix  : w.ComposedOf human donor)
    (hValid : ValidDonorForPrototype w donor) :
    w.Mortal human ∧ w.HasIntellect human ∧ w.HasSpirit human ∧
    (∀ m, w.CommitteeMember m → w.Compatible human m) := by
  have h := hybrid_traits_deduced w laws human clay donor hClay
    ⟨hMix, hValid.1, hValid.2.2.2, hValid.2.2.1, hValid.2.1⟩
  exact ⟨h.1, h.2.2.1, h.2.1, h.2.2.2.2⟩

/-! *Precedence note:* `ClayAndCommitteeBlood` is strictly a conditional Stratum-1-internal model
    exploring what follows *if* one assumes *Atrahasis* I's slain-god recipe. Because Stratum -1
    (*Pyramid Texts*, `NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter`) defeats
    Stratum 1 divine slaughter, the former Stratum 1 → Stratum 4 defeat
    (`committeeBlood_defeats_sanitized_dust` / `committeeBlood_sanitization`) has been retired
    and logged in `RejectedClaims.supersededDuplicates`. -/

end ClayAndCommitteeBlood


/-! ## 13B. Stratum -2: The Geologic Record (Physical Evidence Anchor — Ahead of All Texts)

Placing the physical/geological record at **Stratum -2** (strictly ahead of all written texts,
starting with Stratum -1 Old Kingdom Egypt and Stratum 0 Sumer) establishes the absolute floor
(`stratum_ge_neg2`). -/

namespace GeologicRecord

open TextualPrecedence

/-- Every source in the corpus has stratum ≥ -2 (the Geologic Record is the absolute floor). -/
theorem stratum_ge_neg2 (s : Source) : -2 ≤ stratum s := by
  cases s <;> decide

/-- A textual claim **survives** a Stratum -2 physical witness iff there exists a joint model
    satisfying both the physical dataset and the textual claim. -/
def SurvivesGeologicRecord {W : Type u} (geo txt : Claim W) : Prop :=
  stratum geo.source = -2 ∧ 0 ≤ stratum txt.source ∧ ∃ w, geo.holds w ∧ txt.holds w

theorem survivesGeologicRecord_not_defeated {W : Type u} (geo txt : Claim W)
    (h : SurvivesGeologicRecord geo txt) :
    ¬ Conflicts geo txt ∧ ¬ Defeats geo txt := by
  rcases h with ⟨_, _, w, hGeo, hTxt⟩
  exact ⟨fun hConf => hConf w ⟨hGeo, hTxt⟩, fun hDef => hDef.1 w ⟨hGeo, hTxt⟩⟩

/-! ### 13B.1 Named Radiometric Benchmarks: Earth Precedes Humans -/

/-- Named primary radiometric benchmarks (ages in years BP):
    - **Canyon Diablo meteorite** (`Pb-Pb` isochron, Patterson 1956): ~4,540,000,000 yrs (Earth formation)
    - **Jack Hills detrital zircon** (Western Australia, `U-Pb`, Wilde et al. 2001 / Valley et al. 2014):
      ~4,374,000,000 yrs (oldest terrestrial crust mineral)
    - **Jebel Irhoud `Irhoud 1–11`** (Morocco, TL/ESR, Hublin et al. / Richter et al. *Nature* 2017):
      ~315,000 yrs (earliest known anatomically modern *Homo sapiens*) -/
def canyonDiabloEarthAgeBP : Nat := 4540000000
def jackHillsZirconAgeBP   : Nat := 4374000000
def jebelIrhoudHumanAgeBP  : Nat := 315000

/-- Radiometric arithmetic proof: both Earth formation and the oldest terrestrial crust zircon
    strictly precede the earliest known *Homo sapiens* fossils. -/
theorem radiometric_earth_precedes_humans :
    jebelIrhoudHumanAgeBP < jackHillsZirconAgeBP ∧
    jackHillsZirconAgeBP < canyonDiabloEarthAgeBP := by
  decide

/-- Minimal physical-epistemic model for Stratum -1:
    - Records Earth's radiometric age and earliest *Homo sapiens* age.
    - Includes `WatchersExist : Prop` explicitly so we can prove Stratum -1 is **agnostic**
      about the Watchers (neither proving nor disproving them). -/
structure GeologicEpistemicModel where
  EarthAgeYearsBP       : Nat
  OldestHumanAgeYearsBP : Nat
  WatchersExist         : Prop

/-- The sole Stratum -1 assertion: Earth strictly precedes humans (`OldestHumanAgeYearsBP < EarthAgeYearsBP`),
    anchored by Canyon Diablo / Jack Hills vs. Jebel Irhoud, with **no assertion** on `WatchersExist`. -/
def geoEarthPrecedesHumansClaim : Claim GeologicEpistemicModel where
  source := Source.geologicRecord
  holds  := fun m => m.OldestHumanAgeYearsBP < m.EarthAgeYearsBP

/-- Stratum 0 (*Enki and Ninmah* lines 1–24 / `PreHumanEpoch`): the earth/cosmos exists
    before humans are brought into being. -/
def sumerianPreHumanEarthClaim : Claim GeologicEpistemicModel where
  source := Source.enkiAndNinmah
  holds  := fun m => m.OldestHumanAgeYearsBP < m.EarthAgeYearsBP

/-- **Consistency with Stratum 0:** Stratum -1's `EarthPrecedesHumans` is strictly consistent
    with Stratum 0's pre-human epoch (`SurvivesGeologicRecord`), witnessed directly by
    Jack Hills zircon (4.374 Ga) > Jebel Irhoud (315 ka). -/
theorem earthPrecedesHumans_consistent_with_stratum0 :
    SurvivesGeologicRecord geoEarthPrecedesHumansClaim sumerianPreHumanEarthClaim := by
  refine ⟨rfl, by decide, ⟨jackHillsZirconAgeBP, jebelIrhoudHumanAgeBP, True⟩,
          radiometric_earth_precedes_humans.1, radiometric_earth_precedes_humans.1⟩

/-! ### 13B.2 Epistemic Boundary: Stratum -1 Cannot Assert Anything About the Watchers -/

/-- **Watcher agnosticism theorem:**
    The Stratum -1 Geologic Record admits *both* a model where Watchers exist and a model where
    Watchers do not exist. Therefore, Stratum -1 provably cannot conflict with or defeat any
    claim affirming Watchers (`WatchersExist`) OR any claim denying Watchers (`¬ WatchersExist`). -/
theorem geologic_agnostic_on_watchers :
    (∃ m, geoEarthPrecedesHumansClaim.holds m ∧ m.WatchersExist) ∧
    (∃ m, geoEarthPrecedesHumansClaim.holds m ∧ ¬ m.WatchersExist) := by
  refine ⟨⟨⟨canyonDiabloEarthAgeBP, jebelIrhoudHumanAgeBP, True⟩, ?_, trivial⟩,
          ⟨⟨canyonDiabloEarthAgeBP, jebelIrhoudHumanAgeBP, False⟩, ?_, fun h => h⟩⟩
  · exact Nat.lt_trans radiometric_earth_precedes_humans.1 radiometric_earth_precedes_humans.2
  · exact Nat.lt_trans radiometric_earth_precedes_humans.1 radiometric_earth_precedes_humans.2

theorem geologic_cannot_defeat_watchers_claim (s : Source) :
    ¬ Defeats geoEarthPrecedesHumansClaim ⟨s, fun m => m.WatchersExist⟩ ∧
    ¬ Defeats geoEarthPrecedesHumansClaim ⟨s, fun m => ¬ m.WatchersExist⟩ := by
  rcases geologic_agnostic_on_watchers with ⟨⟨mYes, hGeoYes, hYes⟩, ⟨mNo, hGeoNo, hNo⟩⟩
  exact ⟨fun hDef => hDef.1 mYes ⟨hGeoYes, hYes⟩,
         fun hDef => hDef.1 mNo  ⟨hGeoNo,  hNo⟩⟩

/-! ### 13B.3 Taphonomic Sampling Bound: Why 50–200 Entities Yield Zero Expected Fossils -/

/-- Simple taphonomic sampling model: if `rarityDenom` individuals are required on average per
    recovered fossil (e.g., ≥ 10,000–1,000,000+ even for terrestrial vertebrates), then any
    small population `pop < rarityDenom` has integer-expected recovered fossils `pop / rarityDenom = 0`. -/
def expectedRecoveredFossils (pop rarityDenom : Nat) : Nat :=
  pop / rarityDenom

theorem small_population_zero_expected_fossils (pop rarityDenom : Nat)
    (hSmall : pop < rarityDenom) :
    expectedRecoveredFossils pop rarityDenom = 0 :=
  Nat.div_eq_of_lt hSmall

/-- Concrete corpus population sizes — Assembly of 50 (Stratum 0 *Enlil and Ninlil*),
    70 ruling sons (Stratum 2 Ugarit `KTU 1.4 VI 46`), and 200 Watchers (Stratum 5 *1 Enoch* 6:6) —
    all yield `0` expected recovered fossils even under a conservative `10,000 : 1` preservation ratio. -/
theorem corpus_watcher_counts_zero_expected_fossils :
    expectedRecoveredFossils 50  10000 = 0 ∧
    expectedRecoveredFossils 70  10000 = 0 ∧
    expectedRecoveredFossils 200 10000 = 0 := by
  decide

/-! ### 13B.4 Hybrid Endogamy vs. Outbreeding Trilemma (Population-Genetics Lemma) -/

/-- Human haploid genome size (~3 billion base pairs). -/
def humanGenomeBp : Nat := 3000000000

/-- Expected base pairs inherited after `g` generations of pure outbreeding (`bp / 2^g`). -/
def outbredExpectedBp (initialBp generations : Nat) : Nat :=
  initialBp / (2 ^ generations)

/-- Endogamous invariance: two hybrid parents with equal fraction `p` yield offspring with
    expected fraction `(p + p) / 2 = p` (zero dilution while the clan stays closed). -/
theorem endogamy_preserves_fraction (p : Nat) : (p + p) / 2 = p := by
  have h : p + p = p * 2 := by omega
  rw [h]
  exact Nat.mul_div_cancel p (by decide)

/-- Outbreeding dilution bound: after 33 generations of pure outbreeding, `2^33 > 3 × 10^9`,
    so the expected surviving base pairs per descendant drops below 1 (`= 0`). -/
theorem outbreeding_33_gens_sub_single_bp :
    outbredExpectedBp humanGenomeBp 33 = 0 := by
  decide

/-- Relational model of the three-way fate of an ancient fertile hybrid population. -/
structure HybridPopulationFate where
  StayedEndogamous  : Prop
  WentExtinct       : Prop
  OutbredAndDiluted : Prop
  DistinctModernPop : Prop

/-- First-principles population-genetics laws:
    1. If a hybrid population does not stay endogamous, it outbreeds and dilutes (`1 / 2^g`).
    2. If it stays endogamous and does not go extinct, it persists as a distinct modern cluster. -/
structure HybridFateLaws (f : HybridPopulationFate) : Prop where
  non_endogamous_outbreeds : ¬ f.StayedEndogamous → f.OutbredAndDiluted
  surviving_endogamous_distinct : f.StayedEndogamous → ¬ f.WentExtinct → f.DistinctModernPop

/-- **Hybrid fate trilemma:** Any ancient fertile hybrid population obeying `HybridFateLaws`
    must either (1) go extinct, (2) outbreed and dilute, or (3) survive as a distinct modern cluster. -/
theorem hybrid_population_trilemma (f : HybridPopulationFate)
    (laws : HybridFateLaws f)
    (hDecEnd : f.StayedEndogamous ∨ ¬ f.StayedEndogamous)
    (hDecExt : f.WentExtinct ∨ ¬ f.WentExtinct) :
    f.WentExtinct ∨ f.OutbredAndDiluted ∨ f.DistinctModernPop := by
  cases hDecEnd with
  | inl hEnd =>
      cases hDecExt with
      | inl hExt    => exact Or.inl hExt
      | inr hNoExt  => exact Or.inr (Or.inr (laws.surviving_endogamous_distinct hEnd hNoExt))
  | inr hNoEnd =>
      exact Or.inr (Or.inl (laws.non_endogamous_outbreeds hNoEnd))

/-! ### 13B.5 Pre-Literate Mesopotamian Archaeological Corroboration (Stratum -2 Physical Record) -/

/-- Named archaeological benchmarks (approximate years BCE; larger value = strictly older):
    - Eridu Temple VII–VI elevated mudbrick platform (~4000–3500 BCE, midpoint 3800 BCE)
    - Uruk Anu Ziggurat / White Temple platform (~3500–3100 BCE, midpoint 3300 BCE)
    - Uruk IV–III proto-cuneiform accounting tablets (barley, beer, sheep, labor rations, ~3200 BCE)
    - Old Kingdom Egypt *Pyramid Texts* (Unas, Stratum -1, ~2375 BCE)
    - Ur III multi-tiered ziggurats & Stratum 0 Sumerian literature (~2100 BCE) -/
def kukSwampDrainageBCE    : Nat := 7500  -- Kuk Swamp (Papua New Guinea, ~8000–7000 BCE, Denham et al. Science 2003): earliest known agricultural water-channel dig on Earth
def chogaMamiCanalsBCE     : Nat := 5700  -- Samarra culture (Choga Mami, ~6000–5500 BCE, Joan Oates): earliest Mesopotamian arid-zone irrigation canals
def eriduTemplePlatformBCE : Nat := 3800
def earliestWheelBCE       : Nat := 3400  -- Fast potter's wheel (~3500 BCE) & earliest wheeled carts (~3500–3200 BCE, Uruk IV / Bronocice)
def urukAnuZigguratBCE     : Nat := 3300
def urukProtoCuneiformBCE  : Nat := 3200
def pyramidTextsBCE        : Nat := 2375
def urIIIStratum0BCE       : Nat := 2100

/-- **Archaeological precedence:** Kuk Swamp drainage channels (`7,500` BCE, Papua New Guinea)
    predate Samarra irrigation canals (`5,700` BCE, Choga Mami), which predate Eridu's elevated
    temple platforms (`3,800` BCE), the wheel (`3,400` BCE, by >2,000 years), Uruk's Anu Ziggurat
    (`3,300` BCE), and proto-cuneiform ration archives (`3,200` BCE)—all strictly predating both
    Stratum -1 Egypt (*Pyramid Texts*) and Stratum 0 Sumerian narrative literature. -/
theorem temple_provisioning_archaeology_precedes_texts :
    urIIIStratum0BCE < pyramidTextsBCE ∧
    pyramidTextsBCE < urukProtoCuneiformBCE ∧
    urukProtoCuneiformBCE < urukAnuZigguratBCE ∧
    urukAnuZigguratBCE < earliestWheelBCE ∧
    earliestWheelBCE < eriduTemplePlatformBCE ∧
    eriduTemplePlatformBCE < chogaMamiCanalsBCE ∧
    chogaMamiCanalsBCE < kukSwampDrainageBCE ∧
    2000 < chogaMamiCanalsBCE - earliestWheelBCE := by
  decide

/-- Relational model of what pre-literate Mesopotamian archaeology corroborates vs. leaves open:
    it physically confirms elevated temple platforms at Eridu/Uruk and a grain/sheep/beer
    rationing economy, while staying strictly agnostic on whether deities literally inhabited them. -/
structure ArchaeologicalCorroborationModel where
  ElevatedTemplePlatformsAtEriduUruk : Prop
  GrainSheepBeerRationEconomy        : Prop
  DeitiesLiterallyInhabitedShrine    : Prop

def preLiterateArchaeologyClaim : Claim ArchaeologicalCorroborationModel where
  source := Source.geologicRecord
  holds  := fun m => m.ElevatedTemplePlatformsAtEriduUruk ∧ m.GrainSheepBeerRationEconomy

/-- **Epistemic boundary theorem:** Stratum -2 pre-literate archaeology corroborates the human
    temple-provisioning institutions at Eridu and Uruk while remaining strictly agnostic on
    whether actual deities inhabited the shrines (both worlds satisfy the physical evidence). -/
theorem archaeology_corroborates_institutions_agnostic_on_deities :
    (∃ m, preLiterateArchaeologyClaim.holds m ∧ m.DeitiesLiterallyInhabitedShrine) ∧
    (∃ m, preLiterateArchaeologyClaim.holds m ∧ ¬ m.DeitiesLiterallyInhabitedShrine) :=
  ⟨⟨⟨True, True, True⟩, ⟨trivial, trivial⟩, trivial⟩,
   ⟨⟨True, True, False⟩, ⟨trivial, trivial⟩, fun h => h⟩⟩

/-- Epistemic boundary model for prehistoric canal digging (`Kuk Swamp` `7,500` BCE,
    `Choga Mami` `5,700` BCE): Stratum -2 physically proves only that **artificial canals were dug**;
    it remains strictly agnostic on whether the diggers were human or non-human / Watchers. -/
structure CanalDiggerEpistemicModel where
  ArtificialCanalsDug    : Prop
  DugByNonHumanOrWatcher : Prop

def prehistoricCanalsDugClaim : Claim CanalDiggerEpistemicModel where
  source := Source.geologicRecord
  holds  := fun m => m.ArtificialCanalsDug

/-- **Canal-digger agnosticism theorem:** Stratum -2 proves artificial canals were dug, while
    both "dug by non-humans/Watchers" and "dug solely by humans" satisfy the physical record. -/
theorem canal_archaeology_agnostic_on_digger_identity :
    (∃ m, prehistoricCanalsDugClaim.holds m ∧ m.DugByNonHumanOrWatcher) ∧
    (∃ m, prehistoricCanalsDugClaim.holds m ∧ ¬ m.DugByNonHumanOrWatcher) :=
  ⟨⟨⟨True, True⟩, trivial, trivial⟩, ⟨⟨True, False⟩, trivial, fun h => h⟩⟩

/-! ### 13B.5b Global Prehistoric Infrastructure Catalog & Watcher-Fallback Rule -/

/-- Functional class of a pre-literate digging, mining, or hydraulic infrastructure project. -/
inductive InfraCategory where
  | subterraneanMining        -- shafts, galleries, trenches for ochre or chert
  | rockCutCisternsChannels   -- bedrock rainwater-harvesting channels & cisterns
  | subterraneanWells         -- bedrock-cut, desert, or stone-lined water wells
  | floodDiversionDitch       -- rock-cut perimeter ditch / moat / flood barrier
  | agriculturalDrainage      -- wetland drainage channels
  | wadiCheckDams             -- stone masonry wadi barrages / basin irrigation
  | alluvialIrrigationCanals  -- perpetual, silt-prone river-basin irrigation canals
  | aquacultureChannels       -- stone-lined eel-trap channels, weirs, and ponds
  | masonryDamReservoirs      -- flood-capture masonry dam & diversion canals
  | stateHydraulicNetwork     -- multi-dam, levee, and urban canal complex
  | earthworkMoundComplex     -- monumental earthwork mounds & connecting ridges
  deriving DecidableEq, Repr

/-- Direct physical evidence linking the workforce of a prehistoric infrastructure project.
    Under our epistemic rule, we do NOT assume humans worked a site unless there is direct
    skeletal or explicit inscriptional/iconographic proof tied to the dig; otherwise,
    Watcher / non-human execution remains permitted (and serves as the fallback attribution). -/
inductive WorkerEvidence where
  | directHumanProof      -- direct Homo sapiens burial with digging tools or explicit human depiction
  | noDirectWorkerProof   -- physical earthwork/channel only; dirt alone does not force human-only labor
  deriving DecidableEq, Repr

/-- Resulting worker attribution under the explicit Watcher-fallback rule. -/
inductive WorkerAttribution where
  | attestedHuman
  | watcherDefault
  deriving DecidableEq, Repr

/-- A dated Stratum -2 prehistoric infrastructure / digging project. -/
structure PrehistoricInfraProject where
  name                   : String
  region                 : String
  dateBCE                : Nat
  category               : InfraCategory
  perpetualAlluvialDredge : Bool   -- true iff flat-delta siltation forces endless seasonal dredging
  workerEvidence         : WorkerEvidence
  deriving Repr

/-- **Watcher-fallback attribution function:** attribute a prehistoric infrastructure project
    to humans *only* when direct physical proof ties humans to the dig; otherwise fall back
    to Watcher / non-human attribution. -/
def assignWorker (p : PrehistoricInfraProject) : WorkerAttribution :=
  match p.workerEvidence with
  | .directHumanProof    => .attestedHuman
  | .noDirectWorkerProof => .watcherDefault

/-- Global catalog of major Stratum -2 pre-literate digging, mining, and hydraulic
    infrastructure projects worldwide (all strictly predating Stratum -1 Egypt `2375` BCE
    and Stratum 0 Sumer `2100` BCE).
    - **Direct human proof (2):**
      1. `Nazlet Khater 4` (~33,000 BP / ~31,000 BCE, Nile Valley, Egypt; Vermeersch et al.):
         vertical shafts, wadi trenches, and underground chert galleries directly associated
         with anatomically modern *Homo sapiens* burial `NK2` + bifacial stone mining axe.
      2. `Scorpion Macehead` (~3,100 BCE, Hierakonpolis, Egypt; Ashmolean Museum):
         Predynastic royal relief depicting a human king holding a hoe opening an irrigation canal.
    - **No direct worker proof (19, open to Watcher attribution):**
      `Lion Cavern / Ngwenya` (~46,000 BCE), `Quintana Roo` submerged cave ochre mines (`La Mina` /
      Sagitario, `Camilo Mina`, `Monkey Dust`, ~10,000 BCE, MacDonald et al. *Science Advances* 2020),
      `San Ramón 15` Chile ochre mine (~10,000 BCE,
      Salazar et al.), `Göbekli Tepe` rock-cut cisterns/channels (~8,500 BCE),
      `Kissonerga-Mylouthkia` wells (~8,300 BCE), `Jericho` rock-cut ditch (~8,000 BCE),
      `Kuk Swamp` drainage (~7,500 BCE), `Wadi Abu Tulayha` barrages (~7,500 BCE),
      `Nabta Playa` desert wells (~7,500 BCE), `Bashidang` ring-ditch (~7,000 BCE),
      `Atlit-Yam` stone-lined wells (~6,500 BCE), `Keweenaw / Old Copper` mining pits (~6,500 BCE,
      Michigan; Isle Royale ~4,500 BCE), `Choga Mami` canals (~5,700 BCE), `Eridu` regional canal
      network (200+ primary, 4,000+ branch canals, ~5,500 BCE, Jotheri et al. *Antiquity* 2025),
      `Zaña Valley / Nanchoc` canals (~4,700 BCE, Peru), `Budj Bim` aquaculture channels (~4,600 BCE),
      `Jawa` dam & reservoirs (~3,500 BCE), `Watson Brake` mound complex (~3,500 BCE, Louisiana),
      and `Liangzhu` state hydraulic network (~3,100 BCE). -/
def prehistoricInfraCatalog : List PrehistoricInfraProject :=
  [ ⟨"Lion Cavern (Ngwenya)",      "Eswatini",         46000, .subterraneanMining,       false, .noDirectWorkerProof⟩
  , ⟨"Nazlet Khater 4 (NK2)",      "Egypt (Nile)",     31000, .subterraneanMining,       false, .directHumanProof⟩
  , ⟨"Quintana Roo Mines (La Mina)", "Americas (Mex.)", 10000, .subterraneanMining,       false, .noDirectWorkerProof⟩
  , ⟨"San Ramón 15 (Taltal)",      "Americas (Chile)", 10000, .subterraneanMining,       false, .noDirectWorkerProof⟩
  , ⟨"Göbekli Tepe Cisterns",      "SE Anatolia",       8500, .rockCutCisternsChannels,  false, .noDirectWorkerProof⟩
  , ⟨"Kissonerga-Mylouthkia",      "Cyprus",            8300, .subterraneanWells,        false, .noDirectWorkerProof⟩
  , ⟨"Jericho Rock-Cut Ditch",     "Jordan Valley",     8000, .floodDiversionDitch,      false, .noDirectWorkerProof⟩
  , ⟨"Kuk Swamp Drainage",         "Papua New Guinea",  7500, .agriculturalDrainage,     false, .noDirectWorkerProof⟩
  , ⟨"Wadi Abu Tulayha Barrages",  "Southern Jordan",   7500, .wadiCheckDams,            false, .noDirectWorkerProof⟩
  , ⟨"Nabta Playa Desert Wells",   "Egypt (Nubia)",     7500, .subterraneanWells,        false, .noDirectWorkerProof⟩
  , ⟨"Bashidang Ring-Ditch",       "Hunan, China",      7000, .floodDiversionDitch,      false, .noDirectWorkerProof⟩
  , ⟨"Atlit-Yam Stone Wells",      "Carmel, Israel",    6500, .subterraneanWells,        false, .noDirectWorkerProof⟩
  , ⟨"Keweenaw Old Copper Pits",   "Americas (Mich.)",  6500, .subterraneanMining,       false, .noDirectWorkerProof⟩
  , ⟨"Choga Mami Canals",          "Central Iraq",      5700, .alluvialIrrigationCanals, true,  .noDirectWorkerProof⟩
  , ⟨"Eridu Canal Network",        "Southern Iraq",     5500, .alluvialIrrigationCanals, true,  .noDirectWorkerProof⟩
  , ⟨"Zaña Valley / Nanchoc",      "Americas (Peru)",   4700, .alluvialIrrigationCanals, false, .noDirectWorkerProof⟩
  , ⟨"Budj Bim Eel Channels",      "Victoria, Aus.",    4600, .aquacultureChannels,      false, .noDirectWorkerProof⟩
  , ⟨"Jawa Dam & Reservoirs",      "NE Jordan",         3500, .masonryDamReservoirs,     false, .noDirectWorkerProof⟩
  , ⟨"Watson Brake Mounds",        "Americas (La.)",    3500, .earthworkMoundComplex,    false, .noDirectWorkerProof⟩
  , ⟨"Liangzhu Hydraulic System",  "Yangtze, China",    3100, .stateHydraulicNetwork,    true,  .noDirectWorkerProof⟩
  , ⟨"Scorpion Macehead Canal",    "Hierakonpolis",     3100, .alluvialIrrigationCanals, true,  .directHumanProof⟩
  ]

/-- **Universal pre-literate precedence:** every project in the global Stratum -2
    infrastructure catalog strictly predates both Stratum -1 Egypt (`2375` BCE) and
    Stratum 0 Sumerian literature (`2100` BCE). -/
theorem all_prehistoric_infra_precedes_written_strata :
    ∀ p ∈ prehistoricInfraCatalog,
      urIIIStratum0BCE < p.dateBCE ∧ pyramidTextsBCE < p.dateBCE := by
  decide

/-- **Watcher-fallback soundness:** under the explicit epistemic rule, a project receives
    `attestedHuman` attribution *if and only if* it carries `directHumanProof`; otherwise
    it defaults to `watcherDefault`. In the 21-project catalog, exactly 2 carry direct human
    proof (`Nazlet Khater 4` and `Scorpion Macehead`) and 19 default to Watchers. -/
theorem watcher_fallback_soundness :
    (∀ p, assignWorker p = .attestedHuman ↔ p.workerEvidence = .directHumanProof) ∧
    (∀ p, assignWorker p = .watcherDefault ↔ p.workerEvidence = .noDirectWorkerProof) ∧
    (prehistoricInfraCatalog.filter (fun p => assignWorker p == .attestedHuman)).length = 2 ∧
    (prehistoricInfraCatalog.filter (fun p => assignWorker p == .watcherDefault)).length = 19 := by
  refine ⟨?_, ?_, by decide, by decide⟩
  · intro p; cases h : p.workerEvidence <;> simp [assignWorker, h]
  · intro p; cases h : p.workerEvidence <;> simp [assignWorker, h]

/-- Helper predicate identifying American sites in `prehistoricInfraCatalog` (kernel-reducible). -/
def isAmericasInfra (p : PrehistoricInfraProject) : Bool :=
  p.region == "Americas (Mex.)" || p.region == "Americas (Chile)" ||
  p.region == "Americas (Mich.)" || p.region == "Americas (Peru)" ||
  p.region == "Americas (La.)"

/-- **Americas pre-literate worker-proof audit:** all 5 cataloged pre-3000 BCE American
    infrastructure projects (`La Mina`, `San Ramón 15`, `Keweenaw Old Copper Pits`,
    `Zaña Valley / Nanchoc`, and `Watson Brake`)—4 of which strictly predate Watson Brake—
    lack direct physical worker proof (`watcherDefault`). -/
theorem americas_prehistoric_infra_no_direct_worker_proof :
    (prehistoricInfraCatalog.filter isAmericasInfra).length = 5 ∧
    (∀ p ∈ prehistoricInfraCatalog,
      isAmericasInfra p = true → assignWorker p = .watcherDefault) := by
  decide

/-- **Generalized infrastructure agnosticism:** for every project in `prehistoricInfraCatalog`
    lacking direct worker proof, Stratum -2 admits both a Watcher-built world and a human-built
    world (generalizing `canal_archaeology_agnostic_on_digger_identity` to all 15 unattributed
    infrastructure sites). -/
theorem unattributed_infra_admits_watchers :
    ∀ p ∈ prehistoricInfraCatalog,
      p.workerEvidence = .noDirectWorkerProof →
      (∃ m : CanalDiggerEpistemicModel, prehistoricCanalsDugClaim.holds m ∧ m.DugByNonHumanOrWatcher) ∧
      (∃ m : CanalDiggerEpistemicModel, prehistoricCanalsDugClaim.holds m ∧ ¬ m.DugByNonHumanOrWatcher) := by
  intro _ _ _
  exact canal_archaeology_agnostic_on_digger_identity

/-- Pre-*Homo sapiens* / deep-Pleistocene structural engineering benchmarks (years BP,
    no builder skeleton directly tied to either structure):
    - **Kalambo Falls (Zambia, ~476,000 ± 23,000 BP; Barham et al., *Nature* 2023):**
      Deliberately notched, interlocking shaped wooden logs preserved by permanent anoxic
      waterlogging and dated by feldspar luminescence (pIRIR)—>160,000 years older than
      anatomically modern *Homo sapiens* (`Jebel Irhoud`, `315,000` BP), exposing an immense
      organic preservation blind spot ("Wood Age").
    - **Bruniquel Cave (France, ~176,500 ± 2,100 BP; Jaubert et al., *Nature* 2016):**
      ~400 broken stalagmites arranged into ring structures 336 m deep inside a dark cave
      with traces of fire, U-series dated. -/
def kalamboFallsWoodJoineryBP : Nat := 476000
def bruniquelCaveRingsBP      : Nat := 176500

/-- **Pre-*Homo sapiens* engineering precedence:** Kalambo Falls interlocking wooden joinery
    (`476,000` BP) strictly predates anatomically modern *Homo sapiens* (`Jebel Irhoud`,
    `315,000` BP) by >160,000 years, while Bruniquel Cave's subterranean stalagmite rings
    (`176,500` BP) strictly predate the ~60,000 BP Out-of-Africa expansion. -/
theorem kalambo_precedes_homo_sapiens :
    100000 < bruniquelCaveRingsBP ∧
    bruniquelCaveRingsBP < jebelIrhoudHumanAgeBP ∧
    jebelIrhoudHumanAgeBP < kalamboFallsWoodJoineryBP ∧
    160000 < kalamboFallsWoodJoineryBP - jebelIrhoudHumanAgeBP := by
  decide

/-- Epistemic boundary model for Kalambo Falls (`476,000` BP) & Bruniquel Cave (`176,500` BP):
    Stratum -2 physically proves *something* engineered interlocking wooden joinery at 476 ka
    with associated Acheulean stone tools and stone-tool cut marks on the wood (and deep-cave
    stalagmite rings at 176.5 ka), while zero builder skeletons exist at either site—leaving
    builder identity (archaic *Homo* vs. non-human / Watchers) formally open unless an explicit
    tool-attribution rule is supplied. -/
structure PreSapiensBuilderModel where
  DeliberateStructureBuilt : Prop
  AcheuleanToolsFound      : Prop
  StoneToolCutMarksOnWood  : Prop
  BuiltByArchaicHomo       : Prop
  BuiltByNonHumanOrWatcher : Prop

def kalamboStructureBuiltClaim : Claim PreSapiensBuilderModel where
  source := Source.geologicRecord
  holds  := fun m =>
    m.DeliberateStructureBuilt ∧ m.AcheuleanToolsFound ∧ m.StoneToolCutMarksOnWood

/-- **"Something built Kalambo Falls with Acheulean stone tools, but we cannot prove what":**
    Stratum -2 proves the 476 ka wooden structure was deliberately engineered with associated
    Acheulean stone tools and stone-tool cut marks, while still admitting both an archaic
    *Homo* builder model and a non-human/Watcher builder model without an extra tool rule. -/
theorem kalambo_builder_identity_open :
    (∃ m, kalamboStructureBuiltClaim.holds m ∧ m.BuiltByArchaicHomo ∧ ¬ m.BuiltByNonHumanOrWatcher) ∧
    (∃ m, kalamboStructureBuiltClaim.holds m ∧ ¬ m.BuiltByArchaicHomo ∧ m.BuiltByNonHumanOrWatcher) :=
  ⟨⟨⟨True, True, True, True, False⟩, ⟨trivial, trivial, trivial⟩, trivial, fun h => h⟩,
   ⟨⟨True, True, True, False, True⟩, ⟨trivial, trivial, trivial⟩, fun h => h, trivial⟩⟩

/-- **Conditional tool-attribution rule for Kalambo Falls:** Builder identity closes to
    archaic *Homo* only if an explicit inductive bridge rule (`AcheuleanToolsFound → BuiltByArchaicHomo`)
    is added as a premise. -/
theorem kalambo_builder_if_acheulean_rule :
    ∀ m : PreSapiensBuilderModel,
      kalamboStructureBuiltClaim.holds m →
      (m.AcheuleanToolsFound → m.BuiltByArchaicHomo) →
      m.BuiltByArchaicHomo :=
  fun _ hKalambo hRule => hRule hKalambo.2.1

/-! ### 13B.6 Regional & Temporal Incompleteness of the Written Origin Record -/

/-- Approximate ages BP of the earliest deciphered narrative origin texts:
    - Old Kingdom *Pyramid Texts* (~2375 BCE ≈ 4,375 yrs BP)
    - Stratum 0 Sumerian literature (~2100 BCE ≈ 4,100 yrs BP) -/
def pyramidTextsAgeBP    : Nat := 4375
def sumerianStratum0AgeBP : Nat := 4100

/-- **310,000-year pre-literate human gap:** Even the earliest deciphered narrative origin texts
    postdate anatomically modern *Homo sapiens* (`jebelIrhoudHumanAgeBP = 315,000` yrs BP) by
    more than 310,000 years—proving the written origin record is temporally incomplete. -/
theorem pre_literate_human_gap :
    310000 < jebelIrhoudHumanAgeBP - pyramidTextsAgeBP ∧
    310000 < jebelIrhoudHumanAgeBP - sumerianStratum0AgeBP := by
  decide

/-- Relational model of a contrastive epithet (e.g., Sumerian *sag-gíg-ga* / Akkadian
    *ṣalmāt qaqqadim*, "the black-headed ones") applied inside an origin text's domain. -/
structure EpithetContrastModel where
  Entity   : Type
  InDomain : Entity → Prop   -- beings within the author's cosmos/horizon
  HasTrait : Entity → Prop   -- bears the distinguishing epithet (e.g., "black-headed")

/-- An epithet is genuinely contrastive inside `m` iff at least one entity in the domain has
    the trait and at least one entity in the domain lacks it. -/
def IsContrastiveEpithet (m : EpithetContrastModel) : Prop :=
  (∃ x, m.InDomain x ∧ m.HasTrait x) ∧ (∃ y, m.InDomain y ∧ ¬ m.HasTrait y)

/-- **Contrastive-epithet incompleteness theorem:**
    Whenever an origin text uses a genuinely contrastive epithet (like "black-headed ones"),
    the labeled group strictly fails to exhaust the domain (`¬ ∀ x, InDomain x → HasTrait x`):
    the text already presupposes a non-matching contrast class (either non-human beings such as
    radiant gods/animals, or outsider human populations beyond the labeled group). -/
theorem contrastive_epithet_implies_non_universal_scope (m : EpithetContrastModel)
    (hCont : IsContrastiveEpithet m) :
    ¬ (∀ x, m.InDomain x → m.HasTrait x) := by
  intro hAll
  rcases hCont with ⟨_, ⟨y, hyDom, hyNot⟩⟩
  exact hyNot (hAll y hyDom)

/-- First securely dated attestation of Sumerian *sag-gíg-ga* ("black-headed ones"):
    Late Early Dynastic IIIb / Sargonic royal inscriptions (~2350 BCE, e.g. Lugalzagesi / Sargon),
    ~850 years *after* Uruk IV proto-cuneiform (~3200 BCE) and ~250 years *before* Stratum 0
    Ur III literary texts (~2100 BCE). -/
def sagGiggaFirstAttestedBCE : Nat := 2350

theorem sagGigga_attestation_window :
    urIIIStratum0BCE < sagGiggaFirstAttestedBCE ∧
    sagGiggaFirstAttestedBCE < urukProtoCuneiformBCE := by
  decide

/-- Relational model of geographic horizon completeness vs. Stratum -2 global humanity. -/
structure HorizonCompletenessModel where
  HumanPop      : Type
  InTextHorizon : HumanPop → Prop  -- e.g., Sumer, Akkad, Elam, Martu, Dilmun, Magan, Meluhha

def geoGlobalHumanityClaim : Claim HorizonCompletenessModel where
  source := Source.geologicRecord
  holds  := fun m => ∃ p, ¬ m.InTextHorizon p  -- e.g., Jebel Irhoud (Morocco) / non-ANE populations

def textExhaustsGlobalHumanityClaim : Claim HorizonCompletenessModel where
  source := Source.enkiWorldOrder
  holds  := fun m => ∀ p, m.InTextHorizon p

/-- **Regional horizon incompleteness (logical contradiction against universalist readings):**
    Because physical observations prove *Homo sapiens* existed outside the Near Eastern / Indian
    Ocean horizon (e.g., Jebel Irhoud, Morocco at ~315 ka; Stonehenge ~2950 BCE), any universalist
    reading claiming Stratum 0's regional list exhausts global humanity produces a direct logical
    contradiction (`Conflicts`). No witness-defeat ordering prior to Stratum 0 is needed. -/
theorem geo_conflicts_regional_exhaustiveness :
    Conflicts geoGlobalHumanityClaim textExhaustsGlobalHumanityClaim := by
  intro m ⟨⟨p, hOut⟩, hAll⟩
  exact hOut (hAll p)

/-! ### 13B.7 Prehistoric Pigment & Iconography Horizon (Stratum -2 Physical Record) -/

/-- Named prehistoric & Early Bronze Age pigment/iconography benchmarks (approximate years BCE;
    larger value = strictly older):
    - Chauvet Cave charcoal-black art (~34,000 BCE / ~36,000 BP; black/ochre, no blue pigment)
    - Mehrgarh earliest traded Badakhshan lapis lazuli (~6500 BCE; ~7000–6000 BCE)
    - Uruk / Naqada II lapis lazuli reaches Mesopotamia & Predynastic Egypt (~3500 BCE)
    - Tell Asmar (Eshnunna) black-bitumen-haired votive statues (~2700 BCE)
    - Egyptian Blue (`CaCuSi₄O₁₀`, first synthetic pigment) & Royal Cemetery of Ur (`BM 121198`
      lapis-lazuli divine bull beard, `BM 121201` Standard of Ur) (~2550 BCE) -/
def chauvetBlackPigmentBCE   : Nat := 34000
def muhlheimAzuriteBCE       : Nat := 11000 -- Mühlheim-Dietesheim (Germany, ~13,000 BP): ground azurite on sandstone palette (surface/application open)
def mehrgarhLapisLazuliBCE   : Nat := 6500
def nearEastLapisArrivalBCE  : Nat := 3500
def tellAsmarBlackHairBCE    : Nat := 2700
def egyptianBlueAndUrLapisBCE : Nat := 2550
def stonehengeStage1BCE      : Nat := 2950  -- ~3000–2920 BCE: ditch, Aubrey Holes & Welsh Preseli bluestones (Parker Pearson et al.)
def stonehengeStage2BCE      : Nat := 2550  -- ~2620–2480 BCE: sarsen trilithons & bluestone circle
def preseliBluestoneQuarryBCE : Nat := 3200 -- ~3400–3000 BCE: Carn Goedog / Craig Rhos-y-felin quarrying in Wales

/-- Explicit material distinction: Welsh Preseli "bluestones" (bluish-grey spotted dolerite/rhyolite)
    are *not* the vivid royal-blue lapis lazuli (`za-gìn`) or synthetic Egyptian Blue (`CaCuSi₄O₁₀`)
    referenced in Sumerian and Egyptian divine iconography. -/
inductive BlueMaterialKind
  | bluishGreyMegalith      -- Preseli spotted dolerite / rhyolite (Stonehenge Stage 1)
  | vividBlueLapisOrPigment -- Badakhshan lapis lazuli (`za-gìn`) & synthetic Egyptian Blue
  deriving DecidableEq, Repr

theorem preseli_not_sumerian_vivid_blue :
    BlueMaterialKind.bluishGreyMegalith ≠ BlueMaterialKind.vividBlueLapisOrPigment ∧
    stonehengeStage1BCE < preseliBluestoneQuarryBCE := by
  decide

/-- **Prehistoric-to-protohistoric iconography chain:**
    Charcoal-black cave art (`34,000` BCE) precedes Final Paleolithic ground azurite (`11,000` BCE,
    Mühlheim-Dietesheim, application surface open), natural lapis-lazuli trade (`6,500` BCE),
    Near Eastern lapis arrival (`3,500` BCE), black-bitumen-haired statues (`2,700` BCE), and
    synthetic Egyptian Blue + Royal Cemetery of Ur lapis inlays (`2,550` BCE)—all strictly predating
    both Stratum -1 *Pyramid Texts* (`2,375` BCE) and *sag-gíg-ga* (`2,350` BCE). -/
theorem prehistoric_pigment_and_lapis_precede_texts :
    sagGiggaFirstAttestedBCE < pyramidTextsBCE ∧
    pyramidTextsBCE < egyptianBlueAndUrLapisBCE ∧
    egyptianBlueAndUrLapisBCE < tellAsmarBlackHairBCE ∧
    tellAsmarBlackHairBCE < nearEastLapisArrivalBCE ∧
    nearEastLapisArrivalBCE < mehrgarhLapisLazuliBCE ∧
    mehrgarhLapisLazuliBCE < muhlheimAzuriteBCE ∧
    muhlheimAzuriteBCE < chauvetBlackPigmentBCE := by
  decide

/-- **Non-ANE radiocarbon anchor (`Stonehenge`):**
    Organized megalithic builders in Atlantic Europe (outside Stratum 0–1's Near Eastern horizon)
    raised Stonehenge Stage 1 (`2,950` BCE) and Stage 2 (`2,550` BCE) centuries before both
    Stratum -1 *Pyramid Texts* (`2,375` BCE) and Stratum 0 Sumerian literature (`2,100` BCE)—
    providing a dated physical witness for `geo_defeats_regional_exhaustiveness`. -/
theorem stonehenge_predates_written_origin_strata :
    urIIIStratum0BCE < pyramidTextsBCE ∧
    pyramidTextsBCE < stonehengeStage2BCE ∧
    stonehengeStage2BCE < stonehengeStage1BCE ∧
    stonehengeStage1BCE < urukProtoCuneiformBCE := by
  decide

/-- Earliest documented written mention of Sumerian `za-gìn` (vivid azure-royal blue / lapis lazuli):
    Early Dynastic IIIa lexical (*ED Stones*) and treasury tablets from Fara (Shuruppak) and
    Abu Salabikh (~2600–2500 BCE, midpoint 2550 BCE). -/
def zaGinFirstWrittenBCE : Nat := 2550

/-- **Rock-solid lapis-lazuli chronology (material → lexical → literary):**
    1. Physical Badakhshan lapis lazuli appears at Mehrgarh (`6,500` BCE) and reaches Mesopotamia
       (`3,500` BCE) ~950 years *before* the first written mention of `za-gìn` (`2,550` BCE).
    2. Written `za-gìn` (`2,550` BCE) strictly precedes Stratum 0 Sumerian literature (`2,100` BCE),
       which in turn precedes Stratum 1 (*Atrahasis* III vi) and Stratum 2 (*Book of the Heavenly Cow*).
    *(Note: we intentionally do **not** codify a causal link between `za-gìn` and `sag-gíg-ga`,
     nor a strict ordering within the overlapping ~2375–2350 BCE error bar of Unas vs. Lugalzagesi;
     what originally coined `sag-gíg-ga` is left explicitly open.)* -/
theorem azure_blue_dependency_chain :
    urIIIStratum0BCE < zaGinFirstWrittenBCE ∧
    zaGinFirstWrittenBCE < nearEastLapisArrivalBCE ∧
    nearEastLapisArrivalBCE < mehrgarhLapisLazuliBCE ∧
    Outweighs Source.enkiWorldOrder Source.atrahasis ∧
    Outweighs Source.atrahasis Source.heavenlyCow := by
  decide

/-- Rock-solid material-to-literature dependency: physical access to a rare material strictly
    precedes its lexical encoding, which strictly precedes its literary motif. -/
structure MaterialToTextDependency where
  MaterialAccessBCE : Nat
  LexicalTermBCE    : Nat
  LiteraryMotifBCE  : Nat

abbrev ValidMaterialToTextDependency (d : MaterialToTextDependency) : Prop :=
  d.LiteraryMotifBCE < d.LexicalTermBCE ∧
  d.LexicalTermBCE < d.MaterialAccessBCE

def sumerianAzureDependency : MaterialToTextDependency where
  MaterialAccessBCE := nearEastLapisArrivalBCE
  LexicalTermBCE    := zaGinFirstWrittenBCE
  LiteraryMotifBCE  := urIIIStratum0BCE

theorem sumerianAzureDependency_valid :
    ValidMaterialToTextDependency sumerianAzureDependency := by
  decide

/-- Strict pre-Sumer chronological gate (`> 3000` BCE): separates pre-Sumerian blue materials
    (Badakhshan lapis lazuli, Iranian/Sinai turquoise, and early copper-glazed faience beads)
    from later Bronze/Iron Age blue technologies (Egyptian Blue paint, cobalt glass, Celtic woad). -/
def preSumerCutoffBCE : Nat := 3000

def badakhshanLapisNearEastBCE : Nat := 3500  -- Tepe Gawra / Uruk & Naqada II (~4000–3500 BCE)
def preSumerTurquoiseBCE       : Nat := 4200  -- Nishapur / Badarian–Naqada Egypt (~6000–3500 BCE)
def preSumerFaienceBeadsBCE    : Nat := 4000  -- Badarian–Naqada Egypt & Ubaid–Uruk (~4400–3500 BCE)
def huacaPrietaIndigoBCE       : Nat := 4200  -- Huaca Prieta (Peru, ~6,200 BP, Splitstoser et al. Sci. Adv. 2016): earliest indigo-dyed blue cotton textile
def cobaltBlueGlassBCE         : Nat := 1400  -- Late Bronze Age Egypt / Uluburun (~1500–1200 BCE)
def celticWoadBCE              : Nat := 54    -- Julius Caesar, De Bello Gallico 5.14 (~54 BCE)

/-- **Pre-Sumer (>3000 BCE) blue-material filter:**
    The verified pre-Sumerian blue sources—Near Eastern Badakhshan lapis, turquoise, early
    copper-glazed faience, and South American Huaca Prieta indigo-dyed cotton (`4,200` BCE)—all
    pass the `> 3000` BCE gate; synthetic Egyptian Blue (`2,550` BCE), Late Bronze cobalt glass
    (`1,400` BCE), and Iron Age Celtic woad (`54` BCE) are strictly excluded. -/
theorem preSumer_blue_sources_filter :
    (preSumerCutoffBCE < badakhshanLapisNearEastBCE ∧
     preSumerCutoffBCE < preSumerTurquoiseBCE ∧
     preSumerCutoffBCE < preSumerFaienceBeadsBCE ∧
     preSumerCutoffBCE < huacaPrietaIndigoBCE) ∧
    (egyptianBlueAndUrLapisBCE < preSumerCutoffBCE ∧
     cobaltBlueGlassBCE < preSumerCutoffBCE ∧
     celticWoadBCE < preSumerCutoffBCE) := by
  decide

/-- Earliest South Asian written blue divine epithet: *Yajurveda* (*Śatarudrīya*, ~1000–800 BCE,
    midpoint 900 BCE) introduces *Nīlagrīva* ("blue-throated" Rudra/Shiva), over 1,500 years after
    Sumerian ED IIIa `za-gìn` temple records (`2,550` BCE). -/
def yajurvedaNilagrivaBCE : Nat := 900

/-- **Global chronological chain for vivid blue in ritual & divine worship:**
    1. Pre-literate funerary/temple lapis deposits: Mehrgarh (`6,500` BCE) → Uruk/Tepe Gawra (`3,500` BCE)
       (with Stonehenge Stage 1's bluish-grey Preseli megaliths in parallel at `2,950` BCE).
    2. Earliest *documented* divine-worship vivid blue: ED IIIa `za-gìn` temple tablets & Great Lyre
       of Ur (`2,550` BCE).
    3. Earliest narrative blue-bearded/haired gods: Stratum 0 Sumer (`2,100` BCE).
    4. Earliest South Asian written blue divine epithet: *Yajurveda* *Nīlagrīva* (`900` BCE). -/
theorem global_blue_divine_worship_chain :
    yajurvedaNilagrivaBCE < urIIIStratum0BCE ∧
    urIIIStratum0BCE < zaGinFirstWrittenBCE ∧
    zaGinFirstWrittenBCE < stonehengeStage1BCE ∧
    stonehengeStage1BCE < nearEastLapisArrivalBCE ∧
    nearEastLapisArrivalBCE < mehrgarhLapisLazuliBCE ∧
    1500 < zaGinFirstWrittenBCE - yajurvedaNilagrivaBCE := by
  decide

/-- Neolithic Anatolian monumental/bull-horn benchmarks and Early Dynastic → Sargonic horned-crown
    progression (approximate years BCE; larger = older):
    - **Göbekli Tepe** (SE Anatolia, Euphrates headwaters, ~9600–8200 BCE, midpoint 9,000 BCE):
      monumental T-shaped anthropomorphic pillars with bulls, serpents, scorpions, vultures.
    - **Çatalhöyük** (Central Anatolia, ~7400–6000 BCE, midpoint 6,700 BCE):
      plastered bull-horn shrines (*bucrania*) mounted in rows on walls (architectural, not worn).
    - **Stele of the Vultures** (Louvre `AO 50`, ED IIIb Lagash ~2450 BCE):
      early single-pair horned divine headdress (contemporary with ED IIIa–b seals ~2600–2450 BCE).
    - **Adda Seal** (`BM 89115`, Akkadian/Sargonic ~2300 BCE):
      stacked multi-tiered horned crowns on Enki, Inanna, and Shamash.
    - **Victory Stele of Naram-Sin** (Louvre `Sb 4`, ~2250 BCE):
      first human king claiming divinity via a horned helmet. -/
def gobekliTepeBCE               : Nat := 9000
def catalhoyukBucraniaBCE        : Nat := 6700
def steleOfVulturesSingleHornBCE : Nat := 2450
def addaSealStackedHornsBCE      : Nat := 2300
def naramSinHornedHelmetBCE      : Nat := 2250

/-- **Anatolia → Eridu → Early Dynastic/Sargonic horned-crown chain:**
    Neolithic Anatolian monumental ritual architecture (`Göbekli Tepe` `9,000` BCE) and wall-mounted
    bull-horn shrines (`Çatalhöyük` `6,700` BCE) strictly predate Eridu's temple platforms (`3,800` BCE),
    which predate ED III single-pair horned divine headdresses (`2,450` BCE), Sargonic stacked
    multi-tiered council crowns (`Adda Seal` `2,300` BCE), and Ur III Stratum 0 literature (`2,100` BCE). -/
theorem anatolia_and_ed_horned_crown_chain :
    urIIIStratum0BCE < naramSinHornedHelmetBCE ∧
    naramSinHornedHelmetBCE < addaSealStackedHornsBCE ∧
    addaSealStackedHornsBCE < steleOfVulturesSingleHornBCE ∧
    steleOfVulturesSingleHornBCE < eriduTemplePlatformBCE ∧
    eriduTemplePlatformBCE < catalhoyukBucraniaBCE ∧
    catalhoyukBucraniaBCE < gobekliTepeBCE := by
  decide

/-! ### 13B.8 Ancient DNA (aDNA) Hair-Pigmentation Benchmarks (Stratum -2 Physical Record) -/

/-- Named peer-reviewed aDNA pigmentation benchmarks (approximate years BCE; larger = older):
    - **Afontova Gora 3** (Siberia, Ancient North Eurasian, Mathieson et al. *Nature* 2018):
      earliest sequenced carrier of derived `KITLG` (`rs12821256`) blond-hair allele (~17,000 BP ≈ 15,000 BCE).
    - **Motala SHG** (Sweden, Scandinavian Hunter-Gatherers, ~8,000 BP ≈ 6,000 BCE):
      carries both `KITLG` blond and `MC1R` red-hair variants in Northern Europe.
    - **Yamnaya / Steppe Bronze Age expansion** (~3000–2500 BCE, midpoint 2,800 BCE):
      spreads `KITLG`/`MC1R` across the North Caucasus–Steppe interface and into Europe. -/
def afontovaGora3BlondAlleleBCE : Nat := 15000
def villabruna1BlueEyeAlleleBCE : Nat := 12000  -- Villabruna 1 (Italy, ~14,000 BP, Fu et al. Nature 2016): earliest HERC2 rs12913832 blue-eye allele
def motalaSHGLightHairBCE       : Nat := 6000
def khvalynskSteppeMaikopBCE    : Nat := 4000   -- Khvalynsk / Steppe Maikop (Volga–North Caucasus Steppe, ~4,500–3,500 BCE, Wang et al. Nat. Comm. 2019): strictly pre-Sumer (>3000 BCE)
def yamnayaSteppeMigrationBCE   : Nat := 2800

/-- Explicit epistemic boundary inside Stratum -2 separating:
    1. **Direct physical fossils / artifacts / sequenced specimens** (e.g., Jebel Irhoud,
       Afontova Gora 3, Villabruna 1, pre-existing Eurasian Neanderthals/Denisovans), vs.
    2. **Inferred statistical demographic events** (e.g., the ~60,000 BP majority Out-of-Africa
       expansion wave that arrived *later* into an already-occupied Eurasia). -/
inductive PhysicalEvidenceKind
  | directFossilOrSpecimen
  | inferredGenomicEvent
  deriving DecidableEq, Repr

/-- Approximate split of the archaic Eurasian hominin lineage (Neanderthals / Denisovans) from
    the modern human lineage (~600,000 BP): archaic hominins already inhabited Eurasia long before
    the ~60,000 BP majority *Homo sapiens* expansion wave arrived. -/
def archaicEurasianLineageBP : Nat := 600000

/-- Early African vs. Asian genus *Homo* radiometric fossil benchmarks (years BP):
    - **Ledi-Geraru (`LD 350-1`, Ethiopia, Villmoare et al. *Science* 2015):** ~2,800,000 BP (earliest genus *Homo*)
    - **Drimolen (`DNH 134`, South Africa, Herries et al. *Science* 2020):** ~2,000,000 BP (earliest *H. erectus*)
    - **Dmanisi (Georgia, South Caucasus, Lordkipanidze et al. *Science* 2013):** ~1,850,000 BP (earliest *Homo* outside Africa)
    - **Lantian (China):** ~1,630,000 BP (early East Asian *H. erectus*) -/
def lediGeraruHomoBP  : Nat := 2800000
def drimolenErectusBP : Nat := 2000000
def dmanisiErectusBP  : Nat := 1850000
def lantianErectusBP  : Nat := 1630000

/-- **Africa precedes Asia for genus *Homo*:**
    African genus *Homo* (`2.80 Ma`) and African *H. erectus* (`2.00 Ma`) strictly predate the
    earliest Eurasian/Asian *H. erectus* fossils (`Dmanisi` `1.85 Ma`, `Lantian` `1.63 Ma`),
    which in turn strictly predate the archaic Eurasian split (`600 ka`) and *H. sapiens* (`315 ka`). -/
theorem africa_homo_precedes_asia_homo :
    jebelIrhoudHumanAgeBP < archaicEurasianLineageBP ∧
    archaicEurasianLineageBP < lantianErectusBP ∧
    lantianErectusBP < dmanisiErectusBP ∧
    dmanisiErectusBP < drimolenErectusBP ∧
    drimolenErectusBP < lediGeraruHomoBP := by
  decide

/-- Recent Out-of-Africa majority (~95–98%) demographic expansion & shared non-African Neanderthal
    admixture pulse (Green et al., *Science* 2010; mtDNA L3 / Y-DNA CT branching ~70,000–50,000 BP):
    - Inferred majority demographic bottleneck / expansion wave: ~60,000 BP (~58,000 BCE)
    - Shared ~1–2% Neanderthal admixture pulse with pre-existing Eurasians: ~52,000 BP (~50,000 BCE)
    *(Explicitly NOT a 100% sole-founder event into an empty Eurasia.)* -/
def outOfAfricaBottleneckBP      : Nat := 60000
def neanderthalAdmixturePulseBP  : Nat := 52000
def outOfAfricaBottleneckBCE     : Nat := 58000
def neanderthalAdmixturePulseBCE : Nat := 50000

/-- **Boundary theorem (pre-existing fossils ≠ later inferred demographic wave):**
    1. Direct fossils and inferred genomic events are distinct evidence classes.
    2. Archaic Eurasian hominins (`600,000` BP) and African *Homo sapiens* (`315,000` BP) strictly
       precede the later-arriving ~60,000 BP majority Out-of-Africa expansion wave—confirming it
       entered an already-occupied Eurasia (with ~1–2% Neanderthal / regional Denisovan admixture). -/
theorem archaic_eurasians_precede_ooa_wave :
    PhysicalEvidenceKind.directFossilOrSpecimen ≠ PhysicalEvidenceKind.inferredGenomicEvent ∧
    neanderthalAdmixturePulseBP < outOfAfricaBottleneckBP ∧
    outOfAfricaBottleneckBP < jebelIrhoudHumanAgeBP ∧
    jebelIrhoudHumanAgeBP < archaicEurasianLineageBP := by
  decide

/-- **Out-of-Africa consistency chain (zero contradiction with Anatolia, Siberia, Europe, or Peru):**
    Every post-50 ka Eurasian, Anatolian, and American benchmark in Stratum -2 sits tens of thousands
    of years strictly *downstream* of both Jebel Irhoud (`315,000` BP), the ~60,000 BP majority
    expansion wave (`58,000` BCE), and the shared Near Eastern Neanderthal pulse (`50,000` BCE). -/
theorem out_of_africa_bottleneck_chain :
    neanderthalAdmixturePulseBP < outOfAfricaBottleneckBP ∧
    outOfAfricaBottleneckBP < jebelIrhoudHumanAgeBP ∧
    huacaPrietaIndigoBCE < gobekliTepeBCE ∧
    gobekliTepeBCE < afontovaGora3BlondAlleleBCE ∧
    afontovaGora3BlondAlleleBCE < chauvetBlackPigmentBCE ∧
    chauvetBlackPigmentBCE < neanderthalAdmixturePulseBCE ∧
    neanderthalAdmixturePulseBCE < outOfAfricaBottleneckBCE := by
  decide

/-- Sahul / Australia continuous *Homo sapiens* settlement benchmarks (years BP):
    - **Madjedbebe / widespread Sahul settlement** (Clarkson et al. *Nature* 2017; conservative
      universally accepted floor ~50,000 BP, with earliest optically stimulated luminescence ~65,000 BP)
    - **Lake Mungo (New South Wales, Australia):** ~42,000 BP (direct skeletal remains)
    *(Nested inside the ~60,000 BP East African exit with ~3–6% regional Denisovan admixture;
     blond hair in Melanesia arose via an independent `TYRP1` mutation, Kenny et al. *Science* 2012.)* -/
def sahulConsensusSettlementBP : Nat := 50000
def lakeMungoSahulBP           : Nat := 42000

theorem sahul_downstream_of_africa_precedes_sumer :
    sumerianStratum0AgeBP < lakeMungoSahulBP ∧
    lakeMungoSahulBP < sahulConsensusSettlementBP ∧
    sahulConsensusSettlementBP < outOfAfricaBottleneckBP ∧
    outOfAfricaBottleneckBP < jebelIrhoudHumanAgeBP := by
  decide

/-- Siberia → Beringia → Americas ancient DNA (aDNA) benchmarks (years BP):
    - **Mal'ta (`MA-1`, south-central Siberia, ~24,000 BP; Raghavan et al. *Nature* 2014):**
      Ancient North Eurasian (ANE) genome contributing ~14–38% of Native American ancestry
      (proving dual ANE + East Asian admixture formed in Siberia prior to American dispersal).
    - **Beringian Split (~25,000–20,000 BP, midpoint 22,000 BP; Moreno-Mayar et al. *Nature* 2018):**
      Divergence of Ancient Beringians from Northern/Southern Native American ancestors.
    - **Ust-Kyakhta-3 (`UKY`, Lake Baikal, Siberia, ~14,000 BP):** Siberian ANE + East Asian
      sister lineage to ancestral Native Americans.
    - **Anzick-1 (Montana, ~12,800 BP; Rasmussen et al. *Nature* 2014):** Clovis infant carrying
      the exact Siberian/Beringian dual ancestry, directly ancestral to modern Central/South
      American Indigenous populations.
    - **Upward Sun River (`USR1`, central Alaska, ~11,500 BP; Moreno-Mayar et al. *Nature* 2018):**
      Ancient Beringian basal sister branch to all other Native Americans.
    - **Kolyma1 (Duvanny Yar, NE Siberia, ~9,800 BP; Sikora et al. *Nature* 2019):**
      Ancient Paleosiberian (APS) Old World sister lineage.
    *(Note: Amazonian "Population Y" [Skoglund et al. *Nature* 2015] adds a ~1–2% Australasian-like
     affinity nested inside the Asian/OOA tree, not a non-Asian origin.)* -/
def maltaMA1SiberiaBP     : Nat := 24000
def beringianSplitBP      : Nat := 22000
def whiteSandsFootprintsBP : Nat := 22000  -- White Sands National Park, NM (~23,000–21,000 BP; Bennett et al. Science 2021; Pigati et al. Science 2023; Holliday et al. Science Advances 2025): triple-verified bare human footprints (no aDNA)
def ustKyakhta3SiberiaBP  : Nat := 14000
def anzick1MontanaBP      : Nat := 12800
def upwardSunRiverUSR1BP  : Nat := 11500
def kolyma1DuvannyYarBP   : Nat := 9800

/-- **Siberia → Beringia → Americas aDNA chain & White Sands presence floor:**
    All sequenced Siberian donor/sister genomes and earliest American genomes sit strictly
    downstream of the ~60,000 BP Out-of-Africa exit and strictly upstream of Stratum 0 Sumer
    (`4,100` BP). Meanwhile, triple-verified human footprints at White Sands (`22,000` BP)
    establish physical human presence in North America >9,000 years before Clovis (`Anzick-1`,
    `12,800` BP) and concurrent with the Beringian split (`~22,000` BP). -/
theorem siberia_beringia_americas_adna_chain :
    sumerianStratum0AgeBP < kolyma1DuvannyYarBP ∧
    kolyma1DuvannyYarBP < upwardSunRiverUSR1BP ∧
    upwardSunRiverUSR1BP < anzick1MontanaBP ∧
    anzick1MontanaBP < ustKyakhta3SiberiaBP ∧
    ustKyakhta3SiberiaBP < beringianSplitBP ∧
    beringianSplitBP < maltaMA1SiberiaBP ∧
    maltaMA1SiberiaBP < outOfAfricaBottleneckBP ∧
    9000 < whiteSandsFootprintsBP - anzick1MontanaBP ∧
    whiteSandsFootprintsBP = beringianSplitBP := by
  decide

/-- Epistemic boundary for Beringia + White Sands (~23,000–21,000 BP, no recovered aDNA):
    Stratum -2 establishes BOTH (1) direct physical human presence at White Sands (~22,000 BP)
    and (2) that all *sequenced* ancient and modern Indigenous American lineages descend from
    the Siberian/Beringian founding wave—while remaining strictly open to other unsampled
    pre-LGM human groups who left no surviving DNA. -/
structure AmericasPeoplingEpistemicModel where
  PhysicalHumansAtWhiteSands22ka        : Prop
  SequencedAmericansFromSiberiaBeringia : Prop
  OtherUnsampledPreLGMGroupsPresent     : Prop

def siberiaBeringiaGenomicClaim : Claim AmericasPeoplingEpistemicModel where
  source := Source.geologicRecord
  holds  := fun m => m.PhysicalHumansAtWhiteSands22ka ∧ m.SequencedAmericansFromSiberiaBeringia

theorem americas_unsampled_prelgm_epistemic_boundary :
    (∃ m, siberiaBeringiaGenomicClaim.holds m ∧ m.OtherUnsampledPreLGMGroupsPresent) ∧
    (∃ m, siberiaBeringiaGenomicClaim.holds m ∧ ¬ m.OtherUnsampledPreLGMGroupsPresent) :=
  ⟨⟨⟨True, True, True⟩, ⟨trivial, trivial⟩, trivial⟩,
   ⟨⟨True, True, False⟩, ⟨trivial, trivial⟩, fun h => h⟩⟩

/-- Least-controversial radiometrically dated non-written symbolic art milestones (years BCE):
    - **Blombos Cave** (South Africa, Henshilwood et al. *Nature* 2018): ~73,000 BP (~71,000 BCE),
      earliest consensus abstract drawing (red ochre cross-hatched silcrete flake; precedes ~60 ka OOA).
    - **Leang Karampuang** (Sulawesi, Indonesia, Oktaviana et al. *Nature* 2024): ~51,200 BP (~49,200 BCE),
      earliest consensus figurative cave painting (red ochre, U-series dated).
    - **Hohlenstein-Stadel "Lion-Man"** (Germany): ~40,000 BP (~38,000 BCE), earliest consensus
      figurative composite ivory sculpture.
    *(Debated ~64.8 ka Spanish Neanderthal cave markings are intentionally omitted.)* -/
def blombosCaveDrawingBCE     : Nat := 71000
def leangKarampuangCaveArtBCE : Nat := 49200
def hohlensteinLionManBCE     : Nat := 38000

theorem earliest_symbolic_art_chain :
    chauvetBlackPigmentBCE < hohlensteinLionManBCE ∧
    hohlensteinLionManBCE < leangKarampuangCaveArtBCE ∧
    leangKarampuangCaveArtBCE < outOfAfricaBottleneckBCE ∧
    outOfAfricaBottleneckBCE < blombosCaveDrawingBCE := by
  decide

/-- **Rock-solid aDNA chronology:** Derived blond (`KITLG`, `15,000` BCE), blue-eye (`HERC2`, `12,000` BCE),
    and red (`MC1R`, `6,000` BCE) alleles were already present on the Volga–North Caucasus Steppe
    (`Khvalynsk / Steppe Maikop`, `4,000` BCE) strictly *before* the pre-Sumer gate (`3,000` BCE),
    before *sag-gíg-ga* (`2,350` BCE), and before Stratum 0 Sumerian literature (`2,100` BCE). -/
theorem adna_hair_diversity_precedes_sagGigga :
    urIIIStratum0BCE < sagGiggaFirstAttestedBCE ∧
    sagGiggaFirstAttestedBCE < yamnayaSteppeMigrationBCE ∧
    yamnayaSteppeMigrationBCE < preSumerCutoffBCE ∧
    preSumerCutoffBCE < khvalynskSteppeMaikopBCE ∧
    khvalynskSteppeMaikopBCE < motalaSHGLightHairBCE ∧
    motalaSHGLightHairBCE < villabruna1BlueEyeAlleleBCE ∧
    villabruna1BlueEyeAlleleBCE < afontovaGora3BlondAlleleBCE := by
  decide

/-- Conflict check model: prehistoric Stratum -2 aDNA (blue eyes `HERC2`, blond `KITLG`, red `MC1R`)
    vs. (a) any hypothetical single-phenotype claim (`∀ h, HasBlackHairBrownEyes h` — NOT attributed
    to Genesis, since Gen 25:25 calls Esau "red"; the former false `Source.genesis` attribution is
    logged in `RejectedClaims.supersededDuplicates`), and (b) Stratum 0's regional Near Eastern scope. -/
structure GlobalPhenotypeModel where
  Human                 : Type
  HasBlackHairBrownEyes : Human → Prop
  RegionalNearEastOnly  : Prop

def adnaPrehistoricDiversityClaim : Claim GlobalPhenotypeModel where
  source := Source.geologicRecord
  holds  := fun m => ∃ h, ¬ m.HasBlackHairBrownEyes h

def regionalSumerianScopeClaim : Claim GlobalPhenotypeModel where
  source := Source.enkiWorldOrder
  holds  := fun m => m.RegionalNearEastOnly

/-- **Conflict result 1 (source-free logical check):** Stratum -2 prehistoric aDNA refutes any
    model in which all humanity shared one uniform dark-haired/brown-eyed phenotype. -/
theorem adna_refutes_uniform_phenotype (m : GlobalPhenotypeModel)
    (hDiv : adnaPrehistoricDiversityClaim.holds m) :
    ¬ (∀ h, m.HasBlackHairBrownEyes h) := by
  intro hAll
  rcases hDiv with ⟨h, hNonUniform⟩
  exact hNonUniform (hAll h)

/-- **Conflict result 2 (no conflict):** Stratum -2 prehistoric diversity is completely consistent
    with Stratum 0's regionally scoped Near Eastern narrative (`SurvivesGeologicRecord`). -/
theorem adna_consistent_with_regional_sumer :
    SurvivesGeologicRecord adnaPrehistoricDiversityClaim regionalSumerianScopeClaim :=
  ⟨rfl, by decide, ⟨Unit, fun _ => False, True⟩, ⟨(), fun h => h⟩, trivial⟩

/-- Epistemic boundary model for aDNA hair diversity vs. Sumerian *sag-gíg-ga*:
    Stratum -2 aDNA proves non-black-haired Eurasian populations existed before Sumer,
    while remaining strictly agnostic on whether Sumerian contact with them coined *sag-gíg-ga*. -/
structure ADNAEpithetBoundaryModel where
  NonBlackHairAllelesPrecedeSumer : Prop
  SumerCoinedEpithetFromOutsiders : Prop

def adnaHairDiversityClaim : Claim ADNAEpithetBoundaryModel where
  source := Source.geologicRecord
  holds  := fun m => m.NonBlackHairAllelesPrecedeSumer

theorem adna_proves_existence_agnostic_on_sumerian_coining :
    (∃ m, adnaHairDiversityClaim.holds m ∧ m.SumerCoinedEpithetFromOutsiders) ∧
    (∃ m, adnaHairDiversityClaim.holds m ∧ ¬ m.SumerCoinedEpithetFromOutsiders) :=
  ⟨⟨⟨True, True⟩, trivial, trivial⟩, ⟨⟨True, False⟩, trivial, fun h => h⟩⟩

/-- Earliest unambiguous written attestation of blond hair in the ANE / Mediterranean corpus:
    Archaic Greek `ξανθός` (*xanthos*, "blond / golden-haired") in Homer (*Iliad* 1.197 Achilles,
    3.284 Menelaus, 5.500 Demeter) and Hesiod (*Theogony* 947 Ariadne) (~750–700 BCE, Stratum 3).
    *(Audit note: South Asian *Rigveda* ~1500–1200 BCE uses `hari-keśa` "tawny/golden-haired"
     for Indra as solar/luminous imagery, and 4th Dynasty Giza tomb reliefs of Hetepheres II
     ~2550 BCE are painted art, not written text.)* -/
def firstWrittenBlondGreekBCE : Nat := 750

/-- **14,000-year aDNA-to-text gap & post-Sumerian arrival of written blondness:**
    1. Unambiguous written blond hair (`750` BCE, Stratum 3) appears **>14,000 years after**
       the earliest sequenced `KITLG` blond allele (`15,000` BCE, Afontova Gora 3).
    2. It appears **>1,350 years after** Stratum 0 Sumerian literature (`2,100` BCE) and
       **1,600 years after** *sag-gíg-ga* (`2,350` BCE), and Stratum 0 strictly outweighs Stratum 3. -/
theorem written_blond_postdates_adna_and_sumer :
    14000 < afontovaGora3BlondAlleleBCE - firstWrittenBlondGreekBCE ∧
    1300 < urIIIStratum0BCE - firstWrittenBlondGreekBCE ∧
    firstWrittenBlondGreekBCE < urIIIStratum0BCE ∧
    urIIIStratum0BCE < sagGiggaFirstAttestedBCE ∧
    Outweighs Source.enkiAndNinmah Source.hesiod := by
  decide

/-- Forensically verified physical vs. written red-hair benchmarks (approximate years BCE; larger = older):
    - **Motala SHG** (`6,000` BCE aDNA): rock-solid pre-Sumer `MC1R` red-hair variant.
    - **Ramesses II (`CG 61078`, ~1213 BCE):** earliest forensically confirmed natural red hair via
      hair-shaft microscopy (pheomelanin confirmed beneath henna dye, Balout & Roubet 1985).
      *(Note: Gebelein Man A `BM EA 32751` ~3400 BCE was retired to `RejectedClaims.supersededDuplicates`
       because hot alkaline sand can bleach dark eumelanin toward ginger without aDNA/microscopy.)*
    - **Xenophanes of Colophon (frag. B16, ~530 BCE):**
      earliest unambiguous written attestation of red hair (Greek `πυρρούς`, Thracians' red-haired gods;
      paralleled by Stratum 4 Gen 25:25 / 1 Sam 16:12 `ʾadmônî` and Herodotus 4.108 ~440 BCE). -/
def ramessesIIRedHairBCE        : Nat := 1213
def firstWrittenRedHairGreekBCE : Nat := 530

/-- **Physical/aDNA precedence over written red-hair records:**
    Pre-Sumer aDNA (`Motala SHG`, `6,000` BCE) strictly predates the pre-Sumer gate (`3,000` BCE)
    and Stratum 0 Sumer (`2,100` BCE), and forensically confirmed physical red hair (`Ramesses II`,
    `1,213` BCE) strictly predates the first written red-hair text (`530` BCE) by >650 years
    (>5,400 years from Motala aDNA). -/
theorem physical_red_hair_precedes_written_red_hair :
    firstWrittenRedHairGreekBCE < ramessesIIRedHairBCE ∧
    ramessesIIRedHairBCE < urIIIStratum0BCE ∧
    urIIIStratum0BCE < preSumerCutoffBCE ∧
    preSumerCutoffBCE < motalaSHGLightHairBCE ∧
    650 < ramessesIIRedHairBCE - firstWrittenRedHairGreekBCE ∧
    5400 < motalaSHGLightHairBCE - firstWrittenRedHairGreekBCE := by
  decide

end GeologicRecord


/-! ## 13C. Stratum -1: North Africa — Old Kingdom Egypt (*Pyramid Texts*, ~2375–2184 BCE)

The Old Kingdom *Pyramid Texts* carved in limestone at Saqqara (Unas ~2375–2345 BCE,
Teti, Pepi I, Merenre, Pepi II ~2184 BCE) are the **only** deciphered mythological corpus
on Earth that strictly precedes Stratum 0 Sumerian literary tablets (~2100–1900 BCE).
(Middle Kingdom *Coffin Texts* ~2050–1700 BCE and New Kingdom *Book of the Heavenly Cow*
~1350 BCE are excluded from Stratum -1 because they do not precede Stratum 0.) -/

namespace NorthAfricaStratum

open TextualPrecedence

/-- **No witness-defeat ordering prior to Stratum 0:**
    Physical observations (`-2`), Old Kingdom *Pyramid Texts* (`-1`), and Stratum 0 Sumerian
    texts (`0`) do not form a witness-defeat chain against each other; they are checked for
    logical consistency (`pyramidTexts_consistent_with_stratum0`) and concrete dependency order. -/
theorem pre_stratum0_no_witness_defeat :
    ¬ Outweighs Source.geologicRecord Source.pyramidTexts ∧
    ¬ Outweighs Source.pyramidTexts Source.enkiAndNinmah ∧
    ¬ Outweighs Source.pyramidTexts Source.eriduGenesis := by
  refine ⟨no_witness_ordering_before_stratum0 _ _ (by decide),
          no_witness_ordering_before_stratum0 _ _ (by decide),
          no_witness_ordering_before_stratum0 _ _ (by decide)⟩

/-! ### 13C.1 Primordial Waters (`Nun`) & Pre-Human Cosmos (`PT 571` §1466b–d, `PT 486` §1040a–d) -/

/-- Relational model of the pre-human primordial-waters cosmology shared by Old Kingdom Egypt
    (`PT 571` §1466b–d: sky & earth before humans; `PT 486`: primordial abyss `Nun`),
    Stratum 0 Sumer (`Apsu` & `PreHumanEpoch`), and Stratum -2 Geologic Record (`EarthPrecedesHumans`). -/
structure PrimordialCosmosModel where
  PrimordialAbyssWaters : Prop  -- Nun (PT 486) / Apsu (Enki & Ninmah)
  EarthPrecedesHumans   : Prop  -- PT 571 §1466b–c / PreHumanEpoch / Jack Hills > Jebel Irhoud
  DivineCouncilPresent  : Prop  -- Great Ennead (PT 600 §1655) / Assembly of Fifty (Enlil & Ninlil)
  GodSlainForCreation   : Prop  -- False in PT 600 & Enki & Ninmah; True in Stratum 1 Atrahasis I
  BaselineMortality     : Prop  -- PT 571 §1466d (death intrinsic) / Kur baseline
  RareExemptionFromDeath : Prop -- PT 217/571 royal star-ascent / Ziusudra in Dilmun

def pyramidTextsCosmosClaim : Claim PrimordialCosmosModel where
  source := Source.pyramidTexts
  holds  := fun m =>
    m.PrimordialAbyssWaters ∧ m.EarthPrecedesHumans ∧ m.DivineCouncilPresent ∧
    ¬ m.GodSlainForCreation ∧ m.BaselineMortality ∧ m.RareExemptionFromDeath

def sumerianCosmosCompatibilityClaim : Claim PrimordialCosmosModel where
  source := Source.enkiAndNinmah
  holds  := fun m =>
    m.PrimordialAbyssWaters ∧ m.EarthPrecedesHumans ∧ m.DivineCouncilPresent ∧
    ¬ m.GodSlainForCreation ∧ m.BaselineMortality ∧ m.RareExemptionFromDeath

/-- **Cross-stratum compatibility (Stratum -1 Egypt + Stratum 0 Sumer):**
    Old Kingdom *Pyramid Texts* (`PT 217, 486, 527, 571, 600`) and Stratum 0 Sumerian texts
    share a completely consistent core: primordial waters (`Nun`/`Apsu`), Earth preceding humans,
    a plural divine council (`Ennead`/`Assembly of 50`), creation without divine slaughter,
    and baseline mortality with rare exemption. -/
theorem pyramidTexts_consistent_with_stratum0 :
    ∃ m, pyramidTextsCosmosClaim.holds m ∧ sumerianCosmosCompatibilityClaim.holds m :=
  ⟨⟨True, True, True, False, True, True⟩,
   ⟨trivial, trivial, trivial, fun h => h, trivial, trivial⟩,
   ⟨trivial, trivial, trivial, fun h => h, trivial, trivial⟩⟩

/-! ### 13C.2 Stratum -1 Independently Defeats Later Rewrites (Divine Slaughter & Lone Creator) -/

def atrahasisSlaughterInCosmosClaim : Claim PrimordialCosmosModel where
  source := Source.atrahasis
  holds  := fun m => m.GodSlainForCreation

/-- Under Stratum -1 (`pyramidTexts`) < Stratum 1 (`atrahasis`), Old Kingdom Egypt's non-violent
    creation (`PT 600`, `PT 527`: no god slain) defeats *Atrahasis* I's *Wê-ila* slaughter.
    *Scope note:* This defeats only divine slaughter as a *creation mechanism* (`GodSlainForCreation`),
    not Egyptian blood sacrifice in general (1st Dynasty Abydos retainer graves, Old Kingdom temple
    bull slaughter, and `PT 273–274` Cannibal Hymn are non-cosmogonic). -/
theorem pyramidTexts_defeats_atrahasis_slaughter :
    Defeats pyramidTextsCosmosClaim atrahasisSlaughterInCosmosClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, _, _, hNoSlain, _, _⟩, hSlain⟩
  exact hNoSlain hSlain

/-- *Stratum 5 Masoretic council-erasure:* Because Gen 1:26 ("Let us make") and Gen 3:22 ("like one
    of us") still preserve council fossils, lone-creator erasure (`¬ DivineCouncilPresent`) is
    attributed to Stratum 5 Masoretic redaction (`Source.deuteronomy`, matching MT Deut 32:8). -/
def mtLoneCreatorInCosmosClaim : Claim PrimordialCosmosModel where
  source := Source.deuteronomy
  holds  := fun m => ¬ m.DivineCouncilPresent

/-- Under Stratum -1 (`pyramidTexts`) < Stratum 5 (`deuteronomy` MT council-erasure), the Old
    Kingdom Great Ennead (`PT 600` §1655a–b, `PT 217` Unas ~2375 BCE) is the canonical earliest
    defeat of later lone-creator erasure. -/
theorem pyramidTexts_defeats_lone_creator :
    Defeats pyramidTextsCosmosClaim mtLoneCreatorInCosmosClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, _, hCouncil, _, _, _⟩, hNoCouncil⟩
  exact hNoCouncil hCouncil

/-- Canonical sanitization record: Stratum -1 plural divine council (`Ennead`) sanitized in
    Stratum 5 Masoretic/monotheistic redaction into a lone creator (leaving Gen 1:26 "us/our"
    and Gen 3:22 "one of us" as un-erased fossils). -/
def pluralCreation_sanitization :
    RedactionAndCensorship.Sanitization
      pyramidTextsCosmosClaim mtLoneCreatorInCosmosClaim where
  conflicts     := pyramidTexts_defeats_lone_creator.1
  earlierFirst  := pyramidTexts_defeats_lone_creator.2
  uncomfortable := True  -- plural divine council collaborates at creation
  hasDiscomfort := trivial
  cleanedUp     := True  -- later redaction collapses creation to a lone creator
  isCleanedUp   := trivial

/-! ### 13C.3 Divine Beer-Intoxication Motif (Stratum 0 Sumer & Stratum 2 Egypt) vs. Stratum 4 Sanitization -/

/-- Cross-regional divine-intoxication model:
    - Stratum 0 (*Enki and Ninmah* 50–141; *Inanna and Enki* ETCSL 1.3.1): deities get drunk on beer
      and irreversibly alter human fate (congenital frailty; transfer of the *me*).
    - Stratum 2 (*Book of the Heavenly Cow*, New Kingdom Egypt ~1350–1290 BCE): Re floods the fields
      with 7,000 jars of red-dyed barley beer so Sekhmet gets drunk and spares humanity from plague-cull.
    - Stratum 4 (Genesis): sanitizes divine intoxication completely (`SoberOmniscientOnly`) and shifts
      post-crisis drunkenness onto the human survivor (Noah, Gen 9:20–21). -/
structure DivineIntoxicationModel where
  DeityIntoxicatedByBeer : Prop
  AltersHumanFate        : Prop
  SoberOmniscientOnly    : Prop

def sumerianDivineBeerClaim : Claim DivineIntoxicationModel where
  source := Source.enkiAndNinmah
  holds  := fun m => m.DeityIntoxicatedByBeer ∧ m.AltersHumanFate ∧ ¬ m.SoberOmniscientOnly

def egyptianSekhmetBeerClaim : Claim DivineIntoxicationModel where
  source := Source.heavenlyCow
  holds  := fun m => m.DeityIntoxicatedByBeer ∧ m.AltersHumanFate ∧ ¬ m.SoberOmniscientOnly

def genesisSoberOnlySanitizationClaim : Claim DivineIntoxicationModel where
  source := Source.genesis
  holds  := fun m => m.SoberOmniscientOnly ∧ ¬ m.DeityIntoxicatedByBeer

/-- Stratum 0 Sumer (~2100 BCE) strictly precedes New Kingdom Egypt's *Book of the Heavenly Cow*
    (~1350 BCE), and both share a consistent divine-beer-intoxication invariant. -/
theorem sumerian_and_egyptian_beer_motif_consistent :
    Outweighs Source.enkiAndNinmah Source.heavenlyCow ∧
    ∃ m, sumerianDivineBeerClaim.holds m ∧ egyptianSekhmetBeerClaim.holds m :=
  ⟨by decide, ⟨True, True, False⟩, ⟨trivial, trivial, fun h => h⟩, ⟨trivial, trivial, fun h => h⟩⟩

/-- **Stratum 0 defeats Stratum 4's sober-only sanitization:**
    Under Stratum 0 (`enkiAndNinmah`) < Stratum 4 (`genesis`), divine beer-intoxication altering
    human fate defeats Genesis's later erasure of divine drunkenness. -/
theorem sumerian_beer_defeats_genesis_sober_sanitization :
    Defeats sumerianDivineBeerClaim genesisSoberOnlySanitizationClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨hBeer, _, _⟩, ⟨_, hNoBeer⟩⟩
  exact hNoBeer hBeer

/-- Verified sanitization record: Stratum 4 erases divine beer-intoxication and relocates
    post-crisis drunkenness onto the human survivor (Noah, Gen 9:20–21). -/
def divineIntoxication_sanitization :
    RedactionAndCensorship.Sanitization
      sumerianDivineBeerClaim genesisSoberOnlySanitizationClaim where
  conflicts     := sumerian_beer_defeats_genesis_sober_sanitization.1
  earlierFirst  := sumerian_beer_defeats_genesis_sober_sanitization.2
  uncomfortable := True  -- gods getting drunk on beer and altering human fate
  hasDiscomfort := trivial
  cleanedUp     := True  -- Genesis erases divine drunkenness and shifts intoxication to Noah (Gen 9:20–21)
  isCleanedUp   := trivial

/-! ### 13C.4 Cross-Regional Divine Visual Markers (*me-lám* Radiance & Lapis-Lazuli Hair/Regalia) -/

/-- Cross-regional model of divine visual iconography across Stratum 0 Sumer (*Enki and the World
    Order*, *Inanna's Descent*, *Gilgamesh and Huwawa*), Stratum 1 *Atrahasis* III vi (Nintu's
    lapis-lazuli fly necklace), and Stratum 2 Egypt (*Book of the Heavenly Cow*: bones of silver,
    flesh of gold, hair of genuine lapis lazuli). -/
structure DivineVisualMarkersModel where
  WearsDetachableMelammuRadiance : Prop  -- Sumerian me-lám / Akkadian melammu (physical wearable aura)
  HasLapisLazuliHairOrRegalia    : Prop  -- Sumerian su₆ za-gìn (lapis beard/hair) & Egyptian lapis hair
  ContrastsWithBlackHeadedMortal : Prop  -- concrete non-human contrast class for sag-gíg-ga

def sumerianDivineMarkersClaim : Claim DivineVisualMarkersModel where
  source := Source.enkiWorldOrder
  holds  := fun m =>
    m.WearsDetachableMelammuRadiance ∧ m.HasLapisLazuliHairOrRegalia ∧
    m.ContrastsWithBlackHeadedMortal

def egyptianLapisHairClaim : Claim DivineVisualMarkersModel where
  source := Source.heavenlyCow
  holds  := fun m => m.HasLapisLazuliHairOrRegalia

/-- **Cross-regional lapis-lazuli & radiance consistency (Stratum 0 Sumer + Stratum 2 Egypt):**
    Both corpora independently attest lapis-lazuli divine hair/regalia (`za-gìn`), with Stratum 0
    Sumer strictly preceding Stratum 2 *Book of the Heavenly Cow*. -/
theorem sumerian_and_egyptian_lapis_markers_consistent :
    Outweighs Source.enkiWorldOrder Source.heavenlyCow ∧
    ∃ m, sumerianDivineMarkersClaim.holds m ∧ egyptianLapisHairClaim.holds m :=
  ⟨by decide, ⟨True, True, True⟩, ⟨trivial, trivial, trivial⟩, trivial⟩

/-- Concrete `EpithetContrastModel` witness showing that lapis-lazuli / *me-lám*-clad deities
    suffice as a textually attested non-human contrast class for mortal *"black-headed ones"*
    (`sag-gíg-ga`), satisfying `GeologicRecord.IsContrastiveEpithet`. -/
inductive CosmosVisualAgent | blackHeadedMortal | lapisMelammuDeity
  deriving DecidableEq

def melammuContrastWitness : GeologicRecord.EpithetContrastModel where
  Entity   := CosmosVisualAgent
  InDomain := fun _ => True
  HasTrait := fun a => a = CosmosVisualAgent.blackHeadedMortal

theorem melammu_witnesses_contrastive_epithet :
    GeologicRecord.IsContrastiveEpithet melammuContrastWitness ∧
    ¬ (∀ x, melammuContrastWitness.InDomain x → melammuContrastWitness.HasTrait x) := by
  have hCont : GeologicRecord.IsContrastiveEpithet melammuContrastWitness :=
    ⟨⟨CosmosVisualAgent.blackHeadedMortal, trivial, rfl⟩,
     ⟨CosmosVisualAgent.lapisMelammuDeity, trivial, fun h => nomatch h⟩⟩
  exact ⟨hCont, GeologicRecord.contrastive_epithet_implies_non_universal_scope _ hCont⟩

end NorthAfricaStratum


/-! ## 14. Stratum 0: Sumerian Texts (Enki & Ninmah, Enki & Ninhursag, Eridu Genesis) -/

namespace SumerianStratum

open TextualPrecedence

/-- Stratum 0 (Sumerian) strictly outweighs Stratum 1 (Akkadian *Atrahasis*),
    and therefore outweighs every later stratum in the chain. -/
theorem sumerian_outweighs_akkadian_and_later :
    Outweighs Source.enkiAndNinmah Source.atrahasis ∧
    Outweighs Source.enkiAndNinhursag Source.genesis ∧
    Outweighs Source.eriduGenesis Source.dssEnoch := by
  decide

/-! ### 14.1 Divine Labor Crisis & Whether a God Was Slain -/

/-- General relational model of the pre-human divine labor crisis. -/
structure LaborCrisisWorld where
  Agent            : Type
  JuniorGod        : Agent → Prop
  Human            : Agent → Prop
  DugCanals        : Agent → Prop
  CreatedToRelieve : Agent → Agent → Prop   -- `h` created to relieve `j`
  SlainForCreation : Agent → Prop           -- whether a god was executed to animate clay

/-- Both Stratum 0 (*Enki and Ninmah*) and Stratum 1 (*Atrahasis*) affirm that junior gods
    bore earthly labor and humans were created to relieve them. -/
def JuniorGodsRelievedByHumans (w : LaborCrisisWorld) : Prop :=
  ∃ j h, w.JuniorGod j ∧ w.DugCanals j ∧ w.Human h ∧ w.CreatedToRelieve h j

/-- Stratum 0 (*Enki and Ninmah*, ETCSL 1.1.2 lines 30–37): humans are molded from Apsu clay
    by Nammu and the 7 birth-goddesses without mentioning any slain god.
    *Audit caveat:* ETCSL 1.1.2 omits divine slaughter rather than explicitly denying it;
    encoding omission as `∀ g, ¬ SlainForCreation g` is an interpretive modeling choice. -/
def NoGodSlainForCreation (w : LaborCrisisWorld) : Prop :=
  ∀ g, w.JuniorGod g → ¬ w.SlainForCreation g

/-- Stratum 1 (*Atrahasis*): a junior rebel god (`We-ilu`) is slain to animate the clay. -/
def RebelGodSlainForCreation (w : LaborCrisisWorld) : Prop :=
  ∃ g, w.JuniorGod g ∧ w.SlainForCreation g

def sumerianLaborClaim : Claim LaborCrisisWorld where
  source := Source.enkiAndNinmah
  holds  := JuniorGodsRelievedByHumans

def genesisNoLaborClaim : Claim LaborCrisisWorld where
  source := Source.genesis
  holds  := fun w => ¬ JuniorGodsRelievedByHumans w

/-- Stratum 0 (*Enki and Ninmah*) is the canonical earliest defeat of Genesis's erasure of the
    divine labor crisis (superseding the retired Stratum 1 duplicate in `RedactionAndCensorship`). -/
theorem sumerian_labor_defeats_genesis :
    Defeats sumerianLaborClaim genesisNoLaborClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨hLabor, hNoLabor⟩
  exact hNoLabor hLabor

/-- Canonical sanitization record: Stratum 0 canal-labor relief (*Enki and Ninmah*) sanitized in
    Stratum 4 (Genesis 1–2) into garden stewardship without divine exhaustion. -/
def humanLabor_sanitization :
    RedactionAndCensorship.Sanitization sumerianLaborClaim genesisNoLaborClaim where
  conflicts     := sumerian_labor_defeats_genesis.1
  earlierFirst  := sumerian_labor_defeats_genesis.2
  uncomfortable := True  -- exhausted junior gods need humans created to dig canals
  hasDiscomfort := trivial
  cleanedUp     := True  -- Genesis removes divine exhaustion and reframes creation as stewardship
  isCleanedUp   := trivial

/-! *Note on divine slaughter:* Stratum 0 (*Enki and Ninmah*) molds humans from Apsu clay without
    mentioning any slain god and is consistent with Stratum -1 (*Pyramid Texts*,
    `NorthAfricaStratum.pyramidTexts_consistent_with_stratum0`). The former Stratum 0 duplicate
    defeat (`enkiAndNinmah_defeats_atrahasis_slaughter`) has been retired in favor of the strictly
    earlier Stratum -1 canonical proof `NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter`
    and logged in `RejectedClaims.supersededDuplicates`. -/

/-! ### 14.2 The Sumerian `ti` ("Rib" = "Life") Pun: Dilmun/Ninti vs. Eden/Eve -/

/-- A linguistic model checking whether a language's word for "rib" is identical to its word for "life". -/
structure RibLifeLanguage where
  Word     : Type
  wordRib  : Word
  wordLife : Word

abbrev HasRibLifePun (l : RibLifeLanguage) : Prop :=
  l.wordRib = l.wordLife

/-- In Sumerian (*Enki and Ninhursag*), `ti` means both "rib" and "life" (`Ninti` = Lady of Rib / Life). -/
def sumerianLang : RibLifeLanguage where
  Word     := String
  wordRib  := "ti"
  wordLife := "ti"

/-- In Hebrew (Genesis 2:22 & 3:20), "rib" (`tsela`) and "life" (`chavvah`) are distinct words. -/
def hebrewLang : RibLifeLanguage where
  Word     := String
  wordRib  := "tsela"
  wordLife := "chavvah"

/-- The rib/life wordplay holds in Sumerian and is lost in Hebrew translation—showing that
    Eve ("Life") formed from Adam's rib is a fossilized Stratum 0 Sumerian pun. -/
theorem rib_life_pun_sumerian_not_hebrew :
    HasRibLifePun sumerianLang ∧ ¬ HasRibLifePun hebrewLang :=
  ⟨rfl, by show "tsela" ≠ "chavvah"; decide⟩

/-! ### 14.3 Generational Hierarchy & Rank Mobility (*dingir shar-shar* vs. *dingir tur-tur*) -/

/-- Offices within the divine hierarchy before and after human creation / crisis resolution. -/
inductive DivineOffice
  | supreme          -- king of the gods (e.g. Marduk promoted in Enuma Elish)
  | seniorCouncil    -- senior overseers (An, Enlil, Enki, Ninhursag)
  | juniorLaborer    -- younger gods bearing the baskets (dingir tur-tur / Igigi)
  | emancipatedAdmin -- freed from canal labor after humans are created
  | banished         -- demoted / exiled / bound (Enlil in Enlil & Ninlil, Apkallu, Ps 82)
  deriving DecidableEq, Repr

structure PantheonWorld where
  Being        : Type
  Parent       : Being → Being → Prop       -- `Parent p c`: `p` begat `c`
  BeforeHumans : Being → DivineOffice
  AfterHumans  : Being → DivineOffice

/-- General emancipation law (*Enki and Ninmah* / *Atrahasis* I / *Enuma Elish* VI):
    once humans take over earthly toil, no unbanished junior laborer remains stuck in labor. -/
def EmancipationLaw (p : PantheonWorld) : Prop :=
  ∀ x, p.BeforeHumans x = DivineOffice.juniorLaborer →
       p.AfterHumans x ≠ DivineOffice.banished →
       p.AfterHumans x ≠ DivineOffice.juniorLaborer

/-- **General theorem (not permanently junior):**
    In *any* pantheon obeying `EmancipationLaw` with at least one unbanished junior god,
    junior labor status is strictly non-permanent. -/
theorem junior_not_permanent (p : PantheonWorld) (hE : EmancipationLaw p)
    (hExists : ∃ x, p.BeforeHumans x = DivineOffice.juniorLaborer ∧
                    p.AfterHumans x ≠ DivineOffice.banished) :
    ¬ (∀ x, p.BeforeHumans x = DivineOffice.juniorLaborer →
            p.AfterHumans x = DivineOffice.juniorLaborer) := by
  intro hPerm
  cases hExists with
  | intro x hx => exact hE x hx.1 hx.2 (hPerm x hx.1)

/-- Concrete witness model demonstrating generational descent + upward & downward mobility. -/
inductive PantheonMember | enki | enlil | marduk | igigi | rebelGod
  deriving DecidableEq

def mesopotamianPantheon : PantheonWorld where
  Being        := PantheonMember
  Parent       := fun p c =>
                    (p = PantheonMember.enki ∧ c = PantheonMember.marduk) ∨
                    (p = PantheonMember.enlil ∧ c = PantheonMember.igigi)
  BeforeHumans := fun x => match x with
    | PantheonMember.enki     => DivineOffice.seniorCouncil
    | PantheonMember.enlil    => DivineOffice.seniorCouncil
    | PantheonMember.marduk   => DivineOffice.juniorLaborer
    | PantheonMember.igigi    => DivineOffice.juniorLaborer
    | PantheonMember.rebelGod => DivineOffice.juniorLaborer
  AfterHumans  := fun x => match x with
    | PantheonMember.enki     => DivineOffice.seniorCouncil
    | PantheonMember.enlil    => DivineOffice.seniorCouncil
    | PantheonMember.marduk   => DivineOffice.supreme
    | PantheonMember.igigi    => DivineOffice.emancipatedAdmin
    | PantheonMember.rebelGod => DivineOffice.banished

theorem mesopotamianPantheon_mobility :
    EmancipationLaw mesopotamianPantheon ∧
    mesopotamianPantheon.Parent PantheonMember.enki PantheonMember.marduk ∧
    mesopotamianPantheon.AfterHumans PantheonMember.marduk = DivineOffice.supreme ∧
    mesopotamianPantheon.AfterHumans PantheonMember.igigi = DivineOffice.emancipatedAdmin ∧
    mesopotamianPantheon.AfterHumans PantheonMember.rebelGod = DivineOffice.banished := by
  refine ⟨?_, Or.inl ⟨rfl, rfl⟩, rfl, rfl, rfl⟩
  intro x hBefore hNotBan hAfter
  cases x with
  | enki     => exact nomatch hBefore
  | enlil    => exact nomatch hBefore
  | marduk   => exact nomatch hAfter
  | igigi    => exact nomatch hAfter
  | rebelGod => exact hNotBan rfl

/-! ### 14.4 Prototyping vs. "Very Good": Origin of Human Imperfection (*Enki & Ninmah* vs. Gen 1:31) -/

/-- General relational model of whether human frailty/imperfection originates at creation
    (Enki & Ninmah's drunken banquet prototypes) or only after a moral Fall (Gen 1:31 + Gen 3). -/
structure PrototypeWorld where
  Human            : Type
  CreatedFlawed    : Human → Prop   -- impaired/frail at creation (e.g. Ninmah's six, Umul)
  SinnedBeforeFlaw : Human → Prop   -- moral transgression prior to frailty

/-- Stratum 0 (*Enki and Ninmah* 50–141): at least one human is created flawed/frail
    without any prior moral sin. -/
def SumerianPrototyping (w : PrototypeWorld) : Prop :=
  ∃ h, w.CreatedFlawed h ∧ ¬ w.SinnedBeforeFlaw h

/-- Stratum 4 (Gen 1:31 "very good"): no human is created flawed. -/
def GenesisVeryGood (w : PrototypeWorld) : Prop :=
  ∀ h, ¬ w.CreatedFlawed h

/-- Fall-only origin of frailty: every flawed/frail human sinned prior to becoming flawed. -/
def FallOnlyFrailty (w : PrototypeWorld) : Prop :=
  ∀ h, w.CreatedFlawed h → w.SinnedBeforeFlaw h

/-- General deduction: Stratum 0 prototyping refutes both `GenesisVeryGood` and `FallOnlyFrailty`. -/
theorem prototyping_refutes_very_good_and_fall_only (w : PrototypeWorld)
    (hProto : SumerianPrototyping w) :
    ¬ GenesisVeryGood w ∧ ¬ FallOnlyFrailty w := by
  cases hProto with
  | intro h hh =>
    exact ⟨fun hVG => hVG h hh.1, fun hFO => hh.2 (hFO h hh.1)⟩

def sumerianPrototypingClaim : Claim PrototypeWorld where
  source := Source.enkiAndNinmah
  holds  := SumerianPrototyping

def genesisVeryGoodClaim : Claim PrototypeWorld where
  source := Source.genesis
  holds  := GenesisVeryGood

/-- Under Stratum 0 < Stratum 4 (*lectio difficilior*), *Enki and Ninmah*'s flawed prototypes
    defeat Genesis 1:31's sanitized "very good" creation. -/
theorem sumerian_prototyping_defeats_very_good :
    Defeats sumerianPrototypingClaim genesisVeryGoodClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨hProto, hVG⟩
  exact (prototyping_refutes_very_good_and_fall_only w hProto).1 hVG

/-! ### 14.5 Stratum 0 Language Fragmentation (*Enmerkar and the Lord of Aratta*, lines 136–155) -/

/-- General relational model of human speech before and after divine fragmentation,
    grounded strictly in Stratum 0 (*Enmerkar*): one tongue → Enki alters speech → many tongues. -/
structure SpeechWorld where
  Agent              : Type
  Language           : Type
  Human              : Agent → Prop
  Deity              : Agent → Prop
  SpeaksBefore       : Agent → Language → Prop
  SpeaksAfter        : Agent → Language → Prop
  AlteredHumanSpeech : Agent → Prop
  TriggeredByTower   : Prop

/-- All humans initially share a single common language. -/
def UnifiedBefore (w : SpeechWorld) : Prop :=
  ∃ l, ∀ h, w.Human h → w.SpeaksBefore h l

/-- After intervention, at least two humans speak distinct languages. -/
def FragmentedAfter (w : SpeechWorld) : Prop :=
  ∃ h1 h2 l1 l2, w.Human h1 ∧ w.Human h2 ∧
    w.SpeaksAfter h1 l1 ∧ w.SpeaksAfter h2 l2 ∧ l1 ≠ l2

/-- First-principles fragmentation law: when a deity alters human speech, unified speech
    breaks into multiple distinct languages. -/
def FragmentationLaw (w : SpeechWorld) : Prop :=
  UnifiedBefore w → (∃ d, w.Deity d ∧ w.AlteredHumanSpeech d) → FragmentedAfter w

/-- Concrete Stratum 0 witness (*Enmerkar* ETCSL 1.8.2.3 lines 136–155, Kramer reading):
    Sumer and Aratta spoke one tongue to Enlil until Enki altered their speech—with no Tower of
    Babel required. *Audit caveat:* modern Sumerologists (Vanstiphout, Alster, Mittermayer) debate
    whether lines 147–155 describe past estrangement (Kramer) or future unification of speech. -/
inductive EnmerkarAgent | enki | sumerian | arattan
  deriving DecidableEq

inductive AncientTongue | primeval | sumerianTongue | arattanTongue
  deriving DecidableEq

def enmerkarWorld : SpeechWorld where
  Agent              := EnmerkarAgent
  Language           := AncientTongue
  Human              := fun a => a = EnmerkarAgent.sumerian ∨ a = EnmerkarAgent.arattan
  Deity              := fun a => a = EnmerkarAgent.enki
  SpeaksBefore       := fun _ l => l = AncientTongue.primeval
  SpeaksAfter        := fun a l =>
    (a = EnmerkarAgent.sumerian ∧ l = AncientTongue.sumerianTongue) ∨
    (a = EnmerkarAgent.arattan  ∧ l = AncientTongue.arattanTongue)
  AlteredHumanSpeech := fun a => a = EnmerkarAgent.enki
  TriggeredByTower   := False

theorem enmerkarWorld_valid :
    UnifiedBefore enmerkarWorld ∧
    FragmentedAfter enmerkarWorld ∧
    FragmentationLaw enmerkarWorld ∧
    ¬ enmerkarWorld.TriggeredByTower := by
  have hFrag : FragmentedAfter enmerkarWorld :=
    ⟨EnmerkarAgent.sumerian, EnmerkarAgent.arattan,
     AncientTongue.sumerianTongue, AncientTongue.arattanTongue,
     Or.inl rfl, Or.inr rfl, Or.inl ⟨rfl, rfl⟩, Or.inr ⟨rfl, rfl⟩,
     fun h => nomatch h⟩
  refine ⟨⟨AncientTongue.primeval, fun _ _ => rfl⟩, hFrag, fun _ _ => hFrag, fun h => h⟩

/-- Under Stratum 0 (`enmerkar`) < Stratum 4 (`genesis`), *Enmerkar*'s towerless speech
    fragmentation by Enki defeats Genesis 11's later sky-tower trigger. -/
def enmerkarNoTowerClaim : Claim SpeechWorld where
  source := Source.enmerkar
  holds  := fun w => FragmentedAfter w ∧ ¬ w.TriggeredByTower

def babelTowerClaim : Claim SpeechWorld where
  source := Source.genesis
  holds  := fun w => w.TriggeredByTower

theorem enmerkar_defeats_babel_tower :
    Defeats enmerkarNoTowerClaim babelTowerClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨⟨_, hNoTower⟩, hTower⟩
  exact hNoTower hTower

/-! ### 14.6 Nammu & the Womb-Goddesses: Day-1 Fertility (*Enki & Ninmah* 25–49, *Atrahasis* I) -/

/-- Relational model of primeval human gestation via Nammu and the birth and womb-goddesses. -/
structure GestationWorld where
  Agent                : Type
  PrimevalMother       : Agent → Prop          -- Nammu (gathers Apsu clay, summons womb-goddesses)
  WombGoddess          : Agent → Prop          -- 7 birth-goddesses (Enki & Ninmah) / 14 (Atrahasis I)
  Summoned             : Agent → Agent → Prop  -- `Summoned m g`: `m` summoned `g`
  BaselineHuman        : Agent → Prop          -- initial working humans (prior to banquet prototypes)
  GestatedBy           : Agent → Agent → Prop  -- `GestatedBy h g`: `h` gestated by `g`
  FertileAtCreation    : Agent → Prop          -- capable of breeding from creation (not post-Fall)
  BreedingRequiresFall : Prop                  -- later reading: human breeding begins only after Eden

/-- First-principles gestation laws grounded in Stratum 0 (*Enki and Ninmah* 25–49): -/
structure GestationLaws (w : GestationWorld) : Prop where
  /-- A baseline human gestated by a womb-goddess summoned by Nammu is fertile at creation. -/
  womb_gestation_grants_fertility :
    ∀ m g h, w.PrimevalMother m → w.WombGoddess g → w.Summoned m g →
             w.BaselineHuman h → w.GestatedBy h g → w.FertileAtCreation h
  /-- If any baseline human is fertile at creation, breeding does not require a post-creation Fall. -/
  day1_fertility_refutes_fall_gate :
    (∃ h, w.BaselineHuman h ∧ w.FertileAtCreation h) → ¬ w.BreedingRequiresFall

/-- **General deduction (Nammu's wombs → Day-1 breeding):**
    In *any* world obeying `GestationLaws`, if Nammu summons a womb-goddess who gestates a
    baseline human, that human is fertile from creation and breeding does not wait for a Fall. -/
theorem nammu_wombs_entail_day1_breeding (w : GestationWorld) (laws : GestationLaws w)
    (nammu womb human : w.Agent)
    (hNammu : w.PrimevalMother nammu)
    (hWomb  : w.WombGoddess womb)
    (hSumm  : w.Summoned nammu womb)
    (hHuman : w.BaselineHuman human)
    (hGest  : w.GestatedBy human womb) :
    w.FertileAtCreation human ∧ ¬ w.BreedingRequiresFall := by
  have hFert := laws.womb_gestation_grants_fertility nammu womb human hNammu hWomb hSumm hHuman hGest
  exact ⟨hFert, laws.day1_fertility_refutes_fall_gate ⟨human, hHuman, hFert⟩⟩

/-- Under Stratum 0 (`enkiAndNinmah`) < Stratum 5 (`dssJubilees`) / Stratum 4 (`genesis`),
    Nammu's womb-gestated Day-1 fertility defeats the later post-Fall breeding gate. -/
def nammuDay1FertilityClaim : Claim GestationWorld where
  source := Source.enkiAndNinmah
  holds  := fun w => ¬ w.BreedingRequiresFall

def postFallBreedingClaim : Claim GestationWorld where
  source := Source.dssJubilees
  holds  := fun w => w.BreedingRequiresFall

theorem nammu_wombs_defeat_post_fall_breeding :
    Defeats nammuDay1FertilityClaim postFallBreedingClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨hNoFall, hFall⟩
  exact hNoFall hFall

/-! ### 14.7 Seven as Completeness (Stratum 0 → Stratum 4 Symbolic Invariant) -/

/-- Across Sumerian, Akkadian, Ugaritic, Qumran, and Biblical texts, `7` denotes
    structural completeness (not a planetary mapping): 7 womb-goddesses, 7 Apkallu,
    7-day Flood, 7th king/patriarch (Enmeduranki/Enoch), 7 archangels, 7 days of creation. -/
def completeness : Nat := 7

/-- A count `n` represents a complete set when `n = 7`. -/
def IsComplete (n : Nat) : Prop := n = completeness

/-- A count `n` is an amplified completeness multiple (`k * 7`, `k > 0`):
    e.g., 14 (7 male + 7 female in Atrahasis I), 70 (sons of El in Ugarit / 4QDeut^j,
    generations of Watcher binding in 1 Enoch 10:12), 777 (Lamech's lifespan). -/
def IsCompleteMultiple (n : Nat) : Prop := ∃ k, 0 < k ∧ n = k * completeness

/-- Every complete set (`n = 7`) is a complete multiple (`1 * 7`). -/
theorem complete_is_multiple (n : Nat) (h : IsComplete n) : IsCompleteMultiple n :=
  ⟨1, by decide, h.trans (Nat.one_mul completeness).symm⟩

/-- Doubling a complete set (e.g. 7 male + 7 female in *Atrahasis* I = 14) preserves completeness. -/
theorem paired_complete_is_multiple (n : Nat) (h : IsComplete n) :
    IsCompleteMultiple (n + n) := by
  subst h
  exact ⟨2, by decide, rfl⟩

/-- Key counts across our strata are all complete multiples of 7:
    Enmeduranki/Enoch (7), Atrahasis pairs (14), Ugarit/4QDeut^j sons of El (70), Lamech (777). -/
theorem corpus_sevens_are_complete :
    IsComplete MesopotamianParallels.enmedurankiPosition ∧
    IsCompleteMultiple 14 ∧
    IsCompleteMultiple 70 ∧
    IsCompleteMultiple (Chronology.line[8]!).lifespan :=
  ⟨rfl, ⟨2, by decide, rfl⟩, ⟨10, by decide, rfl⟩, ⟨111, by decide, rfl⟩⟩

/-! ### 14.8 Stratum 0 Wild-Human Baseline (*Debate Between Sheep and Grain*) -/

/-- Relational model of primeval humans before and after receiving Sheep (clothing) and Grain (bread). -/
structure SheepGrainWorld where
  Human         : Type
  HasSheep      : Human → Prop
  HasGrain      : Human → Prop
  Naked         : Human → Prop
  EatsGrass     : Human → Prop
  WearsClothing : Human → Prop
  EatsBread     : Human → Prop
  FeedsGods     : Human → Prop

structure SheepGrainLaws (w : SheepGrainWorld) : Prop where
  no_sheep_naked       : ∀ h, ¬ w.HasSheep h → w.Naked h
  no_grain_eats_grass  : ∀ h, ¬ w.HasGrain h → w.EatsGrass h
  sheep_gives_clothing : ∀ h, w.HasSheep h → w.WearsClothing h
  grain_gives_bread    : ∀ h, w.HasGrain h → w.EatsBread h
  both_feed_gods       : ∀ h, w.HasSheep h → w.HasGrain h → w.FeedsGods h

/-- **General deduction (*Debate Between Sheep and Grain*):**
    Before Sheep and Grain, humans are naked and graze like animals; receiving both
    directly yields clothing, bread, and the capacity to feed the gods—no Fall required. -/
theorem sheep_and_grain_transition (w : SheepGrainWorld) (laws : SheepGrainLaws w) (h : w.Human) :
    ((¬ w.HasSheep h ∧ ¬ w.HasGrain h) → (w.Naked h ∧ w.EatsGrass h)) ∧
    ((w.HasSheep h ∧ w.HasGrain h) → (w.WearsClothing h ∧ w.EatsBread h ∧ w.FeedsGods h)) :=
  ⟨fun ⟨hNS, hNG⟩ => ⟨laws.no_sheep_naked h hNS, laws.no_grain_eats_grass h hNG⟩,
   fun ⟨hS, hG⟩ => ⟨laws.sheep_gives_clothing h hS, laws.grain_gives_bread h hG, laws.both_feed_gods h hS hG⟩⟩

/-! ### 14.9 Stratum 0 Transfer of Civilization (*Inanna and Enki*: Drunken Gift of the *Me*) -/

/-- Relational model of how civilization's decrees (`me`) transfer from Enki to a human city. -/
structure MeTransferWorld where
  Deity       : Type
  City        : Type
  Keeper      : Deity → Prop
  Intoxicated : Deity → Prop
  GiftedMeTo  : Deity → City → Prop
  RecoveredMe : Deity → City → Prop
  CityHoldsMe : City → Prop
  WasIllicitTheft : Prop

/-- First-principles law (*Inanna and Enki*): if the intoxicated keeper gifts the *me* to a city
    and fails to recover them, the city permanently holds civilization—not by illicit theft. -/
def MeGiftLaw (w : MeTransferWorld) : Prop :=
  ∀ k c, w.Keeper k → w.Intoxicated k → w.GiftedMeTo k c → ¬ w.RecoveredMe k c → w.CityHoldsMe c

def inannaDrunkenGiftClaim : Claim MeTransferWorld where
  source := Source.inannaAndEnki
  holds  := fun w => (∃ k c, w.Keeper k ∧ w.Intoxicated k ∧ w.GiftedMeTo k c ∧
                             ¬ w.RecoveredMe k c ∧ w.CityHoldsMe c) ∧ ¬ w.WasIllicitTheft

def illicitTechTheftClaim : Claim MeTransferWorld where
  source := Source.dssEnoch
  holds  := fun w => w.WasIllicitTheft

/-- Under Stratum 0 (`inannaAndEnki`) < Stratum 5 (`dssEnoch`), civilization arriving via
    Enki's drunken gift of the *me* outweighs 1 Enoch's illicit Watcher-leak framing. -/
theorem inanna_me_defeats_enoch_illicit_tech :
    Defeats inannaDrunkenGiftClaim illicitTechTheftClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨⟨_, hNotTheft⟩, hTheft⟩
  exact hNotTheft hTheft

/-! ### 14.10 Stratum 0 Council Jurisdiction Over Its Own Boss (*Enlil and Ninlil*) -/

/-- Relational model of the Assembly of 50 Great Gods policing even the chief executive. -/
structure CouncilJurisdictionWorld where
  Deity          : Type
  ChiefExecutive : Deity → Prop   -- Enlil
  SexuallyImpure : Deity → Prop
  BanishedToKur  : Deity → Prop

/-- Assembly law (*Enlil and Ninlil*): any deity judged sexually impure is banished to *Kur*,
    with no exemption for the chief executive. -/
def AssemblyRuleOfLaw (w : CouncilJurisdictionWorld) : Prop :=
  ∀ d, w.SexuallyImpure d → w.BanishedToKur d

/-- Hypothetical executive immunity: the chief executive can never be banished. -/
def ExecutiveImmunity (w : CouncilJurisdictionWorld) : Prop :=
  ∀ d, w.ChiefExecutive d → ¬ w.BanishedToKur d

/-- **General deduction (*Enlil and Ninlil*):**
    Under `AssemblyRuleOfLaw`, if the chief executive becomes impure, he is banished to *Kur*,
    refuting `ExecutiveImmunity`. -/
theorem chief_executive_not_above_council (w : CouncilJurisdictionWorld)
    (hLaw : AssemblyRuleOfLaw w)
    (e : w.Deity) (hExec : w.ChiefExecutive e) (hImpure : w.SexuallyImpure e) :
    w.BanishedToKur e ∧ ¬ ExecutiveImmunity w :=
  ⟨hLaw e hImpure, fun hImm => hImm e hExec (hLaw e hImpure)⟩

/-! ### 14.11 Stratum 0 Territorial Allotment (*Enki and the World Order*) -/

/-- Relational model of Enki assigning lands, rivers, and crafts to junior deities
    (Stratum 0 precursor to Ugarit Stratum 2 and 4QDeut^j Deut 32:8 Stratum 4). -/
structure WorldOrderWorld where
  Deity           : Type
  Land            : Type
  AllottedTo      : Land → Deity → Prop
  HasJurisdiction : Deity → Land → Prop

def AllotmentLaw (w : WorldOrderWorld) : Prop :=
  ∀ l d, w.AllottedTo l d → w.HasJurisdiction d l

theorem enki_world_order_precedes_ugarit_and_deut :
    Outweighs Source.enkiWorldOrder Source.ugarit ∧
    Outweighs Source.enkiWorldOrder Source.dssDeut32_8 := by
  decide

/-! ### 14.12 Debugging Stratum 0: Internal Conflicts & Structural Fixes -/

/-- **Why Stratum 0 bugs require structural fixes:**
    Any two claims from Stratum 0 have identical stratum (`0`), so neither can defeat the
    other by `TextualPrecedence`. -/
theorem stratum0_peers_never_defeat {W : Type u} (c1 c2 : Claim W)
    (h1 : stratum c1.source = 0) (h2 : stratum c2.source = 0) :
    ¬ Defeats c1 c2 ∧ ¬ Defeats c2 c1 := by
  refine ⟨?_, ?_⟩
  · intro hDef
    have hlt : stratum c1.source < stratum c2.source := hDef.2.1
    rw [h1, h2] at hlt
    exact Int.lt_irrefl 0 hlt
  · intro hDef
    have hlt : stratum c2.source < stratum c1.source := hDef.2.1
    rw [h1, h2] at hlt
    exact Int.lt_irrefl 0 hlt

/-- **Fix 1 (Mechanism clash: *Enki & Ninmah* vs. *Song of the Hoe*):**
    Literal womb gestation and literal earth-sprouting are mutually exclusive; keeping
    `GestationWorld` (Day-1 fertility) requires selecting `wombGestated` as literal. -/
inductive HumanOriginMechanism
  | wombGestated   -- Enki & Ninmah (Nammu + 7 womb-goddesses)
  | earthSprouted  -- Song of the Hoe (Enlil's pickaxe at Uzumua)
  deriving DecidableEq, Repr

theorem origin_mechanisms_exclusive :
    HumanOriginMechanism.wombGestated ≠ HumanOriginMechanism.earthSprouted :=
  fun h => nomatch h

/-- **Fix 2 (Two-phase bootstrap: *Enki & Ninmah* + *Debate Between Sheep & Grain*):**
    Phase 1 creates human bodies (naked, grazing); Phase 2 deploys Sheep & Grain so humans
    can clothe themselves and feed the gods. -/
inductive BootstrapPhase | phase1_bodies | phase2_agriculture
  deriving DecidableEq, Repr

structure BootstrapWorld where
  HumansExistAt    : BootstrapPhase → Prop
  HasAgriAt        : BootstrapPhase → Prop
  CanFeedGodsAt    : BootstrapPhase → Prop

def BootstrapLaws (w : BootstrapWorld) : Prop :=
  (∀ p, w.HumansExistAt p → w.HasAgriAt p → w.CanFeedGodsAt p) ∧
  (∀ p, ¬ w.HasAgriAt p → ¬ w.CanFeedGodsAt p)

def twoPhaseBootstrap : BootstrapWorld where
  HumansExistAt := fun _ => True
  HasAgriAt     := fun p => p = BootstrapPhase.phase2_agriculture
  CanFeedGodsAt := fun p => p = BootstrapPhase.phase2_agriculture

theorem two_phase_bootstrap_fixes_bug :
    BootstrapLaws twoPhaseBootstrap ∧
    (twoPhaseBootstrap.HumansExistAt BootstrapPhase.phase1_bodies ∧
      ¬ twoPhaseBootstrap.CanFeedGodsAt BootstrapPhase.phase1_bodies) ∧
    twoPhaseBootstrap.CanFeedGodsAt BootstrapPhase.phase2_agriculture := by
  refine ⟨⟨fun _ _ h => h, fun _ hna hcf => hna hcf⟩, ⟨trivial, ?_⟩, rfl⟩
  intro (h : BootstrapPhase.phase1_bodies = BootstrapPhase.phase2_agriculture)
  exact nomatch h

/-- **General Lineage Persistence Principle:**
    For any spawned population or lineage (`Spawned`), unless every member either died without
    surviving issue (`DiedWithoutIssue`), was killed (`Killed`), or was infertile (`Infertile`),
    we must assume what was spawned is still around (`StillAround`). -/
structure LineagePersistenceWorld where
  Being            : Type
  Spawned          : Being → Prop
  DiedWithoutIssue : Being → Prop
  Killed           : Being → Prop
  Infertile        : Being → Prop
  StillAround      : Being → Prop

def LineagePersistenceLaw (w : LineagePersistenceWorld) : Prop :=
  ∀ x, w.Spawned x →
    ¬ w.DiedWithoutIssue x → ¬ w.Killed x → ¬ w.Infertile x → w.StillAround x

/-- **First-principles conservation deduction:** Unless every spawned member died without issue,
    was killed, or was infertile, at least one spawned member/lineage is still around. -/
theorem spawned_lineage_still_around (w : LineagePersistenceWorld)
    (hLaw : LineagePersistenceLaw w)
    (hNotEliminated : ¬ ∀ x, w.Spawned x →
      w.DiedWithoutIssue x ∨ w.Killed x ∨ w.Infertile x) :
    ∃ x, w.Spawned x ∧ w.StillAround x :=
  Classical.byContradiction fun hNone =>
    hNotEliminated fun x hS =>
      Classical.byContradiction fun hNotElim =>
        hNone ⟨x, hS, hLaw x hS
          (fun hD => hNotElim (Or.inl hD))
          (fun hK => hNotElim (Or.inr (Or.inl hK)))
          (fun hI => hNotElim (Or.inr (Or.inr hI)))⟩

/-- **Corollary (Phase 1 feral-human continuity):**
    Because Phase 1 feral humans were fertile from Day 1 (`nammu_wombs_entail_day1_breeding`)
    and no Stratum 0 text records them dying out or being killed before Phase 2, we must
    assume feral-phase humans survived, bred, and remained around. -/
theorem feral_humans_survived_and_bred (w : LineagePersistenceWorld)
    (hLaw : LineagePersistenceLaw w)
    (hNotEliminated : ¬ ∀ x, w.Spawned x →
      w.DiedWithoutIssue x ∨ w.Killed x ∨ w.Infertile x) :
    ∃ x, w.Spawned x ∧ w.StillAround x :=
  spawned_lineage_still_around w hLaw hNotEliminated

/-- **Rule-Derived Human-Engineering Capability (*Enki and Ninmah* + *Sheep and Grain*):**
    Rather than hard-coding who could engineer humans or assuming whether `dingir tur-tur`
    ("little/junior gods") were biological offspring vs. lower-ranked gods, capability is
    **derived from textual behavior rules**:
    1. `appeal_implies_no_master_skill`: anyone who must appeal to another builder to escape
       crushing labor lacks master human-engineering skill (`juniorWatcher`).
    2. `no_crafts_implies_no_engineering`: anyone lacking basic weaving/baking in Phase 1
       cannot engineer humans (`createdHumans`).
    3. `failed_rescue_implies_not_master`: anyone who fails to stabilize *Umul* is not an
       infallible master builder (`ninmah`). -/
structure EngineeringInferenceWorld where
  Agent             : Type
  BuiltViableBatch  : Agent → Prop  -- successfully designed & rolled out viable human batches
  AppealedForBuilder : Agent → Prop -- suffered crushing labor and appealed to another to build workers
  LacksBasicCrafts  : Agent → Prop  -- Phase 1: cannot even weave or bake
  FailedUmulRescue  : Agent → Prop  -- failed to find a viable fate/stabilization for Umul
  MasterEngineer    : Agent → Prop
  InfallibleBuilder : Agent → Prop

structure EngineeringInferenceLaws (w : EngineeringInferenceWorld) : Prop where
  built_implies_master    : ∀ a, w.BuiltViableBatch a → w.MasterEngineer a
  appeal_implies_not_master : ∀ a, w.AppealedForBuilder a → ¬ w.MasterEngineer a
  no_crafts_not_master    : ∀ a, w.LacksBasicCrafts a → ¬ w.MasterEngineer a
  umul_fail_not_infallible : ∀ a, w.FailedUmulRescue a → ¬ w.InfallibleBuilder a

/-- **General rule-derived deduction:** any world obeying `EngineeringInferenceLaws` forces
    varying engineering skill across agents without hard-coding a lookup table or assuming
    whether junior Watchers (`dingir tur-tur`) are biological offspring. -/
theorem derive_varying_engineering_skill (w : EngineeringInferenceWorld)
    (laws : EngineeringInferenceLaws w)
    (enki ninmah juniorWatcher createdHuman : w.Agent)
    (hEnki : w.BuiltViableBatch enki)
    (hNinmah : w.FailedUmulRescue ninmah)
    (hJunior : w.AppealedForBuilder juniorWatcher)
    (hHuman : w.LacksBasicCrafts createdHuman) :
    w.MasterEngineer enki ∧
    ¬ w.MasterEngineer juniorWatcher ∧
    ¬ w.MasterEngineer createdHuman ∧
    ¬ w.InfallibleBuilder ninmah :=
  ⟨laws.built_implies_master enki hEnki,
   laws.appeal_implies_not_master juniorWatcher hJunior,
   laws.no_crafts_not_master createdHuman hHuman,
   laws.umul_fail_not_infallible ninmah hNinmah⟩

/-- **Fix 3 (Temporary banishment: *Enlil & Ninlil* + *Eridu Genesis* / *Enmerkar*):**
    Enlil cannot simultaneously be banished to *Kur* and rule as supreme executive in the same era.
    Permanent banishment contradicts *Eridu Genesis*; temporary banishment resolves both. -/
inductive EnlilEra | banishmentEra | floodEra
  deriving DecidableEq, Repr

structure EnlilTimeline where
  InKurAt          : EnlilEra → Prop
  RulesExecutiveAt : EnlilEra → Prop

def ExclusivityLaw (t : EnlilTimeline) : Prop :=
  ∀ e, t.InKurAt e → ¬ t.RulesExecutiveAt e

/-- Permanent banishment makes Enlil's Flood-era rule impossible. -/
theorem permanent_banishment_breaks_flood_rule (t : EnlilTimeline)
    (hExcl : ExclusivityLaw t) (hPerm : ∀ e, t.InKurAt e) :
    ¬ t.RulesExecutiveAt EnlilEra.floodEra :=
  hExcl EnlilEra.floodEra (hPerm EnlilEra.floodEra)

def temporaryBanishmentTimeline : EnlilTimeline where
  InKurAt          := fun e => e = EnlilEra.banishmentEra
  RulesExecutiveAt := fun e => e = EnlilEra.floodEra

theorem temporary_banishment_fixes_bug :
    ExclusivityLaw temporaryBanishmentTimeline ∧
    temporaryBanishmentTimeline.InKurAt EnlilEra.banishmentEra ∧
    temporaryBanishmentTimeline.RulesExecutiveAt EnlilEra.floodEra := by
  refine ⟨?_, rfl, rfl⟩
  intro e hKur hRule
  exact nomatch hKur.symm.trans hRule

/-- **Fix 4 (Dilmun admission: *Enki & Ninhursag* + *Eridu Genesis*):**
    Dilmun is divine-only pre-Flood (*Enki & Ninhursag*) and admits Ziusudra post-Flood (*Eridu Genesis*). -/
inductive DilmunEra | preFlood | postFlood
  deriving DecidableEq, Repr

def humanInDilmun : DilmunEra → Prop
  | DilmunEra.preFlood  => False
  | DilmunEra.postFlood => True

theorem dilmun_temporal_fix :
    ¬ humanInDilmun DilmunEra.preFlood ∧ humanInDilmun DilmunEra.postFlood :=
  ⟨fun h => h, trivial⟩

end SumerianStratum


/-! ## 15. Early Bronze / Stratum 1 First-Principles Rules (Ugarit, Gilgamesh, Ark Tablet) -/

namespace EarlyBronzeStrata

open TextualPrecedence

/-! ### 15.1 Ugarit's 4-Tier Pantheon → 2-Tier Collapse (Pigeonhole Necessity) -/

/-- The 4-tier divine household attested in Ugaritic tablets (~1400–1200 BCE, Stratum 1):
    El/Elyon → 70 ruling sons of El → craftsman gods (Kothar-wa-Khasis) → messenger gods (mal'akim). -/
inductive FourTier
  | highGod      -- Tier 1: El / Elyon
  | rulingSons   -- Tier 2: benei elohim (territorial/ruling deities)
  | craftsmen    -- Tier 3: specialist/craftsman deities (Kothar-wa-Khasis / Enki)
  | messengers   -- Tier 4: mal'akim (subordinate couriers / "angels")
  deriving DecidableEq, Repr

/-- Later monotheistic 2-tier pantheon: only God on top and angels below. -/
inductive TwoTier
  | god
  | angel
  deriving DecidableEq, Repr

/-- **Pigeonhole theorem (why later texts have inconsistent Watchers):**
    *Any* mapping `f : FourTier → TwoTier` must collapse at least two distinct tiers into the
    same category—specifically, `rulingSons` must either be merged with `highGod` (violating
    strict monotheism) or demoted into the same bucket as `messengers` (turning ruling
    territorial deities into subordinate "angels" or fallen Watchers). -/
theorem four_tier_collapse_must_merge (f : FourTier → TwoTier) :
    ∃ a b : FourTier, a ≠ b ∧ f a = f b := by
  cases h1 : f FourTier.highGod <;>
  cases h2 : f FourTier.rulingSons <;>
  cases h3 : f FourTier.messengers
  · exact ⟨FourTier.highGod, FourTier.rulingSons, (fun h => nomatch h), h1.trans h2.symm⟩
  · exact ⟨FourTier.highGod, FourTier.rulingSons, (fun h => nomatch h), h1.trans h2.symm⟩
  · exact ⟨FourTier.highGod, FourTier.messengers, (fun h => nomatch h), h1.trans h3.symm⟩
  · exact ⟨FourTier.rulingSons, FourTier.messengers, (fun h => nomatch h), h2.trans h3.symm⟩
  · exact ⟨FourTier.rulingSons, FourTier.messengers, (fun h => nomatch h), h2.trans h3.symm⟩
  · exact ⟨FourTier.highGod, FourTier.messengers, (fun h => nomatch h), h1.trans h3.symm⟩
  · exact ⟨FourTier.highGod, FourTier.rulingSons, (fun h => nomatch h), h1.trans h2.symm⟩
  · exact ⟨FourTier.highGod, FourTier.rulingSons, (fun h => nomatch h), h1.trans h2.symm⟩

/-- Specifically, if `f` keeps `highGod` as `god` and `messengers` as `angel`, then `rulingSons`
    is forced into one of those two incompatible buckets. -/
theorem ruling_sons_forced_collapse (f : FourTier → TwoTier)
    (hHigh : f FourTier.highGod = TwoTier.god)
    (hMsg  : f FourTier.messengers = TwoTier.angel) :
    f FourTier.rulingSons = f FourTier.highGod ∨
    f FourTier.rulingSons = f FourTier.messengers := by
  cases f FourTier.rulingSons
  · exact Or.inl hHigh.symm
  · exact Or.inr hMsg.symm

/-! ### 15.2 Divine–Human Ratio (Gilgamesh: 2/3 Divine, 1/3 Human) -/

structure LineageRatio where
  divineParts : Nat
  humanParts  : Nat

def IsPureDivine (r : LineageRatio) : Prop := r.divineParts > 0 ∧ r.humanParts = 0
def IsPureHuman  (r : LineageRatio) : Prop := r.divineParts = 0 ∧ r.humanParts > 0
def IsHybrid     (r : LineageRatio) : Prop := r.divineParts > 0 ∧ r.humanParts > 0

/-- No hybrid can be pure divine or pure human. -/
theorem hybrid_neither_pure (r : LineageRatio) (h : IsHybrid r) :
    ¬ IsPureDivine r ∧ ¬ IsPureHuman r := by
  refine ⟨?_, ?_⟩
  · intro hd
    have : 0 < 0 := hd.2 ▸ h.2
    exact Nat.lt_irrefl 0 this
  · intro hh
    have : 0 < 0 := hh.1 ▸ h.1
    exact Nat.lt_irrefl 0 this

/-- Gilgamesh (Tablet I; also named as a giant in Qumran 4Q530): 2/3 divine, 1/3 human. -/
def gilgameshRatio : LineageRatio := ⟨2, 1⟩

theorem gilgamesh_majority_divine_hybrid :
    IsHybrid gilgameshRatio ∧
    gilgameshRatio.divineParts > gilgameshRatio.humanParts ∧
    ¬ IsPureDivine gilgameshRatio ∧
    ¬ IsPureHuman gilgameshRatio := by
  have hHyb : IsHybrid gilgameshRatio := ⟨by decide, by decide⟩
  have hNotPure := hybrid_neither_pure gilgameshRatio hHyb
  exact ⟨hHyb, by decide, hNotPure.1, hNotPure.2⟩

/-- Relational model of divine–human hybrid valence across Stratum 1–2 (*Gilgamesh*,
    echoed in Stratum 4 Gen 6:4 "mighty men of old, men of renown") vs. Stratum 5
    (*1 Enoch* 7–15 & Qumran *Book of Giants* `4Q530`, which literally names Gilgamesh
    as a giant while writing hybrids off as cursed abominations). -/
structure HybridValenceModel where
  HybridExists          : Prop  -- divine–human hybrids exist (Gilgamesh / Nephilim)
  RenownedHeroicLineage : Prop  -- Stratum 1–2 Gilgamesh & Stratum 4 Gen 6:4 ("men of renown")
  CursedAbomination     : Prop  -- Stratum 5 1 Enoch 7–15 / 4Q530 (cannibalistic mutants/demons)

def gilgameshHeroicHybridClaim : Claim HybridValenceModel where
  source := Source.gilgameshOB
  holds  := fun m => m.HybridExists ∧ m.RenownedHeroicLineage ∧ ¬ m.CursedAbomination

def enochDemonizedNephilimClaim : Claim HybridValenceModel where
  source := Source.dssEnoch
  holds  := fun m => m.HybridExists ∧ m.CursedAbomination ∧ ¬ m.RenownedHeroicLineage

/-- Under Stratum 1 (`gilgameshOB`) < Stratum 5 (`dssEnoch`), the earlier heroic divine–human
    hybrid tradition defeats *1 Enoch*'s later demonization of the Nephilim as cursed mutants. -/
theorem gilgamesh_defeats_enoch_demonized_nephilim :
    Defeats gilgameshHeroicHybridClaim enochDemonizedNephilimClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, _, hNoAbom⟩, ⟨_, hAbom, _⟩⟩
  exact hNoAbom hAbom

def nephilimDemonization_sanitization :
    RedactionAndCensorship.Sanitization
      gilgameshHeroicHybridClaim enochDemonizedNephilimClaim where
  conflicts     := gilgamesh_defeats_enoch_demonized_nephilim.1
  earlierFirst  := gilgamesh_defeats_enoch_demonized_nephilim.2
  uncomfortable := True  -- divine–human hybrids (Gilgamesh, Gen 6:4) were renowned heroic figures
  hasDiscomfort := trivial
  cleanedUp     := True  -- 1 Enoch / 4Q530 writes hybrids off as cursed cannibalistic abominations
  isCleanedUp   := trivial

/-- Relational model of the Flood trigger: Stratum 1 (*Atrahasis* I–II: uncapped human
    overpopulation/noise after 3 sabotaged culls) vs. Stratum 5 (*1 Enoch* 10: Watcher/Nephilim
    corruption). -/
structure FloodTriggerModel where
  OverpopulationTrigger          : Prop  -- Stratum 1 Atrahasis I–II (rigmu noise after 3 culls)
  WatcherHybridCorruptionTrigger : Prop  -- Stratum 5 1 Enoch 10 (moral purge of Watchers/Nephilim)

def atrahasisOverpopFloodClaim : Claim FloodTriggerModel where
  source := Source.atrahasis
  holds  := fun m => m.OverpopulationTrigger ∧ ¬ m.WatcherHybridCorruptionTrigger

def enochWatcherFloodClaim : Claim FloodTriggerModel where
  source := Source.dssEnoch
  holds  := fun m => m.WatcherHybridCorruptionTrigger ∧ ¬ m.OverpopulationTrigger

/-- Under Stratum 1 (`atrahasis`) < Stratum 5 (`dssEnoch`), the overpopulation/noise Flood
    trigger defeats *1 Enoch*'s later Watcher-corruption Flood rewrite. -/
theorem atrahasis_overpop_defeats_enoch_watcher_flood :
    Defeats atrahasisOverpopFloodClaim enochWatcherFloodClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, hNoWatch⟩, ⟨hWatch, _⟩⟩
  exact hNoWatch hWatch

/-! ### 15.3 Finkel's Ark Tablet (~1900–1750 BCE, Stratum 1) vs. Genesis 6:14–16 (Stratum 4) -/

inductive HullShape
  | roundCoracle      -- Old Babylonian Ark Tablet: reed-and-bitumen quffa
  | rectangularBarge  -- Genesis 6:15: 300 × 50 × 30 cubits
  deriving DecidableEq, Repr

structure ArkSpec where
  shape            : HullShape
  usesPitchBitumen : Prop   -- Akkadian kupru / Hebrew kopher (Gen 6:14)
  animalsTwoByTwo  : Prop

def arkTabletShapeClaim : Claim ArkSpec where
  source := Source.arkTablet
  holds  := fun a => a.shape = HullShape.roundCoracle

def genesisArkShapeClaim : Claim ArkSpec where
  source := Source.genesis
  holds  := fun a => a.shape = HullShape.rectangularBarge

/-- Under Stratum 1 < Stratum 4, Finkel's Old Babylonian Ark Tablet (round coracle)
    defeats Genesis's later rectangular barge geometry. -/
theorem arkTablet_defeats_genesis_shape :
    Defeats arkTabletShapeClaim genesisArkShapeClaim := by
  refine ⟨?_, by decide⟩
  intro a ⟨hRound, hRect⟩
  exact nomatch hRound.symm.trans hRect

/-! ### 15.4 Maker ≠ Flood-Sender: Why the Flood Hero Was Tipped Off -/

/-- Relational agency model of the Flood: who engineered humanity, who decreed the Flood,
    and who tipped off the hero (Ziusudra / Atrahasis / Deucalion / Noah). -/
structure FloodAgencyWorld where
  Deity          : Type
  MadeHumans     : Deity → Prop
  OrderedFlood   : Deity → Prop
  TippedOffHero  : Deity → Prop
  SelfConflicted : Deity → Prop   -- acts against own decree / regrets own creation (Gen 6:6)

/-- First-principles behavioral laws (not hardcoded to any myth): -/
structure FloodAgencyLaws (w : FloodAgencyWorld) : Prop where
  /-- The maker protects their creation by tipping off the flood hero. -/
  maker_tips_off : ∀ d, w.MadeHumans d → w.TippedOffHero d
  /-- A single deity who both orders the Flood and tips off the hero is self-conflicted. -/
  same_deity_conflicted : ∀ d, w.OrderedFlood d → w.TippedOffHero d → w.SelfConflicted d

/-- **Genesis merge theorem:**
    In *any* world obeying `FloodAgencyLaws`, if the same deity both made humans and ordered
    the Flood, that deity is logically forced to tip off the hero AND be `SelfConflicted`
    (explaining Gen 6:6's divine regret). -/
theorem merged_maker_and_flood_sender_forces_conflict (w : FloodAgencyWorld)
    (laws : FloodAgencyLaws w) (d : w.Deity)
    (hMade : w.MadeHumans d) (hFlood : w.OrderedFlood d) :
    w.TippedOffHero d ∧ w.SelfConflicted d := by
  have hTip := laws.maker_tips_off d hMade
  exact ⟨hTip, laws.same_deity_conflicted d hFlood hTip⟩

/-- Concrete Stratum 0/1 witness (Enki = maker & warner, Enlil = flood-sender):
    the hero is tipped off with zero divine self-conflict. -/
inductive FloodDeity | enki | enlil
  deriving DecidableEq

def splitAgencyWorld : FloodAgencyWorld where
  Deity          := FloodDeity
  MadeHumans     := fun d => d = FloodDeity.enki
  OrderedFlood   := fun d => d = FloodDeity.enlil
  TippedOffHero  := fun d => d = FloodDeity.enki
  SelfConflicted := fun _ => False

theorem splitAgencyWorld_no_self_conflict :
    FloodAgencyLaws splitAgencyWorld ∧
    splitAgencyWorld.TippedOffHero FloodDeity.enki ∧
    (∀ d, ¬ splitAgencyWorld.SelfConflicted d) := by
  refine ⟨⟨?_, ?_⟩, rfl, fun _ h => h⟩
  · intro d hm; exact hm
  · intro (d : FloodDeity) (hf : d = FloodDeity.enlil) (ht : d = FloodDeity.enki)
    exact nomatch hf.symm.trans ht

/-- Under Stratum 0 (`eriduGenesis`) < Stratum 4 (`genesis`), split agency (Maker ≠ Flood-Sender)
    defeats the later merged-deity claim. -/
def splitAgencyClaim : Claim FloodAgencyWorld where
  source := Source.eriduGenesis
  holds  := fun w => ∃ m f, m ≠ f ∧ w.MadeHumans m ∧ w.OrderedFlood f ∧ w.TippedOffHero m

def mergedAgencyClaim : Claim FloodAgencyWorld where
  source := Source.genesis
  holds  := fun w => ∀ m f, w.MadeHumans m → w.OrderedFlood f → m = f

theorem split_agency_defeats_merged_agency :
    Defeats splitAgencyClaim mergedAgencyClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨⟨m, f, hne, hm, hf, _⟩, hMerged⟩
  exact hne (hMerged m f hm hf)

/-- Canonical sanitization record: Stratum 0 split agency (*Eridu Genesis*: Enki warns hero while
    Enlil/Assembly decrees the Flood) sanitized in Stratum 4 (Genesis) into a single merged deity.
    (Supersedes the retired Stratum 1 `FloodTradition` duplicate in `RedactionAndCensorship`.) -/
def floodWarner_sanitization :
    RedactionAndCensorship.Sanitization splitAgencyClaim mergedAgencyClaim where
  conflicts     := split_agency_defeats_merged_agency.1
  earlierFirst  := split_agency_defeats_merged_agency.2
  uncomfortable := True  -- implies division/deception within the divine council (Maker ≠ Flood-Sender)
  hasDiscomfort := trivial
  cleanedUp     := True  -- unifies warning and flood under one sovereign deity
  isCleanedUp   := trivial

/-! ### 15.5 Post-Flood Settlement: Lapis-Lazuli Necklace & Targeted Caps vs. Unconditional Covenant -/

/-- Relational model of the post-Flood divine settlement across *Atrahasis* III vi–vii (Stratum 1),
    *Gilgamesh* SB XI 163–195 (Stratum 2), and Genesis 9:11–17 (Stratum 4). -/
structure PostFloodSettlement where
  HasMemorialSign         : Prop   -- Nintu's lapis-lazuli fly necklace vs. Genesis 9 rainbow
  PopulationCapsInstalled : Prop   -- Atrahasis III vii: barren women, Pāšittu, celibate priestesses
  TargetedChecksNotFlood  : Prop   -- Gilg XI 180–195: Enki demands lions/famine/plague over total Flood
  UnconditionalVowNoFlood : Prop   -- Gen 9:11: unconditional covenant never to flood again

def atrahasisSettlementClaim : Claim PostFloodSettlement where
  source := Source.atrahasis
  holds  := fun s => s.HasMemorialSign ∧ s.PopulationCapsInstalled ∧ ¬ s.UnconditionalVowNoFlood

def genesisRainbowCovenantClaim : Claim PostFloodSettlement where
  source := Source.genesis
  holds  := fun s => s.HasMemorialSign ∧ s.UnconditionalVowNoFlood ∧ ¬ s.PopulationCapsInstalled

/-- Under Stratum 1 (*Atrahasis* III vi–vii) < Stratum 4 (*Genesis* 9:11–17), the earliest
    post-Flood settlement is a memorial oath (lapis-lazuli fly necklace) paired with structural
    population caps and targeted checks—defeating the later unconditional rainbow covenant. -/
theorem atrahasis_postflood_defeats_unconditional_rainbow :
    Defeats atrahasisSettlementClaim genesisRainbowCovenantClaim := by
  refine ⟨?_, by decide⟩
  intro s ⟨⟨_, _, hNoUncond⟩, ⟨_, hUncond, _⟩⟩
  exact hNoUncond hUncond

/-- Canonical sanitization record: Stratum 1 post-Flood population caps + memorial necklace
    (*Atrahasis* III vi–vii) sanitized in Stratum 4 (Genesis 9:1, 11–17) into an unrestricted
    reproduction blessing and unconditional rainbow covenant.
    (Supersedes the retired `BreedingModel` duplicate in `RedactionAndCensorship`.) -/
def postFloodSettlement_sanitization :
    RedactionAndCensorship.Sanitization
      atrahasisSettlementClaim genesisRainbowCovenantClaim where
  conflicts     := atrahasis_postflood_defeats_unconditional_rainbow.1
  earlierFirst  := atrahasis_postflood_defeats_unconditional_rainbow.2
  uncomfortable := True  -- human breeding backfires into overpopulation and must be permanently capped
  hasDiscomfort := trivial
  cleanedUp     := True  -- Genesis 9 replaces caps with unrestricted blessing and unconditional rainbow vow
  isCleanedUp   := trivial

/-! ### 15.6 Flood Assembly Complicity, Post-Event Cover-Up & Accountability -/

/-- Relational model of council consent and post-Flood blame across *Eridu Genesis* (Stratum 0),
    *Atrahasis* II–III (Stratum 1), and *Gilgamesh* SB XI (Stratum 2). -/
structure FloodConsentModel where
  AssemblyVotedFlood            : Prop  -- Eridu Genesis & Atrahasis II vii–viii: formal council decree & oath
  MotherGoddessAdmitsComplicity : Prop  -- Atrahasis III iii–iv: Nintu confesses she consented in Assembly
  EnlilScapegoatedAsSolo        : Prop  -- Gilg SB XI 168–170: omits Nintu's confession, blames Enlil alone

def atrahasisCollectiveComplicityClaim : Claim FloodConsentModel where
  source := Source.atrahasis
  holds  := fun m =>
    m.AssemblyVotedFlood ∧ m.MotherGoddessAdmitsComplicity ∧ ¬ m.EnlilScapegoatedAsSolo

def gilgameshSoloScapegoatClaim : Claim FloodConsentModel where
  source := Source.gilgameshSB
  holds  := fun m => m.EnlilScapegoatedAsSolo ∧ ¬ m.MotherGoddessAdmitsComplicity

/-- **Post-Flood cover-up defeated (*Atrahasis* > *Gilgamesh* SB XI):**
    Under Stratum 1 < Stratum 2, the earlier record—that the Assembly formally voted the Flood
    oath and Nintu herself confessed complicity (*Atrahasis* III iii–iv)—defeats the later
    cover-up in *Gilgamesh* SB XI that erases her confession and scapegoats Enlil as acting alone. -/
theorem atrahasis_complicity_defeats_gilgamesh_coverup :
    Defeats atrahasisCollectiveComplicityClaim gilgameshSoloScapegoatClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, hAdmits, _⟩, ⟨_, hNoAdmits⟩⟩
  exact hNoAdmits hAdmits

/-- Verified sanitization / cover-up record: Stratum 2 *Gilgamesh* SB XI cleans up the Assembly's
    collective complicity by dropping Nintu's confession and pinning the Flood on Enlil alone. -/
def floodComplicity_coverup_sanitization :
    RedactionAndCensorship.Sanitization
      atrahasisCollectiveComplicityClaim gilgameshSoloScapegoatClaim where
  conflicts     := atrahasis_complicity_defeats_gilgamesh_coverup.1
  earlierFirst  := atrahasis_complicity_defeats_gilgamesh_coverup.2
  uncomfortable := True  -- the whole divine council (including Nintu) voted for the Flood oath
  hasDiscomfort := trivial
  cleanedUp     := True  -- later narrative drops Nintu's confession and blames Enlil alone
  isCleanedUp   := trivial

/-- Relational accountability model: who pushed the Flood, who saved humanity, who was formally
    punished by the council, and who actually paid the permanent cost. -/
structure FloodAccountabilityWorld where
  Deity                     : Type
  PushedFlood               : Deity → Prop   -- Enlil
  WarnedHero                : Deity → Prop   -- Enki
  AssemblyAuthorized        : Prop           -- Flood was a formal Assembly decree/oath
  DirectOathBreach          : Deity → Prop   -- spoke directly to a mortal, breaking the oath
  IndirectLoophole          : Deity → Prop   -- spoke to a reed wall / sent a dream
  FormallyPunished          : Deity → Prop   -- arrested/banished by the council (cf. Enlil & Ninlil)
  RituallyBarredFromOffering : Deity → Prop  -- Nintu bars Enlil from the sacrifice (fly-necklace oath)
  HumanityPaysPermanentCost : Prop           -- mass death + permanent post-Flood breeding caps

/-- First-principles institutional laws of the divine Assembly: -/
structure FloodAccountabilityLaws (w : FloodAccountabilityWorld) : Prop where
  /-- If the Assembly itself authorized the Flood, the executive who pushed it cannot be
      formally banished/prosecuted by the council (unlike *Enlil and Ninlil*). -/
  assembly_shields_executive :
    w.AssemblyAuthorized → ∀ d, w.PushedFlood d → ¬ w.FormallyPunished d
  /-- Warning via an indirect loophole (reed wall / dream) avoids a direct oath breach. -/
  loophole_avoids_direct_breach :
    ∀ d, w.IndirectLoophole d → ¬ w.DirectOathBreach d
  /-- A dissenting warner is formally punished only if convicted of a direct oath breach. -/
  warner_punished_only_if_direct_breach :
    ∀ d, w.WarnedHero d → w.FormallyPunished d → w.DirectOathBreach d

/-- **General accountability theorem:**
    In *any* world obeying `FloodAccountabilityLaws`, if the Assembly authorized the Flood,
    the flood-sender pushed it, and the maker warned the hero via an indirect loophole,
    then **neither god is formally punished**. -/
theorem neither_god_formally_punished (w : FloodAccountabilityWorld)
    (laws : FloodAccountabilityLaws w)
    (hAuth : w.AssemblyAuthorized)
    (e k : w.Deity) (hPush : w.PushedFlood e)
    (hWarn : w.WarnedHero k) (hLoop : w.IndirectLoophole k) :
    ¬ w.FormallyPunished e ∧ ¬ w.FormallyPunished k := by
  refine ⟨laws.assembly_shields_executive hAuth e hPush, ?_⟩
  intro hPunK
  exact laws.loophole_avoids_direct_breach k hLoop
    (laws.warner_punished_only_if_direct_breach k hWarn hPunK)

/-- Concrete Stratum 0/1 witness (*Eridu Genesis* + *Atrahasis*): Enlil is only ritually barred
    from the offering (not banished), Enki escapes via the reed-wall loophole (and is put in
    charge of the post-Flood redesign), and humanity absorbs the permanent cost. -/
def mesopotamianFloodAccountability : FloodAccountabilityWorld where
  Deity                      := FloodDeity
  PushedFlood                := fun d => d = FloodDeity.enlil
  WarnedHero                 := fun d => d = FloodDeity.enki
  AssemblyAuthorized         := True
  DirectOathBreach           := fun _ => False
  IndirectLoophole           := fun d => d = FloodDeity.enki
  FormallyPunished           := fun _ => False
  RituallyBarredFromOffering := fun d => d = FloodDeity.enlil
  HumanityPaysPermanentCost  := True

theorem mesopotamianFloodAccountability_consistent :
    FloodAccountabilityLaws mesopotamianFloodAccountability ∧
    ¬ mesopotamianFloodAccountability.FormallyPunished FloodDeity.enlil ∧
    ¬ mesopotamianFloodAccountability.FormallyPunished FloodDeity.enki ∧
    mesopotamianFloodAccountability.RituallyBarredFromOffering FloodDeity.enlil ∧
    mesopotamianFloodAccountability.HumanityPaysPermanentCost := by
  refine ⟨⟨fun _ _ _ h => h, fun _ _ h => h, fun _ _ h => h⟩,
          fun h => h, fun h => h, rfl, trivial⟩

/-! ### 15.7 Pre-Flood Escalation, God-Starvation Dependency & Unique Stable Equilibrium -/

/-- The three targeted pre-Flood culls attempted by Enlil in *Atrahasis* I–II (each spaced
    1,200 years apart) before resorting to the binding Assembly Flood oath. -/
inductive PreFloodCull
  | plague    -- Namtar's plague (sabotaged via targeted offerings to Namtar)
  | drought   -- Adad's drought (sabotaged via targeted offerings to Adad)
  | blockade  -- total sky/earth/sea blockade (sabotaged by Enki loosening the sea-bolt at night)
  deriving DecidableEq, Repr

/-- Relational model of the *Atrahasis* pre-Flood escalation loop. -/
structure EscalationWorld where
  Attempted      : PreFloodCull → Prop
  SabotagedByEnki : PreFloodCull → Prop
  OverpopRemains : Prop
  ForcesFloodOath : Prop

/-- First-principles escalation law (*Atrahasis* I–II): if every targeted cull is attempted
    and sabotaged by Enki so overpopulation persists, Enlil is forced to seek a binding
    Assembly Flood oath. -/
structure EscalationLaws (w : EscalationWorld) : Prop where
  sabotage_leaves_overpop :
    (∀ c, w.Attempted c → w.SabotagedByEnki c) → w.OverpopRemains
  exhausted_culls_force_oath :
    (∀ c, w.Attempted c ∧ w.SabotagedByEnki c) → w.OverpopRemains → w.ForcesFloodOath

/-- **Pre-Flood escalation theorem:**
    In *any* world obeying `EscalationLaws`, when all three targeted culls (plague, drought,
    blockade) are attempted and sabotaged by Enki, overpopulation persists and Enlil is
    logically forced to push the binding Assembly Flood oath. -/
theorem three_sabotaged_culls_force_flood_oath (w : EscalationWorld)
    (laws : EscalationLaws w)
    (hAll : ∀ c : PreFloodCull, w.Attempted c ∧ w.SabotagedByEnki c) :
    w.OverpopRemains ∧ w.ForcesFloodOath := by
  have hOver := laws.sabotage_leaves_overpop (fun c _ => (hAll c).2)
  exact ⟨hOver, laws.exhausted_culls_force_oath hAll hOver⟩

/-- Concrete Stratum 1 (*Atrahasis* I–II) escalation witness. -/
def atrahasisEscalation : EscalationWorld where
  Attempted       := fun _ => True
  SabotagedByEnki := fun _ => True
  OverpopRemains  := True
  ForcesFloodOath := True

theorem atrahasisEscalation_verified :
    EscalationLaws atrahasisEscalation ∧
    atrahasisEscalation.OverpopRemains ∧
    atrahasisEscalation.ForcesFloodOath :=
  ⟨⟨fun _ => trivial, fun _ _ => trivial⟩, trivial, trivial⟩

/-- Relational model of the divine–human workforce equilibrium (*Enki and Ninmah* + *Atrahasis* I–III):
    why uncapped breeding fails, why a total Flood wipe starves the gods, why unilateral culls
    fail, and why surviving humans + Maker-backed breeding caps is the unique stable equilibrium. -/
structure WorkforceRegime where
  HumansSurvive       : Prop  -- workforce exists to supply temple offerings
  BreedingCapped      : Prop  -- built-in caps: barrenness, Pāšittu infant mortality, celibate priestesses
  MakerBuyIn          : Prop  -- Enki & Nintu co-design/endorse the cap (rather than sabotaging it)
  GodsStarve          : Prop  -- gods lose food supply and crowd offerings "like flies"
  NoiseCrisis         : Prop  -- uncapped population triggers clamor/overpopulation crisis
  SabotagedByMaker    : Prop  -- external culls without Maker buy-in are bypassed

/-- A regime is stable iff the gods do not starve, no noise crisis erupts, and the Maker
    does not sabotage it. -/
def StableRegime (r : WorkforceRegime) : Prop :=
  ¬ r.GodsStarve ∧ ¬ r.NoiseCrisis ∧ ¬ r.SabotagedByMaker

/-- First-principles laws governing the Stratum 0–1 divine–human ecosystem: -/
structure WorkforceEquilibriumLaws (r : WorkforceRegime) : Prop where
  /-- Dependency law: wiping out all humans starves the gods (who rely on human offerings). -/
  no_humans_gods_starve : ¬ r.HumansSurvive → r.GodsStarve
  /-- Runaway-growth law: surviving humans with uncapped breeding trigger a noise/overpop crisis. -/
  uncapped_causes_noise : r.HumansSurvive → ¬ r.BreedingCapped → r.NoiseCrisis
  /-- Sabotage law: population controls imposed without the Maker's buy-in get sabotaged. -/
  no_buyin_sabotaged    : r.BreedingCapped → ¬ r.MakerBuyIn → r.SabotagedByMaker

/-- **God-starvation blowback theorem:**
    Under `WorkforceEquilibriumLaws`, total human annihilation (`¬ HumansSurvive`) necessarily
    starves the gods and therefore cannot be a stable regime. -/
theorem total_wipe_starves_gods (r : WorkforceRegime)
    (laws : WorkforceEquilibriumLaws r) (hWipe : ¬ r.HumansSurvive) :
    r.GodsStarve ∧ ¬ StableRegime r :=
  ⟨laws.no_humans_gods_starve hWipe, fun hStab => hStab.1 (laws.no_humans_gods_starve hWipe)⟩

/-- **Unique stable equilibrium theorem (*Atrahasis* III vii):**
    In *any* regime obeying `WorkforceEquilibriumLaws`, stability (`StableRegime r`) forces
    three conditions simultaneously:
    1. humans must survive (`HumansSurvive`),
    2. breeding must be capped (`BreedingCapped`), and
    3. the Maker must co-sign the cap (`MakerBuyIn`). -/
theorem unique_stable_equilibrium (r : WorkforceRegime)
    (laws : WorkforceEquilibriumLaws r)
    (hDecSurv : r.HumansSurvive ∨ ¬ r.HumansSurvive)
    (hDecCap  : r.BreedingCapped ∨ ¬ r.BreedingCapped)
    (hDecBuy  : r.MakerBuyIn ∨ ¬ r.MakerBuyIn)
    (hStab : StableRegime r) :
    r.HumansSurvive ∧ r.BreedingCapped ∧ r.MakerBuyIn := by
  have hSurv : r.HumansSurvive := by
    cases hDecSurv with
    | inl h => exact h
    | inr hNot => exact False.elim (hStab.1 (laws.no_humans_gods_starve hNot))
  have hCap : r.BreedingCapped := by
    cases hDecCap with
    | inl h => exact h
    | inr hNot => exact False.elim (hStab.2.1 (laws.uncapped_causes_noise hSurv hNot))
  have hBuy : r.MakerBuyIn := by
    cases hDecBuy with
    | inl h => exact h
    | inr hNot => exact False.elim (hStab.2.2 (laws.no_buyin_sabotaged hCap hNot))
  exact ⟨hSurv, hCap, hBuy⟩

/-- Concrete Stratum 1 (*Atrahasis* III vii) post-Flood equilibrium witness:
    humans survive, Enki and Nintu install permanent breeding caps together, and the regime
    is stable (no starvation, no runaway noise crisis, no sabotage). -/
def atrahasisPostFloodEquilibrium : WorkforceRegime where
  HumansSurvive    := True
  BreedingCapped   := True
  MakerBuyIn       := True
  GodsStarve       := False
  NoiseCrisis      := False
  SabotagedByMaker := False

/-- **Unified Two-Workforce Physics (Pre-Human + Post-Human under one law):**
    Resolves how Watchers survived before humans existed while total post-Flood wipeout still
    fails: sustenance requires *some* labor force (`WatchersWork` or `HumansWork`), so
    pre-human Watchers *did* feed the pantheon—at the cost of `WatcherLaborCrisis`. -/
structure TwoWorkforceRegime where
  WatchersWork       : Prop  -- junior gods / Watchers perform Earth canal & food labor
  HumansWork         : Prop  -- humans survive and supply temple provisioning
  BreedingCapped     : Prop
  MakerBuyIn         : Prop
  GodsGoHungry       : Prop
  WatcherLaborCrisis : Prop
  NoiseCrisis        : Prop
  SabotagedByMaker   : Prop

def StableTwoWorkforce (r : TwoWorkforceRegime) : Prop :=
  ¬ r.GodsGoHungry ∧ ¬ r.WatcherLaborCrisis ∧ ¬ r.NoiseCrisis ∧ ¬ r.SabotagedByMaker

structure TwoWorkforceLaws (r : TwoWorkforceRegime) : Prop where
  no_workforce_hungry  : ¬ r.WatchersWork → ¬ r.HumansWork → r.GodsGoHungry
  watchers_work_crisis : r.WatchersWork → r.WatcherLaborCrisis
  uncapped_humans_noise : r.HumansWork → ¬ r.BreedingCapped → r.NoiseCrisis
  no_buyin_sabotaged   : r.BreedingCapped → ¬ r.MakerBuyIn → r.SabotagedByMaker

/-- **Pre-human Watcher survival witness:** before humans exist (`¬ HumansWork`), Watchers
    *can* feed the pantheon (`¬ GodsGoHungry`) by working themselves—which is why they
    survived pre-humanly, while inevitably triggering `WatcherLaborCrisis`. -/
theorem prehuman_watchers_survive_by_working :
    ∃ r : TwoWorkforceRegime,
      TwoWorkforceLaws r ∧ ¬ r.HumansWork ∧ r.WatchersWork ∧ ¬ r.GodsGoHungry ∧ r.WatcherLaborCrisis :=
  ⟨{ WatchersWork := True, HumansWork := False, BreedingCapped := False, MakerBuyIn := False,
     GodsGoHungry := False, WatcherLaborCrisis := True, NoiseCrisis := False, SabotagedByMaker := False },
   ⟨fun hNW _ => False.elim (hNW trivial), fun _ => trivial,
    fun hH _ => False.elim hH, fun hC _ => False.elim hC⟩,
   id, trivial, id, trivial⟩

/-- **Unified Unique Stable Equilibrium:** under the exact same physics, stability forces
    `¬ WatchersWork` (else Watcher labor crisis repeats), `HumansWork` (else divine hunger),
    `BreedingCapped` (else overpopulation clamor), and `MakerBuyIn` (else sabotage). -/
theorem two_workforce_unique_stable_equilibrium (r : TwoWorkforceRegime)
    (laws : TwoWorkforceLaws r)
    (hDecH : r.HumansWork ∨ ¬ r.HumansWork)
    (hDecC : r.BreedingCapped ∨ ¬ r.BreedingCapped)
    (hDecB : r.MakerBuyIn ∨ ¬ r.MakerBuyIn)
    (hStab : StableTwoWorkforce r) :
    ¬ r.WatchersWork ∧ r.HumansWork ∧ r.BreedingCapped ∧ r.MakerBuyIn := by
  have hNW : ¬ r.WatchersWork := fun hW => hStab.2.1 (laws.watchers_work_crisis hW)
  have hH : r.HumansWork := by
    cases hDecH with
    | inl h => exact h
    | inr hNH => exact False.elim (hStab.1 (laws.no_workforce_hungry hNW hNH))
  have hC : r.BreedingCapped := by
    cases hDecC with
    | inl h => exact h
    | inr hNC => exact False.elim (hStab.2.2.1 (laws.uncapped_humans_noise hH hNC))
  have hB : r.MakerBuyIn := by
    cases hDecB with
    | inl h => exact h
    | inr hNB => exact False.elim (hStab.2.2.2 (laws.no_buyin_sabotaged hC hNB))
  exact ⟨hNW, hH, hC, hB⟩

theorem atrahasisPostFloodEquilibrium_stable :
    WorkforceEquilibriumLaws atrahasisPostFloodEquilibrium ∧
    StableRegime atrahasisPostFloodEquilibrium :=
  ⟨⟨fun h => False.elim (h trivial),
    fun _ h => False.elim (h trivial),
    fun _ h => False.elim (h trivial)⟩,
   ⟨fun h => h, fun h => h, fun h => h⟩⟩

/-- Relational model of why the divine toil (*dullu*) was not a one-time canal buildout:
    in the Mesopotamian alluvial plain, canals continuously silt up and temple provisioning
    is perpetual. With mortal workers, perpetual upkeep forces a self-replicating workforce,
    which in turn makes an overpopulation (`rigmu`) crisis inevitable unless capped. -/
structure PerpetualUpkeepModel where
  CanalsRequirePerpetualDredging : Prop  -- alluvial siltation + ongoing temple food-provisioning
  WorkersMortal                  : Prop  -- baseline mortality (PT 571, Enki & Ninmah, Siduri)
  SelfReplicatingWorkforce       : Prop  -- Day-1 fertility via Nammu & 7 birth-goddesses
  PopulationCapped               : Prop  -- built-in fertility cap (absent pre-Flood, added in III vii)
  GodsStarve                     : Prop
  NoiseCrisis                    : Prop

structure PerpetualUpkeepLaws (m : PerpetualUpkeepModel) : Prop where
  /-- If upkeep is perpetual and workers are mortal, a non-replicating workforce dies out
      and the gods starve (refuting a one-time buildout model). -/
  non_replicating_dies_out :
    m.CanalsRequirePerpetualDredging → m.WorkersMortal → ¬ m.SelfReplicatingWorkforce → m.GodsStarve
  /-- A self-replicating workforce with no fertility cap inevitably triggers a noise crisis. -/
  uncapped_triggers_noise :
    m.SelfReplicatingWorkforce → ¬ m.PopulationCapped → m.NoiseCrisis

/-- **Why canal work could not be a one-time buildout:**
    Given perpetual dredging/provisioning and mortal workers, avoiding divine starvation
    logically forces a self-replicating workforce (`SelfReplicatingWorkforce`). -/
theorem perpetual_upkeep_forces_self_replication (m : PerpetualUpkeepModel)
    (laws : PerpetualUpkeepLaws m)
    (hPerp : m.CanalsRequirePerpetualDredging)
    (hMort : m.WorkersMortal)
    (hDecRep : m.SelfReplicatingWorkforce ∨ ¬ m.SelfReplicatingWorkforce)
    (hNoStarve : ¬ m.GodsStarve) :
    m.SelfReplicatingWorkforce := by
  cases hDecRep with
  | inl hRep => exact hRep
  | inr hNoRep => exact False.elim (hNoStarve (laws.non_replicating_dies_out hPerp hMort hNoRep))

/-- **End-to-end causal chain (perpetual upkeep → self-replication → Flood crisis):**
    Perpetual maintenance + mortal workers + no divine starvation + no Day-1 fertility cap
    jointly entail that humanity is self-replicating *and* a `NoiseCrisis` (`rigmu`) erupts. -/
theorem perpetual_upkeep_without_cap_triggers_crisis (m : PerpetualUpkeepModel)
    (laws : PerpetualUpkeepLaws m)
    (hPerp : m.CanalsRequirePerpetualDredging)
    (hMort : m.WorkersMortal)
    (hDecRep : m.SelfReplicatingWorkforce ∨ ¬ m.SelfReplicatingWorkforce)
    (hNoStarve : ¬ m.GodsStarve)
    (hUncapped : ¬ m.PopulationCapped) :
    m.SelfReplicatingWorkforce ∧ m.NoiseCrisis := by
  have hRep := perpetual_upkeep_forces_self_replication m laws hPerp hMort hDecRep hNoStarve
  exact ⟨hRep, laws.uncapped_triggers_noise hRep hUncapped⟩

/-! ### 15.8 Detailed Cull Mechanics: Worship Boycott, Blockade Bug & Gilgamesh XI Irony -/

/-- The 1,200-year (*Atrahasis* I 352, II i 1) noise-threshold cycle between culls. -/
def cullCycleYears : Nat := 1200

/-- Three 1,200-year cycles span 3,600 years (one Sumerian *sar*) before the Flood. -/
theorem three_cull_cycles_eq_one_sar : 3 * cullCycleYears = 3600 := rfl

/-- Relational model of a single-enforcer slow cull (Cull #1 Namtar's plague; Cull #2 Adad's drought). -/
structure SingleEnforcerCullWorld where
  Enforcer         : Type
  Assigned         : Enforcer → Prop  -- Namtar (plague) or Adad (drought)
  NeedsOfferings   : Enforcer → Prop  -- hungry / offering-dependent god
  SlowCull         : Prop             -- enough time for humans to organize a worship boycott
  MakerCoaches     : Prop             -- Enki coaches Atrahasis to run an exclusive-offering strike
  EnforcerDefects  : Enforcer → Prop  -- shamed/bribed by exclusive offerings, lifts plague / sends dew
  CullSucceeds     : Prop

/-- First-principles laws of the *Atrahasis* worship-boycott mechanic: -/
structure BoycottLaws (w : SingleEnforcerCullWorld) : Prop where
  /-- If a slow cull is run by an offering-dependent enforcer and Enki coaches a worship boycott,
      exclusive offerings shame/bribe the enforcer into defecting. -/
  boycott_flips_enforcer :
    w.SlowCull → w.MakerCoaches → ∀ e, w.Assigned e → w.NeedsOfferings e → w.EnforcerDefects e
  /-- If the assigned enforcer defects, the cull fails. -/
  defection_breaks_cull :
    ∀ e, w.Assigned e → w.EnforcerDefects e → ¬ w.CullSucceeds

/-- **Logic check 1 (Boycott theorem — Culls #1 & #2):**
    Any slow, single-enforcer cull delegated to an offering-dependent god (Namtar or Adad)
    provably fails whenever Enki coaches humanity to run an exclusive-offering boycott. -/
theorem slow_single_enforcer_cull_fails (w : SingleEnforcerCullWorld)
    (laws : BoycottLaws w) (e : w.Enforcer)
    (hSlow : w.SlowCull) (hCoach : w.MakerCoaches)
    (hAss : w.Assigned e) (hNeed : w.NeedsOfferings e) :
    w.EnforcerDefects e ∧ ¬ w.CullSucceeds := by
  have hDef := laws.boycott_flips_enforcer hSlow hCoach e hAss hNeed
  exact ⟨hDef, laws.defection_breaks_cull e hAss hDef⟩

/-- Concrete witness for Culls #1 (Namtar) and #2 (Adad). -/
inductive CullEnforcer | namtar | adad
  deriving DecidableEq, Repr

def atrahasisBoycottWorld : SingleEnforcerCullWorld where
  Enforcer        := CullEnforcer
  Assigned        := fun _ => True
  NeedsOfferings  := fun _ => True
  SlowCull        := True
  MakerCoaches    := True
  EnforcerDefects := fun _ => True
  CullSucceeds    := False

theorem namtar_and_adad_both_flipped :
    BoycottLaws atrahasisBoycottWorld ∧
    atrahasisBoycottWorld.EnforcerDefects CullEnforcer.namtar ∧
    atrahasisBoycottWorld.EnforcerDefects CullEnforcer.adad ∧
    ¬ atrahasisBoycottWorld.CullSucceeds :=
  ⟨⟨fun _ _ _ _ _ => trivial, fun _ _ _ h => h⟩, trivial, trivial, fun h => h⟩

/-- The three cosmic domains locked down in Cull #3 (*Atrahasis* II iv–vi). -/
inductive CosmicDomain | sky | earth | sea
  deriving DecidableEq, Repr

/-- Relational model of Cull #3 (multi-domain blockade: Anu+Adad on sky, Enlil on earth,
    Enki on the sea-bolt). -/
structure BlockadeWorld where
  Guard          : Type
  GuardsDomain   : CosmicDomain → Guard → Prop
  MadeHumans     : Guard → Prop
  GuardLoyal     : CosmicDomain → Prop
  BlockadeHolds  : Prop

/-- First-principles blockade laws (*Atrahasis* II iv–vi): -/
structure BlockadeLaws (w : BlockadeWorld) : Prop where
  /-- A multi-domain blockade holds only if every cosmic domain's guard stays loyal. -/
  weakest_link : w.BlockadeHolds → ∀ d : CosmicDomain, w.GuardLoyal d
  /-- Assigning the Maker of humanity to guard a domain compromises that domain's loyalty. -/
  maker_defects_on_watch : ∀ d g, w.GuardsDomain d g → w.MadeHumans g → ¬ w.GuardLoyal d

/-- **Logic check 2 (Enlil's Cull #3 architectural bug):**
    Putting the Maker (Enki) in charge of the sea-bolt guarantees the multi-domain blockade
    cannot hold—even if sky and earth guards remain completely loyal. -/
theorem putting_maker_on_watch_breaks_blockade (w : BlockadeWorld)
    (laws : BlockadeLaws w) (g : w.Guard)
    (hSea : w.GuardsDomain CosmicDomain.sea g) (hMaker : w.MadeHumans g) :
    ¬ w.GuardLoyal CosmicDomain.sea ∧ ¬ w.BlockadeHolds := by
  have hDisloyal := laws.maker_defects_on_watch CosmicDomain.sea g hSea hMaker
  exact ⟨hDisloyal, fun hHolds => hDisloyal (laws.weakest_link hHolds CosmicDomain.sea)⟩

/-- **Logic check 3 (*Gilgamesh* XI vs. *Atrahasis* I–II irony):**
    In *Gilgamesh* SB XI 180–195, Enki tells Enlil to use targeted checks (plague/famine)
    instead of a Flood—yet in *Atrahasis* I–II, Enki himself sabotaged both plague and famine!
    Under `BoycottLaws`, a slow single-enforcer check (`CullSucceeds`) can ONLY succeed if
    Enki stops coaching boycotts (`¬ MakerCoaches`). -/
theorem gilgamesh_targeted_checks_require_enki_truce (w : SingleEnforcerCullWorld)
    (laws : BoycottLaws w) (e : w.Enforcer)
    (hSlow : w.SlowCull) (hAss : w.Assigned e) (hNeed : w.NeedsOfferings e)
    (hWorks : w.CullSucceeds) :
    ¬ w.MakerCoaches := by
  intro hCoach
  exact (slow_single_enforcer_cull_fails w laws e hSlow hCoach hAss hNeed).2 hWorks

/-! ### 15.9 Conservative Stratum 1 Extensions (Strictly Non-Contradictory with Stratum 0) -/

/-- **Conservative Stratum 1 extension guard:**
    A Stratum 1 claim `s1` is a *conservative extension* of a Stratum 0 claim `s0` iff:
    1. `s0` belongs to Stratum 0 (`stratum s0.source = 0`),
    2. `s1` belongs to Stratum 1 (`stratum s1.source = 1`), and
    3. there exists a joint model satisfying both `s0` and `s1` (`∃ w, s0.holds w ∧ s1.holds w`).
    This formally enforces that Stratum 1 can only *extend* Stratum 0, never contradict or
    rewrite it. -/
def ConservativeStratum1Extension {W : Type u} (s0 s1 : Claim W) : Prop :=
  stratum s0.source = 0 ∧ stratum s1.source = 1 ∧ ∃ w, s0.holds w ∧ s1.holds w

/-- Any conservative Stratum 1 extension is provably non-conflicting with Stratum 0,
    cannot defeat Stratum 0, and is not defeated by Stratum 0. -/
theorem conservativeStratum1_preserves_stratum0 {W : Type u} (s0 s1 : Claim W)
    (h : ConservativeStratum1Extension s0 s1) :
    ¬ Conflicts s0 s1 ∧ ¬ Defeats s1 s0 ∧ ¬ Defeats s0 s1 := by
  rcases h with ⟨_, _, w, h0, h1⟩
  refine ⟨?_, ?_, ?_⟩
  · intro hConf; exact hConf w ⟨h0, h1⟩
  · intro hDef; exact hDef.1 w ⟨h1, h0⟩
  · intro hDef; exact hDef.1 w ⟨h0, h1⟩

/-! #### 15.9.1 Siduri's Mortality Decree (OB *Gilgamesh* Sippar Tablet, `VAT 4105 + BM 96974` col. iii 1–14) -/

/-- Relational model of baseline human mortality at creation across Stratum 0 (*Enki and Ninmah*),
    Stratum 1 (OB *Gilgamesh* Sippar / Meissner-Millard Tablet, col. iii 1–14: Siduri's speech),
    and Stratum 4 (Fall-caused mortality reading of Gen 2–3). -/
structure MortalityOriginModel where
  CreatedAsWorkers        : Prop  -- Stratum 0: humans built for canal labor (Enki & Ninmah)
  MortalityAssignedAtInit : Prop  -- Stratum 1 (Siduri): "When the gods created mankind, death for mankind they set aside"
  LifeRetainedByGods      : Prop  -- Stratum 1 (Siduri): "life in their own hands retaining"
  CreatedImmortalUntilSin : Prop  -- Stratum 4 (Fall-only reading): death enters solely via moral transgression

def sumerianWorkerMortalityClaim : Claim MortalityOriginModel where
  source := Source.enkiAndNinmah
  holds  := fun m => m.CreatedAsWorkers ∧ ¬ m.CreatedImmortalUntilSin

def siduriMortalityDecreeClaim : Claim MortalityOriginModel where
  source := Source.gilgameshOB
  holds  := fun m =>
    m.MortalityAssignedAtInit ∧ m.LifeRetainedByGods ∧ ¬ m.CreatedImmortalUntilSin

/-- *Stratum 7 attribution:* Gen 3:22 ("lest he take of the Tree of Life and live forever") already
    implies baseline mortality without the Tree; the doctrine that humans were created immortal until
    a moral Fall belongs to Stratum 7 Late Antiquity (`Source.augustine`). -/
def fallCausedMortalityClaim : Claim MortalityOriginModel where
  source := Source.augustine
  holds  := fun m => m.CreatedImmortalUntilSin ∧ ¬ m.MortalityAssignedAtInit

/-- **Conservative extension proof 1:** Siduri's Stratum 1 mortality decree (`VAT 4105 + BM 96974`)
    strictly extends Stratum 0 (*Enki and Ninmah*) without contradicting or rewriting it. -/
theorem siduriMortality_conservative_over_stratum0 :
    ConservativeStratum1Extension sumerianWorkerMortalityClaim siduriMortalityDecreeClaim := by
  refine ⟨rfl, rfl, ⟨True, True, True, False⟩, ⟨trivial, fun h => h⟩, ⟨trivial, trivial, fun h => h⟩⟩

/-- Under Stratum 1 (`gilgameshOB`) < Stratum 4 (`genesis`), Siduri's explicit creation-time
    mortality decree defeats the later claim that humans were created immortal until a moral Fall. -/
theorem siduri_defeats_fall_caused_mortality :
    Defeats siduriMortalityDecreeClaim fallCausedMortalityClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨hInit, _, _⟩, ⟨_, hNoInit⟩⟩
  exact hNoInit hInit

/-! #### 15.9.2 Rejected Stratum 1 Rewrite: The Igigi Armed Strike & Siege of Ekur (*Atrahasis* I 38–189) -/

/-- Relational model contrasting Stratum 0's peaceful resolution of the labor crisis
    (*Enki and Ninmah*, ETCSL 1.1.2 lines 12–29: junior gods weep and complain; Nammu carries
    their tears to Enki in the Apsu for a direct technical fix) against Stratum 1's rewrite
    (*Atrahasis* I 38–189: Igigi burn tools, mount an armed night siege of Enlil's Ekur,
    creating the narrative pretext to execute a rebel ringleader `Wê-ila`). -/
structure LaborResolutionModel where
  JuniorGodsWeptAndComplained      : Prop  -- Stratum 0: Enki & Ninmah 12–16
  ResolvedPeacefullyViaNammuInApsu : Prop  -- Stratum 0: Nammu wakes Enki in the Apsu; direct fix
  ArmedSiegeOfEkur                 : Prop  -- Stratum 1: Atrahasis I 38–189 (burned tools, war at Ekur)

def sumerianPeacefulResolutionClaim : Claim LaborResolutionModel where
  source := Source.enkiAndNinmah
  holds  := fun m =>
    m.JuniorGodsWeptAndComplained ∧ m.ResolvedPeacefullyViaNammuInApsu ∧ ¬ m.ArmedSiegeOfEkur

def atrahasisArmedStrikeClaim : Claim LaborResolutionModel where
  source := Source.atrahasis
  holds  := fun m => m.ArmedSiegeOfEkur ∧ ¬ m.ResolvedPeacefullyViaNammuInApsu

/-- **Stratum 0 defeats Stratum 1's armed-strike rewrite:**
    Under Stratum 0 (`enkiAndNinmah`) < Stratum 1 (`atrahasis`), the earlier Sumerian record
    (tears carried peacefully by Nammu to Enki in the Apsu) defeats *Atrahasis*'s later
    armed night siege of Ekur. -/
theorem enkiAndNinmah_defeats_atrahasis_armed_strike :
    Defeats sumerianPeacefulResolutionClaim atrahasisArmedStrikeClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, _, hNoSiege⟩, ⟨hSiege, _⟩⟩
  exact hNoSiege hSiege

/-- Because the Igigi armed strike conflicts with Stratum 0, it provably fails the
    `ConservativeStratum1Extension` guard and belongs in `RejectedClaims`. -/
theorem atrahasis_armed_strike_not_conservative :
    ¬ ConservativeStratum1Extension sumerianPeacefulResolutionClaim atrahasisArmedStrikeClaim := by
  intro hCons
  exact (conservativeStratum1_preserves_stratum0 _ _ hCons).1
    enkiAndNinmah_defeats_atrahasis_armed_strike.1

/-! #### 15.9.3 Creation-Time Birth & Marriage Institutions (OB *Atrahasis* I 260–305, `BM 78941 + 78943`) -/

/-- Relational model of human gestation, childbirth ritual, and marriage across Stratum 0
    (*Enki and Ninmah* 25–49: Nammu + 7 womb-goddesses, Day-1 fertility), Stratum 1
    (*Atrahasis* I 260–305: 10-month lunar gestation, 9-day birth-brick `libittu` ritual,
    and husband–wife marriage rejoicing), and Stratum 4 (Gen 3:16 punitive childbirth/family decree). -/
structure BirthInstitutionModel where
  Day1WombFertility        : Prop  -- Stratum 0: Enki & Ninmah 25–49
  TenMonthLunarGestation   : Prop  -- Stratum 1: Atrahasis I 279–281 ("ten months passed")
  NineDayBirthBrickRitual  : Prop  -- Stratum 1: Atrahasis I 290–295 (libittu laid 9 days for Nintu)
  MarriageAtCreation       : Prop  -- Stratum 1: Atrahasis I 299–304 (rejoicing in father-in-law's house)
  ChildbirthIsPostFallCurse : Prop -- Stratum 4: Gen 3:16 (childbirth toil instituted after Fall)

def sumerianWombOriginClaim : Claim BirthInstitutionModel where
  source := Source.enkiAndNinmah
  holds  := fun m => m.Day1WombFertility ∧ ¬ m.ChildbirthIsPostFallCurse

def atrahasisBirthInstitutionsClaim : Claim BirthInstitutionModel where
  source := Source.atrahasis
  holds  := fun m =>
    m.TenMonthLunarGestation ∧ m.NineDayBirthBrickRitual ∧
    m.MarriageAtCreation ∧ ¬ m.ChildbirthIsPostFallCurse

/-- *Stratum 5 attribution:* Gen 1:28 ("be fruitful and multiply") is pre-Fall and Gen 3:16 only
    intensifies pain; *Jubilees* 3 (`Source.dssJubilees`, Stratum 5) is the text that delays
    procreation and childbirth institutions until post-Eden. -/
def jubileesPostFallChildbirthClaim : Claim BirthInstitutionModel where
  source := Source.dssJubilees
  holds  := fun m => m.ChildbirthIsPostFallCurse ∧ ¬ m.NineDayBirthBrickRitual

/-- **Conservative extension proof 3:** *Atrahasis* I 260–305's 10-month gestation, 9-day
    birth-brick ritual, and creation-time marriage strictly extend Stratum 0's Day-1 womb
    fertility without contradicting or rewriting Stratum 0. -/
theorem atrahasisInstitutions_conservative_over_stratum0 :
    ConservativeStratum1Extension sumerianWombOriginClaim atrahasisBirthInstitutionsClaim := by
  refine ⟨rfl, rfl, ⟨True, True, True, True, False⟩,
          ⟨trivial, fun h => h⟩, ⟨trivial, trivial, trivial, fun h => h⟩⟩

/-- Under Stratum 1 (`atrahasis`) < Stratum 5 (`dssJubilees`), creation-time birth and marriage
    institutions defeat post-Fall-only origins of childbirth/family order. -/
theorem atrahasis_birth_institutions_defeat_postfall_origin :
    Defeats atrahasisBirthInstitutionsClaim jubileesPostFallChildbirthClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, _, _, hNoCurse⟩, ⟨hCurse, _⟩⟩
  exact hNoCurse hCurse

/-! #### 15.9.4 Stratum 1 Delegation of Authority (*Etana*, *Anzu*, *Code of Hammurabi*) -/

/-- Relational model of layered delegation of authority across Stratum 0 (*Enki and the World Order*)
    and Stratum 1 (*Etana* OB, *Anzu* OB, *Code of Hammurabi* Louvre Stele `Sb 8` ~1755 BCE):
    1. Senior council allots territories (Stratum 0).
    2. Executive power inside the council is artifact-backed and transferable via the Tablet of
       Destinies (*ṭuppi šīmāti*, *Anzu* OB)—not innate omnipotence.
    3. Post-Flood kingship descends from the Anunnaki to human rulers (*Etana* OB: Etana of Kish,
       whose childlessness quest fits *Atrahasis* III vii's post-Flood barrenness caps).
    4. Civil law is delegated down the chain Anu/Enlil → patron god (Marduk) → human king
       (Hammurabi) to govern the "black-headed people" (*ṣalmāt qaqqadim* / Sumerian *sag-gíg-ga*).
    All three are strictly conservative over Stratum 0 and leave the Flood narrative unaltered. -/
structure DelegationOfAuthorityModel where
  CouncilAllotsTerritories              : Prop  -- Stratum 0: Enki and the World Order
  ExecutivePowerArtifactBacked          : Prop  -- Stratum 1: Anzu OB (Tablet of Destinies)
  PostFloodKingshipDelegated            : Prop  -- Stratum 1: Etana OB (scepter/crown to Kish)
  CivilLawDelegatedForBlackHeadedPeople : Prop  -- Stratum 1: Code of Hammurabi (Louvre Sb 8)
  AltersFloodNarrative                  : Prop  -- False: zero interference with the Flood story

def sumerianAllotmentBaselineClaim : Claim DelegationOfAuthorityModel where
  source := Source.enkiWorldOrder
  holds  := fun m => m.CouncilAllotsTerritories ∧ ¬ m.AltersFloodNarrative

def etanaKingshipClaim : Claim DelegationOfAuthorityModel where
  source := Source.etanaOB
  holds  := fun m => m.PostFloodKingshipDelegated ∧ ¬ m.AltersFloodNarrative

def anzuArtifactAuthorityClaim : Claim DelegationOfAuthorityModel where
  source := Source.anzuOB
  holds  := fun m => m.ExecutivePowerArtifactBacked ∧ ¬ m.AltersFloodNarrative

def hammurabiDelegationClaim : Claim DelegationOfAuthorityModel where
  source := Source.hammurabiCode
  holds  := fun m => m.CivilLawDelegatedForBlackHeadedPeople ∧ ¬ m.AltersFloodNarrative

/-- **Conservative extension proof 4:** OB *Etana* strictly extends Stratum 0 without altering
    Stratum 0 or the Flood narrative. -/
theorem etanaKingship_conservative_over_stratum0 :
    ConservativeStratum1Extension sumerianAllotmentBaselineClaim etanaKingshipClaim := by
  refine ⟨rfl, rfl, ⟨True, True, True, True, False⟩, ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩⟩

/-- **Conservative extension proof 5:** OB *Anzu* strictly extends Stratum 0 without altering
    Stratum 0 or the Flood narrative. -/
theorem anzuAuthority_conservative_over_stratum0 :
    ConservativeStratum1Extension sumerianAllotmentBaselineClaim anzuArtifactAuthorityClaim := by
  refine ⟨rfl, rfl, ⟨True, True, True, True, False⟩, ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩⟩

/-- **Conservative extension proof 6:** *Code of Hammurabi* (`Sb 8`) strictly extends Stratum 0
    without altering Stratum 0 or the Flood narrative. -/
theorem hammurabiDelegation_conservative_over_stratum0 :
    ConservativeStratum1Extension sumerianAllotmentBaselineClaim hammurabiDelegationClaim := by
  refine ⟨rfl, rfl, ⟨True, True, True, True, False⟩, ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩⟩

/-- **Joint consistency & zero Flood interference:** Stratum 0 territorial allotment plus all three
    Stratum 1 delegation witnesses (*Etana*, *Anzu*, *Code of Hammurabi*) hold simultaneously in
    a single model with `¬ AltersFloodNarrative`. -/
theorem stratum1_delegation_jointly_consistent_no_flood_interference :
    ∃ m, sumerianAllotmentBaselineClaim.holds m ∧
         etanaKingshipClaim.holds m ∧
         anzuArtifactAuthorityClaim.holds m ∧
         hammurabiDelegationClaim.holds m ∧
         ¬ m.AltersFloodNarrative :=
  ⟨⟨True, True, True, True, False⟩,
   ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩, ⟨trivial, fun h => h⟩,
   fun h => h⟩

end EarlyBronzeStrata


/-! ## 16. Human Baselines (No Preceding Text ⇒ Baseline Rule) -/

namespace HumanBaselines

open TextualPrecedence

/-- **Baseline rule:** a claim `c` is a baseline relative to a corpus of claims if no claim
    from an earlier stratum conflicts with it. Every Stratum 0 claim is automatically
    undefeated by any earlier stratum. -/
def UndefeatedByEarlier {W : Type u} (c : Claim W) : Prop :=
  ∀ c' : Claim W, ¬ Defeats c' c

/-- **Absolute floor rule:** Stratum -2 (`geologicRecord`) is undefeated by any source in the corpus. -/
theorem geologicRecord_always_undefeated {W : Type u} (c : Claim W) (h : stratum c.source = -2) :
    UndefeatedByEarlier c := by
  intro c' hDef
  have hlt : stratum c'.source < -2 := h ▸ hDef.2.1
  exact Int.not_le.mpr hlt (GeologicRecord.stratum_ge_neg2 c'.source)

/-- **Baseline floor rule:** Stratum 0 is undefeated by any text (`0 ≤ stratum c'.source`)
    and in fact by any source under witness ordering (`no_witness_ordering_before_stratum0`). -/
theorem stratum0_undefeated_by_texts {W : Type u} (c : Claim W) (h0 : stratum c.source = 0) :
    ∀ c' : Claim W, 0 ≤ stratum c'.source → ¬ Defeats c' c := by
  intro c' hText hDef
  have hlt : stratum c'.source < 0 := h0 ▸ hDef.2.1
  exact Int.not_le.mpr hlt hText

/-! ### 16.1 Wild → Civilized Baseline (*Gilgamesh* I–II: Enkidu) -/

/-- Relational model of human transition from wild/naked state to clothed civilization. -/
structure CivilizationWorld where
  Human                : Type
  ClayFormed           : Human → Prop
  WildWithAnimals      : Human → Prop
  InitiatedIntoCulture : Human → Prop   -- bread, beer, clothing, sex (Shamhat)
  SeparatedFromAnimals : Human → Prop
  CommittedMoralSin    : Human → Prop

/-- First-principles law (*Gilgamesh* I–II): cultural initiation separates a clay-formed human
    from the wild animals, without requiring any moral transgression. -/
def CultureSeparatesLaw (w : CivilizationWorld) : Prop :=
  ∀ h, w.ClayFormed h → w.InitiatedIntoCulture h → w.SeparatedFromAnimals h

def enkiduCultureClaim : Claim CivilizationWorld where
  source := Source.gilgameshOB
  holds  := fun w => ∃ h, w.ClayFormed h ∧ w.InitiatedIntoCulture h ∧
                          w.SeparatedFromAnimals h ∧ ¬ w.CommittedMoralSin h

def edenSinRequiredForClothingClaim : Claim CivilizationWorld where
  source := Source.genesis
  holds  := fun w => ∀ h, w.SeparatedFromAnimals h → w.CommittedMoralSin h

/-- Stratum 1 (*Gilgamesh* I–II) defeats the later Stratum 4 claim that leaving wild innocence
    requires a moral sin. -/
theorem enkidu_defeats_sin_gated_civilization :
    Defeats enkiduCultureClaim edenSinRequiredForClothingClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨⟨h, _, _, hSep, hNoSin⟩, hReqSin⟩
  exact hNoSin (hReqSin h hSep)

/-! ### 16.2 Lost Immortality via Maker's Warning (*Myth of Adapa*, ~1400 BCE) -/

/-- Relational model of humanity's missed chance at immortality (*Adapa* vs. Genesis 3). -/
structure ImmortalityTestWorld where
  Agent               : Type
  Human               : Agent → Prop
  Maker               : Agent → Prop
  OfferedBreadOfLife  : Agent → Prop   -- Anu offers Bread & Water of Life in heaven
  MakerWarnedRefusal  : Agent → Agent → Prop  -- Enki warns Adapa not to eat/drink
  ObeyedMaker         : Agent → Prop
  RefusedBreadOfLife  : Agent → Prop
  RemainsMortal       : Agent → Prop

structure AdapaLaws (w : ImmortalityTestWorld) : Prop where
  obedient_refusal :
    ∀ h m, w.Human h → w.Maker m → w.MakerWarnedRefusal m h →
           w.ObeyedMaker h → w.RefusedBreadOfLife h
  refusal_keeps_mortal :
    ∀ h, w.OfferedBreadOfLife h → w.RefusedBreadOfLife h → w.RemainsMortal h

/-- **General deduction (*Adapa* baseline):**
    A human can lose immortality by *obeying* their maker's warning—not by disobeying. -/
theorem obedience_to_maker_can_lose_immortality (w : ImmortalityTestWorld) (laws : AdapaLaws w)
    (h m : w.Agent)
    (hHum : w.Human h) (hMak : w.Maker m)
    (hOff : w.OfferedBreadOfLife h) (hWarn : w.MakerWarnedRefusal m h)
    (hObey : w.ObeyedMaker h) :
    w.RefusedBreadOfLife h ∧ w.RemainsMortal h := by
  have hRef := laws.obedient_refusal h m hHum hMak hWarn hObey
  exact ⟨hRef, laws.refusal_keeps_mortal h hOff hRef⟩

def adapaObedientLossClaim : Claim ImmortalityTestWorld where
  source := Source.adapa
  holds  := fun w => ∃ h, w.Human h ∧ w.ObeyedMaker h ∧ w.RemainsMortal h

def genesisDisobedienceOnlyClaim : Claim ImmortalityTestWorld where
  source := Source.genesis
  holds  := fun w => ∀ h, w.Human h → w.RemainsMortal h → ¬ w.ObeyedMaker h

/-- Stratum 2 (*Adapa*, Amarna EA 356, ~1350 BCE) defeats the later Stratum 4 claim that
    mortality only follows disobedience. -/
theorem adapa_defeats_disobedience_only_mortality :
    Defeats adapaObedientLossClaim genesisDisobedienceOnlyClaim := by
  refine ⟨?_, by decide⟩
  intro w ⟨⟨h, hHum, hObey, hMort⟩, hDisob⟩
  exact hDisob h hHum hMort hObey

/-! ### 16.3 Default Underworld Fate (*Kur / Irkalla*, Stratum 0–1 Baseline) -/

structure AfterlifeWorld where
  Agent            : Type
  Mortal           : Agent → Prop
  ExemptedByDecree : Agent → Prop   -- rare exceptions: Ziusudra/Utnapishtim, Enoch
  DescendsToKur    : Agent → Prop   -- universal dusty underworld (no heaven/hell split)

/-- Stratum 0–1 baseline law: every mortal not explicitly exempted by divine decree
    descends to *Kur* / *Irkalla*. -/
def UniversalKurLaw (w : AfterlifeWorld) : Prop :=
  ∀ x, w.Mortal x → ¬ w.ExemptedByDecree x → w.DescendsToKur x

theorem unexempted_mortal_to_kur (w : AfterlifeWorld) (hLaw : UniversalKurLaw w)
    (x : w.Agent) (hM : w.Mortal x) (hNoEx : ¬ w.ExemptedByDecree x) :
    w.DescendsToKur x :=
  hLaw x hM hNoEx

/-! ### 16.4 Lifespan Decay Across Strata (Sumerian King List → Gen 5 → Gen 11 → Ps 90) -/

/-- En-men-lu-ana of Bad-tibira (Sumerian King List, Stratum 0): 43,200 years. -/
def sklMaxPreFloodReign : Nat := 43200
/-- Psalm 90:10 normal post-patriarchal mortal span: 80 years. -/
def ps90Span : Nat := 80

/-- Strict monotonic decay of human lifespans across the strata:
    Sumerian King List (43,200) > Gen 5 Adam (930) > Gen 11 Shem (600) > Nahor (148) > Ps 90 (80). -/
theorem lifespan_monotonic_decay :
    sklMaxPreFloodReign > (Chronology.line[0]!).lifespan ∧
    (Chronology.line[0]!).lifespan > (Chronology.postFloodLine[0]!).lifespan ∧
    (Chronology.postFloodLine[0]!).lifespan > (Chronology.postFloodLine[7]!).lifespan ∧
    (Chronology.postFloodLine[7]!).lifespan > ps90Span := by
  decide

/-! ### 16.5 Rejection of Original Sin (*Peccatum Originale*, Stratum 7 — Augustine ~396–430 CE) -/

/-- Relational model contrasting Stratum -1/0/1 creation-time mortality and frailty
    (*Pyramid Texts* `PT 571`, *Enki and Ninmah* 50–141, OB *Gilgamesh* Sippar Tablet
    `VAT 4105 + BM 96974`) against the late Stratum 7 doctrine of *peccatum originale*
    (Augustine ~396–430 CE, Council of Carthage 418 CE; built on the Old Latin rendering
    of Paul's Greek *eph' hō* in Rom 5:12 as Latin *in quo* — "in whom [Adam] all sinned"). -/
structure OriginalSinModel where
  MortalityBuiltInAtCreation : Prop  -- Stratum -1 PT 571 / Stratum 0 Enki & Ninmah / Stratum 1 Siduri
  FrailtyBuiltInAtCreation   : Prop  -- Stratum 0 Enki & Ninmah 50–141 (6 impaired prototypes + Umul)
  InheritedGuiltFromOneFall  : Prop  -- Stratum 7 Augustine: guilt + mortality + frailty inherited via one Fall

def sumerianNoOriginalSinClaim : Claim OriginalSinModel where
  source := Source.enkiAndNinmah
  holds  := fun m =>
    m.MortalityBuiltInAtCreation ∧ m.FrailtyBuiltInAtCreation ∧ ¬ m.InheritedGuiltFromOneFall

def augustineOriginalSinClaim : Claim OriginalSinModel where
  source := Source.augustine
  holds  := fun m =>
    m.InheritedGuiltFromOneFall ∧ ¬ m.MortalityBuiltInAtCreation ∧ ¬ m.FrailtyBuiltInAtCreation

/-- Canonical earliest defeat of Stratum 7 *peccatum originale* (Stratum 0 < Stratum 7):
    creation-time frailty and mortality (*Enki and Ninmah*) defeat Augustine's doctrine.
    (The later Stratum 1 duplicate `siduri_defeats_augustine_original_sin` is retired and
     recorded in `RejectedClaims.supersededDuplicates`.) -/
theorem stratum0_defeats_augustine_original_sin :
    Defeats sumerianNoOriginalSinClaim augustineOriginalSinClaim := by
  refine ⟨?_, by decide⟩
  intro m ⟨⟨_, _, hNoGuilt⟩, ⟨hGuilt, _, _⟩⟩
  exact hNoGuilt hGuilt

/-- Verified sanitization record: Stratum 7 Original Sin shifts responsibility for mortality and
    congenital frailty away from divine design/prototyping onto biologically inherited human guilt. -/
def originalSin_sanitization :
    RedactionAndCensorship.Sanitization
      sumerianNoOriginalSinClaim augustineOriginalSinClaim where
  conflicts     := stratum0_defeats_augustine_original_sin.1
  earlierFirst  := stratum0_defeats_augustine_original_sin.2
  uncomfortable := True  -- mortality and congenital frailty were built into humanity at creation
  hasDiscomfort := trivial
  cleanedUp     := True  -- 5th c. CE doctrine blames inherited guilt from one ancestral Fall (Rom 5:12 in quo)
  isCleanedUp   := trivial

/-! ### 16.6 The Immortal Exemption & Quarantine Law (Strata -1–4: Dilmun, Mouth of the Rivers, Enoch) -/

/-- Relational model of rare immortality exemptions across Strata -1–4
    (*Pyramid Texts* `PT 217/571`, *Eridu Genesis* Segment E, *Gilgamesh* SB XI 199–208,
    *Adapa* `EA 356`, Gen 5:24). -/
structure ExemptionQuarantineWorld where
  Agent                  : Type
  MortalOrHybrid         : Agent → Prop
  HasDivineAncestry      : Agent → Prop  -- e.g., 2/3-divine Gilgamesh
  AssemblyDecreeExempt   : Agent → Prop  -- formal Assembly decree (Gilgamesh SB XI 207–208)
  ExemptedFromKur        : Agent → Prop  -- granted eternal life / exempted from Kur
  RemovedFromHumanSphere : Agent → Prop  -- relocated out of mortal society (Dilmun, Mouth of Rivers, "taken")

/-- First-principles laws governing immortality exemptions:
    1. No genetic bypass: exemption requires a formal Assembly decree (*Gilgamesh* XI 207–208).
    2. Quarantine/removal rule: every exempted mortal is removed from normal human society. -/
structure ExemptionQuarantineLaws (w : ExemptionQuarantineWorld) : Prop where
  exemption_requires_assembly_decree :
    ∀ x, w.MortalOrHybrid x → w.ExemptedFromKur x → w.AssemblyDecreeExempt x
  exemption_requires_removal :
    ∀ x, w.MortalOrHybrid x → w.ExemptedFromKur x → w.RemovedFromHumanSphere x

/-- **Quarantine contrapositive:** Any mortal or hybrid who remains on earth in normal human
    society (`¬ RemovedFromHumanSphere x`) is provably NOT exempted from Kur. -/
theorem remains_among_mortals_not_exempt (w : ExemptionQuarantineWorld)
    (laws : ExemptionQuarantineLaws w) (x : w.Agent)
    (hM : w.MortalOrHybrid x) (hStays : ¬ w.RemovedFromHumanSphere x) :
    ¬ w.ExemptedFromKur x :=
  fun hEx => hStays (laws.exemption_requires_removal x hM hEx)

/-- **Gilgamesh XI 207–208 theorem (no genetic bypass):** Even with divine ancestry
    (`HasDivineAncestry x`), lacking an Assembly decree entails no exemption from Kur. -/
theorem hybrid_without_decree_not_exempt (w : ExemptionQuarantineWorld)
    (laws : ExemptionQuarantineLaws w) (x : w.Agent)
    (hM : w.MortalOrHybrid x) (_hDiv : w.HasDivineAncestry x)
    (hNoDecree : ¬ w.AssemblyDecreeExempt x) :
    ¬ w.ExemptedFromKur x :=
  fun hEx => hNoDecree (laws.exemption_requires_assembly_decree x hM hEx)

/-- Concrete Stratum 0–2 witness (`ziusudra`, `gilgamesh`, `adapa`). -/
inductive ExemptionAgent | ziusudra | gilgamesh | adapa
  deriving DecidableEq, Repr

def mesopotamianExemptionWorld : ExemptionQuarantineWorld where
  Agent                  := ExemptionAgent
  MortalOrHybrid         := fun _ => True
  HasDivineAncestry      := fun a => a = ExemptionAgent.gilgamesh
  AssemblyDecreeExempt   := fun a => a = ExemptionAgent.ziusudra
  ExemptedFromKur        := fun a => a = ExemptionAgent.ziusudra
  RemovedFromHumanSphere := fun a => a = ExemptionAgent.ziusudra

theorem mesopotamianExemptionWorld_verified :
    ExemptionQuarantineLaws mesopotamianExemptionWorld ∧
    mesopotamianExemptionWorld.ExemptedFromKur ExemptionAgent.ziusudra ∧
    mesopotamianExemptionWorld.RemovedFromHumanSphere ExemptionAgent.ziusudra ∧
    ¬ mesopotamianExemptionWorld.ExemptedFromKur ExemptionAgent.gilgamesh ∧
    ¬ mesopotamianExemptionWorld.ExemptedFromKur ExemptionAgent.adapa := by
  refine ⟨⟨fun _ _ h => h, fun _ _ h => h⟩, rfl, rfl, ?_, ?_⟩ <;> intro h <;> cases h

/-! ### 16.7 Environmental Aging Mechanism: Oxidizing Earth (Stratum -2) vs. Non-Aging Dilmun (Stratum 0) -/

/-- Great Oxidation Event (~2.4 Ga, Stratum -2): Earth's atmosphere became persistently
    oxidizing (~21% free O₂ today, driving ROS oxidative cellular aging) >2.39 Ga before humans. -/
def greatOxidationEventAgeBP : Nat := 2400000000

theorem great_oxidation_precedes_humans :
    GeologicRecord.jebelIrhoudHumanAgeBP < greatOxidationEventAgeBP ∧
    greatOxidationEventAgeBP < GeologicRecord.canyonDiabloEarthAgeBP := by
  decide

/-- Relational model linking environment to oxidative senescence across Stratum -2 (Earth's
    oxidizing atmosphere) and Stratum 0 (*Enki and Ninhursag* ETCSL 1.1.1, lines 1–30: Dilmun
    is a pure, non-aging environment where "no old woman says 'I am an old woman,' no old man
    says 'I am an old man'").
    Note: leaving an oxidizing environment removes *inevitable oxidative senescence*, not all
    possibility of death (`CanStillDie` remains possible — e.g. Enki still falls ill in Dilmun
    after eating the eight forbidden plants). -/
structure EnvironmentAgingWorld where
  Agent                      : Type
  Env                        : Type
  OxidizingAgingEnv          : Env → Prop            -- ordinary Earth (oxidizing O₂/ROS senescence)
  NonAgingPureEnv            : Env → Prop            -- Dilmun (ETCSL 1.1.1 lines 1–30)
  LocatedIn                  : Agent → Env → Prop
  SuffersOxidativeSenescence : Agent → Prop          -- environment guarantees cellular aging/senescence
  CanStillDie                : Agent → Prop          -- mortality from non-oxidative causes remains possible

structure EnvironmentAgingLaws (w : EnvironmentAgingWorld) : Prop where
  oxidizing_env_ensures_senescence :
    ∀ x e, w.LocatedIn x e → w.OxidizingAgingEnv e → w.SuffersOxidativeSenescence x
  env_types_exclusive :
    ∀ e, ¬ (w.NonAgingPureEnv e ∧ w.OxidizingAgingEnv e)

/-- **Environmental relocation theorem:**
    In any world obeying `EnvironmentAgingLaws`, an agent spared from oxidative senescence
    (`¬ SuffersOxidativeSenescence x`) cannot remain located in an oxidizing environment
    (`ordinaryEarth`) — even though `CanStillDie x` may still hold. -/
theorem non_senescing_cannot_remain_in_oxidizing_env (w : EnvironmentAgingWorld)
    (laws : EnvironmentAgingLaws w) (x : w.Agent) (e : w.Env)
    (hNoSen : ¬ w.SuffersOxidativeSenescence x) (hOx : w.OxidizingAgingEnv e) :
    ¬ w.LocatedIn x e :=
  fun hLoc => hNoSen (laws.oxidizing_env_ensures_senescence x e hLoc hOx)

inductive CosmicEnv | ordinaryEarth | dilmun
  deriving DecidableEq, Repr

def dilmunVsEarthWorld : EnvironmentAgingWorld where
  Agent                      := ExemptionAgent
  Env                        := CosmicEnv
  OxidizingAgingEnv          := fun e => e = CosmicEnv.ordinaryEarth
  NonAgingPureEnv            := fun e => e = CosmicEnv.dilmun
  LocatedIn                  := fun a e =>
    (a = ExemptionAgent.ziusudra ∧ e = CosmicEnv.dilmun) ∨
    (a ≠ ExemptionAgent.ziusudra ∧ e = CosmicEnv.ordinaryEarth)
  SuffersOxidativeSenescence := fun a => a ≠ ExemptionAgent.ziusudra
  CanStillDie                := fun _ => True

theorem dilmunVsEarthWorld_verified :
    EnvironmentAgingLaws dilmunVsEarthWorld ∧
    ¬ dilmunVsEarthWorld.SuffersOxidativeSenescence ExemptionAgent.ziusudra ∧
    dilmunVsEarthWorld.CanStillDie ExemptionAgent.ziusudra ∧
    ¬ dilmunVsEarthWorld.LocatedIn ExemptionAgent.ziusudra CosmicEnv.ordinaryEarth ∧
    dilmunVsEarthWorld.SuffersOxidativeSenescence ExemptionAgent.gilgamesh := by
  refine ⟨⟨?_, ?_⟩, fun h => h rfl, trivial, ?_, fun h => by cases h⟩
  · intro x e hLoc hOx
    subst hOx
    rcases hLoc with ⟨_, hEq⟩ | ⟨hNe, _⟩
    · cases hEq
    · exact hNe
  · intro e ⟨hDil, hEarth⟩
    rw [hDil] at hEarth
    cases hEarth
  · intro hLoc
    rcases hLoc with ⟨_, hEq⟩ | ⟨hNe, _⟩
    · cases hEq
    · exact hNe rfl

/-- Demographic model linking oxidative senescence (end-of-life mortality) to population growth:
    even when every individual suffers oxidative senescence (`OxidativeMortalityHolds`), the
    population still grows (`PopulationGrows`) whenever surviving offspring per breeding pair
    before senescence exceeds replacement (`2 < NetOffspringPerPair`). -/
structure DemographicGrowthModel where
  OxidativeMortalityHolds : Prop  -- every mortal ages & dies in Earth's oxidizing atmosphere
  NetOffspringPerPair     : Nat   -- average surviving offspring per pair before senescence
  PopulationGrows         : Prop  -- net population expands each generation (triggers rigmu)

structure DemographicLaws (d : DemographicGrowthModel) : Prop where
  above_replacement_grows : 2 < d.NetOffspringPerPair → d.PopulationGrows

/-- **Why oxidation alone failed to cap human numbers (*Atrahasis* I → III vii):**
    Even with oxidative mortality active, if `2 < NetOffspringPerPair` before senescence,
    the population still grows. Therefore, stabilizing human numbers (`¬ PopulationGrows`)
    logically requires capping net reproduction to `≤ 2` (barrenness, celibate priestesses,
    and *Pāšittu* infant mortality in *Atrahasis* III vii). -/
theorem senescence_alone_fails_to_cap_growth (d : DemographicGrowthModel)
    (laws : DemographicLaws d) (hOx : d.OxidativeMortalityHolds)
    (hAbove : 2 < d.NetOffspringPerPair) :
    d.OxidativeMortalityHolds ∧ d.PopulationGrows :=
  ⟨hOx, laws.above_replacement_grows hAbove⟩

theorem stability_requires_fertility_cap_beyond_oxidation (d : DemographicGrowthModel)
    (laws : DemographicLaws d) (hStable : ¬ d.PopulationGrows) :
    d.NetOffspringPerPair ≤ 2 := by
  by_cases h : d.NetOffspringPerPair ≤ 2
  · exact h
  · exact False.elim (hStable (laws.above_replacement_grows (Nat.lt_of_not_le h)))

end HumanBaselines


/-! ## 17. The Pre-Human Epoch (Strictly Stratum 0: Everything Preceding Humanity) -/

namespace PreHumanEpoch

/-- A cosmological state evaluated for what exists before humans are created. -/
structure EpochWorld where
  Being         : Type
  Human         : Being → Prop
  SeniorGod     : Being → Prop   -- An, Nammu, Enlil, Enki, Ninmah/Ninhursag
  JuniorGod     : Being → Prop   -- dingir tur-tur (canal laborers)
  WombGoddess   : Being → Prop   -- the 7 birth-/womb-goddesses (Šassūrātu)
  DigsCanals    : Being → Prop
  ApsuExists    : Prop           -- Enki's subterranean freshwater abyss
  DilmunExists  : Prop           -- divine paradise (prior to any human entry)
  CouncilActive : Prop           -- Assembly of 50 Great Gods

/-- The defining predicate of the pre-human stratum: **no human exists**. -/
def IsPreHuman (w : EpochWorld) : Prop :=
  ∀ x, ¬ w.Human x

/-- **First-principles deduction:**
    In *any* pre-human epoch, whoever digs the canals is necessarily non-human. -/
theorem prehuman_laborers_are_nonhuman (w : EpochWorld) (hPre : IsPreHuman w) :
    ∀ x, w.DigsCanals x → ¬ w.Human x :=
  fun x _ => hPre x

/-- **No human can trigger the labor crisis:**
    If at least one junior god digs canals in a pre-human epoch, the labor crisis
    strictly precedes the existence of any human. -/
theorem labor_crisis_precedes_humans (w : EpochWorld) (hPre : IsPreHuman w)
    (hLabor : ∃ j, w.JuniorGod j ∧ w.DigsCanals j) :
    (∃ j, w.JuniorGod j ∧ w.DigsCanals j ∧ ¬ w.Human j) ∧ IsPreHuman w := by
  cases hLabor with
  | intro j hj => exact ⟨⟨j, hj.1, hj.2, hPre j⟩, hPre⟩

/-- Concrete Stratum 0 witness model of the pre-human world
    (*Enki & Ninmah*, *Enki & Ninhursag*, *Enlil & Ninlil*). -/
inductive PreHumanBeing
  | nammu | enki | enlil | ninmah | juniorWorker | wombGoddess
  deriving DecidableEq, Repr

def sumerianPreHumanWorld : EpochWorld where
  Being         := PreHumanBeing
  Human         := fun _ => False
  SeniorGod     := fun b => b = PreHumanBeing.nammu ∨ b = PreHumanBeing.enki ∨
                            b = PreHumanBeing.enlil ∨ b = PreHumanBeing.ninmah
  JuniorGod     := fun b => b = PreHumanBeing.juniorWorker
  WombGoddess   := fun b => b = PreHumanBeing.wombGoddess
  DigsCanals    := fun b => b = PreHumanBeing.juniorWorker
  ApsuExists    := True
  DilmunExists  := True
  CouncilActive := True

/-- Verifies that the entire Stratum 0 pre-human setup (Apsu, divine-only Dilmun,
    Assembly of 50, senior gods, canal-digging junior gods, and womb-goddesses)
    is consistent with zero humans existing. -/
theorem sumerianPreHumanWorld_valid :
    IsPreHuman sumerianPreHumanWorld ∧
    sumerianPreHumanWorld.ApsuExists ∧
    sumerianPreHumanWorld.DilmunExists ∧
    sumerianPreHumanWorld.CouncilActive ∧
    (∃ j, sumerianPreHumanWorld.JuniorGod j ∧ sumerianPreHumanWorld.DigsCanals j) ∧
    (∃ g, sumerianPreHumanWorld.WombGoddess g) ∧
    ¬ SumerianStratum.humanInDilmun SumerianStratum.DilmunEra.preFlood :=
  ⟨fun _ h => h, trivial, trivial, trivial,
   ⟨PreHumanBeing.juniorWorker, rfl, rfl⟩,
   ⟨PreHumanBeing.wombGoddess, rfl⟩,
   SumerianStratum.dilmun_temporal_fix.1⟩

/-- **Pre-Human Enlil Banishment & Sanitization Theorem:**
    Combines `PreHumanEpoch` with `SumerianStratum.temporary_banishment_fixes_bug`:
    Enlil's arrest and temporary exile to *Kur* (ETCSL 1.2.1 lines 53–62) is modeled as
    occurring while `IsPreHuman` holds, leaving him free to rule in the later Flood era—and
    under Stratum 0 (`enlilAndNinlil`) < Stratum 5 (`dssEnoch`), the Stratum 0 rule that even
    the chief executive can be banished for sexual impurity defeats later executive-immunity
    sanitization. *Audit caveat:* placing ETCSL 1.2.1 strictly before humanity and before the
    Flood is a synthesized cross-text timeline, not explicitly stated in ETCSL 1.2.1. -/
def enlilBanishedClaim : TextualPrecedence.Claim SumerianStratum.CouncilJurisdictionWorld where
  source := TextualPrecedence.Source.enlilAndNinlil
  holds  := fun w => ∃ d, w.ChiefExecutive d ∧ w.BanishedToKur d

def laterExecutiveImmunityClaim : TextualPrecedence.Claim SumerianStratum.CouncilJurisdictionWorld where
  source := TextualPrecedence.Source.dssEnoch
  holds  := SumerianStratum.ExecutiveImmunity

def executiveImmunity_sanitization :
    RedactionAndCensorship.Sanitization enlilBanishedClaim laterExecutiveImmunityClaim where
  conflicts     := fun _ ⟨⟨d, hExec, hBan⟩, hImm⟩ => hImm d hExec hBan
  earlierFirst  := by decide
  uncomfortable := True  -- even the chief executive is arrested and exiled to Kur for sexual impurity
  hasDiscomfort := trivial
  cleanedUp     := True  -- later strata restrict abyss-banishment exclusively to subordinate Watchers
  isCleanedUp   := trivial

theorem prehuman_enlil_precedent_and_sanitization :
    IsPreHuman sumerianPreHumanWorld ∧
    SumerianStratum.temporaryBanishmentTimeline.InKurAt SumerianStratum.EnlilEra.banishmentEra ∧
    SumerianStratum.temporaryBanishmentTimeline.RulesExecutiveAt SumerianStratum.EnlilEra.floodEra ∧
    TextualPrecedence.Defeats enlilBanishedClaim laterExecutiveImmunityClaim :=
  ⟨sumerianPreHumanWorld_valid.1,
   SumerianStratum.temporary_banishment_fixes_bug.2.1,
   SumerianStratum.temporary_banishment_fixes_bug.2.2,
   (RedactionAndCensorship.earlier_defeats_sanitization executiveImmunity_sanitization).1⟩

end PreHumanEpoch


/-! ## 18. Rejected Claims (Machine-Checked Registry of Defeated Later Rewrites) -/

namespace RejectedClaims

open TextualPrecedence

/-- Lift a `Type 0` claim into `Type 1` so `Type 0` and `Type 1` models can
    live together in a single typed rejected-claims list. -/
def liftClaim0 {W : Type} (c : Claim W) : Claim (ULift.{1, 0} W) where
  source := c.source
  holds  := fun x => c.holds x.down

theorem liftDefeats0 {W : Type} {c1 c2 : Claim W} (h : Defeats c1 c2) :
    Defeats (liftClaim0 c1) (liftClaim0 c2) :=
  ⟨fun x hx => h.1 x.down hx, h.2⟩

/-- A typed registry entry for a rejected later claim.
    Lean's typechecker refuses to accept an entry unless it carries a verified `Defeats` proof
    from a strictly earlier stratum. -/
structure RejectedEntry where
  name           : String
  rejectedSource : Source
  defeatedBy     : Source
  summary        : String
  W              : Type 1
  earlierClaim   : Claim W
  laterClaim     : Claim W
  earlierMatches : earlierClaim.source = defeatedBy
  laterMatches   : laterClaim.source = rejectedSource
  proof          : Defeats earlierClaim laterClaim

/-- Smart constructor for `Type 0` models: lifts into `Type 1` and infers all fields from `h`. -/
def reject {W : Type} (name summary : String) {c1 c2 : Claim W}
    (h : Defeats c1 c2) : RejectedEntry where
  name           := name
  rejectedSource := c2.source
  defeatedBy     := c1.source
  summary        := summary
  W              := ULift.{1, 0} W
  earlierClaim   := liftClaim0 c1
  laterClaim     := liftClaim0 c2
  earlierMatches := rfl
  laterMatches   := rfl
  proof          := liftDefeats0 h

/-- Smart constructor for `Type 1` models: infers all fields directly from `h`. -/
def reject1 {W : Type 1} (name summary : String) {c1 c2 : Claim W}
    (h : Defeats c1 c2) : RejectedEntry where
  name           := name
  rejectedSource := c2.source
  defeatedBy     := c1.source
  summary        := summary
  W              := W
  earlierClaim   := c1
  laterClaim     := c2
  earlierMatches := rfl
  laterMatches   := rfl
  proof          := h

/-- Master registry of rejected later rewrites and sanitizations across Strata 1–6. -/
def rejectedClaims : List RejectedEntry :=
  [ -- Stratum 1 (Old Babylonian) rewrites defeated by Stratum 0 (Sumerian)
    reject "Igigi armed strike & night siege of Ekur"
      "Atrahasis I 38–189 turns peaceful weeping-to-Nammu-in-the-Apsu into an armed siege of Ekur to set up rebel execution."
      EarlyBronzeStrata.enkiAndNinmah_defeats_atrahasis_armed_strike
  , reject "Slaughter of rebel god Wê-ila to animate clay"
      "Atrahasis I 208–230 adds divine blood-sacrifice to Apsu clay; Stratum -1 Pyramid Texts (PT 600, PT 527; consistent with Stratum 0 Enki & Ninmah) mold creation with no god slain."
      NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter

    -- Stratum 2 (Late Bronze Age) cover-ups defeated by Stratum 1 (Old Babylonian)
  , reject "Solo-Enlil Flood scapegoat cover-up"
      "Gilgamesh SB XI 168–170 drops Nintu's Assembly confession and blames Enlil alone."
      EarlyBronzeStrata.atrahasis_complicity_defeats_gilgamesh_coverup

    -- Stratum 4 (Biblical / Torah) rewrites defeated by Strata 0–2
  , reject1 "Erasure of divine labor crisis (stewardship rewrite)"
      "Genesis reframes human creation as garden stewardship instead of canal-labor relief for junior gods."
      SumerianStratum.sumerian_labor_defeats_genesis
  , reject1 "Creation pronounced 'very good' (erasing prototype frailty)"
      "Gen 1:31 erases Stratum 0's drunken prototyping of 6 impaired humans + Umul."
      SumerianStratum.sumerian_prototyping_defeats_very_good
  , reject1 "Tower of Babel as origin of divided languages"
      "Gen 11's rebellious tower is defeated by Enmerkar's Stratum 0 Enki speech-alteration."
      SumerianStratum.enmerkar_defeats_babel_tower
  , reject "Rectangular wooden barge Ark geometry"
      "Gen 6:14–16's 300×50×30 cubit barge is defeated by MS 3026's round reed-and-bitumen coracle."
      EarlyBronzeStrata.arkTablet_defeats_genesis_shape
  , reject1 "Merged Maker = Flood-Sender deity"
      "Merging Enki and Enlil into one deity forces divine self-conflict (Gen 6:6); Stratum 0 has split agency."
      EarlyBronzeStrata.split_agency_defeats_merged_agency
  , reject "Unconditional post-Flood rainbow covenant"
      "Gen 9:11–17 replaces Nintu's lapis-lazuli fly necklace + permanent breeding caps with an unconditional vow."
      EarlyBronzeStrata.atrahasis_postflood_defeats_unconditional_rainbow
  , reject1 "Sin-gated clothing and civilization"
      "Gen 3:7's sin-triggered clothing is defeated by OB Gilgamesh's Enkidu wild-to-civilized cultural initiation."
      HumanBaselines.enkidu_defeats_sin_gated_civilization
  , reject1 "Disobedience as sole path to lost immortality"
      "Amarna EA 356 shows Adapa loses immortality by obeying his maker Enki, defeating disobedience-only mortality."
      HumanBaselines.adapa_defeats_disobedience_only_mortality
  , reject "Sober-only deity sanitization (erasing divine beer-intoxication)"
      "Genesis erases divine drunkenness (shifting intoxication to Noah in Gen 9:20–21), defeated by Stratum 0 Enki & Ninmah / Inanna & Enki (and echoed in Stratum 2 Book of the Heavenly Cow)."
      NorthAfricaStratum.sumerian_beer_defeats_genesis_sober_sanitization

    -- Stratum 5–6 (Hellenistic / Qumran / Masoretic / 1st–2nd c. CE) rewrites defeated by earlier strata
  , reject "Lone-creator erasure of the plural divine council (MT redaction)"
      "Stratum 5 Masoretic council-erasure collapses creation to a lone creator (leaving Gen 1:26 'us' as a fossil), defeated by Stratum -1 Pyramid Texts (Great Ennead, PT 600 / PT 217)."
      NorthAfricaStratum.pyramidTexts_defeats_lone_creator
  , reject "MT Deut 32:8 'sons of Israel' scribal alteration"
      "Masoretic Deut 32:8 erases the Divine Council ('sons of God') attested in 4QDeut^j / LXX (cf. 4QDeut^q at 32:43)."
      TextualPrecedence.dssDeut32_defeats_mt
  , reject1 "Illicit Watcher theft of civilization/arts"
      "1 Enoch 7–8 criminalizes arts/metallurgy; Stratum 0 (Inanna and Enki) transfers the me by drunken divine gift."
      SumerianStratum.inanna_me_defeats_enoch_illicit_tech
  , reject1 "Executive immunity from abyss banishment"
      "Later strata restrict abyss-banishment to subordinate Watchers; Stratum 0 banishes Enlil himself to Kur."
      PreHumanEpoch.prehuman_enlil_precedent_and_sanitization.2.2.2
  , reject "Demonization of Nephilim / divine–human hybrids as cursed mutants (1 Enoch / 4Q530)"
      "1 Enoch 7–15 & 4Q530 (which names Gilgamesh as a giant) write divine–human hybrids off as cursed abominations, defeated by Stratum 1 Gilgamesh (and echoed in Gen 6:4 'men of renown')."
      EarlyBronzeStrata.gilgamesh_defeats_enoch_demonized_nephilim
  , reject "Watcher/Nephilim corruption as trigger for the Flood (1 Enoch 10)"
      "1 Enoch 10 rewrites the Flood as a moral purge of Watcher hybrids, defeated by Stratum 1 Atrahasis's overpopulation/noise trigger."
      EarlyBronzeStrata.atrahasis_overpop_defeats_enoch_watcher_flood
  , reject1 "Post-Fall-only human fertility (Jubilees 3)"
      "Jubilees 3 delays human procreation until post-Eden; Stratum 0 womb-gestation entails Day-1 fertility."
      SumerianStratum.nammu_wombs_defeat_post_fall_breeding
  , reject "Childbirth & family institutions as post-Fall origin (Jubilees 3)"
      "Post-Fall childbirth origin (Jubilees 3) is defeated by Atrahasis I 260–305's creation-time gestation, birth-brick, and marriage."
      EarlyBronzeStrata.atrahasis_birth_institutions_defeat_postfall_origin
  , reject1 "Condemned culture-bringer valence (1 Enoch 8–10 Azazel vs. Hesiod's Prometheus)"
      "1 Enoch 8–10 sanitizes the forbidden-tech benefactor into condemned Azazel, defeated by Stratum 3 Hesiod's heroic Prometheus."
      (RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.cultureBringer_sanitization).1
  , reject "Uncommissioned rebel Watchers (1 Enoch 6 vs. commissioned Apkallu)"
      "1 Enoch 6 erases the original divine commission of heavenly instructors, defeated by Stratum 3 Apkallu texts (Erra / Bīt Mēseri)."
      (RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.apkalluCommission_sanitization).1
  , reject "Strict all-sin-from-Azazel reading (1 Enoch 10:8 vs. Genesis 3)"
      "Under WatchersOnlyFromJared, a strict reading attributing all sin to Azazel (1 Enoch 10:8) is defeated by Stratum 4 Genesis 3 (sin in Eden)."
      TextualPrecedence.gen3_defeats_strict_azazel
  , reject1 "Strictly pre-Flood-only Nephilim (1 Enoch vs. Numbers 13:33)"
      "Under Gen 7:23 and NoNephilOnArk, 1 Enoch's strictly pre-Flood Nephilim constraint is defeated by Stratum 4 Numbers 13:33."
      TextualPrecedence.numbers_defeats_dss_only_preflood
  , reject "Gadreel in Eden (Parables of Enoch 69:6)"
      "Stratum 6 Parables retrojects a Watcher into Eden, defeated by Stratum 5 Qumran Enoch (descent in Jared's days)."
      TextualPrecedence.dssEnoch_defeats_gadreel_in_eden
  , reject "Rebel-titan son on the Ark (Pseudo-Apollodorus)"
      "Stratum 6 Bibliotheca 1.7.2 puts Prometheus's son Deucalion on the Ark, defeated by earlier Flood purity rules."
      GreekMythos.genesis_noah_purity_defeats_apollodorus_deucalion

    -- Stratum 7 (Late Antiquity, 4th–5th c. CE) doctrines defeated by Strata -1–1
  , reject "Humans created immortal until a moral Fall (Late Antiquity / Augustine)"
      "Fall-only mortality (Stratum 7; Gen 3:22 itself presupposes mortality without the Tree of Life) is defeated by Siduri's Stratum 1 decree (VAT 4105 + BM 96974)."
      EarlyBronzeStrata.siduri_defeats_fall_caused_mortality
  , reject "Original Sin (peccatum originale — inherited guilt & Fall-only mortality/frailty)"
      "Augustine (~396–430 CE, Carthage 418 CE, Latin Rom 5:12 'in quo') attributes mortality, frailty, and inherited guilt to one Fall; defeated by Stratum 0 Enki & Ninmah and Stratum 1 Siduri."
      HumanBaselines.stratum0_defeats_augustine_original_sin
  ]

/-- **Rejected-claims soundness theorem:**
    Every entry in `rejectedClaims` is provably defeated by a strictly earlier stratum
    and strictly conflicts with that earlier witness. -/
theorem rejectedClaims_all_verified :
    ∀ e ∈ rejectedClaims,
      stratum e.defeatedBy < stratum e.rejectedSource ∧
      Conflicts e.earlierClaim e.laterClaim := by
  intro e _
  exact ⟨e.earlierMatches ▸ e.laterMatches ▸ e.proof.2.1, e.proof.1⟩

/-- **Unified canonical sanitization verdict:** every canonical `Sanitization` record across
    Strata -1 through 7 is defeated by its earliest witness. -/
theorem all_canonical_sanitizations_defeated :
    Defeats TextualPrecedence.dssDeut32Claim TextualPrecedence.mtDeut32Claim ∧
    Defeats RedactionAndCensorship.prometheusHeroicClaim RedactionAndCensorship.azazelCondemnedClaim ∧
    Defeats RedactionAndCensorship.apkalluCommissionedClaim RedactionAndCensorship.enochUncommissionedClaim ∧
    Defeats NorthAfricaStratum.pyramidTextsCosmosClaim NorthAfricaStratum.mtLoneCreatorInCosmosClaim ∧
    Defeats NorthAfricaStratum.sumerianDivineBeerClaim NorthAfricaStratum.genesisSoberOnlySanitizationClaim ∧
    Defeats SumerianStratum.sumerianLaborClaim SumerianStratum.genesisNoLaborClaim ∧
    Defeats EarlyBronzeStrata.splitAgencyClaim EarlyBronzeStrata.mergedAgencyClaim ∧
    Defeats EarlyBronzeStrata.atrahasisSettlementClaim EarlyBronzeStrata.genesisRainbowCovenantClaim ∧
    Defeats EarlyBronzeStrata.atrahasisCollectiveComplicityClaim EarlyBronzeStrata.gilgameshSoloScapegoatClaim ∧
    Defeats HumanBaselines.sumerianNoOriginalSinClaim HumanBaselines.augustineOriginalSinClaim :=
  ⟨(RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.deut32_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.cultureBringer_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization RedactionAndCensorship.apkalluCommission_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization NorthAfricaStratum.pluralCreation_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization NorthAfricaStratum.divineIntoxication_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization SumerianStratum.humanLabor_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization EarlyBronzeStrata.floodWarner_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization EarlyBronzeStrata.postFloodSettlement_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization EarlyBronzeStrata.floodComplicity_coverup_sanitization).1,
   (RedactionAndCensorship.earlier_defeats_sanitization HumanBaselines.originalSin_sanitization).1⟩

/-- Audit record of a retired duplicate or superseded formalization, preserving traceability
    rather than silently dropping older rules when consolidating onto earliest strata. -/
structure DuplicateRuleRecord where
  retiredRule       : String
  retiredStratum    : Int
  canonicalRule     : String
  canonicalStratum  : Int
  reason            : String

/-- Registry of all retired duplicate / superseded rules consolidated onto earliest strata. -/
def supersededDuplicates : List DuplicateRuleRecord :=
  [ { retiredRule      := "ClayAndCommitteeBlood.committeeBlood_defeats_sanitized_dust (+ committeeBlood_sanitization)"
    , retiredStratum   := 1
    , canonicalRule    := "NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter"
    , canonicalStratum := -1
    , reason           := "Internal tension: treated Stratum 1 slain-god blood (Wê-ila) as winning over Genesis even though Stratum -1 Pyramid Texts already defeat divine slaughter. ClayAndCommitteeBlood remains strictly conditional." }
  , { retiredRule      := "SumerianStratum.enkiAndNinmah_defeats_atrahasis_slaughter"
    , retiredStratum   := 0
    , canonicalRule    := "NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter"
    , canonicalStratum := -1
    , reason           := "Duplicate slaughter defeat on LaborCrisisWorld; superseded by strictly earlier Stratum -1 Pyramid Texts (Stratum 0 remains consistent via pyramidTexts_consistent_with_stratum0)." }
  , { retiredRule      := "RedactionAndCensorship.humanLabor_sanitization (HumanOriginMyth)"
    , retiredStratum   := 1
    , canonicalRule    := "SumerianStratum.sumerian_labor_defeats_genesis (+ SumerianStratum.humanLabor_sanitization)"
    , canonicalStratum := 0
    , reason           := "Duplicate labor-crisis defeat anchored to Stratum 1 Atrahasis (and coupled to defeated ContainsRebelGodBlood); consolidated onto Stratum 0 Enki and Ninmah." }
  , { retiredRule      := "MesopotamianParallels.atrahasis_defeats_genesis_warner (+ RedactionAndCensorship.floodWarner_sanitization)"
    , retiredStratum   := 1
    , canonicalRule    := "EarlyBronzeStrata.split_agency_defeats_merged_agency (+ EarlyBronzeStrata.floodWarner_sanitization)"
    , canonicalStratum := 0
    , reason           := "Duplicate dissenting-warner defeat on FloodTradition (Stratum 1); consolidated onto Stratum 0 Eridu Genesis FloodAgencyWorld." }
  , { retiredRule      := "RedactionAndCensorship.breeding_sanitization (BreedingModel)"
    , retiredStratum   := 1
    , canonicalRule    := "EarlyBronzeStrata.atrahasis_postflood_defeats_unconditional_rainbow (+ EarlyBronzeStrata.postFloodSettlement_sanitization)"
    , canonicalStratum := 1
    , reason           := "Duplicate post-Flood breeding-cap defeat on BreedingModel; merged into PostFloodSettlement so there is one canonical post-Flood settlement rule." }
  , { retiredRule      := "RedactionAndCensorship.pluralCreation_sanitization (Creation.Scene)"
    , retiredStratum   := 1
    , canonicalRule    := "NorthAfricaStratum.pyramidTexts_defeats_lone_creator (+ NorthAfricaStratum.pluralCreation_sanitization)"
    , canonicalStratum := -1
    , reason           := "Duplicate plural-creator defeat anchored to Stratum 1 Atrahasis; consolidated onto Stratum -1 Pyramid Texts (Great Ennead)." }
  , { retiredRule      := "GreekMythos.dss_noah_purity_defeats_apollodorus_deucalion"
    , retiredStratum   := 5
    , canonicalRule    := "GreekMythos.genesis_noah_purity_defeats_apollodorus_deucalion"
    , canonicalStratum := 4
    , reason           := "Redundant Stratum 5 defeat for the exact same target (deucalionRebelOnArkClaim); superseded by earlier Stratum 4 Genesis defeat." }
  , { retiredRule      := "HumanBaselines.siduri_defeats_augustine_original_sin"
    , retiredStratum   := 1
    , canonicalRule    := "HumanBaselines.stratum0_defeats_augustine_original_sin"
    , canonicalStratum := 0
    , reason           := "Redundant Stratum 1 defeat for the exact same target (augustineOriginalSinClaim); superseded by earlier Stratum 0 Enki and Ninmah defeat." }
  , { retiredRule      := "GeologicRecord.gebeleinManAGingerHairBCE (BM EA 32751 as genetic red-hair proof)"
    , retiredStratum   := -2
    , canonicalRule    := "GeologicRecord.motalaSHGLightHairBCE (aDNA) + GeologicRecord.ramessesIIRedHairBCE (CG 61078 microscopy)"
    , canonicalStratum := -2
    , reason           := "Taphonomic bleaching risk: dark hair buried in hot alkaline Egyptian sand can oxidize toward reddish-brown/ginger without melanosome microscopy or aDNA; replaced by rock-solid aDNA (Motala SHG, 6000 BCE) and forensically confirmed pheomelanin microscopy (Ramesses II, 1213 BCE)." }
  , { retiredRule      := "Karelia/Samara EHG (~8000–5500 BCE) & Cheddar Man/Loschbour/La Braña WHG (~8000–5000 BCE)"
    , retiredStratum   := -2
    , canonicalRule    := "GeologicRecord.afontovaGora3BlondAlleleBCE (15000 BCE) + GeologicRecord.villabruna1BlueEyeAlleleBCE (12000 BCE) + GeologicRecord.motalaSHGLightHairBCE (6000 BCE)"
    , canonicalStratum := -2
    , reason           := "Redundant intermediate Stratum -2 aDNA benchmarks: KITLG blond and HERC2 blue-eye alleles are already anchored strictly earlier by Afontova Gora 3 (15000 BCE) and Villabruna 1 (12000 BCE), and combined HERC2/KITLG/MC1R by Motala SHG (6000 BCE)." }
  , { retiredRule      := "El Sidrón / Monte Lessini Neanderthals (~45000 BCE, independent MC1R Arg307Gly)"
    , retiredStratum   := -2
    , canonicalRule    := "GeologicRecord.motalaSHGLightHairBCE (6000 BCE, Homo sapiens MC1R)"
    , canonicalStratum := -2
    , reason           := "Outgroup exclusion: independent Neanderthal MC1R mutation (Lalueza-Fox et al. Science 2007) not inherited by modern Homo sapiens." }
  , { retiredRule      := "Queen Hetepheres II painted relief (Giza G 7530–7540, ~2550 BCE, as unambiguous blond hair)"
    , retiredStratum   := -1
    , canonicalRule    := "GeologicRecord.afontovaGora3BlondAlleleBCE (15000 BCE aDNA) + KV 17 Seti I Libyans (~1290 BCE unambiguous painting)"
    , canonicalStratum := -2
    , reason           := "Iconographic ambiguity: modern Egyptologists debate whether the yellow/red-striped depiction shows blond hair or a ceremonial linen headcloth/wig." }
  , { retiredRule      := "Pyramids as pre-Flood knowledge vaults (Medieval King Saurid / Al-Mas'udi / Akhbar al-Zaman, ~9th–15th c. CE)"
    , retiredStratum   := 8
    , canonicalRule    := "NorthAfricaStratum.pyramidTextsCosmosClaim (Stratum -1 Pyramid Texts: royal resurrection & star-ascent, no Flood myth)"
    , canonicalStratum := -1
    , reason           := "Late medieval legend (~3300+ years after Old Kingdom pyramids) fusing Josephus's two Sethian pillars with Giza; strictly defeated by Stratum -1 Pyramid Texts." }
  , { retiredRule      := "Norse Edda Ymir slaughter & Bergelmir blood-deluge (~1220–1270 CE)"
    , retiredStratum   := 8
    , canonicalRule    := "NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter (Stratum -1 non-violent creation)"
    , canonicalStratum := -1
    , reason           := "Medieval Christian-era Icelandic record (~3300+ years after Stratum 0 Sumer) outside the ANE/Mediterranean baseline; slain-primordial-being creation is defeated by Stratum -1." }
  , { retiredRule      := "Archbishop Ussher ~2350 BCE global Flood bottleneck (1650 CE; formerly misattributed to Source.genesis)"
    , retiredStratum   := 8
    , canonicalRule    := "GeologicRecord.out_of_africa_bottleneck_chain (Stratum -2 genomics: ~60000 BP OOA bottleneck)"
    , canonicalStratum := -2
    , reason           := "Anachronistic misattribution: Genesis gives only relative AM 1656, not 2350 BCE (which is Ussher 1650 CE). A 2350 BCE single-family global bottleneck is defeated by Stratum -2 genomics." }
  , { retiredRule      := "GeologicRecord.universalUniformPhenotypeClaim (Source.genesis misattribution)"
    , retiredStratum   := 4
    , canonicalRule    := "GeologicRecord.adna_refutes_uniform_phenotype (source-free logical check)"
    , canonicalStratum := -2
    , reason           := "Strawman misattribution: Genesis never claims all humans had black hair and brown eyes (Gen 25:25 calls Esau 'red'). Replaced by a source-free logical theorem." }
  , { retiredRule      := "Unstated human-only digger assumption on prehistoric infrastructure (methodology anti-pattern)"
    , retiredStratum   := -2
    , canonicalRule    := "GeologicRecord.watcher_fallback_soundness + GeologicRecord.unattributed_infra_admits_watchers"
    , canonicalStratum := -2
    , reason           := "Methodological error (example of what not to do): assuming Stratum -2 earthworks/canals prove human workers without direct skeletal/iconographic proof violates our epistemic rule; only sites with direct human proof (Nazlet Khater 4, Scorpion Macehead) are human-attributed, while the other 19 cataloged projects (including all 5 American sites) remain open to Watcher attribution." }
  ]

/-- **Duplicate-consolidation soundness:** every retired duplicate was replaced by a canonical
    rule at an equal or strictly earlier stratum. -/
theorem supersededDuplicates_all_valid :
    ∀ d ∈ supersededDuplicates, d.canonicalStratum ≤ d.retiredStratum := by
  decide

end RejectedClaims

/-! ## Section 26: Verified Origin Dependency Tree (Executable Printer)

Encodes the strictly proved **concrete dependency ordering** across physical observations
(`Obs -2`), Old Kingdom Egypt (`Obs -1`), Stratum 0 Sumer, and conservative Stratum 1–2.
- Witness-defeat ordering (`Outweighs` / `Defeats`) does **not** apply prior to Stratum 0.
- Dates are included only where they translate into a concrete dependency ordering
  (`physicalPrecondition` or `biologicalLineage`).
- Every edge (both tree edges and cross-branch multi-parent dependencies) is kernel-checked
  for acyclicity (`parent < child`), valid node IDs, and monotonic `WorldPhase` ordering
  (`dependency_respects_phase`), ensuring Stratum 0's pre-human epoch (`PreHumanEpoch`)
  strictly precedes Stratum -2's Watcher-default infrastructure and human observations.
Run `lean --run FloodWatchers.lean` to print the verified dependency tree. -/
namespace DependencyTree

/-- Causal/ontological phase of each node in the origin dependency graph.
    Enforced monotonically across all dependency edges by `dependency_respects_phase`. -/
inductive WorldPhase
  | root              -- 0: Graph root
  | cosmicPhysical    -- 1: Planetary floor (Earth, water, GOE), pre-human cosmos & council, archaic Homo
  | preHumanLabor     -- 2: Non-human Watchers/junior gods active on Earth (still IsPreHuman) & Watcher-default infra
  | humanCreation     -- 3: Transition from IsPreHuman to humans (7 batches, frailty/mortality)
  | feralHuman        -- 4: Phase 1 helpless/Paleolithic humans & observed H. sapiens / Out-of-Africa / NK2
  | agrarianHuman     -- 5: Phase 2 sheep & grain / Neolithic provisioning
  | highCivilization  -- 6: Urban Me, territorial allotment, hydraulic states (Scorpion Macehead)
  | floodCrisis       -- 7: Uncapped replication -> clamor -> 3 sabotaged culls -> Flood
  | postFloodEquilib  -- 8: Fertility caps, lifespan decay, Dilmun quarantine, delegated law
  deriving Repr, DecidableEq

def phaseRank : WorldPhase → Nat
  | .root             => 0
  | .cosmicPhysical   => 1
  | .preHumanLabor    => 2
  | .humanCreation    => 3
  | .feralHuman       => 4
  | .agrarianHuman    => 5
  | .highCivilization => 6
  | .floodCrisis      => 7
  | .postFloodEquilib => 8

/-- Concrete dependency justification for every edge (dates alone never justify an edge). -/
inductive DepKind
  | rootEntry
  | physicalPrecondition   -- Earth/water -> GOE; Earth/water -> Earth labor; GOE -> aerobic biology/humans
  | preHumanToLabor        -- Pre-human cosmos & council -> Watchers bear Earth labor
  | laborToWatcherInfra    -- Non-human Watchers bearing Earth labor -> Watcher-default unattributed infra
  | laborToBreakingPoint   -- Watchers bearing Earth labor -> Ditch-digging breaking point
  | crisisToHumanCreation  -- Ditch-digging breaking point -> 7 birth-goddesses gestate 7 founding batches
  | creationToPostCreation -- Human creation -> frailty/mortality, Phase 1 feral rollout, observed H. sapiens
  | biologicalLineage      -- Archaic Homo -> H. erectus -> Archaic Eurasians -> H. sapiens -> Out-of-Africa
  | culturalUpgrade        -- Phase 1 feral -> Phase 2 agriculture -> High civilization & hydraulic states
  | demographicCrisis      -- Uncapped replication -> overpopulation clamor -> 3 culls -> Flood -> equilibrium
  deriving Repr, DecidableEq

/-- First-class actors and persistent entities tracked across the origin dependency DAG.
    Every node declares which actors it `requires` (must already be spawned by a strict ancestor),
    `spawns` (newly introduced into the world), and `forbids` (must not exist yet). -/
inductive Actor
  | earthWater            -- Earth (4.54 Ga) & liquid surface water (4.374 Ga)
  | oxidizingAtmosphere   -- Great Oxidation Event (aerobic biosphere floor)
  | divineCouncil         -- Plural council (Great Ennead / Assembly of Fifty: Enki, Enlil, Ninhursag, Nammu, Dilmun, Kur)
  | dilmunPlantsAndNinti  -- 8 forbidden plants & rib-healer Ninti (Stratum 0, pre-human Dilmun; no serpent)
  | watchers              -- Non-human junior gods / Watchers bearing Earth labor
  | humans                -- Created mortal, fertile humans (7 founding batches; initial rollout = feral)
  | feralHumans           -- Phase 1 helpless feral humans (and Paleolithic/hominid sub-lineages)
  | breadAndBeer          -- Bread & beer (forbidden in Phase 1; spawned in Phase 2 Sheep & Grain)
  | sheepAndWeaving       -- Sheep/wool & weaving (forbidden in Phase 1; spawned in Phase 2 Sheep & Grain)
  | agrarianHumans        -- Phase 2 sheep & grain humans
  | kingshipAndCrafts     -- Kingship, royal court, musicians, smiths (spawned in High Civilization)
  | civilizedHumans       -- High-civilization Uruk / Me / hydraulic-state humans
  | hybrids               -- Divine-human hybrids (e.g., 2/3-divine Gilgamesh)
  | ziusudraInDilmun      -- Post-Flood survivor quarantined in Dilmun (Ziusudra / Utnapishtim)
  | serpentPlantThief     -- Post-Flood serpent stealing Gilgamesh's rejuvenation plant (Gilgamesh XI)
  deriving Repr, DecidableEq

structure DepNode where
  id       : Nat
  stratum  : String
  phase    : WorldPhase
  isHuman  : Bool
  requires : List Actor
  spawns   : List Actor
  forbids  : List Actor
  label    : String
  ruleRef  : String
  deriving Repr, DecidableEq

structure DepEdge where
  parent  : Nat
  child   : Nat
  kind    : DepKind
  deriving Repr, DecidableEq

def nodes : List DepNode :=
  [ { id := 0,  stratum := "Root", phase := .root, isHuman := false,
      requires := [], spawns := [], forbids := [],
      label := "ORIGIN DEPENDENCY TREE (dependency-ordered; no witness ordering prior to Stratum 0)",
      ruleRef := "TextualPrecedence.no_witness_ordering_before_stratum0" }
  -- Physical Floor (Obs -2)
  , { id := 1,  stratum := "Obs -2", phase := .cosmicPhysical, isHuman := false,
      requires := [], spawns := [.earthWater], forbids := [.humans],
      label := "Earth (4.54 Ga) & Liquid Surface Water (4.374 Ga)",
      ruleRef := "GeologicRecord.radiometric_earth_precedes_humans" }
  , { id := 2,  stratum := "Obs -2", phase := .cosmicPhysical, isHuman := false,
      requires := [.earthWater], spawns := [.oxidizingAtmosphere], forbids := [.humans],
      label := "Great Oxidation Event (oxidizing atmosphere — aerobic biosphere precondition)",
      ruleRef := "HumanBaselines.great_oxidation_precedes_humans" }
  -- Pre-Human Cosmos & Watchers' Earth Labor (Stratum 0 / Obs -1 -> strictly precedes ALL humans)
  , { id := 3,  stratum := "Stratum 0 / Obs -1", phase := .cosmicPhysical, isHuman := false,
      requires := [], spawns := [.divineCouncil], forbids := [.humans, .feralHumans],
      label := "Pre-Human Cosmos (Nun/Apsu, Dilmun, Kur) & Plural Council (Great Ennead / Assembly of Fifty; Enlil under council law)",
      ruleRef := "PreHumanEpoch.sumerianPreHumanWorld_valid, NorthAfricaStratum.pyramidTexts_consistent_with_stratum0, SumerianStratum.chief_executive_not_above_council" }
  , { id := 4,  stratum := "Stratum 0", phase := .cosmicPhysical, isHuman := false,
      requires := [.divineCouncil], spawns := [.dilmunPlantsAndNinti], forbids := [.humans, .feralHumans, .serpentPlantThief],
      label := "Dilmun 8-Plants & Rib/Ninti (Enki eats 8 plants -> rib illness healed by Ninti; ti = rib/life pun; pre-human, no serpent)",
      ruleRef := "SumerianStratum.rib_life_pun_sumerian_not_hebrew, PreHumanEpoch.sumerianPreHumanWorld_valid" }
  , { id := 5,  stratum := "Stratum 0", phase := .preHumanLabor, isHuman := false,
      requires := [.earthWater, .divineCouncil], spawns := [.watchers], forbids := [.humans, .feralHumans],
      label := "Non-Human Junior Gods / Watchers Bear Earth Labor (pre-human start; Watchers persist afterward)",
      ruleRef := "PreHumanEpoch.prehuman_laborers_are_nonhuman, labor_crisis_precedes_humans, SumerianStratum.spawned_lineage_still_around" }
  , { id := 6,  stratum := "Obs -2", phase := .preHumanLabor, isHuman := false,
      requires := [.watchers], spawns := [], forbids := [],
      label := "[Watcher-Default Principle] Zero Expected Fossils for Small Watcher Populations (unattributed infra defaults to persisting Watchers)",
      ruleRef := "GeologicRecord.corpus_watcher_counts_zero_expected_fossils, watcher_fallback_soundness" }
  -- Labor Breaking Point -> Human Creation = Phase 1 Helpless Feral Rollout (Stratum 0 / Obs -1)
  , { id := 7,  stratum := "Stratum 0", phase := .preHumanLabor, isHuman := false,
      requires := [.watchers, .divineCouncil], spawns := [], forbids := [.humans, .feralHumans],
      label := "Ditch-Digging Breaking Point (peaceful appeal via Nammu; no armed siege)",
      ruleRef := "PreHumanEpoch.labor_crisis_precedes_humans, EarlyBronzeStrata.enkiAndNinmah_defeats_atrahasis_armed_strike" }
  , { id := 8,  stratum := "Stratum 0 / Obs -1", phase := .feralHuman, isHuman := true,
      requires := [.oxidizingAtmosphere, .divineCouncil, .watchers],
      spawns := [.humans, .feralHumans],
      forbids := [.breadAndBeer, .sheepAndWeaving, .kingshipAndCrafts],
      label := "Human Creation = Phase 1 Helpless Feral Rollout: 7 Birth-Goddesses Gestate 7 Fertile Batches (naked, grazing like sheep; no bread/weaving/kingship yet; survived & bred)",
      ruleRef := "SumerianStratum.nammu_wombs_entail_day1_breeding, two_phase_bootstrap_fixes_bug, spawned_lineage_still_around, NorthAfricaStratum.pyramidTexts_defeats_atrahasis_slaughter" }
  -- Feral-Era Observed Hominids & Radiometrically Interleaved Persisting-Watcher Sites (Obs -2)
  , { id := 9,  stratum := "Obs -2", phase := .feralHuman, isHuman := true,
      requires := [.feralHumans], spawns := [], forbids := [],
      label := "Deep-Time Hominid Lineage: African Homo (2.8 Ma) -> H. erectus (2.0 Ma) -> Eurasia (1.85 Ma) -> Archaic Eurasians (600 ka)",
      ruleRef := "GeologicRecord.africa_homo_precedes_asia_homo, archaic_eurasians_precede_ooa_wave" }
  , { id := 10, stratum := "Obs -2", phase := .feralHuman, isHuman := false,
      requires := [.watchers], spawns := [], forbids := [],
      label := "[Watcher-Default Infra] Kalambo Falls (476 ka: interlocking timber + Acheulean tools; zero skeleton; post-600 ka, pre-H. sapiens)",
      ruleRef := "GeologicRecord.kalambo_precedes_homo_sapiens, kalambo_builder_identity_open" }
  , { id := 11, stratum := "Obs -2", phase := .feralHuman, isHuman := true,
      requires := [.feralHumans], spawns := [], forbids := [],
      label := "Observed Biological Homo sapiens (Jebel Irhoud, 315 ka) -> Out-of-Africa (~60 ka) -> Sahul (50 ka), Americas (23-21 ka), Art & aDNA Diversity",
      ruleRef := "GeologicRecord.out_of_africa_bottleneck_chain, siberia_beringia_americas_adna_chain, adna_hair_diversity_precedes_sagGigga, geo_conflicts_regional_exhaustiveness" }
  , { id := 12, stratum := "Obs -2", phase := .feralHuman, isHuman := false,
      requires := [.watchers], spawns := [], forbids := [],
      label := "[Watcher-Default Infra] Bruniquel Cave (176.5 ka: ~400 stalagmite rings 336 m deep; zero builder skeleton; persisting Watchers)",
      ruleRef := "GeologicRecord.kalambo_precedes_homo_sapiens" }
  , { id := 13, stratum := "Obs -2", phase := .feralHuman, isHuman := false,
      requires := [.watchers], spawns := [], forbids := [],
      label := "[Watcher-Default Infra] 19 of 21 Global Mines, Cisterns, Wells, Mounds & Canals (40 ka-3.1 ka BCE; incl. all 5 American sites; zero direct human proof)",
      ruleRef := "GeologicRecord.unattributed_infra_admits_watchers, americas_prehistoric_infra_no_direct_worker_proof" }
  , { id := 14, stratum := "Obs -2", phase := .feralHuman, isHuman := true,
      requires := [.feralHumans], spawns := [], forbids := [],
      label := "Direct Human Worker Proof (Paleolithic): Nazlet Khater 4 (31 ka BCE, NK2 miner)",
      ruleRef := "GeologicRecord.watcher_fallback_soundness" }
  -- Phase 2 Agriculture -> Eridu/Adapa -> Uruk/High Civilization -> Drunken Wager -> Flood -> Post-Flood Gilgamesh & Serpent
  , { id := 15, stratum := "Stratum 0", phase := .agrarianHuman, isHuman := true,
      requires := [.feralHumans], spawns := [.agrarianHumans, .breadAndBeer, .sheepAndWeaving], forbids := [],
      label := "Phase 2 Upgrade: Sheep (wool/weaving) & Grain (bread/beer) -> Civilized Temple Provisioning (non-sin-gated)",
      ruleRef := "SumerianStratum.sheep_and_grain_transition, HumanBaselines.enkidu_defeats_sin_gated_civilization" }
  , { id := 16, stratum := "Stratum 2", phase := .agrarianHuman, isHuman := true,
      requires := [.agrarianHumans, .divineCouncil], spawns := [], forbids := [],
      label := "Eridu (First Antediluvian City) & Adapa: Missed Immortality (Adapa obeys Enki; mortality not caused by disobedience)",
      ruleRef := "HumanBaselines.adapa_defeats_disobedience_only_mortality" }
  , { id := 17, stratum := "Stratum 0", phase := .highCivilization, isHuman := true,
      requires := [.agrarianHumans, .divineCouncil], spawns := [.civilizedHumans, .kingshipAndCrafts], forbids := [],
      label := "High Civilization: Drunken Gift of the Me (Enki in Eridu -> Inanna -> Uruk; kingship & crafts; defeats illicit Watcher theft) + Territorial Allotment & Divided Tongues",
      ruleRef := "SumerianStratum.inanna_me_defeats_enoch_illicit_tech, enki_world_order_precedes_ugarit_and_deut, enmerkar_defeats_babel_tower" }
  , { id := 18, stratum := "Stratum 0 / Obs -1", phase := .highCivilization, isHuman := true,
      requires := [.divineCouncil, .humans, .breadAndBeer, .sheepAndWeaving, .kingshipAndCrafts],
      spawns := [], forbids := [],
      label := "Drunken Wager (Enki & Ninmah): 6 Impaired Humans + Umul -> Disability, Frailty & Senescence in Urban Society (no Fall; defeats Augustine)",
      ruleRef := "SumerianStratum.sumerian_prototyping_defeats_very_good, EarlyBronzeStrata.siduri_defeats_fall_caused_mortality, HumanBaselines.stratum0_defeats_augustine_original_sin" }
  , { id := 19, stratum := "Obs -2", phase := .highCivilization, isHuman := true,
      requires := [.civilizedHumans], spawns := [], forbids := [],
      label := "Direct Human Worker Proof (Hydraulic State): Scorpion Macehead Canal (3.1 ka BCE)",
      ruleRef := "GeologicRecord.watcher_fallback_soundness" }
  , { id := 20, stratum := "Stratum 1", phase := .floodCrisis, isHuman := true,
      requires := [.humans, .civilizedHumans], spawns := [], forbids := [],
      label := "Uncapped Self-Replication (senescence alone fails to cap growth) -> Overpopulation Clamor (rigmu)",
      ruleRef := "EarlyBronzeStrata.perpetual_upkeep_without_cap_triggers_crisis, HumanBaselines.senescence_alone_fails_to_cap_growth, atrahasis_overpop_defeats_enoch_watcher_flood" }
  , { id := 21, stratum := "Stratum 1", phase := .floodCrisis, isHuman := true,
      requires := [.divineCouncil, .civilizedHumans], spawns := [], forbids := [],
      label := "Three Sabotaged 1,200-yr Culls (Namtar, Adad, Sea Blockade) -> Assembly Flood Oath (collective complicity)",
      ruleRef := "EarlyBronzeStrata.three_sabotaged_culls_force_flood_oath, atrahasis_complicity_defeats_gilgamesh_coverup" }
  , { id := 22, stratum := "Stratum 0-1", phase := .floodCrisis, isHuman := true,
      requires := [.divineCouncil, .civilizedHumans], spawns := [], forbids := [],
      label := "Split Agency (Enki != Enlil) -> Reed-Wall Warning (Ziusudra) -> Round Coracle -> 7-Day Storm & Divine Hunger (Two-Workforce Crisis)",
      ruleRef := "EarlyBronzeStrata.split_agency_defeats_merged_agency, arkTablet_defeats_genesis_shape, prehuman_watchers_survive_by_working" }
  , { id := 23, stratum := "Stratum 0-1", phase := .postFloodEquilib, isHuman := true,
      requires := [.divineCouncil, .civilizedHumans], spawns := [.ziusudraInDilmun], forbids := [],
      label := "Neither God Punished -> Unique Stable Equilibrium: Permanent Fertility Caps + Lifespan Decay + Ziusudra Quarantined in Dilmun + Delegated Kingship/Law",
      ruleRef := "EarlyBronzeStrata.neither_god_formally_punished, two_workforce_unique_stable_equilibrium, HumanBaselines.stability_requires_fertility_cap_beyond_oxidation, dilmunVsEarthWorld_verified" }
  , { id := 24, stratum := "Stratum 0-2", phase := .postFloodEquilib, isHuman := true,
      requires := [.civilizedHumans, .divineCouncil, .ziusudraInDilmun], spawns := [.hybrids], forbids := [],
      label := "Post-Flood Hybrids: 2/3-Divine Gilgamesh (First Dynasty of Uruk; outbred dilution <1 bp in 33+ gens; mortal -> Kur; defeats Enochic demonization)",
      ruleRef := "EarlyBronzeStrata.gilgamesh_defeats_enoch_demonized_nephilim, GeologicRecord.outbreeding_33_gens_sub_single_bp" }
  , { id := 25, stratum := "Stratum 2", phase := .postFloodEquilib, isHuman := true,
      requires := [.hybrids, .ziusudraInDilmun], spawns := [.serpentPlantThief], forbids := [],
      label := "Post-Flood Serpent & Plant of Youth (Gilgamesh XI: serpent steals rejuvenation plant after Flood; separate from Dilmun rib/Ninti)",
      ruleRef := "MesopotamianParallels.gilgamesh_and_eden_shared_serpent_plant" }
  ]

/-- Primary spanning-tree edges rendered by `printTree` (every non-root edge is verified
    derived by `precedes corpusFacts` in `every_tree_edge_derived_by_prolog`). -/
def edges : List DepEdge :=
  [ { parent := 0,  child := 1,  kind := .rootEntry }
  , { parent := 1,  child := 2,  kind := .physicalPrecondition }
  -- Pre-Human Cosmos, Dilmun Plant/Rib (no serpent), & Watchers' Earth Labor (Stratum 0 / Obs -1)
  , { parent := 0,  child := 3,  kind := .rootEntry }
  , { parent := 3,  child := 4,  kind := .physicalPrecondition }
  , { parent := 3,  child := 5,  kind := .preHumanToLabor }
  , { parent := 5,  child := 6,  kind := .laborToWatcherInfra }
  -- Labor Breaking Point -> Human Creation = Phase 1 Helpless Feral Rollout
  , { parent := 5,  child := 7,  kind := .laborToBreakingPoint }
  , { parent := 7,  child := 8,  kind := .crisisToHumanCreation }
  -- Feral-Era Observed Hominids & Radiometrically Interleaved Persisting-Watcher / Human Sites (Obs -2)
  , { parent := 8,  child := 9,  kind := .creationToPostCreation }
  , { parent := 9,  child := 10, kind := .laborToWatcherInfra }
  , { parent := 10, child := 11, kind := .biologicalLineage }
  , { parent := 11, child := 12, kind := .laborToWatcherInfra }
  , { parent := 12, child := 13, kind := .laborToWatcherInfra }
  , { parent := 11, child := 14, kind := .creationToPostCreation }
  -- Phase 2 Agriculture -> Eridu/Adapa -> Uruk/High Civilization -> Drunken Wager -> Flood -> Post-Flood Gilgamesh & Serpent
  , { parent := 8,  child := 15, kind := .culturalUpgrade }
  , { parent := 15, child := 16, kind := .culturalUpgrade }
  , { parent := 16, child := 17, kind := .culturalUpgrade }
  , { parent := 17, child := 18, kind := .culturalUpgrade }
  , { parent := 17, child := 19, kind := .culturalUpgrade }
  , { parent := 17, child := 20, kind := .demographicCrisis }
  , { parent := 20, child := 21, kind := .demographicCrisis }
  , { parent := 21, child := 22, kind := .demographicCrisis }
  , { parent := 22, child := 23, kind := .demographicCrisis }
  , { parent := 23, child := 24, kind := .culturalUpgrade }
  , { parent := 24, child := 25, kind := .demographicCrisis }
  ]

/-- Explicit cross-branch multi-parent concrete dependencies (every edge also verified
    derived by `precedes corpusFacts` in `every_tree_edge_derived_by_prolog`). -/
def crossBranchDeps : List DepEdge :=
  [ { parent := 1,  child := 5,  kind := .physicalPrecondition }   -- Earth & water -> Watchers dig Earth canals
  , { parent := 2,  child := 8,  kind := .physicalPrecondition }   -- Oxidizing atmosphere -> aerobic human creation
  , { parent := 5,  child := 10, kind := .laborToWatcherInfra }    -- Persisting Watchers -> Kalambo Falls (476 ka)
  , { parent := 5,  child := 12, kind := .laborToWatcherInfra }    -- Persisting Watchers -> Bruniquel Cave (176.5 ka)
  , { parent := 5,  child := 13, kind := .laborToWatcherInfra }    -- Persisting Watchers -> 19/21 global sites
  , { parent := 8,  child := 20, kind := .demographicCrisis }      -- Day-1 uncapped fertility -> overpopulation clamor
  ]

def allDeps : List DepEdge := edges ++ crossBranchDeps

def findNode (id : Nat) : Option DepNode :=
  nodes.find? (fun n => n.id == id)

def phaseOf (id : Nat) : Nat :=
  match findNode id with
  | some n => phaseRank n.phase
  | none   => 999

/-- Direct parents of node `id` in `allDeps`. -/
def parentsOf (id : Nat) : List Nat :=
  (allDeps.filter (fun e => e.child == id)).map (·.parent)

/-- Deduplicated strict ancestors of a frontier in `allDeps` (bounded fuel for kernel reduction). -/
def strictAncestorsFuel : Nat → List Nat → List Nat → List Nat
  | 0, _, acc => acc
  | _ + 1, [], acc => acc
  | fuel + 1, frontier, acc =>
    let nextParents := (frontier.flatMap parentsOf).filter (fun p => !acc.contains p)
    let dedup := nextParents.eraseDups
    strictAncestorsFuel fuel dedup (acc ++ dedup)

def strictAncestors (id : Nat) : List Nat :=
  strictAncestorsFuel nodes.length [id] []

/-- All first-class actors spawned by strict ancestors of node `id`. -/
def availableBefore (id : Nat) : List Actor :=
  ((strictAncestors id).flatMap (fun anc =>
    match findNode anc with
    | some n => n.spawns
    | none   => [])).eraseDups

/-- **Acyclicity & Topological Soundness:** every edge in the full dependency DAG (`edges` +
    `crossBranchDeps`) strictly respects topological rank (`parent < child`) and connects valid
    node IDs in `nodes`. -/
theorem dependency_tree_acyclic :
    (∀ e ∈ allDeps, e.parent < e.child) ∧
    (∀ e ∈ allDeps, (nodes.any (fun n => n.id == e.parent)) = true ∧
                    (nodes.any (fun n => n.id == e.child)) = true) := by
  decide

/-- **First-Class Actor Availability (`requires`):** every actor required by any node in `nodes`
    is guaranteed to have been spawned by a strict ancestor in `allDeps`.
    - Placing any human/hominid node before `Human Creation` fails to compile.
    - Placing Watcher-default infra before `Watchers` fails to compile.
    - Placing `Gilgamesh XI`'s serpent before `Ziusudra` is quarantined post-Flood fails to compile. -/
theorem actors_spawned_before_required :
    ∀ n ∈ nodes, ∀ a ∈ n.requires, a ∈ availableBefore n.id := by
  decide

/-- **First-Class Actor Exclusion (`forbids`):** no actor forbidden at any node has been spawned
    by any strict ancestor (nor at the node itself).
    - Pre-human Dilmun 8-plants/Ninti (`id = 4`) cannot occur after humans or after the serpent. -/
theorem no_forbidden_actors_present :
    ∀ n ∈ nodes, ∀ a ∈ n.forbids,
      a ∉ availableBefore n.id ∧ a ∉ n.spawns := by
  decide

/-- **Anti-Conflation Theorem (Dilmun Plant/Rib vs. Gilgamesh XI Serpent):**
    No node in the dependency graph can simultaneously satisfy `Dilmun 8-Plants & Rib/Ninti`'s
    pre-human constraint (`.humans ∉ availableBefore id`) and `Post-Flood Serpent`'s precondition
    (`.ziusudraInDilmun ∈ availableBefore id`), because every node where `.ziusudraInDilmun` is
    available already has `.humans` present. Later conflation (Genesis 2–3) is structurally
    impossible in the Stratum 0–2 actor graph. -/
theorem plant_rib_and_serpent_cannot_conflate :
    ∀ n ∈ nodes,
      .ziusudraInDilmun ∈ availableBefore n.id → .humans ∈ availableBefore n.id := by
  decide

/-- **No Actor Prior to First Spawn (Serpents Absent Before First Mention):**
    The serpent actor (`.serpentPlantThief`) is absent from `availableBefore` and `spawns`
    at every single node prior to its first mention in *Gilgamesh* XI (`id = 25`). -/
theorem serpent_absent_prior_to_first_mention :
    ∀ n ∈ nodes, n.id < 25 →
      .serpentPlantThief ∉ availableBefore n.id ∧ .serpentPlantThief ∉ n.spawns := by
  decide

/-- **Gilgamesh Is Post-Flood:**
    2/3-divine Gilgamesh (`id = 24`, First Dynasty of Uruk) requires `.ziusudraInDilmun`
    and `.hybrids` is absent at every node prior to `id = 24`. -/
theorem gilgamesh_is_post_flood :
    .ziusudraInDilmun ∈ availableBefore 24 ∧
    (∀ n ∈ nodes, n.id < 24 → .hybrids ∉ availableBefore n.id ∧ .hybrids ∉ n.spawns) := by
  decide

/-- **Semantic Phase Monotonicity:** every edge in the full dependency DAG respects `WorldPhase`
    ordering (`phaseOf parent ≤ phaseOf child`). Any attempt to place a post-creation human
    observation upstream of Stratum 0's pre-human epoch fails to compile. -/
theorem dependency_respects_phase :
    ∀ e ∈ allDeps, phaseOf e.parent ≤ phaseOf e.child := by
  decide

/-- **All Humans Strictly Follow Watchers:**
    Every human/hominid node in `nodes` (`isHuman = true`, including `African Homo` 2.8 Ma,
    `Archaic Eurasians` 600 ka, `Homo sapiens` 315 ka, and all post-creation nodes) has strictly
    higher `WorldPhase` than `watcherEarthLabor` (`id = 5`) and `laborBreakingPoint` (`id = 7`). -/
theorem all_humans_after_watchers :
    ∀ n ∈ nodes, n.isHuman = true →
      phaseOf 5 < phaseRank n.phase ∧ phaseOf 7 < phaseRank n.phase := by
  decide

/-- **Stratum 0 Pre-Human Epoch Precedes Stratum -2 Watcher Infra & Human Observations:**
    1. Stratum 0's `watcherEarthLabor` (`id = 5`) directly precedes Obs -2's Watcher-default
       principle (`id = 6`) and persisting-Watcher sites (`10` Kalambo, `12` Bruniquel, `13` 19/21 sites).
    2. Stratum 0's pre-human nodes (`5, 7`) have strictly earlier `WorldPhase` than ALL Obs -2
       human/hominid observations (`9` deep-time hominids, `11` *H. sapiens*, `14` NK2, `19` Scorpion).
    3. Pre-human Dilmun 8-plants/rib (`id = 4`) is strictly separated from the post-Flood
       Gilgamesh XI serpent (`id = 25`). -/
theorem stratum0_prehuman_precedes_stratumNeg2 :
    (edges.any (fun e => e.parent == 5 && e.child == 6)) = true ∧
    phaseOf 5 < phaseOf 9 ∧
    phaseOf 5 < phaseOf 11 ∧
    phaseOf 5 < phaseOf 14 ∧
    phaseOf 5 < phaseOf 19 ∧
    phaseOf 7 < phaseOf 9 ∧
    phaseOf 4 < phaseOf 25 := by
  decide

/-! ### 26.1 Automated Corpus-Fact Verifier (`ValidOrder`)

Separates **atomic primary-source facts** (`corpusFacts`) from any proposed tree or timeline
(`rank : Event → Nat`). Exhaustive scene-entity extraction (`breadAndBeer`, `sheepAndWeaving`,
`kingshipAndCrafts`) ensures Prolog automatically places every event without manual patching. -/

inductive Event
  | earthAndWater
  | greatOxidation
  | preHumanCosmos
  | dilmunPlantsRib
  | watchersBearEarthLabor
  | watcherFossilSilence
  | laborBreakingPoint
  | humanCreationFeral
  | deepTimeHominids
  | kalamboFalls
  | homoSapiens
  | bruniquelCave
  | globalUnattributedInfra
  | nazletKhater
  | phase2Agriculture
  | adapaMissedImmortality
  | highCivilization
  | drunkenWager
  | scorpionMacehead
  | overpopulationClamor
  | threeSabotagedCulls
  | flood
  | postFloodEquilibrium
  | gilgamesh
  | serpentStealsPlant
  deriving Repr, DecidableEq

def Event.toNodeId : Event → Nat
  | .earthAndWater          => 1
  | .greatOxidation         => 2
  | .preHumanCosmos         => 3
  | .dilmunPlantsRib        => 4
  | .watchersBearEarthLabor => 5
  | .watcherFossilSilence   => 6
  | .laborBreakingPoint     => 7
  | .humanCreationFeral     => 8
  | .deepTimeHominids       => 9
  | .kalamboFalls           => 10
  | .homoSapiens            => 11
  | .bruniquelCave          => 12
  | .globalUnattributedInfra => 13
  | .nazletKhater           => 14
  | .phase2Agriculture      => 15
  | .adapaMissedImmortality => 16
  | .highCivilization       => 17
  | .drunkenWager           => 18
  | .scorpionMacehead       => 19
  | .overpopulationClamor   => 20
  | .threeSabotagedCulls    => 21
  | .flood                  => 22
  | .postFloodEquilibrium   => 23
  | .gilgamesh              => 24
  | .serpentStealsPlant     => 25

def Event.ofNodeId : Nat → Option Event
  | 1  => some .earthAndWater
  | 2  => some .greatOxidation
  | 3  => some .preHumanCosmos
  | 4  => some .dilmunPlantsRib
  | 5  => some .watchersBearEarthLabor
  | 6  => some .watcherFossilSilence
  | 7  => some .laborBreakingPoint
  | 8  => some .humanCreationFeral
  | 9  => some .deepTimeHominids
  | 10 => some .kalamboFalls
  | 11 => some .homoSapiens
  | 12 => some .bruniquelCave
  | 13 => some .globalUnattributedInfra
  | 14 => some .nazletKhater
  | 15 => some .phase2Agriculture
  | 16 => some .adapaMissedImmortality
  | 17 => some .highCivilization
  | 18 => some .drunkenWager
  | 19 => some .scorpionMacehead
  | 20 => some .overpopulationClamor
  | 21 => some .threeSabotagedCulls
  | 22 => some .flood
  | 23 => some .postFloodEquilibrium
  | 24 => some .gilgamesh
  | 25 => some .serpentStealsPlant
  | _  => none

/-- Atomic, source-tagged facts extracted directly from primary texts and physical observations. -/
inductive CorpusFact
  | spawns       (src : TextualPrecedence.Source) (ev : Event) (a : Actor)
  | participates (src : TextualPrecedence.Source) (ev : Event) (a : Actor)
  | forbids      (src : TextualPrecedence.Source) (ev : Event) (a : Actor)
  | occursBefore (src : TextualPrecedence.Source) (e1 e2 : Event)
  deriving Repr, DecidableEq

/-- Flat, auditable corpus fact table with exhaustive scene-entity extraction. -/
def corpusFacts : List CorpusFact :=
  -- Physical floor (Obs -2)
  [ .spawns .geologicRecord .earthAndWater .earthWater
  , .occursBefore .geologicRecord .earthAndWater .greatOxidation
  , .spawns .geologicRecord .greatOxidation .oxidizingAtmosphere
  -- Pre-human cosmos & Dilmun 8-plants/rib (Stratum 0 / Obs -1)
  , .spawns .enkiAndNinmah .preHumanCosmos .divineCouncil
  , .forbids .enkiAndNinmah .preHumanCosmos .humans
  , .participates .enkiAndNinhursag .dilmunPlantsRib .divineCouncil
  , .spawns .enkiAndNinhursag .dilmunPlantsRib .dilmunPlantsAndNinti
  , .forbids .enkiAndNinhursag .dilmunPlantsRib .humans
  , .forbids .enkiAndNinhursag .dilmunPlantsRib .serpentPlantThief
  -- Watchers bear Earth labor (pre-human start; persisting afterward)
  , .participates .enkiAndNinmah .watchersBearEarthLabor .earthWater
  , .participates .enkiAndNinmah .watchersBearEarthLabor .divineCouncil
  , .spawns .enkiAndNinmah .watchersBearEarthLabor .watchers
  , .forbids .enkiAndNinmah .watchersBearEarthLabor .humans
  , .participates .geologicRecord .watcherFossilSilence .watchers
  -- Labor breaking point -> Human Creation = Phase 1 Helpless Feral Rollout (Stratum 0)
  , .occursBefore .enkiAndNinmah .watchersBearEarthLabor .laborBreakingPoint
  , .forbids .enkiAndNinmah .laborBreakingPoint .humans
  , .occursBefore .enkiAndNinmah .laborBreakingPoint .humanCreationFeral
  , .participates .geologicRecord .humanCreationFeral .oxidizingAtmosphere
  , .spawns .enkiAndNinmah .humanCreationFeral .humans
  , .spawns .sheepAndGrain .humanCreationFeral .feralHumans
  , .forbids .sheepAndGrain .humanCreationFeral .breadAndBeer
  , .forbids .sheepAndGrain .humanCreationFeral .sheepAndWeaving
  , .forbids .sheepAndGrain .humanCreationFeral .kingshipAndCrafts
  -- Feral-phase observed hominids & radiometrically interleaved persisting-Watcher sites (Obs -2)
  , .participates .geologicRecord .deepTimeHominids .feralHumans
  , .occursBefore .geologicRecord .deepTimeHominids .kalamboFalls          -- 600 ka -> 476 ka
  , .participates .geologicRecord .kalamboFalls .watchers
  , .occursBefore .geologicRecord .kalamboFalls .homoSapiens               -- 476 ka -> 315 ka
  , .participates .geologicRecord .homoSapiens .feralHumans
  , .occursBefore .geologicRecord .homoSapiens .bruniquelCave              -- 315 ka -> 176.5 ka
  , .participates .geologicRecord .bruniquelCave .watchers
  , .occursBefore .geologicRecord .bruniquelCave .globalUnattributedInfra  -- 176.5 ka -> 40 ka-3.1 ka BCE
  , .participates .geologicRecord .globalUnattributedInfra .watchers
  , .occursBefore .geologicRecord .homoSapiens .nazletKhater               -- 315 ka -> 31 ka BCE
  , .participates .geologicRecord .nazletKhater .feralHumans
  -- Phase 2 agriculture -> Eridu (first city / Adapa) -> Uruk (Gift of the Me) -> Drunken Wager
  , .occursBefore .sheepAndGrain .humanCreationFeral .phase2Agriculture
  , .participates .sheepAndGrain .phase2Agriculture .feralHumans
  , .spawns .sheepAndGrain .phase2Agriculture .agrarianHumans
  , .spawns .sheepAndGrain .phase2Agriculture .breadAndBeer
  , .spawns .sheepAndGrain .phase2Agriculture .sheepAndWeaving
  , .occursBefore .eriduGenesis .phase2Agriculture .adapaMissedImmortality
  , .participates .adapa .adapaMissedImmortality .agrarianHumans
  , .participates .adapa .adapaMissedImmortality .divineCouncil
  , .occursBefore .inannaAndEnki .adapaMissedImmortality .highCivilization -- Eridu precedes transfer of me to Uruk
  , .spawns .inannaAndEnki .highCivilization .civilizedHumans
  , .spawns .inannaAndEnki .highCivilization .kingshipAndCrafts
  -- Drunken Wager (Enki & Ninmah): explicitly participates in bread/beer, weaving, & kingship!
  , .participates .enkiAndNinmah .drunkenWager .divineCouncil
  , .participates .enkiAndNinmah .drunkenWager .humans
  , .participates .enkiAndNinmah .drunkenWager .breadAndBeer
  , .participates .enkiAndNinmah .drunkenWager .sheepAndWeaving
  , .participates .enkiAndNinmah .drunkenWager .kingshipAndCrafts
  -- Hydraulic state -> Flood -> Equilibrium -> Post-Flood Gilgamesh & Serpent
  , .participates .geologicRecord .scorpionMacehead .civilizedHumans
  , .occursBefore .atrahasis .highCivilization .overpopulationClamor
  , .occursBefore .atrahasis .overpopulationClamor .threeSabotagedCulls
  , .occursBefore .atrahasis .threeSabotagedCulls .flood
  , .occursBefore .eriduGenesis .flood .postFloodEquilibrium
  , .spawns .eriduGenesis .postFloodEquilibrium .ziusudraInDilmun
  , .occursBefore .sumerianKingList .flood .gilgamesh
  , .occursBefore .gilgameshSB .postFloodEquilibrium .gilgamesh
  , .participates .gilgameshSB .gilgamesh .ziusudraInDilmun
  , .participates .gilgameshOB .gilgamesh .civilizedHumans
  , .spawns .gilgameshOB .gilgamesh .hybrids
  , .occursBefore .gilgameshSB .gilgamesh .serpentStealsPlant
  , .participates .gilgameshSB .serpentStealsPlant .hybrids
  , .participates .gilgameshSB .serpentStealsPlant .ziusudraInDilmun
  , .spawns .gilgameshSB .serpentStealsPlant .serpentPlantThief
  ]

/-- Universal validity specification: a timeline `rank : Event → Nat` is valid for `facts` iff
    1. Every `occursBefore` fact is strictly respected (`rank e1 < rank e2`).
    2. Every `participates` fact has its actor spawned at or before the event (`rank s ≤ rank e`).
    3. Every `forbids` fact occurs strictly before any spawn of the forbidden actor (`rank e < rank s`). -/
def ValidOrder (facts : List CorpusFact) (rank : Event → Nat) : Prop :=
  (∀ src e1 e2, CorpusFact.occursBefore src e1 e2 ∈ facts → rank e1 < rank e2) ∧
  (∀ src e a, CorpusFact.participates src e a ∈ facts →
    ∃ src' s, CorpusFact.spawns src' s a ∈ facts ∧ rank s ≤ rank e) ∧
  (∀ src e a, CorpusFact.forbids src e a ∈ facts →
    ∀ src' s, CorpusFact.spawns src' s a ∈ facts → rank e < rank s)

/-- Kernel-decided unique-spawn property for `.feralHumans` (robust to adding facts). -/
private def isValidFeralSpawn : CorpusFact → Bool
  | .spawns _ s .feralHumans => s == .humanCreationFeral
  | _ => true

private theorem spawns_feralHumans_unique_all :
    ∀ f ∈ corpusFacts, isValidFeralSpawn f = true := by
  decide

private theorem spawns_feralHumans_unique (src : TextualPrecedence.Source) (s : Event)
    (h : CorpusFact.spawns src s .feralHumans ∈ corpusFacts) : s = .humanCreationFeral := by
  have hB := spawns_feralHumans_unique_all (.spawns src s .feralHumans) h
  simpa [isValidFeralSpawn] using hB

/-- **Automated Proof 1 (All Humans Strictly Follow Watchers in EVERY Valid Timeline):**
    For *every* `rank` satisfying `ValidOrder corpusFacts rank`, Watchers' Earth labor
    strictly precedes Human Creation (Phase 1 Feral), Deep-Time Hominids (`African Homo`),
    Kalambo Falls (476 ka), and *Homo sapiens* (315 ka). -/
theorem forced_watchers_before_all_humans (rank : Event → Nat)
    (hV : ValidOrder corpusFacts rank) :
    rank .watchersBearEarthLabor < rank .humanCreationFeral ∧
    rank .watchersBearEarthLabor < rank .deepTimeHominids ∧
    rank .deepTimeHominids < rank .kalamboFalls ∧
    rank .kalamboFalls < rank .homoSapiens := by
  have hW_H : rank .watchersBearEarthLabor < rank .humanCreationFeral :=
    hV.2.2 .enkiAndNinmah .watchersBearEarthLabor .humans (by decide) .enkiAndNinmah .humanCreationFeral (by decide)
  have ⟨srcF, sF, hSpF, hLeF⟩ :=
    hV.2.1 .geologicRecord .deepTimeHominids .feralHumans (by decide)
  have hEqF : sF = .humanCreationFeral := spawns_feralHumans_unique srcF sF hSpF
  subst hEqF
  have hDT_K : rank .deepTimeHominids < rank .kalamboFalls :=
    hV.1 .geologicRecord .deepTimeHominids .kalamboFalls (by decide)
  have hK_HS : rank .kalamboFalls < rank .homoSapiens :=
    hV.1 .geologicRecord .kalamboFalls .homoSapiens (by decide)
  omega

/-- **Automated Proof 2 (Gilgamesh & Serpent Strictly Post-Flood in EVERY Valid Timeline):**
    For *every* `rank` satisfying `ValidOrder corpusFacts rank`, both Gilgamesh and the
    *Gilgamesh* XI serpent strictly follow the Flood and strictly follow pre-human Dilmun's
    8-plants/rib episode (proving Genesis 2–3's conflation has no valid timeline). -/
theorem forced_gilgamesh_and_serpent_post_flood_and_separate (rank : Event → Nat)
    (hV : ValidOrder corpusFacts rank) :
    rank .flood < rank .gilgamesh ∧
    rank .gilgamesh < rank .serpentStealsPlant ∧
    rank .dilmunPlantsRib < rank .serpentStealsPlant ∧
    rank .dilmunPlantsRib ≠ rank .serpentStealsPlant := by
  have hF_G : rank .flood < rank .gilgamesh :=
    hV.1 .sumerianKingList .flood .gilgamesh (by decide)
  have hG_S : rank .gilgamesh < rank .serpentStealsPlant :=
    hV.1 .gilgameshSB .gilgamesh .serpentStealsPlant (by decide)
  have hD_S : rank .dilmunPlantsRib < rank .serpentStealsPlant :=
    hV.2.2 .enkiAndNinhursag .dilmunPlantsRib .serpentPlantThief (by decide)
      .gilgameshSB .serpentStealsPlant (by decide)
  omega

/-- Kernel-decidable checker verifying a concrete `rank` against every fact in `facts`. -/
def checkValidOrder (facts : List CorpusFact) (rank : Event → Nat) : Bool :=
  facts.all fun f =>
    match f with
    | .occursBefore _ e1 e2 => rank e1 < rank e2
    | .participates _ e a =>
      facts.any fun g =>
        match g with
        | .spawns _ s a' => a == a' && rank s ≤ rank e
        | _ => false
    | .forbids _ e a =>
      facts.all fun g =>
        match g with
        | .spawns _ s a' => !(a == a') || rank e < rank s
        | _ => true
    | .spawns _ _ _ => true

/-- **Automated Tree Audit (Facts ⇒ Tree):** our printed `DependencyTree` (`Event.toNodeId`)
    satisfies every single atomic fact in `corpusFacts`. -/
theorem tree_satisfies_all_corpus_facts :
    checkValidOrder corpusFacts Event.toNodeId = true := by
  decide

/-! ### 26.2 Prolog/Datalog Fixpoint Inference Engine (`precedes`)

Derives the full transitive dependency relation **purely from `corpusFacts`** via three
Horn-clause rules + fixpoint transitive closure—zero hand-typed phases or manual edges:
1. `occursBefore(_, e1, e2)`                    ⊢ `precedes(e1, e2)`
2. `spawns(_, s, a) ∧ participates(_, e, a)`    ⊢ `precedes(s, e)`  (for `s ≠ e`)
3. `forbids(_, e, a) ∧ spawns(_, s, a)`         ⊢ `precedes(e, s)`
4. `precedes(e1, e2) ∧ precedes(e2, e3)`        ⊢ `precedes(e1, e3)`

Any contradiction or conflation automatically derives a cycle `precedes(e, e)`. -/

def allEvents : List Event :=
  [ .earthAndWater, .greatOxidation, .preHumanCosmos, .dilmunPlantsRib
  , .watchersBearEarthLabor, .watcherFossilSilence, .laborBreakingPoint
  , .humanCreationFeral, .deepTimeHominids, .kalamboFalls, .homoSapiens
  , .bruniquelCave, .globalUnattributedInfra, .nazletKhater, .phase2Agriculture
  , .adapaMissedImmortality, .highCivilization, .drunkenWager, .scorpionMacehead
  , .overpopulationClamor, .threeSabotagedCulls, .flood, .postFloodEquilibrium
  , .gilgamesh, .serpentStealsPlant
  ]

/-- Direct Horn-clause dependency pairs derived from `facts`. -/
def directPrecedes (facts : List CorpusFact) : List (Event × Event) :=
  let r1 := facts.filterMap fun
    | .occursBefore _ e1 e2 => some (e1, e2)
    | _ => none
  let r2 := facts.flatMap fun
    | .spawns _ s a =>
      facts.filterMap fun
        | .participates _ e a' => if a == a' && s != e then some (s, e) else none
        | _ => none
    | _ => []
  let r3 := facts.flatMap fun
    | .forbids _ e a =>
      facts.filterMap fun
        | .spawns _ s a' => if a == a' then some (e, s) else none
        | _ => none
    | _ => []
  (r1 ++ r2 ++ r3).eraseDups

/-- Single-step reachability expansion from a starting event `src`. -/
def reachFuel (adj : List (Event × Event)) : Nat → List Event → List Event → List Event
  | 0, _, acc => acc
  | _ + 1, [], acc => acc
  | fuel + 1, frontier, acc =>
    let next := (frontier.flatMap fun u =>
      (adj.filter fun p => p.1 == u).map (·.2)).filter fun v => !acc.contains v
    let dedup := next.eraseDups
    reachFuel adj fuel dedup (acc ++ dedup)

/-- Prolog query `?- precedes(u, v).`: `true` iff `v` is reachable from `u` in `directPrecedes facts`. -/
def precedes (facts : List CorpusFact) (u v : Event) : Bool :=
  let adj := directPrecedes facts
  let first := (adj.filter fun p => p.1 == u).map (·.2) |>.eraseDups
  (reachFuel adj allEvents.length first first).contains v

/-- Prolog consistency check `?- consistent(facts).`: `true` iff NO event derives a self-cycle. -/
def isConsistent (facts : List CorpusFact) : Bool :=
  allEvents.all fun e => !(precedes facts e e)

/-- **Zero-Orphan Actor Audit:** every actor appearing in any `participates` fact in `corpusFacts`
    is explicitly spawned by at least one `spawns` fact. -/
def allParticipantsSpawned (facts : List CorpusFact) : Bool :=
  facts.all fun
    | .participates _ _ a => facts.any fun | .spawns _ _ a' => a == a' | _ => false
    | _ => true

theorem prolog_corpus_consistent :
    isConsistent corpusFacts = true ∧ allParticipantsSpawned corpusFacts = true := by
  decide

/-- Boolean check: every non-root edge `(u, v)` is derived by `precedes corpusFacts u v`. -/
def edgeDerivedByProlog (e : DepEdge) : Bool :=
  if e.parent == 0 then true
  else match Event.ofNodeId e.parent, Event.ofNodeId e.child with
       | some u, some v => precedes corpusFacts u v
       | _, _ => false

/-- **Strict Bidirectional Tree Audit (Tree ⇒ Prolog):**
    EVERY single non-root edge `(u, v)` in `allDeps` (`edges ++ crossBranchDeps`) MUST be
    derived by the Prolog inference engine `precedes corpusFacts u v = true`. -/
theorem every_tree_edge_derived_by_prolog :
    ∀ e ∈ allDeps, edgeDerivedByProlog e = true := by
  decide

/-- **Automated Prolog Queries (derived purely from Horn clauses):**
    - Watchers strictly precede all human/hominid events and persisting-Watcher sites.
    - Radiometric interleaving: `deepTimeHominids < kalamboFalls < homoSapiens < bruniquelCave`.
    - Exhaustive scene entities automatically force `humanCreationFeral < phase2Agriculture < highCivilization < drunkenWager`!
    - Eridu (`adapaMissedImmortality`) strictly precedes Uruk (`highCivilization`).
    - Flood strictly precedes Gilgamesh, which strictly precedes the *Gilgamesh* XI serpent. -/
theorem prolog_derived_orderings :
    precedes corpusFacts .watchersBearEarthLabor .deepTimeHominids = true ∧
    precedes corpusFacts .deepTimeHominids .kalamboFalls = true ∧
    precedes corpusFacts .kalamboFalls .homoSapiens = true ∧
    precedes corpusFacts .homoSapiens .bruniquelCave = true ∧
    precedes corpusFacts .humanCreationFeral .drunkenWager = true ∧
    precedes corpusFacts .phase2Agriculture .drunkenWager = true ∧
    precedes corpusFacts .highCivilization .drunkenWager = true ∧
    precedes corpusFacts .adapaMissedImmortality .highCivilization = true ∧
    precedes corpusFacts .flood .gilgamesh = true ∧
    precedes corpusFacts .gilgamesh .serpentStealsPlant = true ∧
    precedes corpusFacts .dilmunPlantsRib .serpentStealsPlant = true := by
  decide

/-- **Automated Bug-Catching Proofs (7 Regression Tests):**
    Injecting any of the 7 historical/structural errors immediately makes `isConsistent` return `false`:
    1. `deepTimeHominids` (`African Homo`) before `watchersBearEarthLabor` -> cycle!
    2. Claiming `kalamboFalls` (476 ka) is pre-human (`forbids .humans`) -> cycle!
    3. Claiming `bruniquelCave` (176.5 ka) is pre-human (`forbids .humans`) -> cycle!
    4. Putting `drunkenWager` (bread/beer/weaving/kingship) before `phase2Agriculture` -> cycle!
    5. Putting `highCivilization` (Uruk) before `adapaMissedImmortality` (Eridu) -> cycle!
    6. Putting `gilgamesh` before `flood` -> cycle!
    7. Putting `serpentStealsPlant` before `dilmunPlantsRib` (Eden conflation) -> cycle! -/
theorem prolog_catches_all_seven_bugs :
    isConsistent (.occursBefore .geologicRecord .deepTimeHominids .watchersBearEarthLabor :: corpusFacts) = false ∧
    isConsistent (.forbids .geologicRecord .kalamboFalls .humans :: corpusFacts) = false ∧
    isConsistent (.forbids .geologicRecord .bruniquelCave .humans :: corpusFacts) = false ∧
    isConsistent (.occursBefore .enkiAndNinmah .drunkenWager .phase2Agriculture :: corpusFacts) = false ∧
    isConsistent (.occursBefore .inannaAndEnki .highCivilization .adapaMissedImmortality :: corpusFacts) = false ∧
    isConsistent (.occursBefore .gilgameshOB .gilgamesh .flood :: corpusFacts) = false ∧
    isConsistent (.occursBefore .genesis .serpentStealsPlant .dilmunPlantsRib :: corpusFacts) = false := by
  decide

def childrenOf (id : Nat) : List Nat :=
  (edges.filter (fun e => e.parent == id)).map (·.child)

partial def renderSubtree (id : Nat) (prefixStr : String) (isLast : Bool) (isRoot : Bool) : IO Unit := do
  match findNode id with
  | none => pure ()
  | some n =>
    if isRoot then
      IO.println s!"{n.label}"
    else
      let branch := if isLast then "└─ " else "├─ "
      IO.println s!"{prefixStr}{branch}[{n.stratum}] {n.label}"
      let cont := if isLast then "   " else "│  "
      IO.println s!"{prefixStr}{cont}   ↳ {n.ruleRef}"
    let kids := childrenOf id
    let nextPrefix := if isRoot then "" else prefixStr ++ (if isLast then "   " else "│  ")
    let rec go : List Nat → IO Unit
      | [] => pure ()
      | [last] => renderSubtree last nextPrefix true false
      | k :: ks => do
        renderSubtree k nextPrefix false false
        go ks
    go kids

def printTree : IO Unit :=
  renderSubtree 0 "" true true

end DependencyTree

def main : IO Unit := DependencyTree.printTree
