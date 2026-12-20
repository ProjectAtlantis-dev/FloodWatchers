# Human Origin Story

A rule-checked reconstruction of the earliest human origins narrative, traced from the New Testament, Dead Sea Scrolls, *1 Enoch*, and the Hebrew Bible back through Ugaritic, Babylonian, Egyptian, and Sumerian primary texts—and checked against the physical/geologic record.

**How it works in one paragraph:** All facts, causal dependencies, textual claims, motifs, and quotes live in [db/seed.py](db/seed.py), and all logic lives in SQLite views and triggers in [db/schema.sql](db/schema.sql). Earlier primary texts defeat later contradictory rewrites (`v_rejected_claims`), undated myths are ordered by explicit dependencies (`dependencies`), and classifications like `is_human`, `is_hybrid`, `is_flood_lethal`, and `could_have_built` are derived declaratively from the database—never hardcoded.

## Quick Start

Only **Python 3** (with built-in `sqlite3`) is required—no external packages to install.

```sh
# 1. Build solaris.db from db/seed.py + db/schema.sql, run all rule tests, and regenerate the markdown docs
./runDb

# 2. Verify constraints, tests, and doc sync without modifying files
./runDb --check

# 3. Inspect the dependency tree
./viewDb tree
```

### Query the Database (`./askDb`)

```sh
./askDb "is_hybrid(?Who)"              # who is a divine-human hybrid (gilgamesh, jesus)
./askDb "is_human(enki)"               # check agent lineage
./askDb "is_flood_lethal(watchers)"    # check Flood survivability
./askDb "created_by(?Who, beer)"       # check accepted earliest creator
./askDb "could_have_built(?Who, kalambo_falls)"
./askDb "before(?Earlier, humans)"     # walk causal ordering
./askDb who Ea                         # look up a figure across languages/strata
./askDb rejected flood                 # search defeated later claims
./askDb trace genesis                  # walk motifs back to their earliest sources
./askDb section 7                      # list the steps under a numbered heading
./askDb text dssEnoch                  # view statements beside their source quotes
./askDb                                # print all available queries
```

To edit the model, change [db/seed.py](db/seed.py) (not the generated `.md` files) and re-run `./runDb`.

## Why SQLite?

This project started in **Lean 4**, growing to ~5,000 lines of rules—but in practice it lacked real rigor and never caught any actual errors in the model. It was then rewritten in **Prolog** for declarative querying, and finally simplified into the current **SQLite dependency-tree database** ([db/schema.sql](db/schema.sql) + [db/seed.py](db/seed.py)), where foreign keys, triggers, recursive views, and automated rule tests ([db/test_claims.py](db/test_claims.py)) catch contradictions, ordering bugs, unbacked quotes, and missing dependencies on every `./runDb`.

## What the Rule Set Does

1. **Builds a logically consistent human origins story from the earliest actual artifacts.** The earliest uncontradicted primary texts establish the baseline for each topic (creation, civilization, mortality, the Flood, and post-Flood terms).
2. **The older text wins.** When a later text contradicts an earlier witness, the earlier one defeats it (view `v_rejected_claims`). That includes Early Dynastic Sumer (Stratum `-2`) over the Stratum `0` Sumerian texts. Old Kingdom Egypt (Stratum `-1`) is the exception: it grew up beside Sumer, so neither is a rewrite of the other and their disagreements stay undecided (view `v_claim_tiers`). The physical record (Strata `-5` to `-3`) is checked for logical consistency. Steps are ordered strictly by concrete causal dependencies (table `dependencies`, trigger `trg_dep_no_cycle_insert`, view `v_date_violations`), where dates only matter when they translate into a concrete dependency.
3. **Later contradictory artifacts are never trusted because of possible censorship and sanitization.** Later scribes and redactors routinely smooth over, censor, or sanitize uncomfortable earlier details—so any later claim that conflicts with an earlier witness is formally rejected and logged in [rejected.md](rejected.md). The one exception is a claim held undecided by decision (`HELD_CLAIMS` in [db/seed.py](db/seed.py), `./askDb undecided`): the earlier witness still stands in the story, but the later claim is left open, with the reason recorded. **Omission is not a conflict:** a claim is never rejected because another text leaves it out, whichever text is older. Two claims conflict only if both cannot be true. Claims cleared this way are in `COMPATIBLE_CLAIMS` (`./askDb cleared`).
4. **Written strata assume earlier prehistoric oral transmission.** A core assumption of this project is that whatever Stratum `-2` and `0` Sumer and Stratum `-1` Egypt first wrote down about human origins (~2600–1900 BCE) was likely passed down orally from earlier prehistoric times—centuries or millennia after physical humanity (`315 ka`), canal irrigation (`~5700 BCE`), and Eridu/Uruk temple provisioning (`~3800 BCE`) were already underway. Egypt and Sumer were the first to record the story, which does not mean it happened there. Because only surviving artifacts can be audited, texts are ranked by composition stratum while explicitly keeping prehistoric roots open. **The Sumerian account is therefore canon by default:** it is assumed to be the faithfully transmitted prehistoric story unless physical evidence actually contradicts it. Physical-record findings are tested for contradiction against the canon, not required to independently prove it. The Sumerian stories give no dates, so a dated find cannot contradict when something in them happened (`./askDb cleared`). A prehistoric site with no direct evidence of its builders is open to anyone who could have worked there by then: Watchers only before the first humans, and Watchers, humans or both afterwards. All 21 such sites in the database are later than the first humans (`./askDb "could_have_built(?Who, ?Site)"`).

