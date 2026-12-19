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
CREATE TABLE topics (
  id          TEXT PRIMARY KEY,
  description TEXT NOT NULL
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

CREATE VIEW v_topic_min_stratum AS
SELECT c.topic_id, MIN(s.stratum) AS min_stratum
FROM source_claims c
JOIN sources s ON s.id = c.source_id
GROUP BY c.topic_id;

-- Accepted baseline claims: claims at the earliest stratum for each topic.
CREATE VIEW v_accepted_claims AS
SELECT c.topic_id, c.source_id, s.stratum, c.value, c.node_id, c.epistemic_status, c.statement
FROM source_claims c
JOIN sources s ON s.id = c.source_id
JOIN v_topic_min_stratum m ON m.topic_id = c.topic_id AND s.stratum = m.min_stratum;

-- Declaratively discovered witness & physical defeats:
-- Later-stratum claim disagrees with the earliest-stratum claim on the SAME topic.
CREATE VIEW v_rejected_claims AS
SELECT
  c_later.topic_id,
  CASE WHEN s_early.stratum < 0 THEN 'physical_defeat' ELSE 'witness_defeat' END AS resolution_type,
  c_later.source_id   AS later_source_id,
  s_later.label       AS later_label,
  s_later.stratum     AS later_stratum,
  c_later.value       AS later_value,
  c_later.statement   AS later_statement,
  c_early.source_id   AS earlier_source_id,
  s_early.label       AS earlier_label,
  s_early.stratum     AS earlier_stratum,
  c_early.value       AS earlier_value,
  c_early.node_id     AS defeated_by_node,
  c_early.statement   AS earlier_statement
FROM source_claims c_later
JOIN sources s_later ON s_later.id = c_later.source_id
JOIN v_topic_min_stratum m ON m.topic_id = c_later.topic_id
JOIN source_claims c_early ON c_early.topic_id = c_later.topic_id
JOIN sources s_early ON s_early.id = c_early.source_id AND s_early.stratum = m.min_stratum
WHERE s_early.stratum < s_later.stratum
  AND c_early.value <> c_later.value
  AND (s_early.stratum < 0 OR s_later.stratum >= 1);

-- Declaratively discovered Stratum 0 peer conflicts (two Stratum 0 sources asserting different values on the same topic).
CREATE VIEW v_peer_conflicts AS
SELECT
  c1.topic_id,
  c1.source_id AS source_a,
  s1.label     AS label_a,
  c1.value     AS value_a,
  c1.node_id   AS node_a,
  c1.statement AS statement_a,
  c2.source_id AS source_b,
  s2.label     AS label_b,
  c2.value     AS value_b,
  c2.node_id   AS node_b,
  c2.statement AS statement_b
FROM source_claims c1
JOIN sources s1 ON s1.id = c1.source_id
JOIN source_claims c2 ON c2.topic_id = c1.topic_id AND c1.source_id < c2.source_id
JOIN sources s2 ON s2.id = c2.source_id
WHERE s1.stratum = 0 AND s2.stratum = 0 AND c1.value <> c2.value;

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
