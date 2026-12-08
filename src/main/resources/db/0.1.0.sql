-- Initial PostgreSQL schema for the FusionAuth Free Cloud account app.
--
-- Migrations in this directory are applied on the classpath by org.lattejava.database's Migrator when the app starts
-- (see DatabaseService). Files are named <semver>.sql and applied in SemVer order; each applied file is recorded in
-- the `versions` table with its SHA-256 checksum, so an applied migration must never be edited — add a new migration
-- instead. Timestamps are epoch-millis stored as BIGINT and enums are TEXT + CHECK; jOOQ forced-type converters map
-- them to java.time.Instant and the Java enums.

-- organizations: one per Free Cloud instance. The cloud id is the unique DNS label; the name is for display only.
CREATE TABLE organizations (
  id         UUID   PRIMARY KEY,
  cloud_id   TEXT   NOT NULL UNIQUE,
  name       TEXT   NOT NULL,
  created_at BIGINT NOT NULL
);

-- members: organization x user
CREATE TABLE members (
  organization_id UUID   NOT NULL,
  user_id         UUID   NOT NULL,
  role            TEXT   NOT NULL CHECK (role  IN ('OWNER', 'CONTRIBUTOR')),
  state           TEXT   NOT NULL CHECK (state IN ('PENDING', 'ACTIVE')),
  invited_by      UUID,
  invited_at      BIGINT,
  joined_at       BIGINT,
  PRIMARY KEY (organization_id, user_id),
  FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE
);

CREATE INDEX members_user_id_idx ON members(user_id);
