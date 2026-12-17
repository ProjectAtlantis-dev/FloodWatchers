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

`FloodWatchers.lean` (~2,800 lines, 112 theorems) is organized into these sections:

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
