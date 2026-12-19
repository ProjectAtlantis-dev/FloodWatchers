# Human Origin Story

A rule-checked reconstruction of the earliest human origins narrative, traced from the Hebrew Bible, Dead Sea Scrolls, and 1 Enoch back through Greek, Ugaritic, Babylonian, and Sumerian artifacts. The story, its sources and the rules that check them live in a SQLite database, `solaris.db`, built from [db/seed.py](db/seed.py) and [db/schema.sql](db/schema.sql).

## What the Rule Set Does

1. **Builds a logically consistent human origins story from the earliest actual artifacts.** The earliest uncontradicted primary texts establish the baseline for each topic (creation, civilization, mortality, the Flood, and post-Flood terms).
2. **Witness ordering applies from Stratum 1 onward; prior to Stratum 0 we check logic & concrete dependency ordering.** Whenever a later redaction stratum (`stratum ≥ 1`) contradicts an earlier witness, the earlier witness strictly defeats it (view `v_rejected_claims`). Prior to Stratum 0 (the Stratum `-2` physical record, Stratum `-1` Old Kingdom Egypt, and the Stratum `0` baseline), witness-defeat ordering does **not** apply (view `v_claim_tiers` ranks Stratum `-1` and `0` as equals, and `v_rejected_claims` never rejects a claim from before Stratum `0`); those inputs are checked for logical consistency and ordered strictly by concrete causal dependencies (table `dependencies`, trigger `trg_dep_no_cycle_insert`, view `v_date_violations`), where dates only matter when they translate into a concrete dependency.
3. **Later contradictory artifacts are never trusted because of possible censorship and sanitization.** Later scribes and redactors routinely smooth over, censor, or sanitize uncomfortable earlier details—so any later claim that conflicts with an earlier witness is formally rejected and logged in [rejected.md](rejected.md).
4. **Written strata assume earlier prehistoric oral transmission.** A core assumption of this project is that whatever Stratum `-1` Egypt and Stratum `0` Sumer first wrote down about human origins (~2375–1900 BCE) was likely passed down orally from earlier prehistoric times—centuries or millennia after physical humanity (`315 ka`), canal irrigation (`~5700 BCE`), and Eridu/Uruk temple provisioning (`~3800 BCE`) were already underway. Because only surviving artifacts can be audited, texts are ranked by composition stratum while explicitly keeping prehistoric roots open. **The Sumerian account is therefore canon by default:** it is assumed to be the faithfully transmitted prehistoric story unless physical evidence actually contradicts it. Physical-record findings are tested for contradiction against the canon, not required to independently prove it. The Sumerian stories give no dates, so a dated find cannot contradict when something in them happened (`./askDb cleared`). A prehistoric site with no direct evidence of its builders is open to anyone who could have worked there by then: Watchers only before the first humans, and Watchers, humans or both afterwards. All 21 such sites in the database are later than the first humans (`./askDb "could_have_built(?Who, ?Site)"`).

## Order of the Story

Steps (`O31`), claims (`C12`) and sources (`S7`) have permanent numbers, kept in [db/keys.tsv](db/keys.tsv) and loaded into `solaris.db`. `./runDb` gives each new row the next free number; a number is never changed or used again. It is only a name and says nothing about order.

A step's place comes only from the `dependencies` table, which has one row per dependency, so a step may have many. A row points at another step or at a claim (`CLAIMS_NEEDED`). If a claim a step needs is rejected, the step leaves the story, and so does every step that needs it; `./askDb fallen` and the end of [rejected.md](rejected.md) list them. A link said to come from a text we hold must cite the quote that shows it, or be marked as our inference (`./askDb needs O35`). Each row says whether the step `needs` the other or only comes `after` it, and whether we know that from a source, from dates, or by our own inference. If nothing says which of two steps comes first, `./runDb` fails. Headings (`phases`) point to the step they start at. Ask `./askDb "before(?Earlier, humans)"`.

## Strata

A stratum belongs to a source, not to a step: it says how early the text is, which decides who wins when texts disagree. Each source is assigned a stratum by its composition / textual era (see [sources.md](sources.md) for full tablet and manuscript catalogs):

