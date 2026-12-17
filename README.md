# FloodWatchers

An attempt to trace an origin story back as far as the written record goes, from the
Hebrew Bible (Old Testament), the Dead Sea Scrolls, 1 Enoch and Jubilees down through
Greek, Ugaritic, Babylonian and finally Sumerian texts. The account covers creation,
Eden, the Watchers, the Nephilim and the Flood. It is written in [Lean 4](https://lean-lang.org/),
so every step is checked by a machine rather than argued in prose.

## The rule: earlier always wins

These traditions often disagree with each other. When two texts make conflicting claims,
this project settles it with one fixed rule:

> **The earlier text takes priority over the later one.**

Each source is assigned a *stratum* based on when it was composed or first attested:

| Stratum | Era | Examples |
|---|---|---|
| -1 | Geologic / Physical Record | Canyon Diablo `Pb-Pb` (4.54 Ga), Jack Hills zircon `U-Pb` (4.374 Ga), Jebel Irhoud (315 ka) — Earth precedes humans; agnostic on Watchers |
| 0 | Sumerian (~2100–1900 BCE) | *Enki and Ninmah*, *Enki and Ninhursag*, *Eridu Genesis*, *Sumerian King List*, *Enmerkar* |
| 1 | Old Babylonian (~1900–1600 BCE) | *Atrahasis*, the Ark Tablet, Old Babylonian *Gilgamesh* |
| 2 | Late Bronze Age (~1400–1100 BCE) | *Adapa*, Ugaritic texts, Standard Babylonian *Gilgamesh* XI |
| 3 | Early 1st millennium BCE | Apkallu texts, Hesiod |
| 4 | Biblical (Torah, Job, Psalms) | Genesis, Numbers, pre-Masoretic Deut 32:8 (4QDeut^j) |
| 5 | Hellenistic / Qumran | Aramaic 1 Enoch, Book of Giants, Jubilees, Daniel, Masoretic Deut 32:8 |
| 6 | 1st c. BCE – 2nd c. CE | Parables of Enoch, New Testament (Jude, 2 Peter), Pseudo-Apollodorus |

In Lean, a claim from an earlier stratum *defeats* a conflicting claim from a later one.
The file proves that this relation can never run both ways (`defeats_asymmetric`).

Two corollaries follow from the rule:

- **Redaction and censorship (*lectio difficilior*):** when a later text appears to smooth
  over or "clean up" an uncomfortable earlier reading, the earlier reading stands by default.
- **Baselines:** the earliest text that nothing contradicts becomes the baseline for that
  topic, such as the human condition or lifespans.

## What it is (and isn't)

These are formalizations of *claims about* the texts, not of the texts themselves. Each
interpretation is written as a set of premises, and Lean checks what follows from them.
That includes whether a set of readings is consistent at all, and which reading wins under
the precedence rule. The dating of each source is an input to the model. If you disagree
with a date or a reading, you can change the premise and see what changes in the conclusions.

## Contents

`FloodWatchers.lean` (~3,200 lines, 126 theorems) is organized into these sections:

1. **Chronology**: Genesis 5 and 11 ages (Masoretic vs. Septuagint), the Flood year, and Genesis 6:3
2. **Nephilim**: the Numbers 13:33 puzzle and the readings that resolve it
3. **Creation**: "Let us make man" (Gen 1:26) vs. "God created" (Gen 1:27)
4. **Realm and Boundary**: Eden's cherubim, Daniel's Watchers, and the fallen Watchers
5. **Origin of Sin**: Eden (Gen 3) vs. Azazel and the Watchers (1 Enoch)
6. **Flood and Spirits**: total destruction vs. post-Flood evil (1 Enoch 15, Jubilees 10)
7. **Forbidden Knowledge**: the Hermon oath, Watcher-taught arts, and Enoch's denied intercession
8. **Textual Precedence**: the stratum system and the "earlier outweighs later" rule
9. **Human Creation**: Genesis 1 vs. 2, dust and breath, the Tree of Life, and Qumran texts
10. **Greek Mythos**: Prometheus/Azazel, Pandora/Eve, and Deucalion/Noah
11. **Mesopotamian Parallels**: Apkallu/Watchers, Enmeduranki/Enoch, *Atrahasis*, and *Gilgamesh*
12. **Redaction and Censorship**: later texts cleaning up earlier logic
13. **Clay and Committee Blood**: the *Atrahasis* / *Enuma Elish* recipe for creating humans
14. **Sumerian Stratum**: the earliest layer (divine labor, Dilmun/Ninti, the "rib = life" pun)
15. **Early Bronze Strata**: the Ugaritic pantheon, *Gilgamesh*, and Finkel's Ark Tablet
16. **Human Baselines**: the rule that the earliest uncontradicted text sets the baseline
17. **Pre-Human Epoch**: the Stratum 0 world before humans existed

## Checking it

The file uses only Lean core (no Mathlib). With Lean 4 installed via
[elan](https://github.com/leanprover/elan):

```sh
./runLean
# or
lean FloodWatchers.lean
```


## Prior work

Tracing an earlier Mesopotamian origin narrative beneath later biblical texts—and analyzing myth or theology with formal methods—builds on a long line of previous authors:

### Assyriology and comparative reconstructions
- **George Smith** (*The Chaldean Account of Genesis*, 1876) — first translated *Gilgamesh* Tablet XI, establishing Mesopotamian antecedents to the Genesis Flood.
- **Hermann Gunkel** (*Schöpfung und Chaos in Urzeit und Endzeit*, 1895) — pioneered the history-of-religions approach connecting Babylonian creation myths (*Enuma Elish*) to biblical texts.
- **Samuel Noah Kramer** (*Sumerian Mythology*, 1944; *History Begins at Sumer*, 1956) — translated the core Stratum 0 Sumerian myths (*Enki and Ninmah*, *Enki and Ninhursag*, *Eridu Genesis*, *Enmerkar*, *Inanna and Enki*), highlighting the Sumerian `ti` ("rib" / "life") pun and speech-fragmentation parallel.
- **W. G. Lambert & A. R. Millard** (*Atra-ḫasīs: The Babylonian Story of the Flood*, 1969) — reconstructed the Old Babylonian creation-to-Flood sequence (divine labor crisis, clay mixed with *Wê-ila*, overpopulation, Enki's warning, Nintu's lapis-lazuli necklace, and post-Flood population caps).
- **Thorkild Jacobsen** (*The Treasures of Darkness*, 1976; *"The Eridu Genesis"*, 1981) — assembled the fragmentary Sumerian creation and Ziusudra Flood traditions into a continuous primeval history.
- **Lowell K. Handy** (*Among the Host of Heaven*, 1994) & **Mark S. Smith** (*The Origins of Biblical Monotheism*, 2001) — documented the four-tier Ugaritic divine household and its later collapse into two-tier monotheism.
- **Irving Finkel** (*The Ark Before Noah*, 2014) — published the Old Babylonian Ark Tablet (MS 3026), showing the earlier round reed-and-bitumen coracle (*quffa*) vessel.
- **Michael S. Heiser** (*The Unseen Realm*, 2015) — popularized the Divine Council reading across `4QDeut^j` (Deut 32:8), Psalm 82, and Second Temple Watcher traditions.

### Structural and formal-logic approaches
- **Vladimir Propp** (*Morphology of the Folktale*, 1928) & **Claude Lévi-Strauss** (*Structural Anthropology*, 1955) — treated mythic narratives as formal, relational systems of motifs and transformations.
- **Christoph Benzmüller & Bruno Woltzenlogel Paleo** (2013–2016) — formalized classical theological arguments (beginning with Kurt Gödel's ontological proof) in interactive theorem provers (Isabelle/HOL, Coq) to surface hidden premises and check consistency.

### Note on popular speculative reconstructions
- **Zecharia Sitchin** (*The 12th Planet*, 1976) and similar ancient-astronaut writers also tried to weave Sumerian myths into a single human-origin story, but mainstream Assyriologists reject those readings as mistranslations of cuneiform. This project relies strictly on peer-reviewed primary editions (ETCSL, Lambert & Millard, George, Finkel, KTU, Amarna EA 356, Qumran 4Q editions) and uses Lean 4 to keep every premise and deduction explicit.
