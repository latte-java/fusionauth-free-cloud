-- The login of the organization's FusionAuth instance to the email relay. The username is the durable id. See
-- docs/design/2026-12-13-email-relay-design.md.
--
-- smtp_password is the password encrypted in the same way as api_key, so that creating the instance can be run again
-- with the same password: the kickstart file, which gives the password to the instance, only runs once.
--
-- smtp_password_hash is what the relay checks a login against, in a form that Dovecot reads: {SSHA256} followed by the
-- Base64 of the SHA-256 of the password and a salt, then the salt. The password is long and random, so a fast hash is
-- enough.
--
-- Both are null until the creation of the instance first reaches the step that makes the password, and stay null when
-- the app is not set up to send email.
ALTER TABLE deployments ADD COLUMN smtp_password TEXT;
ALTER TABLE deployments ADD COLUMN smtp_password_hash TEXT;

-- What the email relay reads, with a database role that can read nothing else: the logins that work now, and the only
-- address that each may send from. An instance that is being deleted has no login. A view, so that a deleted
-- organization and a changed cloud id show at once.
CREATE VIEW smtp_logins AS
  SELECT d.durable_id                                AS username,
         d.smtp_password_hash                        AS password,
         o.cloud_id || '@mail.fusionauth-free.cloud' AS sender
  FROM deployments d
  JOIN organizations o ON o.id = d.organization_id
  WHERE d.smtp_password_hash IS NOT NULL
    AND d.state <> 'DELETING';
