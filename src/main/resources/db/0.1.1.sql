-- deployments: one per organization. Tracks how far the creation of the organization's FusionAuth instance has got.
-- The states are listed in the order they happen.
CREATE TABLE deployments (
  organization_id UUID   PRIMARY KEY,
  state           TEXT   NOT NULL CHECK (state IN ('CREATING_DATABASE', 'CREATING_SERVER', 'STARTING_FUSIONAUTH', 'DONE')),
  created_at      BIGINT NOT NULL,
  FOREIGN KEY (organization_id) REFERENCES organizations(id) ON DELETE CASCADE
);