## Order of the Story

Steps (`O31`), claims (`C12`) and sources (`S7`) have permanent numbers, kept in [db/keys.tsv](db/keys.tsv) and loaded into `solaris.db`. `./runDb` gives each new row the next free number; a number is never changed or used again. It is only a name and says nothing about order.

A step's place comes only from the `dependencies` table, which has one row per dependency, so a step may have many. A row points at another step or at a claim (`CLAIMS_NEEDED`). If a claim a step needs is rejected, the step leaves the story, and so does every step that needs it; `./askDb fallen` and the end of [rejected.md](rejected.md) list them. A step can also be set aside by decision and still kept whole in the database (`SET_ASIDE_STEPS`; `./askDb dropped`). A link said to come from a text we hold must cite the quote that shows it, or be marked as our inference (`./askDb needs O35`). Each row says whether the step `needs` the other or only comes `after` it, and whether we know that from a source, from dates, or by our own inference. If nothing says which of two steps comes first, `./runDb` fails. Headings (`phases`) point to the step they start at. Ask `./askDb "before(?Earlier, humans)"`.

## Strata

A stratum belongs to a source, not to a step: it says how early the text is, which decides who wins when texts disagree. Each source is assigned a stratum by its composition / textual era (see [sources.md](sources.md) for full tablet and manuscript catalogs):

