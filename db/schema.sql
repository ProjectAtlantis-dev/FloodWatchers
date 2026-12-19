-- SolarIs Minimal Relational Dependency Schema (SQLite)

PRAGMA foreign_keys = ON;

CREATE TABLE phases (
  stratum INTEGER PRIMARY KEY CHECK (stratum BETWEEN -4 AND 8),
  label   TEXT    NOT NULL
);

CREATE TABLE sources (
  id      TEXT    PRIMARY KEY,
  label   TEXT    NOT NULL,
  stratum INTEGER NOT NULL CHECK (stratum BETWEEN -4 AND 8)
);

CREATE TABLE nodes (
  id      TEXT    PRIMARY KEY,
  name    TEXT    NOT NULL,
  stratum INTEGER NOT NULL DEFAULT -4 REFERENCES phases(stratum) ON UPDATE CASCADE ON DELETE RESTRICT,
  layer   TEXT    NOT NULL CHECK (layer IN ('observation', 'tradition', 'history', 'inference')),
  kind    TEXT    NOT NULL CHECK (kind IN ('environment', 'agent', 'event')),
  summary TEXT    NOT NULL
);

CREATE TABLE dependencies (
  node_id       TEXT NOT NULL REFERENCES nodes(id)   ON UPDATE CASCADE ON DELETE RESTRICT,
  depends_on_id TEXT NOT NULL REFERENCES nodes(id)   ON UPDATE CASCADE ON DELETE RESTRICT,
  source_id     TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  note          TEXT NOT NULL,
  PRIMARY KEY (node_id, depends_on_id),
  CHECK (node_id <> depends_on_id)
);

-- Sorted unordered-pair index: preserves directed columns while rejecting reversed mirror pairs (A,B) + (B,A) on INSERT.
CREATE UNIQUE INDEX idx_dependencies_no_reverse ON dependencies (
  CASE WHEN node_id < depends_on_id THEN node_id ELSE depends_on_id END,
  CASE WHEN node_id < depends_on_id THEN depends_on_id ELSE node_id END
);

CREATE TABLE facts (
  id          TEXT    PRIMARY KEY,
  description TEXT    NOT NULL,
  min_stratum INTEGER NOT NULL DEFAULT -4 CHECK (min_stratum BETWEEN -4 AND 8),
  max_stratum INTEGER NOT NULL DEFAULT 8  CHECK (max_stratum BETWEEN -4 AND 8),
  CHECK (min_stratum <= max_stratum)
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

CREATE VIEW v_depends_on AS
WITH RECURSIVE closure(node_id, depends_on_id) AS (
  SELECT node_id, depends_on_id FROM dependencies
  UNION
  SELECT c.node_id, d.depends_on_id
  FROM closure c
  JOIN dependencies d ON c.depends_on_id = d.node_id
)
SELECT node_id, depends_on_id FROM closure;

-- Pure SQL Hasse transitive reduction: keep direct edge (parent -> child) iff no intermediate node lies between them.
CREATE VIEW v_hasse_edges AS
SELECT d.depends_on_id AS parent_id, d.node_id AS child_id
FROM dependencies d
WHERE NOT EXISTS (
  SELECT 1
  FROM v_depends_on c1
  JOIN v_depends_on c2 ON c1.node_id = c2.depends_on_id
  WHERE c1.depends_on_id = d.depends_on_id
    AND c2.node_id = d.node_id
    AND c1.node_id <> d.depends_on_id
    AND c1.node_id <> d.node_id
);

CREATE VIEW v_roots AS
SELECT id AS node_id, stratum
FROM nodes
WHERE NOT EXISTS (SELECT 1 FROM dependencies d WHERE d.node_id = nodes.id);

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

-- Every provided fact must respect its allowed stratum window [min_stratum, max_stratum].
CREATE VIEW v_fact_stratum_violations AS
SELECT p.node_id, p.fact_id, n.stratum AS node_stratum, f.min_stratum, f.max_stratum
FROM node_provides p
JOIN nodes n ON n.id = p.node_id
JOIN facts f ON f.id = p.fact_id
WHERE n.stratum < f.min_stratum OR n.stratum > f.max_stratum;

-- Pure fact-and-dependency-derived human classification (agents providing or descending from o2_adapted_humans).
CREATE VIEW v_is_human AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.kind = 'agent'
  AND n.stratum >= -2
  AND (
    EXISTS (SELECT 1 FROM node_provides p WHERE p.node_id = n.id AND p.fact_id = 'o2_adapted_humans')
    OR EXISTS (
      SELECT 1
      FROM v_depends_on d
      JOIN node_provides p ON p.node_id = d.depends_on_id
      WHERE d.node_id = n.id AND p.fact_id = 'o2_adapted_humans'
    )
  );

-- Pure dependency-derived Earth-native classification:
-- True iff the node is or descends exclusively from Earth's primeval_ocean root (no off-world roots).
CREATE VIEW v_is_earth_native AS
SELECT
  n.id AS node_id,
  n.stratum AS origin_stratum,
  CASE
    WHEN n.stratum = -4 THEN 'pre-oxidation (anoxic) Earth'
    WHEN n.stratum = -3 THEN 'post-GOE pre-human Earth'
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
        SELECT 1 FROM node_provides p WHERE p.node_id = r.node_id AND p.fact_id = 'primeval_ocean'
      )
  );

