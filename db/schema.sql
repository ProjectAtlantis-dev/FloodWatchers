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

-- Pure fact-and-dependency-derived human classification (active once human horizon exists at Stratum >= -2).
CREATE VIEW v_is_human AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.stratum >= -2
  AND (
    EXISTS (SELECT 1 FROM node_provides p WHERE p.node_id = n.id AND p.fact_id = 'o2_adapted_humans')
    OR EXISTS (
      SELECT 1
      FROM v_depends_on d
      JOIN node_provides p ON p.node_id = d.depends_on_id
      WHERE d.node_id = n.id AND p.fact_id = 'o2_adapted_humans'
    )
  );
