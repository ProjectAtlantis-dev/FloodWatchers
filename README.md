# Human Origin Story

The goal of this project is to assemble a coherent human origins story from the earliest known information, using a few precedence rules to decide what goes in:

- **The oldest account wins.** When two texts contradict each other, the earlier one is kept.
- **The physical record comes first.** The story opens with the Earth forming and the first ocean, long before anyone could write, and physical evidence overrules any text.
- **The oldest tablets come next.** The earliest written sources are a handful of Early Dynastic tablets (~2600–2400 BCE): the *Barton Cylinder*, *IAS 114*, the *Kesh Temple Hymn* and *Ezinan's Seven Children*. They are centuries older than the well-known Sumerian poems and overrule them.
- **The Sumerian poems fill in most of the story.** Works such as *Enki and Ninmah* and the *Eridu Genesis* (~2100–1900 BCE) stand unless physical evidence or an older text contradicts them. They were passing on older stories, so the events need not have happened in Sumer.
- **Silence is not a contradiction.** A claim is never rejected just because another text leaves it out.
- **A new claim may go beyond the texts.** An unsupported claim is allowed the first time something is mentioned, as long as it conflicts with nothing said up to that point.
- **Everything has to fit together.** Each step comes after the steps it depends on, and falls if a claim it needs is rejected.

The story runs mainly up to the Flood, because that is where the foundational concepts are laid down: where the gods come from, how oxygen brought aging and death, why humans were made and by whom, how farming, cities and kingship began, and why human life has limits. What comes after the Flood is kept short and builds on those concepts.

**The main product is [origins_plain.md](origins_plain.md): the story itself, in plain English.** Start there. Everything else in this repository exists to build it, check it or show where it comes from.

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

Run `./askDb` with no arguments to list every query, for example:

```sh
./askDb who Ea            # look up a figure by any of its names
./askDb rejected flood    # search the rejected claims
./askDb inferences        # what we add beyond the texts
```

To edit the model, change [db/seed.py](db/seed.py) (not the generated `.md` files) and re-run `./runDb`.

## Why SQLite?

The project has been through three versions, each simpler than the last:

1. **Lean 4.** It started as formal proofs and grew to about 5,000 lines of rules, then ran into semantics. Lean can prove that a conclusion follows from its definitions, but not that the definitions say what a tablet means. The hard questions here are about meaning: whether two names are the same figure, or whether two accounts really conflict. In practice it never caught an actual error in the model.
2. **Prolog.** The proofs were replaced with plain facts and rules that could be queried directly.
3. **SQLite (now).** What was left turned out to be simple relational chains: this step needs that one, this claim rests on that quote, this older text defeats that later one. Those are just rows that point at other rows, so they live in ordinary tables ([db/seed.py](db/seed.py)), and recursive views follow the chains ([db/schema.sql](db/schema.sql)).

Deciding what a text means is left to us and written down as data, with its quote or reason. The database checks that the chains hold: on every `./runDb`, foreign keys, triggers, views and the rule tests ([db/test_claims.py](db/test_claims.py)) catch contradictions, ordering mistakes, unbacked quotes and missing dependencies.

## Where to Find Things

- [origins_plain.md](origins_plain.md): the story. `./makePdf` prints it.
- [origins_detailed.md](origins_detailed.md): the same story with the source and reasoning behind each step.
- [origins.md](origins.md): the dependency tree.
- [sources.md](sources.md): the sources, their dates and how they are ranked by age.
- [figures.md](figures.md) and [nouns.md](nouns.md): who's who, and the recurring places and things.
- [rejected.md](rejected.md): what was rejected or set aside, and why.
- [db/seed.py](db/seed.py) and [db/schema.sql](db/schema.sql): the data and the rules.

Only short quotes are stored here, because modern translations are copyrighted. Full copies go in `texts/` (git-ignored), and `./runDb` checks the quotes against them when they are present.