-- Purely declarative Flood lethality derivation:
-- An agent is vulnerable to drowning in a surface deluge iff it is a post-GOE agent (stratum > -4)
-- that biologically requires atmospheric_o2 (submersion cuts off its required oxygen).
-- Anoxic Stratum -4 agents (Enki, Ninhursag, Watchers) do not require atmospheric_o2 and cannot drown.
CREATE VIEW v_is_flood_lethal AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.kind = 'agent'
  AND n.stratum > -4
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
  AND n.stratum > -4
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

CREATE TABLE topics (
  id          TEXT PRIMARY KEY,
  description TEXT NOT NULL,
  figure_id   TEXT REFERENCES figures(id) ON UPDATE RESTRICT ON DELETE RESTRICT  -- figure the question is about, if one
);

CREATE TABLE source_claims (
  source_id        TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  topic_id         TEXT NOT NULL REFERENCES topics(id)  ON UPDATE CASCADE ON DELETE RESTRICT,
  value            TEXT NOT NULL,
  node_id          TEXT REFERENCES nodes(id)            ON UPDATE CASCADE ON DELETE RESTRICT,
  epistemic_status TEXT NOT NULL DEFAULT 'text' CHECK (epistemic_status IN ('text', 'observation', 'inference')),
  statement        TEXT NOT NULL,
  PRIMARY KEY (source_id, topic_id)
);

-- Age tier of each claim. Strata -4..-2 are the physical record. Strata -1 (Egypt) and 0 (Sumer) are both
-- baseline texts and share tier 0, because age only decides between texts from Stratum 1 onward.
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

-- Declaratively discovered witness & physical defeats:
-- Later-tier claim disagrees with an accepted (earliest-tier, non-inference) claim on the SAME topic.
CREATE VIEW v_rejected_claims AS
SELECT
  c_later.topic_id,
  CASE WHEN c_early.tier < 0 THEN 'physical_defeat' ELSE 'witness_defeat' END AS resolution_type,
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
  AND c_later.tier >= 0
  AND c_early.epistemic_status <> 'inference'
  AND c_early.answer <> c_later.answer;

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
JOIN v_claim_tiers c2 ON c2.topic_id = c1.topic_id AND c2.tier = c1.tier AND c1.source_id < c2.source_id
WHERE c1.tier >= 0
  AND c1.epistemic_status <> 'inference'
  AND c2.epistemic_status <> 'inference'
  AND c1.answer <> c2.answer;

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

-- 1. Reject backward-stratum dependencies (depends_on.stratum > node.stratum).
CREATE TRIGGER trg_dep_no_backward_insert
BEFORE INSERT ON dependencies
FOR EACH ROW
WHEN (SELECT stratum FROM nodes WHERE id = NEW.depends_on_id) > (SELECT stratum FROM nodes WHERE id = NEW.node_id)
BEGIN
  SELECT RAISE(ABORT, 'Backward stratum dependency: depends_on.stratum > node.stratum');
