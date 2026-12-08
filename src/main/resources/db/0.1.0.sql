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

-- deployments: one per organization. Tracks how far the creation of the organization's FusionAuth instance has got.
-- The states are listed in the order they happen. DELETING is an instance that is being removed, after which the
-- organization is deleted.
--
-- The durable id is 32 random lowercase letters and digits. It never changes and is never issued again. Everything
-- that belongs to an instance is named after it: the database, the role, the Kubernetes namespace, and the DNS names.
--
-- Only one app process may create or delete an instance at a time. claimed_by names the process that is doing it now,
-- and claim_expires_at is when its claim ends unless it renews the claim. Both are null when no process is.
CREATE TABLE deployments (
  organization_id  UUID   PRIMARY KEY,
  durable_id       TEXT   NOT NULL UNIQUE CHECK (durable_id ~ '^[a-z0-9]{32}$'),
  state            TEXT   NOT NULL CHECK (state IN ('CREATING_DATABASE', 'CREATING_SERVER', 'STARTING_FUSIONAUTH', 'CONFIGURING_DNS', 'DONE', 'DELETING')),
  claimed_by       TEXT,
  claim_expires_at BIGINT,
  created_at       BIGINT NOT NULL,
  FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE
);