| Stratum | Era | Key Primary Artifacts |
|---|---|---|
| -2 | Geologic / Physical & Prehistoric Record | Canyon Diablo `Pb-Pb` (4.54 Ga), Jack Hills zircon (4.374 Ga), early African *Homo* (2.8 Ma), Jebel Irhoud (315 ka), Out-of-Africa / aDNA benchmarks, Kalambo Falls (476 ka wood joinery), Blombos / Sulawesi / Chauvet art, Bruniquel Cave (176.5 ka), 22 pre-literate digging/hydraulic/earthwork projects (Ngwenya, Nazlet Khater `NK2`, Quintana Roo (`La Mina` / `Camilo Mina` / `Monkey Dust`), San Ramón 15, Göbekli Tepe cisterns, Mylouthkia, Jericho, Kuk Swamp, Keweenaw, Choga Mami, Eridu canals, Zaña Valley, Budj Bim, Jawa, Watson Brake, Liangzhu, Scorpion Macehead), Eridu/Uruk platforms, Stonehenge — Earth & humanity precede writing; sites with no known builder are open to Watchers and humans alike |
| -1 | Old Kingdom Egypt (~2375–2184 BCE) | *Pyramid Texts* (Saqqara: Unas, Teti, Pepi I–II — `PT 217, 486, 527, 571, 600`) |
| 0 | Sumerian (~2100–1900 BCE) | *Enki and Ninmah*, *Enki and Ninhursag*, *Eridu Genesis*, *Sumerian King List*, *Enmerkar*, *Sheep and Grain*, *Inanna and Enki*, *Enlil and Ninlil*, *The Death of Gilgamesh* |
| 1 | Old Babylonian (~1900–1600 BCE) | *Atrahasis*, Old Babylonian Ark Tablet (`MS 3026`), Old Babylonian *Gilgamesh*, *Etana*, *Anzu*, *Code of Hammurabi* (`Sb 8`) |
| 2 | Late Bronze Age (~1400–1100 BCE) | *Adapa* (`EA 356`), Ugaritic Baal Cycle (`KTU 1.4 VI 46`), Standard Babylonian *Gilgamesh* |
| 3 | Early 1st Millennium BCE (~8th–7th c. BCE) | *Apkallu* texts (*Erra Epic*, *Bīt Mēseri*), Hesiod |
| 4 | Biblical (~9th–5th c. BCE) | Genesis, Numbers, pre-Masoretic Deut 32:8 (`4QDeut^j`), Job, Psalms |
| 5 | Hellenistic / Qumran (~3rd–1st c. BCE) | Aramaic *1 Enoch* (`4Q201–202`, `4Q204–212`), *Book of Giants*, *Jubilees*, Daniel, MT Deut 32:8 |
| 6 | 1st c. BCE – 2nd c. CE | *Parables of Enoch*, New Testament (Jude, 2 Peter), Pseudo-Apollodorus |
| 7–8 | Late Antiquity & Early Islam (4th–7th c. CE) | None in the project data. Augustine (*peccatum originale*, ~396–430 CE) and the Qur'an (54:13, ~610–632 CE) are used only as test fixtures in `db/test_claims.py`, to check that late contradictory claims are defeated |

## Repository Files

- [origins.md](origins.md) — The dependency tree. Generated from `solaris.db` by `./runDb`.
- [origins_plain.md](origins_plain.md) — Plain-English narrative, with the names that change under each heading. Generated from `solaris.db` by `./runDb`.
- [sources.md](sources.md) — Primary source catalog by stratum (museum sigla, Qumran manuscripts, and dating).
- [figures.md](figures.md) — Who's who: each figure under a fixed, role-based key, with the names it goes by in each source. Generated by `./runDb`; search it with `./askDb who <name>`.
- [rejected.md](rejected.md) — Later claims defeated by earlier artifacts, indexed by question and by source. Generated from `solaris.db` by `./runDb`; search it with `./askDb rejected <word>`. It ends with the evidence set aside by decision and why (`./askDb dropped`). To walk a text's motifs back to their earliest sources, use `./askDb trace <text>`.

## Scope

This project formalizes *claims about* peer-reviewed primary editions (ETCSL, Lambert & Millard, George, Finkel, KTU, Amarna, and Qumran 4Q editions) rather than the raw ancient texts themselves. Dating and textual readings are explicit entries in `db/seed.py` (`NODE_DATES`, `SOURCE_CLAIMS`, `PASSAGES`): change one and `./runDb` rechecks the rules and rebuilds the conclusions.

## Verification

The story, rejections and names live in `db/seed.py`. A step from the old texts says only what they say; what the model adds is kept in `NODE_INFERENCES` and told in the story without a label (`./askDb inferences` lists which parts are ours). For the Sumerian poems and *Atrahasis*, each statement cites the lines it rests on (`PASSAGES`): `./askDb text sheep_and_grain` shows them side by side, and `./askDb unsupported` lists what we say that the texts do not. Only short quotes are stored, because the modern translations are copyrighted; full copies go in `texts/`, which git ignores, and the build checks the quotes against them when they are there. Edit that, not the generated files, then run:

```sh
# reseed solaris.db, run the tests, and rebuild origins.md, origins_plain.md, rejected.md and figures.md
./runDb

# run the same checks without changing the generated files
./runDb --check
```
