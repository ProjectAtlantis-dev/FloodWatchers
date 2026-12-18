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
  layer   TEXT    NOT NULL CHECK (layer IN ('observation', 'tradition', 'history')),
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

-- Pure dependency-derived human classification (active once human horizon exists at Stratum >= -2).
CREATE VIEW v_is_human AS
SELECT n.id AS node_id
FROM nodes n
WHERE n.stratum >= -2
  AND EXISTS (SELECT 1 FROM v_depends_on d WHERE d.node_id = n.id AND d.depends_on_id = 'great_oxidation')
  AND EXISTS (SELECT 1 FROM v_depends_on d WHERE d.node_id = n.id AND d.depends_on_id = 'labor_breaking_point');