END;

CREATE TRIGGER trg_dep_no_backward_update
BEFORE UPDATE ON dependencies
FOR EACH ROW
WHEN (SELECT stratum FROM nodes WHERE id = NEW.depends_on_id) > (SELECT stratum FROM nodes WHERE id = NEW.node_id)
BEGIN
  SELECT RAISE(ABORT, 'Backward stratum dependency: depends_on.stratum > node.stratum');
END;

-- 2. Reject cycles of any length in dependencies using recursive v_depends_on.
CREATE TRIGGER trg_dep_no_cycle_insert
BEFORE INSERT ON dependencies
FOR EACH ROW
WHEN EXISTS (
  SELECT 1 FROM v_depends_on
  WHERE node_id = NEW.depends_on_id AND depends_on_id = NEW.node_id
)
BEGIN
  SELECT RAISE(ABORT, 'Cycle detected in dependencies');
END;

CREATE TRIGGER trg_dep_no_cycle_update
BEFORE UPDATE ON dependencies
FOR EACH ROW
WHEN EXISTS (
  SELECT 1 FROM v_depends_on
  WHERE node_id = NEW.depends_on_id AND depends_on_id = NEW.node_id
)
BEGIN
  SELECT RAISE(ABORT, 'Cycle detected in dependencies');
END;

-- 3. Reject node_provides outside the fact's [min_stratum, max_stratum] window.
CREATE TRIGGER trg_provides_stratum_insert
BEFORE INSERT ON node_provides
FOR EACH ROW
WHEN (SELECT stratum FROM nodes WHERE id = NEW.node_id) < (SELECT min_stratum FROM facts WHERE id = NEW.fact_id)
  OR (SELECT stratum FROM nodes WHERE id = NEW.node_id) > (SELECT max_stratum FROM facts WHERE id = NEW.fact_id)
BEGIN
  SELECT RAISE(ABORT, 'Fact provided outside allowed stratum window');
END;

CREATE TRIGGER trg_provides_stratum_update
BEFORE UPDATE ON node_provides
FOR EACH ROW
WHEN (SELECT stratum FROM nodes WHERE id = NEW.node_id) < (SELECT min_stratum FROM facts WHERE id = NEW.fact_id)
  OR (SELECT stratum FROM nodes WHERE id = NEW.node_id) > (SELECT max_stratum FROM facts WHERE id = NEW.fact_id)
BEGIN
  SELECT RAISE(ABORT, 'Fact provided outside allowed stratum window');
END;

-- 4. Reject deleting a provided fact if any dependent node's requirement would become unsatisfied.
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

-- 5. Reject node_requires unless satisfied by at least one strict ancestor in v_depends_on.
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

-- 6. Reject deleting or updating dependencies if it leaves any unsatisfied causal requirements.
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

-- 7. Reject updating nodes.stratum if it creates a backward dependency or violates a fact stratum window.
CREATE TRIGGER trg_node_stratum_guards
AFTER UPDATE OF stratum ON nodes
FOR EACH ROW
WHEN EXISTS (
  SELECT 1
  FROM dependencies d
  JOIN nodes n ON n.id = d.node_id
  JOIN nodes p ON p.id = d.depends_on_id
  WHERE p.stratum > n.stratum
)
OR EXISTS (SELECT 1 FROM v_fact_stratum_violations)
BEGIN
  SELECT RAISE(ABORT, 'Node stratum update violates dependency order or fact stratum window');
END;

-- 8. Reject narrowing a fact's stratum window if existing node_provides rows violate the new bounds.
CREATE TRIGGER trg_fact_window_guards
AFTER UPDATE OF min_stratum, max_stratum ON facts
FOR EACH ROW
WHEN EXISTS (SELECT 1 FROM v_fact_stratum_violations)
BEGIN
  SELECT RAISE(ABORT, 'Fact stratum window update violates existing node_provides');
END;
