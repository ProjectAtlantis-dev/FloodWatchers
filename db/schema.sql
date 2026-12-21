-- SolarIs Minimal Relational Dependency Schema (SQLite)

PRAGMA foreign_keys = ON;

-- `num` on sources (S), nodes (O) and source_claims (C) is a permanent number from db/keys.tsv. It says nothing about order.
CREATE TABLE sources (
  id      TEXT    PRIMARY KEY,
  num     INTEGER UNIQUE,
  label   TEXT    NOT NULL,
  stratum INTEGER NOT NULL CHECK (stratum BETWEEN -5 AND 9)
);

-- A step of the story. Its number is only a name: where it falls comes only from its links to other steps (v_before).
CREATE TABLE nodes (
  id      TEXT    PRIMARY KEY,
  num     INTEGER UNIQUE,
  name    TEXT    NOT NULL,
  layer   TEXT    NOT NULL CHECK (layer IN ('observation', 'tradition', 'history', 'inference')),
  kind    TEXT    NOT NULL CHECK (kind IN ('environment', 'agent', 'event')),
  summary TEXT    NOT NULL
);

-- A heading in the story, tied to the step it starts at. It runs until the next heading's step.
CREATE TABLE phases (
  first_node_id TEXT PRIMARY KEY REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  label         TEXT NOT NULL UNIQUE,
  section       INTEGER UNIQUE  -- its number on the page, stamped in reading order at every build; not permanent. NULL: not in the story
);