| Stratum | Era | Key Primary Artifacts |
|---|---|---|
| -5 to -3 | Geologic / Physical & Prehistoric Record | Canyon Diablo `Pb-Pb` (4.54 Ga), Jack Hills zircon (4.374 Ga), early African *Homo* (2.8 Ma), Jebel Irhoud (315 ka), Out-of-Africa / aDNA benchmarks, Kalambo Falls (476 ka wood joinery), Blombos / Sulawesi / Chauvet art, Bruniquel Cave (176.5 ka), 22 pre-literate digging/hydraulic/earthwork projects (Ngwenya, Nazlet Khater `NK2`, Quintana Roo (`La Mina` / `Camilo Mina` / `Monkey Dust`), San Ramón 15, Göbekli Tepe cisterns, Mylouthkia, Jericho, Kuk Swamp, Keweenaw, Choga Mami, Eridu canals, Zaña Valley, Budj Bim, Jawa, Watson Brake, Liangzhu, Scorpion Macehead), Eridu/Uruk platforms, Stonehenge — Earth & humanity precede writing; sites with no known builder are open to Watchers and humans alike |
| -2 | Early Dynastic Sumer (~2600–2400 BCE) | *Ezinan's Seven Children* (Abu Salabikh), *IAS 114* (Abu Salabikh), *Kesh Temple Hymn*, *Barton Cylinder* (Nippur, `CBS 8383`) |
| -1 | Old Kingdom Egypt (~2375–2184 BCE) | *Pyramid Texts* (Saqqara: Unas, Teti, Pepi I–II — `PT 217, 486, 527, 571, 600`) |
| 0 | Sumerian (~2100–1900 BCE) | *Enki and Ninmah*, *Enki and Ninhursag*, *Eridu Genesis*, *Sumerian King List*, *Enmerkar*, *Sheep and Grain*, *Inanna and Enki*, *Enlil and Ninlil*, *The Death of Gilgamesh* |
| 1 | Old Babylonian (~1900–1600 BCE) | *Atrahasis*, Old Babylonian Ark Tablet (`MS 3026`), Old Babylonian *Gilgamesh*, *Etana*, *The Rulers of Lagash*, *Code of Hammurabi* (`Sb 8`) |
| 2 | Late Bronze Age (~1400–1100 BCE) | *Adapa* (`EA 356`), Ugaritic Baal Cycle (`KTU 1.4 VI 46`), Standard Babylonian *Gilgamesh*, Merneptah Stele |
| 3 | Early 1st Millennium BCE (~10th–7th c. BCE) | *Apkallu* texts (*Erra Epic*, *Bīt Mēseri*), pre-Masoretic Deut 32:8 (`4QDeut^j`), Monarchic Psalms (Ps 82), Tel Dan Stele |
| 4 | Exilic / Persian Hebrew Bible (~6th–5th c. BCE) | Genesis, Numbers, Exilic Prophets (Jeremiah, Ezekiel), Job, Plato (*Timaeus* & *Critias*, ~360 BCE) |
| 5 | Hellenistic / Qumran Second Temple (~3rd–1st c. BCE) | Aramaic *1 Enoch* (`4Q201–202`, `4Q204–206`), *Book of Giants* (`4Q203`, `4Q530–533`), *Jubilees* (`4Q216–224`), Berossus, Daniel, MT Deut 32:8 |
| 6 | Late Second Temple Jewish (~1st c. BCE–1st c. CE) | *Parables of Enoch* (*1 Enoch* 37–71) |
| 7 | Jesus & Early Christian (~4 BCE–120 CE) | Matthew & Luke birth narratives, Paul (Rom 5; 1 Cor 15), Jude, 2 Peter, Revelation |
| 8–9 | Late Antiquity & Early Islam (4th–7th c. CE) | None in the project data. Augustine (*peccatum originale*, ~396–430 CE, Stratum 8) and the Qur'an (54:13, ~610–632 CE, Stratum 9) are used only as test fixtures in [db/test_claims.py](db/test_claims.py) to verify that late contradictory claims are defeated |

## Repository Files

- [origins.md](origins.md) — The dependency tree. Generated from `solaris.db` by `./runDb`.
- [origins_plain.md](origins_plain.md) — Plain-English narrative as bare text, with the names that change under each heading. Generated from `solaris.db` by `./runDb`.
- [origins_detailed.md](origins_detailed.md) — The same narrative with every back reference: the sources of each section, the lines each step quotes, the earlier steps it rests on, and links to names. Generated from `solaris.db` by `./runDb`.
- [sources.md](sources.md) — Primary source catalog by stratum (museum sigla, Qumran manuscripts, and dating).
- [figures.md](figures.md) — Who's who: each figure under a fixed, role-based key, with the names it goes by in each source. Generated by `./runDb`; search it with `./askDb who <name>`.
- [rejected.md](rejected.md) — Later claims defeated by earlier artifacts, indexed by question and by source. Generated from `solaris.db` by `./runDb`; search it with `./askDb rejected <word>`. It ends with the evidence set aside by decision and why (`./askDb dropped`). To walk a text's motifs back to their earliest sources, use `./askDb trace <text>`.

## Scope & Verification

This project formalizes *claims about* peer-reviewed primary editions (ETCSL, Lambert & Millard, George, Finkel, KTU, Amarna, Qumran 4Q editions, R. H. Charles, and standard biblical editions) rather than the raw ancient texts themselves. Dating and textual readings are explicit entries in [db/seed.py](db/seed.py) (`NODE_DATES`, `SOURCE_CLAIMS`, `PASSAGES`): change one and `./runDb` rechecks the rules and rebuilds the conclusions.

A step from the old texts says only what they say; what the model adds is kept in `NODE_INFERENCES` and told in the story without a label (`./askDb inferences` lists which parts are ours). Statements from loaded texts (Sumerian poems, *Atrahasis*, Strata 3–7 Hebrew/Qumran/NT texts) cite the passages they rest on (`PASSAGES`): `./askDb text sheep_and_grain` shows them side by side, and `./askDb unsupported` lists what we say that the texts do not. Only short quotes are stored, because modern translations are copyrighted; full copies go in `texts/` (git-ignored), and `./runDb` checks the quotes against them when present.
