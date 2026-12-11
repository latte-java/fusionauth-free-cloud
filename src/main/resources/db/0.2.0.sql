-- The API key of the organization's FusionAuth instance. A kickstart file creates the key in the instance when the
-- instance first starts, and the account app uses it later to repair the login and to add and remove admin users.
--
-- The value is never the key itself. It is the key encrypted with AES-256-GCM, as Base64 of the nonce followed by the
-- cipher text. See APIKeyCipher. It is null until the creation of the instance first reaches the step that deploys
-- the pod.
ALTER TABLE deployments ADD COLUMN api_key TEXT;