-- What each step rests on, one row per dependency; a step may have many. This table alone puts the story in order.
-- A row points at one thing: another step, or a claim. A step that needs a rejected claim falls (v_fallen_steps).
--   needs: the step could not happen without the other.  after: it only comes later; nothing is inherited through it.
--   basis: a source says so, both steps are dated, or it is our inference.
CREATE TABLE dependencies (
  node_id       TEXT NOT NULL REFERENCES nodes(id)   ON UPDATE CASCADE ON DELETE RESTRICT,
  depends_on_id TEXT REFERENCES nodes(id)            ON UPDATE CASCADE ON DELETE RESTRICT,
  claim_num     INTEGER REFERENCES source_claims(num) ON UPDATE CASCADE ON DELETE RESTRICT,
  source_id     TEXT REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  note          TEXT NOT NULL,
  kind          TEXT NOT NULL DEFAULT 'needs'  CHECK (kind IN ('needs', 'after')),
  basis         TEXT NOT NULL DEFAULT 'source' CHECK (basis IN ('source', 'date', 'inference')),
  passage_id    TEXT REFERENCES passages(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  PRIMARY KEY (node_id, depends_on_id),
  CHECK (node_id <> depends_on_id),
  UNIQUE (node_id, claim_num),
  CHECK ((depends_on_id IS NULL) <> (claim_num IS NULL)),
  CHECK (claim_num IS NULL OR kind = 'needs'),
  CHECK (source_id IS NOT NULL OR claim_num IS NOT NULL OR (kind = 'after' AND basis <> 'source')),
  CHECK (passage_id IS NOT NULL OR kind = 'needs' OR basis <> 'source')  -- a text can put one step after another only by quote
);

-- Sorted unordered-pair index: preserves directed columns while rejecting reversed mirror pairs (A,B) + (B,A) on INSERT.
CREATE UNIQUE INDEX idx_dependencies_no_reverse ON dependencies (
  CASE WHEN node_id < depends_on_id THEN node_id ELSE depends_on_id END,
  CASE WHEN node_id < depends_on_id THEN depends_on_id ELSE node_id END
);

-- Physical dates, where known: the start of what the step describes, in years before present.
CREATE TABLE node_dates (
  node_id   TEXT PRIMARY KEY REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE CASCADE,
  years_ago INTEGER NOT NULL CHECK (years_ago > 0)
);

-- The story texts give no calendar dates, so a traditional step can never carry one, and no dated find can contradict its timing.
CREATE TRIGGER trg_no_date_on_tradition_insert
BEFORE INSERT ON node_dates
FOR EACH ROW
WHEN (SELECT layer FROM nodes WHERE id = NEW.node_id) = 'tradition'
BEGIN
  SELECT RAISE(ABORT, 'Traditional steps are undated: no physical date allowed');
END;

CREATE TRIGGER trg_no_date_on_tradition_update
BEFORE UPDATE ON node_dates
FOR EACH ROW
WHEN (SELECT layer FROM nodes WHERE id = NEW.node_id) = 'tradition'
BEGIN
  SELECT RAISE(ABORT, 'Traditional steps are undated: no physical date allowed');
END;

CREATE TRIGGER trg_no_date_on_tradition_relayer
BEFORE UPDATE OF layer ON nodes
FOR EACH ROW
WHEN NEW.layer = 'tradition' AND EXISTS (SELECT 1 FROM node_dates WHERE node_id = NEW.id)
BEGIN
  SELECT RAISE(ABORT, 'Traditional steps are undated: no physical date allowed');
END;

-- A dated step can never be younger than a dated step told after it.
CREATE VIEW v_date_violations AS
SELECT b.earlier_id AS node_id, b.later_id AS conflicts_with, 'told first but younger' AS problem
FROM v_before b
JOIN node_dates e ON e.node_id = b.earlier_id
JOIN node_dates l ON l.node_id = b.later_id
WHERE e.years_ago < l.years_ago;

CREATE TABLE facts (
  id          TEXT    PRIMARY KEY,
  description TEXT    NOT NULL
);

CREATE TABLE node_provides (
  node_id TEXT NOT NULL REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE CASCADE,
  fact_id TEXT NOT NULL REFERENCES facts(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  PRIMARY KEY (node_id, fact_id)
);

CREATE TABLE node_requires (
  node_id TEXT NOT NULL REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE CASCADE,
  fact_id TEXT NOT NULL REFERENCES facts(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  PRIMARY KEY (node_id, fact_id)
);

-- What this model adds to a step beyond what its texts say, kept apart from the step's own summary.
--   placement: where an undated event goes    joining: how several texts fit together    mechanism: how or why it works
-- fact_id names the fact the step provides only because of this inference, if there is one.
CREATE TABLE node_inferences (
  node_id   TEXT NOT NULL REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE CASCADE,
  kind      TEXT NOT NULL CHECK (kind IN ('placement', 'joining', 'mechanism')),
  statement TEXT NOT NULL,
  fact_id   TEXT,
  topic_id  TEXT REFERENCES topics(id) ON UPDATE CASCADE ON DELETE RESTRICT,  -- question it answers, if it answers one
  answer    TEXT,
  CHECK ((topic_id IS NULL) = (answer IS NULL)),
  PRIMARY KEY (node_id, kind),
  FOREIGN KEY (node_id, fact_id) REFERENCES node_provides(node_id, fact_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- A traditional step's summary may only say what its texts say.
CREATE TRIGGER trg_no_inference_in_tradition_insert
BEFORE INSERT ON nodes
FOR EACH ROW
WHEN NEW.layer = 'tradition' AND (NEW.summary LIKE '%inference%' OR NEW.summary LIKE '%inferred%' OR NEW.summary LIKE '%this model%')
BEGIN
  SELECT RAISE(ABORT, 'Inference inside a traditional summary: move it to node_inferences');
END;

CREATE TRIGGER trg_no_inference_in_tradition_update
BEFORE UPDATE OF summary, layer ON nodes
FOR EACH ROW
WHEN NEW.layer = 'tradition' AND (NEW.summary LIKE '%inference%' OR NEW.summary LIKE '%inferred%' OR NEW.summary LIKE '%this model%')
BEGIN
  SELECT RAISE(ABORT, 'Inference inside a traditional summary: move it to node_inferences');
END;

-- Steps that need a fact which only an inference supplies. Not an error, but these fall if the inference does.
CREATE VIEW v_rests_on_inference AS
WITH inferred AS (
  SELECT node_id, fact_id FROM node_inferences WHERE fact_id IS NOT NULL
  UNION
  SELECT p.node_id, p.fact_id FROM node_provides p JOIN nodes n ON n.id = p.node_id WHERE n.layer = 'inference'
)
SELECT r.node_id, r.fact_id, i.node_id AS inferred_at
FROM node_requires r JOIN inferred i ON i.fact_id = r.fact_id;

CREATE VIEW v_depends_on AS
WITH RECURSIVE closure(node_id, depends_on_id) AS (
  SELECT node_id, depends_on_id FROM dependencies WHERE kind = 'needs' AND depends_on_id IS NOT NULL
  UNION
  SELECT c.node_id, d.depends_on_id
  FROM closure c
  JOIN dependencies d ON c.depends_on_id = d.node_id AND d.kind = 'needs'
)
SELECT node_id, depends_on_id FROM closure;

-- Pure SQL Hasse transitive reduction: keep direct edge (parent -> child) iff no intermediate node lies between them.
CREATE VIEW v_hasse_edges AS
SELECT d.depends_on_id AS parent_id, d.node_id AS child_id
FROM dependencies d
WHERE d.kind = 'needs' AND d.depends_on_id IS NOT NULL AND NOT EXISTS (
  SELECT 1
  FROM v_depends_on c1
  JOIN v_depends_on c2 ON c1.node_id = c2.depends_on_id
  WHERE c1.depends_on_id = d.depends_on_id
    AND c2.node_id = d.node_id
    AND c1.node_id <> d.depends_on_id
    AND c1.node_id <> d.node_id
);

CREATE VIEW v_roots AS
SELECT id AS node_id
FROM nodes
WHERE NOT EXISTS (SELECT 1 FROM dependencies d WHERE d.node_id = nodes.id AND d.depends_on_id IS NOT NULL);

-- Every required fact of a node must be provided by at least one strict ancestor in v_depends_on.
CREATE VIEW v_unsatisfied_requirements AS
SELECT r.node_id, r.fact_id
FROM node_requires r
WHERE NOT EXISTS (
  SELECT 1
  FROM v_depends_on d
  JOIN node_provides p ON p.node_id = d.depends_on_id
  WHERE d.node_id = r.node_id
    AND p.fact_id = r.fact_id
);

-- Pure fact-and-dependency-derived human classification (agents providing or descending from o2_adapted_humans).
CREATE VIEW v_is_human AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.kind = 'agent'
  AND (
    EXISTS (SELECT 1 FROM node_provides p WHERE p.node_id = n.id AND p.fact_id = 'o2_adapted_humans')
    OR EXISTS (
      SELECT 1
      FROM v_depends_on d
      JOIN node_provides p ON p.node_id = d.depends_on_id
      WHERE d.node_id = n.id AND p.fact_id = 'o2_adapted_humans'
    )
  );

-- Pure fact-and-dependency-derived divine-human hybrid classification:
-- An agent in the human lineage (v_is_human) that provides or descends from divine_human_offspring.
CREATE VIEW v_is_hybrid AS
SELECT n.id AS node_id
FROM nodes n
JOIN v_is_human h ON h.node_id = n.id
WHERE EXISTS (SELECT 1 FROM node_provides p WHERE p.node_id = n.id AND p.fact_id = 'divine_human_offspring')
   OR EXISTS (
     SELECT 1
     FROM v_depends_on d
     JOIN node_provides p ON p.node_id = d.depends_on_id
     WHERE d.node_id = n.id AND p.fact_id = 'divine_human_offspring'
   );

-- Pure dependency-derived Earth-native classification:
-- True iff the node is or descends exclusively from Earth's primeval_ocean root (no off-world roots).
CREATE VIEW v_is_earth_native AS
SELECT
  n.id AS node_id,
  CASE
    WHEN n.id IN (SELECT b.earlier_id FROM v_before b JOIN node_provides p ON p.node_id = b.later_id AND p.fact_id = 'atmospheric_o2') THEN 'pre-oxidation (anoxic) Earth'
    WHEN n.id IN (SELECT b.earlier_id FROM v_before b JOIN node_provides p ON p.node_id = b.later_id AND p.fact_id = 'o2_adapted_humans') THEN 'post-GOE pre-human Earth'
    ELSE 'post-GOE human-era Earth'
  END AS origin_regime
FROM nodes n
WHERE (
    EXISTS (SELECT 1 FROM node_provides p WHERE p.node_id = n.id AND p.fact_id = 'primeval_ocean')
    OR EXISTS (
      SELECT 1
      FROM v_depends_on d
      JOIN node_provides p ON p.node_id = d.depends_on_id
      WHERE d.node_id = n.id AND p.fact_id = 'primeval_ocean'
    )
  )
  AND NOT EXISTS (
    SELECT 1
    FROM v_depends_on d
    JOIN v_roots r ON r.node_id = d.depends_on_id
    WHERE d.node_id = n.id
      AND NOT EXISTS (
        SELECT 1 FROM node_provides p WHERE p.node_id = r.node_id AND p.fact_id IN ('primeval_ocean', 'storm_rain')
      )
  );

-- Purely declarative Flood lethality derivation:
-- An agent is vulnerable to drowning in a surface deluge iff it is an agent
-- that biologically requires atmospheric_o2 (submersion cuts off its required oxygen).
-- Agents from before oxygen (Enki, Ninhursag, Watchers) do not require atmospheric_o2 and cannot drown.
CREATE VIEW v_is_flood_lethal AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.kind = 'agent'
  AND EXISTS (
    SELECT 1
    FROM node_requires r
    WHERE r.node_id = n.id AND r.fact_id = 'atmospheric_o2'
  );

-- Purely declarative check: terrestrial O2-breathing agents that carry the old water world inside them
-- (post-GOE agent requiring atmospheric_o2, descending from primeval_ocean, and requiring—or descending
-- from an agent requiring—the aquatic material substrate abzu_clay).
CREATE VIEW v_carries_water_world AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.kind = 'agent'
  AND EXISTS (
    SELECT 1 FROM node_requires r WHERE r.node_id = n.id AND r.fact_id = 'atmospheric_o2'
  )
  AND EXISTS (
    SELECT 1
    FROM v_depends_on d
    JOIN node_provides p ON p.node_id = d.depends_on_id
    WHERE d.node_id = n.id AND p.fact_id = 'primeval_ocean'
  )
  AND (
    EXISTS (
      SELECT 1 FROM node_requires r WHERE r.node_id = n.id AND r.fact_id = 'abzu_clay'
    )
    OR EXISTS (
      SELECT 1
      FROM v_depends_on d
      JOIN nodes anc ON anc.id = d.depends_on_id
      JOIN node_requires r ON r.node_id = anc.id
      WHERE d.node_id = n.id
        AND anc.kind = 'agent'
        AND r.fact_id = 'abzu_clay'
    )
  );

-- Declarative oxidation rule (model inference):
-- Once atmospheric_o2 exists, Watchers and humans alike can walk Earth's surface, and both oxidize/age
-- when exposed to Earth's oxidizing air outside sealed Dilmun (excluding photosynthetic O2 producers).
CREATE VIEW v_oxidizes_on_earth AS
SELECT
  n.id AS node_id,
  CASE WHEN h.node_id IS NOT NULL THEN 'human' ELSE 'watcher_or_god' END AS lineage
FROM nodes n
JOIN v_is_earth_native e ON e.node_id = n.id
LEFT JOIN v_is_human h ON h.node_id = n.id
WHERE n.kind = 'agent'
  AND EXISTS (SELECT 1 FROM node_provides p WHERE p.fact_id = 'atmospheric_o2')
  AND NOT EXISTS (SELECT 1 FROM node_provides p WHERE p.node_id = n.id AND p.fact_id = 'oxygenic_photosynthesis');

-- Typed topics & source claims: contradictions are discovered declaratively in SQL, never hand-authored.
-- Figures are keyed by role, never by name, because names shift between languages and centuries.
CREATE TABLE figures (
  id      TEXT PRIMARY KEY,
  role    TEXT NOT NULL,
  node_id TEXT REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TRIGGER trg_figure_id_immutable
BEFORE UPDATE OF id ON figures
FOR EACH ROW
WHEN NEW.id <> OLD.id
BEGIN
  SELECT RAISE(ABORT, 'figures.id is a stable key and cannot be changed');
END;

-- What each source calls a figure. Within one source, a name means one figure; only suspected matches may reuse it.
--   primary:     the name in the earliest texts
--   translation: the same figure in another language (Enki -> Ea)
--   other_name:  another name or epithet for the same figure (Enki -> Nudimmud)
--   same_role:   same part in a retold story, but not one name translated (Ziusudra -> Noah, dingir tur-tur -> Watchers)
--   inference:   a match this model only suspects; rejections that depend on it are flagged
CREATE TABLE figure_names (
  figure_id TEXT NOT NULL REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  name      TEXT NOT NULL COLLATE NOCASE,
  source_id TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE  ON DELETE RESTRICT,
  link      TEXT NOT NULL CHECK (link IN ('primary', 'translation', 'other_name', 'same_role', 'inference')),
  checked   INTEGER NOT NULL DEFAULT 0 CHECK (checked IN (0, 1)),  -- 1 = name read in the source's translation
  PRIMARY KEY (source_id, name, figure_id)
);
CREATE UNIQUE INDEX idx_figure_names_one_figure ON figure_names (source_id, name) WHERE link <> 'inference';

-- Recorded parent-child lineages between figures, each backed by its source.
CREATE TABLE figure_parents (
  child_id  TEXT NOT NULL REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  parent_id TEXT NOT NULL REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  source_id TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE  ON DELETE RESTRICT,
  note      TEXT NOT NULL DEFAULT '',
  PRIMARY KEY (child_id, parent_id, source_id),
  CHECK (child_id <> parent_id)
);

-- Recorded sibling relationships between figures, each backed by its source.
CREATE TABLE figure_siblings (
  figure_a  TEXT NOT NULL REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  figure_b  TEXT NOT NULL REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  source_id TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE  ON DELETE RESTRICT,
  note      TEXT NOT NULL DEFAULT '',
  PRIMARY KEY (figure_a, figure_b, source_id),
  CHECK (figure_a < figure_b)
);

CREATE TABLE topics (
  id          TEXT PRIMARY KEY,
  description TEXT NOT NULL,
  figure_id   TEXT REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT,  -- figure the question is about, if one
  reading     TEXT  -- how this model joins several equally early texts into one answer, if it does
);

CREATE TABLE source_claims (
  num              INTEGER UNIQUE,
  source_id        TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  topic_id         TEXT NOT NULL REFERENCES topics(id)  ON UPDATE CASCADE ON DELETE RESTRICT,
  value            TEXT NOT NULL,
  node_id          TEXT REFERENCES nodes(id)            ON UPDATE CASCADE ON DELETE RESTRICT,
  epistemic_status TEXT NOT NULL DEFAULT 'text' CHECK (epistemic_status IN ('text', 'observation', 'inference')),
  statement        TEXT NOT NULL,
  PRIMARY KEY (source_id, topic_id)
);

-- Age tier of each claim. Strata -5..-3 are the physical record. Early Dynastic Sumer (-2) is older than Stratum 0 Sumer
-- and defeats it. Egypt (-1) grew up beside Sumer, so neither is a rewrite of the other: it shares tier 0, and it stays
-- undecided against Early Dynastic Sumer too.
CREATE TRIGGER trg_sources_num_permanent
BEFORE UPDATE OF num ON sources
FOR EACH ROW
WHEN OLD.num IS NOT NULL AND NEW.num IS NOT OLD.num
BEGIN
  SELECT RAISE(ABORT, 'sources.num is permanent and cannot be changed');
END;

CREATE TRIGGER trg_nodes_num_permanent
BEFORE UPDATE OF num ON nodes
FOR EACH ROW
WHEN OLD.num IS NOT NULL AND NEW.num IS NOT OLD.num
BEGIN
  SELECT RAISE(ABORT, 'nodes.num is permanent and cannot be changed');
END;

CREATE TRIGGER trg_source_claims_num_permanent
BEFORE UPDATE OF num ON source_claims
FOR EACH ROW
WHEN OLD.num IS NOT NULL AND NEW.num IS NOT OLD.num
BEGIN
  SELECT RAISE(ABORT, 'source_claims.num is permanent and cannot be changed');
END;

CREATE VIEW v_claim_tiers AS
-- `answer` replaces a figure's name with its stable key, so a change of name alone is never a contradiction.
-- Inferred matches are not merged: they are this model's opinion.
SELECT c.*, s.label, s.stratum, CASE WHEN s.stratum = -1 THEN 0 ELSE s.stratum END AS tier,
  COALESCE(
    (SELECT f.figure_id FROM figure_names f
     WHERE f.source_id = c.source_id AND f.name = c.value AND f.link <> 'inference'),
    c.value
  ) AS answer
FROM source_claims c
JOIN sources s ON s.id = c.source_id;

-- Earliest tier holding real evidence on each topic. Inferences are skipped, so they can never defeat a text.
CREATE VIEW v_topic_min_tier AS
SELECT topic_id, MIN(tier) AS min_tier
FROM v_claim_tiers
WHERE epistemic_status <> 'inference'
GROUP BY topic_id;

-- Accepted baseline claims: text or observation at the earliest tier for each topic.
CREATE VIEW v_accepted_claims AS
SELECT c.topic_id, c.source_id, c.stratum, c.value, c.node_id, c.epistemic_status, c.statement
FROM v_claim_tiers c
JOIN v_topic_min_tier m ON m.topic_id = c.topic_id AND c.tier = m.min_tier
WHERE c.epistemic_status <> 'inference';

-- Things whose origin/creator is tracked by a topic in v_accepted_claims (e.g. beer -> beer_origin).
CREATE TABLE origin_topics (
  thing    TEXT PRIMARY KEY,
  topic_id TEXT NOT NULL UNIQUE REFERENCES topics(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE VIEW v_created_by AS
SELECT DISTINCT a.value AS creator, o.thing, a.source_id, a.statement
FROM origin_topics o
JOIN v_accepted_claims a ON a.topic_id = o.topic_id;

-- Concrete nouns/resources tracked by the causal graph:
-- Every node whose summary uses `term` (as a whole word) must either provide or require `fact_id`.
CREATE TABLE tracked_nouns (
  term    TEXT PRIMARY KEY,
  fact_id TEXT NOT NULL REFERENCES facts(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Canonical registry of story nouns (places, creatures, things, institutions, events), rendered to nouns.md.
-- Each noun records the step that first introduces it (`introduced_by`) and an optional `fact_id`.
CREATE TABLE nouns (
  id            TEXT PRIMARY KEY,
  label         TEXT NOT NULL,
  kind          TEXT NOT NULL CHECK (kind IN ('place', 'creature', 'thing', 'institution', 'event')),
  introduced_by TEXT NOT NULL REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  fact_id       TEXT REFERENCES facts(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  description   TEXT NOT NULL
);

CREATE TABLE noun_terms (
  term    TEXT PRIMARY KEY COLLATE NOCASE,
  noun_id TEXT NOT NULL REFERENCES nouns(id) ON UPDATE CASCADE ON DELETE CASCADE
);

-- What each source calls a noun when a place or thing changes name across strata (e.g. Abzu -> Engur, Apsu).
CREATE TABLE noun_names (
  noun_id   TEXT NOT NULL REFERENCES nouns(id) ON UPDATE RESTRICT ON DELETE RESTRICT,
  name      TEXT NOT NULL COLLATE NOCASE,
  source_id TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  link      TEXT NOT NULL CHECK (link IN ('primary', 'translation', 'other_name', 'same_role', 'inference')),
  checked   INTEGER NOT NULL DEFAULT 0 CHECK (checked IN (0, 1)),
  PRIMARY KEY (source_id, name, noun_id)
);

-- The breeder's table: how each kind of human came about, and what came out (rendered as breeding.md).
CREATE TABLE breeding (
  num      INTEGER PRIMARY KEY,
  seed     TEXT NOT NULL CHECK (seed IN ('God', 'Human', 'Land', 'N/A')),
  womb     TEXT NOT NULL CHECK (womb IN ('Goddess', 'Human', 'Brick', 'N/A')),
  fertile  TEXT NOT NULL,
  offspring TEXT NOT NULL,
  condition TEXT NOT NULL,
  node_id  TEXT NOT NULL REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Early-noun detector: flags any active step mentioning a registered noun BEFORE its `introduced_by` step.
CREATE VIEW v_early_noun_uses AS
WITH padded AS (
  SELECT
    n.id AS node_id,
    ' ' || replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(
      lower(n.summary || ' ' || COALESCE((SELECT group_concat(i.statement, ' ') FROM node_inferences i WHERE i.node_id = n.id AND i.kind = 'mechanism'), '')),
      '.', ' '), ',', ' '), ';', ' '), ':', ' '), '(', ' '), ')', ' '), '—', ' '), '-', ' '), '''', ' '), '?', ' '), '{', ' '), '}', ' '), '|', ' ') || ' ' AS words
  FROM nodes n
  WHERE n.id NOT IN (SELECT node_id FROM v_fallen_steps)
),
all_noun_terms AS (
  SELECT term, noun_id FROM noun_terms
  UNION
  SELECT name AS term, noun_id FROM noun_names
)
SELECT p.node_id, nt.term, nn.id AS noun_id, nn.introduced_by
FROM padded p
JOIN all_noun_terms nt
  ON instr(p.words, ' ' || lower(nt.term) || ' ') > 0
  OR instr(p.words, ' ' || lower(nt.term) || 's ') > 0
  OR instr(p.words, ' ' || lower(nt.term) || 'es ') > 0
JOIN nouns nn ON nn.id = nt.noun_id
WHERE p.node_id <> nn.introduced_by
  AND (
    -- a noun whose introducing step has left the story is never introduced, so every use of it is early
    nn.introduced_by IN (SELECT node_id FROM v_fallen_steps)
    OR NOT EXISTS (
      SELECT 1 FROM v_before b
      WHERE b.earlier_id = nn.introduced_by AND b.later_id = p.node_id
    )
  );

-- Ghost-noun detector: flags any active node whose rendered text (summary + mechanism inferences)
-- OR any accepted textual claim attached to an active node mentions a tracked noun (singular or plural)
-- without that node providing or requiring its fact.
-- Must always be empty; otherwise a step is using an unmodeled noun that trg_requires_satisfied_* cannot check.
CREATE VIEW v_untracked_noun_uses AS
WITH padded AS (
  SELECT
    n.id AS node_id,
    ' ' || replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(
      lower(
        n.summary
        || ' ' || COALESCE((SELECT group_concat(i.statement, ' ') FROM node_inferences i WHERE i.node_id = n.id AND i.kind = 'mechanism'), '')
        || ' ' || COALESCE((SELECT group_concat(a.statement, ' ') FROM v_accepted_claims a WHERE a.node_id = n.id AND a.epistemic_status = 'text'), '')
      ),
      '.', ' '), ',', ' '), ';', ' '), ':', ' '), '(', ' '), ')', ' '), '—', ' '), '-', ' '), '''', ' '), '?', ' '), '{', ' '), '}', ' '), '|', ' ') || ' ' AS words
  FROM nodes n
  WHERE n.id NOT IN (SELECT node_id FROM v_fallen_steps)
)
SELECT p.node_id, t.term, t.fact_id
FROM padded p
JOIN tracked_nouns t
  ON instr(p.words, ' ' || lower(t.term) || ' ') > 0
  OR instr(p.words, ' ' || lower(t.term) || 's ') > 0
  OR instr(p.words, ' ' || lower(t.term) || 'es ') > 0
WHERE NOT EXISTS (SELECT 1 FROM node_provides np WHERE np.node_id = p.node_id AND np.fact_id = t.fact_id)
  AND NOT EXISTS (SELECT 1 FROM node_requires nr WHERE nr.node_id = p.node_id AND nr.fact_id = t.fact_id);

-- General figure-reference detector: automatically derived from `figures` + `figure_names`.
-- Any active node mentioning a figure's name (where that figure has an origin `node_id`) must either:
--   - be that figure's node,
--   - causally depend on it (`v_depends_on`), or
--   - for `observation` nodes only (which don't causally require a mythic agent), occur strictly after it (`v_before`).
-- Catches both missing dependencies and forward-references to figures not yet introduced.
CREATE VIEW v_untracked_figure_uses AS
WITH padded AS (
  SELECT
    n.id AS node_id,
    n.layer,
    ' ' || replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(replace(
      lower(n.summary || ' ' || COALESCE((SELECT group_concat(i.statement, ' ') FROM node_inferences i WHERE i.node_id = n.id AND i.kind = 'mechanism'), '')),
      '.', ' '), ',', ' '), ';', ' '), ':', ' '), '(', ' '), ')', ' '), '—', ' '), '-', ' '), '''', ' '), '?', ' '), '{', ' '), '}', ' '), '|', ' ') || ' ' AS words
  FROM nodes n
  WHERE n.id NOT IN (SELECT node_id FROM v_fallen_steps)
),
fig_terms AS (
  SELECT DISTINCT f.id AS figure_id, f.node_id AS origin_node, lower(fn.name) AS term
  FROM figures f
  JOIN figure_names fn ON fn.figure_id = f.id
  WHERE f.node_id IS NOT NULL AND length(fn.name) >= 3
)
SELECT p.node_id, ft.figure_id, ft.term, ft.origin_node
FROM padded p
JOIN fig_terms ft
  ON instr(p.words, ' ' || ft.term || ' ') > 0
WHERE p.node_id <> ft.origin_node
  AND NOT EXISTS (
    SELECT 1 FROM v_depends_on d
    WHERE d.node_id = p.node_id AND d.depends_on_id = ft.origin_node
  )
  AND NOT (
    p.layer = 'observation'
    AND EXISTS (
      SELECT 1 FROM v_before b
      WHERE b.earlier_id = ft.origin_node AND b.later_id = p.node_id
    )
  );

-- Parent-order detector: if both child and parent figures have introducing nodes in the active story,
-- the parent must be introduced at the same step or strictly earlier (never after the child).
CREATE VIEW v_parent_order_violations AS
SELECT p.child_id, c.node_id AS child_node, p.parent_id, par.node_id AS parent_node, p.source_id
FROM figure_parents p
JOIN figures c ON c.id = p.child_id
JOIN figures par ON par.id = p.parent_id
WHERE c.node_id IS NOT NULL
  AND par.node_id IS NOT NULL
  AND c.node_id <> par.node_id
  AND c.node_id NOT IN (SELECT node_id FROM v_fallen_steps)
  AND par.node_id NOT IN (SELECT node_id FROM v_fallen_steps)
  AND NOT EXISTS (
    SELECT 1 FROM v_before b
    WHERE b.earlier_id = par.node_id AND b.later_id = c.node_id
  );

-- Sibling-parent consistency detector: if two figures are recorded as siblings and both have
-- recorded parents in figure_parents, they must share at least one parent.
CREATE VIEW v_sibling_parent_conflicts AS
SELECT s.figure_a, s.figure_b, s.source_id, s.note
FROM figure_siblings s
WHERE EXISTS (SELECT 1 FROM figure_parents pa WHERE pa.child_id = s.figure_a)
  AND EXISTS (SELECT 1 FROM figure_parents pb WHERE pb.child_id = s.figure_b)
  AND NOT EXISTS (
    SELECT 1
    FROM figure_parents pa
    JOIN figure_parents pb ON pb.parent_id = pa.parent_id
    WHERE pa.child_id = s.figure_a AND pb.child_id = s.figure_b
  );

-- Defeated-parentage detector: a figure_parents row may not rest on a source defeated on that figure's parentage topic.
CREATE VIEW v_defeated_figure_parents AS
SELECT p.child_id, p.parent_id, p.source_id, r.topic_id, r.earlier_source_id
FROM figure_parents p
JOIN topics t ON t.figure_id = p.child_id AND t.id LIKE '%_parents'
JOIN v_rejected_claims r ON r.topic_id = t.id AND r.later_source_id = p.source_id;

-- Declaratively discovered witness & physical defeats:
-- Later-tier claim disagrees with an accepted (earliest-tier, non-inference) claim on the SAME topic.
CREATE VIEW v_defeats AS
SELECT
  c_later.topic_id,
  CASE WHEN c_early.stratum <= -3 THEN 'physical_defeat' ELSE 'witness_defeat' END AS resolution_type,
  c_later.source_id   AS later_source_id,
  c_later.label       AS later_label,
  c_later.stratum     AS later_stratum,
  c_later.value       AS later_value,
  c_later.statement   AS later_statement,
  c_early.source_id   AS earlier_source_id,
  c_early.label       AS earlier_label,
  c_early.stratum     AS earlier_stratum,
  c_early.value       AS earlier_value,
  c_early.node_id     AS defeated_by_node,
  c_early.statement   AS earlier_statement
FROM v_claim_tiers c_later
JOIN v_topic_min_tier m ON m.topic_id = c_later.topic_id
JOIN v_claim_tiers c_early ON c_early.topic_id = c_later.topic_id AND c_early.tier = m.min_tier
WHERE c_early.tier < c_later.tier
  AND c_later.stratum >= -2
  AND NOT (c_early.stratum = -2 AND c_later.stratum = -1)  -- Early Dynastic Sumer and Egypt: side by side
  AND c_early.epistemic_status <> 'inference'
  AND c_early.answer <> c_later.answer;

-- Later claims held undecided by decision instead of rejected. The earlier claim still stands in the story; this only
-- keeps the later one open. Each row must be one the age rule would reject, so none can outlive its purpose.
CREATE TABLE held_claims (
  source_id  TEXT NOT NULL, topic_id TEXT NOT NULL,
  reason     TEXT NOT NULL,
  decided_by TEXT NOT NULL CHECK (decided_by IN ('user', 'model')),
  decided_on TEXT NOT NULL CHECK (decided_on GLOB '????-??-??'),
  PRIMARY KEY (source_id, topic_id),
  FOREIGN KEY (source_id, topic_id) REFERENCES source_claims(source_id, topic_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Later claims the age rule would reject although both can be true: the other text only leaves something out, and omission
-- is not a conflict. They are neither rejected nor undecided. Each row must be one the age rule would reject.
CREATE TABLE compatible_claims (
  source_id  TEXT NOT NULL, topic_id TEXT NOT NULL,
  reason     TEXT NOT NULL,
  decided_by TEXT NOT NULL CHECK (decided_by IN ('user', 'model')),
  decided_on TEXT NOT NULL CHECK (decided_on GLOB '????-??-??'),
  PRIMARY KEY (source_id, topic_id),
  FOREIGN KEY (source_id, topic_id) REFERENCES source_claims(source_id, topic_id) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE VIEW v_rejected_claims AS
SELECT d.* FROM v_defeats d
WHERE NOT EXISTS (SELECT 1 FROM held_claims h WHERE h.source_id = d.later_source_id AND h.topic_id = d.topic_id)
  AND NOT EXISTS (SELECT 1 FROM compatible_claims k WHERE k.source_id = d.later_source_id AND k.topic_id = d.topic_id);

-- Our own inferences that contradict the accepted texts. Must be empty: an inference may add to a text, never overrule it.
CREATE VIEW v_inference_conflicts AS
SELECT i.node_id, i.kind, i.topic_id, i.answer AS inferred, a.value AS accepted, a.source_id
FROM node_inferences i JOIN v_accepted_claims a ON a.topic_id = i.topic_id
WHERE a.value <> i.answer;

-- Undecided: two texts in the same tier disagree and nothing earlier settles the topic.
CREATE VIEW v_peer_conflicts AS
SELECT
  c1.topic_id,
  c1.source_id AS source_a,
  c1.label     AS label_a,
  c1.value     AS value_a,
  c1.node_id   AS node_a,
  c1.statement AS statement_a,
  c2.source_id AS source_b,
  c2.label     AS label_b,
  c2.value     AS value_b,
  c2.node_id   AS node_b,
  c2.statement AS statement_b
FROM v_claim_tiers c1
JOIN v_topic_min_tier m ON m.topic_id = c1.topic_id AND c1.tier = m.min_tier
JOIN v_claim_tiers c2 ON c2.topic_id = c1.topic_id AND (
    (c2.tier = c1.tier AND c1.source_id < c2.source_id) OR (c1.stratum = -2 AND c2.stratum = -1))
WHERE c1.stratum >= -2
  AND c1.epistemic_status <> 'inference'
  AND c2.epistemic_status <> 'inference'
  AND c1.answer <> c2.answer;

-- Evidence or ideas deliberately left out of the model, and why. Deleting a row elsewhere leaves no trace, so record it here.
-- This is not for claims that lose to an earlier source: v_rejected_claims finds those by itself.
CREATE TABLE set_aside (
  id          TEXT PRIMARY KEY,
  name        TEXT NOT NULL,
  search_term TEXT CHECK (length(search_term) >= 4),  -- must not appear anywhere in the model; NULL if only one use of it was dropped
  together_with TEXT CHECK (together_with IS NULL OR (length(together_with) >= 4 AND search_term IS NOT NULL)),  -- if set, only the two terms in one place are banned; each may appear alone
  reason      TEXT NOT NULL,
  decided_by  TEXT NOT NULL CHECK (decided_by IN ('user', 'model')),
  decided_on  TEXT NOT NULL CHECK (decided_on GLOB '????-??-??')
);

-- Steps left out of the story by decision but kept in the database, text and sources included. They leave it through
-- v_fallen_steps, with every step that needs them; deleting the row here puts them back.
CREATE TABLE set_aside_steps (
  node_id      TEXT PRIMARY KEY REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  set_aside_id TEXT NOT NULL REFERENCES set_aside(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Facts that mean "a workforce able to labor on Earth's surface exists".
CREATE TABLE workforce_facts (
  fact_id TEXT PRIMARY KEY REFERENCES facts(id) ON UPDATE CASCADE ON DELETE RESTRICT
);

-- Built sites with no direct evidence of who built them. Most are data only; a site that is also a story step takes its
-- date from node_dates.
CREATE TABLE unattributed_sites (
  id        TEXT PRIMARY KEY,
  name      TEXT NOT NULL,
  place     TEXT NOT NULL,
  what      TEXT NOT NULL,
  years_ago INTEGER CHECK (years_ago > 0),  -- earliest date given, in years before present
  node_id   TEXT UNIQUE REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  CHECK ((years_ago IS NULL) <> (node_id IS NULL))
);

-- Who could have built each one: every workforce that existed by then, meaning it is, or is told before, some dated step
-- at least as old as the site. This never picks a builder.
CREATE VIEW v_possible_builders AS
SELECT DISTINCT s.id AS site_id, w.id AS builder_id
FROM (SELECT u.id, COALESCE(u.years_ago, d.years_ago) AS years_ago
      FROM unattributed_sites u LEFT JOIN node_dates d ON d.node_id = u.node_id) s
JOIN node_provides p ON p.fact_id IN (SELECT fact_id FROM workforce_facts)
JOIN nodes w ON w.id = p.node_id AND w.kind = 'agent'
JOIN node_dates seen ON seen.years_ago >= s.years_ago
WHERE seen.node_id = w.id OR seen.node_id IN (SELECT later_id FROM v_before WHERE earlier_id = w.id);

-- Apparent contradictions that were looked at and are not contradictions, so they are not raised again.
CREATE TABLE cleared_conflicts (
  id         TEXT PRIMARY KEY,
  node_id    TEXT NOT NULL REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  evidence   TEXT NOT NULL,
  reason     TEXT NOT NULL,
  decided_by TEXT NOT NULL CHECK (decided_by IN ('user', 'model')),
  decided_on TEXT NOT NULL CHECK (decided_on GLOB '????-??-??')
);

-- Anything set aside that has crept back in. Must always be empty.
CREATE VIEW v_set_aside_in_use AS
WITH used(place, body) AS (
  SELECT 'nodes:' || id, id || ' ' || name || ' ' || summary FROM nodes
  UNION ALL SELECT 'dependencies:' || node_id || '->' || COALESCE(depends_on_id, 'C' || claim_num), note FROM dependencies
  UNION ALL SELECT 'facts:' || id, id || ' ' || description FROM facts
  UNION ALL SELECT 'sources:' || id, id || ' ' || label FROM sources
  UNION ALL SELECT 'source_claims:' || source_id || '/' || topic_id, value || ' ' || statement FROM source_claims
  -- an inference, or a site tied to a step, is read together with that step's text
  UNION ALL SELECT 'node_inferences:' || i.node_id || '/' || i.kind, i.statement || ' ' || n.summary FROM node_inferences i JOIN nodes n ON n.id = i.node_id
  UNION ALL SELECT 'unattributed_sites:' || u.id, u.id || ' ' || u.name || ' ' || u.what || ' ' || COALESCE(n.summary, '') FROM unattributed_sites u LEFT JOIN nodes n ON n.id = u.node_id
  UNION ALL SELECT 'source_motifs:' || source_id || '/' || motif_id, detail FROM source_motifs
)
SELECT s.id AS set_aside_id, u.place
FROM set_aside s JOIN used u ON instr(lower(u.body), lower(s.search_term)) > 0
  AND (s.together_with IS NULL OR instr(lower(u.body), lower(s.together_with)) > 0);

-- Story motifs, tagged per source. No row links one source to another: the views below find the links.
CREATE TABLE motifs (
  id          TEXT PRIMARY KEY,
  description TEXT NOT NULL
);

CREATE TABLE source_motifs (
  source_id TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  motif_id  TEXT NOT NULL REFERENCES motifs(id)  ON UPDATE CASCADE ON DELETE RESTRICT,
  detail    TEXT NOT NULL,
  checked   INTEGER NOT NULL DEFAULT 0 CHECK (checked IN (0, 1)),  -- 1 = passage read in translation
  PRIMARY KEY (source_id, motif_id)
);

-- Sources nothing is tested against: no claim, no motif, and not the evidence for a dated step. Must be empty.
CREATE VIEW v_untested_sources AS
SELECT s.id AS source_id FROM sources s
WHERE NOT EXISTS (SELECT 1 FROM source_claims c WHERE c.source_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM source_motifs m WHERE m.source_id = s.id)
  AND NOT EXISTS (SELECT 1 FROM dependencies d JOIN node_dates n ON n.node_id = d.node_id WHERE d.source_id = s.id);

-- One step back: from a source to the nearest earlier tier that has the same motif.
CREATE VIEW v_motif_steps AS
WITH tagged AS (
  SELECT m.source_id, m.motif_id, CASE WHEN s.stratum = -1 THEN 0 ELSE s.stratum END AS tier
  FROM source_motifs m JOIN sources s ON s.id = m.source_id
)
SELECT l.motif_id, l.source_id AS later_source_id, e.source_id AS earlier_source_id
FROM tagged l
JOIN tagged e ON e.motif_id = l.motif_id
WHERE e.tier = (SELECT MAX(x.tier) FROM tagged x WHERE x.motif_id = l.motif_id AND x.tier < l.tier);

-- The whole walk back, from every source to the earliest holders of each of its motifs.
-- A shared motif shows a parallel. That the later text borrowed it is an inference.
CREATE VIEW v_motif_trace AS
WITH RECURSIVE walk(start_source_id, motif_id, source_id, depth) AS (
  SELECT source_id, motif_id, source_id, 0 FROM source_motifs
  UNION
  SELECT w.start_source_id, w.motif_id, s.earlier_source_id, w.depth + 1
  FROM walk w JOIN v_motif_steps s ON s.motif_id = w.motif_id AND s.later_source_id = w.source_id
)
SELECT * FROM walk WHERE depth > 0;

-- Rejections that hold only if this model's own match between two figures is right.
CREATE VIEW v_rejections_on_inferred_match AS
SELECT DISTINCT r.topic_id, r.later_source_id, t.figure_id, f.name
FROM v_rejected_claims r
JOIN topics t ON t.id = r.topic_id
JOIN figure_names f ON f.figure_id = t.figure_id AND f.source_id = r.later_source_id AND f.link = 'inference';

-- =============================================================================
-- Native SQLite Enforcement Triggers (self-enforcing even in raw sqlite3)
-- =============================================================================

-- 1. Reject cycles of any length in dependencies of either kind, using recursive v_before.
CREATE TRIGGER trg_dep_no_cycle_insert
BEFORE INSERT ON dependencies
FOR EACH ROW
WHEN EXISTS (
  SELECT 1 FROM v_before
  WHERE later_id = NEW.depends_on_id AND earlier_id = NEW.node_id
)
BEGIN
  SELECT RAISE(ABORT, 'Cycle detected in dependencies');
END;

CREATE TRIGGER trg_dep_no_cycle_update
BEFORE UPDATE ON dependencies
FOR EACH ROW
WHEN EXISTS (
  SELECT 1 FROM v_before
  WHERE later_id = NEW.depends_on_id AND earlier_id = NEW.node_id
)
BEGIN
  SELECT RAISE(ABORT, 'Cycle detected in dependencies');
END;

-- 2. Reject deleting a provided fact if any dependent node's requirement would become unsatisfied.
CREATE TRIGGER trg_provides_no_orphan_delete
BEFORE DELETE ON node_provides
FOR EACH ROW
WHEN EXISTS (
  SELECT 1
  FROM node_requires r
  JOIN v_depends_on d ON d.node_id = r.node_id AND d.depends_on_id = OLD.node_id
  WHERE r.fact_id = OLD.fact_id
    AND NOT EXISTS (
      SELECT 1
      FROM v_depends_on d2
      JOIN node_provides p2 ON p2.node_id = d2.depends_on_id
      WHERE d2.node_id = r.node_id
        AND p2.fact_id = OLD.fact_id
        AND p2.node_id <> OLD.node_id
    )
)
BEGIN
  SELECT RAISE(ABORT, 'Cannot delete provided fact: dependent node_requires would become unsatisfied');
END;

-- 3. Reject node_requires unless satisfied by at least one strict ancestor in v_depends_on.
CREATE TRIGGER trg_requires_satisfied_insert
BEFORE INSERT ON node_requires
FOR EACH ROW
WHEN NOT EXISTS (
  SELECT 1
  FROM v_depends_on d
  JOIN node_provides p ON p.node_id = d.depends_on_id
  WHERE d.node_id = NEW.node_id AND p.fact_id = NEW.fact_id
)
BEGIN
  SELECT RAISE(ABORT, 'Unsatisfied causal requirement: no ancestor provides required fact');
END;

CREATE TRIGGER trg_requires_satisfied_update
BEFORE UPDATE ON node_requires
FOR EACH ROW
WHEN NOT EXISTS (
  SELECT 1
  FROM v_depends_on d
  JOIN node_provides p ON p.node_id = d.depends_on_id
  WHERE d.node_id = NEW.node_id AND p.fact_id = NEW.fact_id
)
BEGIN
  SELECT RAISE(ABORT, 'Unsatisfied causal requirement: no ancestor provides required fact');
END;

-- 4. Reject deleting or updating dependencies if it leaves any unsatisfied causal requirements.
CREATE TRIGGER trg_dep_no_orphan_delete
AFTER DELETE ON dependencies
FOR EACH ROW
WHEN EXISTS (SELECT 1 FROM v_unsatisfied_requirements)
BEGIN
  SELECT RAISE(ABORT, 'Cannot delete dependency: would leave unsatisfied causal requirements');
END;

CREATE TRIGGER trg_dep_no_orphan_update
AFTER UPDATE ON dependencies
FOR EACH ROW
WHEN EXISTS (SELECT 1 FROM v_unsatisfied_requirements)
BEGIN
  SELECT RAISE(ABORT, 'Cannot update dependency: would leave unsatisfied causal requirements');
END;

-- 5. The texts themselves: short quotes that back our statements. A statement from a text we hold must cite a passage;
--    where the passage does not say all of it, the difference is recorded in text_gaps, never silently reworded.
CREATE TABLE source_texts (
  source_id  TEXT PRIMARY KEY REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  translator TEXT NOT NULL,
  url        TEXT NOT NULL,   -- web address, or publisher of a printed book
  local_file TEXT NOT NULL,   -- full copy under texts/, which git ignores
  read_on    TEXT NOT NULL CHECK (read_on GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]')
);

CREATE TABLE passages (
  id        TEXT PRIMARY KEY,
  source_id TEXT NOT NULL REFERENCES source_texts(source_id) ON UPDATE CASCADE ON DELETE RESTRICT,
  segment   TEXT NOT NULL,    -- '' when the text is not divided into segments
  lines     TEXT NOT NULL,    -- as numbered by the translation, or its page ('p. 15')
  quote     TEXT NOT NULL CHECK (length(quote) BETWEEN 1 AND 300),  -- short: translations are copyrighted
  UNIQUE (id, source_id)
);

-- A claim or motif can cite only passages from its own source.
CREATE TABLE claim_passages (
  source_id TEXT NOT NULL, topic_id TEXT NOT NULL, passage_id TEXT NOT NULL,
  PRIMARY KEY (source_id, topic_id, passage_id),
  FOREIGN KEY (source_id, topic_id)   REFERENCES source_claims(source_id, topic_id) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (passage_id, source_id) REFERENCES passages(id, source_id)            ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE motif_passages (
  source_id TEXT NOT NULL, motif_id TEXT NOT NULL, passage_id TEXT NOT NULL,
  PRIMARY KEY (source_id, motif_id, passage_id),
  FOREIGN KEY (source_id, motif_id)   REFERENCES source_motifs(source_id, motif_id) ON UPDATE CASCADE ON DELETE CASCADE,
  FOREIGN KEY (passage_id, source_id) REFERENCES passages(id, source_id)            ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE node_passages (
  node_id    TEXT NOT NULL REFERENCES nodes(id)    ON UPDATE CASCADE ON DELETE CASCADE,
  passage_id TEXT NOT NULL REFERENCES passages(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  PRIMARY KEY (node_id, passage_id)
);

-- What a statement says that its text does not.
-- Everything told before each step: every dependency of either kind, followed all the way back.
CREATE VIEW v_before AS
WITH RECURSIVE link(earlier_id, later_id) AS (
  SELECT depends_on_id, node_id FROM dependencies WHERE depends_on_id IS NOT NULL
), closure(earlier_id, later_id) AS (
  SELECT earlier_id, later_id FROM link
  UNION
  SELECT l.earlier_id, c.later_id FROM closure c JOIN link l ON l.later_id = c.earlier_id
)
SELECT earlier_id, later_id FROM closure;

-- The story in order. Nothing here is typed in: place counts what comes before, and the heading is the last one begun.
CREATE VIEW v_story AS
WITH placed AS MATERIALIZED (
  SELECT n.id AS node_id, COUNT(b.earlier_id) + 1 AS place
  FROM nodes n LEFT JOIN v_before b ON b.later_id = n.id GROUP BY n.id
)
SELECT placed.node_id, placed.place,
       (SELECT p.label FROM phases p JOIN placed s ON s.node_id = p.first_node_id
        WHERE s.place <= placed.place
          AND p.first_node_id NOT IN (SELECT node_id FROM v_fallen_steps)
        ORDER BY s.place DESC LIMIT 1) AS phase
FROM placed;

CREATE TABLE claim_gaps (
  source_id TEXT NOT NULL, topic_id TEXT NOT NULL, gap TEXT NOT NULL,
  PRIMARY KEY (source_id, topic_id),
  FOREIGN KEY (source_id, topic_id) REFERENCES source_claims(source_id, topic_id) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE motif_gaps (
  source_id TEXT NOT NULL, motif_id TEXT NOT NULL, gap TEXT NOT NULL,
  PRIMARY KEY (source_id, motif_id),
  FOREIGN KEY (source_id, motif_id) REFERENCES source_motifs(source_id, motif_id) ON UPDATE CASCADE ON DELETE CASCADE
);
CREATE TABLE node_gaps (
  node_id TEXT PRIMARY KEY REFERENCES nodes(id) ON UPDATE CASCADE ON DELETE CASCADE,
  gap     TEXT NOT NULL
);

CREATE VIEW v_statement_passages AS
SELECT 'claim' AS kind, l.source_id || '/' || l.topic_id AS ref, p.* FROM claim_passages l JOIN passages p ON p.id = l.passage_id
UNION ALL
SELECT 'motif', l.source_id || '/' || l.motif_id, p.* FROM motif_passages l JOIN passages p ON p.id = l.passage_id
UNION ALL
SELECT 'step', l.node_id, p.* FROM node_passages l JOIN passages p ON p.id = l.passage_id;

-- Every statement that says it comes from a text. loaded = we hold at least one text it draws on.
CREATE VIEW v_statements AS
WITH s(kind, ref, source_id, statement, gap, loaded) AS (
  SELECT 'claim', c.source_id || '/' || c.topic_id, c.source_id, c.statement, g.gap,
         c.source_id IN (SELECT source_id FROM source_texts)
  FROM source_claims c LEFT JOIN claim_gaps g USING (source_id, topic_id)
  WHERE c.epistemic_status = 'text'
  UNION ALL
  SELECT 'motif', m.source_id || '/' || m.motif_id, m.source_id, m.detail, g.gap,
         m.source_id IN (SELECT source_id FROM source_texts)
  FROM source_motifs m LEFT JOIN motif_gaps g USING (source_id, motif_id)
  UNION ALL
  SELECT 'step', n.id, NULL, n.summary, g.gap,
         EXISTS (SELECT 1 FROM dependencies d JOIN source_texts t USING (source_id) WHERE d.node_id = n.id)
         OR EXISTS (SELECT 1 FROM node_passages l WHERE l.node_id = n.id)
  FROM nodes n LEFT JOIN node_gaps g ON g.node_id = n.id
  WHERE n.layer = 'tradition'
)
SELECT s.*, (SELECT COUNT(*) FROM v_statement_passages p WHERE p.kind = s.kind AND p.ref = s.ref) AS passages FROM s;

-- Statements the texts we hold do not fully support.
CREATE VIEW v_unsupported AS
SELECT kind, ref, statement, COALESCE(gap, 'No passage is attached.') AS reason
FROM v_statements WHERE loaded AND (passages = 0 OR gap IS NOT NULL);

-- Steps told on the strength of a rejected claim, and every step that needs one of those. They are left out of the story.
CREATE VIEW v_fallen_steps AS
WITH RECURSIVE lost(node_id, claim_num) AS (
  SELECT d.node_id, d.claim_num
  FROM dependencies d JOIN source_claims c ON c.num = d.claim_num
  WHERE EXISTS (SELECT 1 FROM v_rejected_claims r WHERE r.later_source_id = c.source_id AND r.topic_id = c.topic_id)
), fallen(node_id) AS (
  SELECT node_id FROM lost
  UNION
  SELECT node_id FROM set_aside_steps
  UNION
  SELECT d.node_id FROM dependencies d JOIN fallen f ON d.depends_on_id = f.node_id AND d.kind = 'needs'
)
SELECT node_id FROM fallen;

-- Steps from a text or from history that cite no claim and no quote, and do not say so. Must be empty.
CREATE VIEW v_unfounded_steps AS
SELECT n.id AS node_id FROM nodes n
WHERE n.layer IN ('tradition', 'history')
  AND NOT EXISTS (SELECT 1 FROM dependencies d WHERE d.node_id = n.id AND d.claim_num IS NOT NULL)
  AND NOT EXISTS (SELECT 1 FROM node_passages l WHERE l.node_id = n.id)
  AND NOT EXISTS (SELECT 1 FROM node_gaps g WHERE g.node_id = n.id)
  AND n.id NOT IN (SELECT node_id FROM v_fallen_steps);

-- 'Needs' links said to come from a text we hold, with no quote or with a quote from another text. Must be empty.
CREATE VIEW v_unquoted_links AS
SELECT d.node_id, d.depends_on_id, d.source_id FROM dependencies d
WHERE d.kind = 'needs' AND d.basis = 'source' AND d.depends_on_id IS NOT NULL
  AND d.source_id IN (SELECT source_id FROM source_texts)
  AND NOT EXISTS (SELECT 1 FROM passages p WHERE p.id = d.passage_id AND p.source_id = d.source_id);
