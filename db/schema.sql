-- SolarIs Minimal Relational Dependency Schema (SQLite)

PRAGMA foreign_keys = ON;

CREATE TABLE sources (
  id      TEXT    PRIMARY KEY,
  label   TEXT    NOT NULL,
  stratum INTEGER NOT NULL CHECK (stratum BETWEEN -4 AND 8)
);

CREATE TABLE nodes (
  id      TEXT    PRIMARY KEY,
  name    TEXT    NOT NULL,
  stratum INTEGER NOT NULL DEFAULT -4 CHECK (stratum BETWEEN -4 AND 8),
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

-- Witness-defeat, physical-defeat & Stratum 0 peer-conflict registry.
CREATE TABLE rejected_claims (
  id                TEXT PRIMARY KEY,
  resolution_type   TEXT NOT NULL CHECK (resolution_type IN ('physical_defeat', 'witness_defeat', 'stratum0_peer_conflict')),
  later_source_id   TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  earlier_source_id TEXT NOT NULL REFERENCES sources(id) ON UPDATE CASCADE ON DELETE RESTRICT,
  defeated_by_node  TEXT NOT NULL REFERENCES nodes(id)   ON UPDATE CASCADE ON DELETE RESTRICT,
  claim             TEXT NOT NULL,
  reason            TEXT NOT NULL
);

-- Witness-precedence & physical-floor guard:
--   physical_defeat        => earlier_stratum < 0 AND later_stratum >= 0
--   witness_defeat         => later_stratum >= 1  AND earlier_stratum < later_stratum
--   stratum0_peer_conflict => later_stratum = 0   AND earlier_stratum = 0
CREATE VIEW v_invalid_rejections AS
SELECT r.id, r.resolution_type, ls.stratum AS later_stratum, es.stratum AS earlier_stratum
FROM rejected_claims r
JOIN sources ls ON ls.id = r.later_source_id
JOIN sources es ON es.id = r.earlier_source_id
WHERE (r.resolution_type = 'physical_defeat' AND (es.stratum >= 0 OR ls.stratum < 0))
   OR (r.resolution_type = 'witness_defeat' AND (ls.stratum < 1 OR es.stratum >= ls.stratum))
   OR (r.resolution_type = 'stratum0_peer_conflict' AND (ls.stratum <> 0 OR es.stratum <> 0));
