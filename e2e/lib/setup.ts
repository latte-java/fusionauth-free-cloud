import { rmSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { APP, AUTH, EMAIL_DOMAIN, MAILPIT, PREFIX, kickstart } from './env';
import { sql } from './db';

async function answers(name: string, url: string, fix: string): Promise<void> {
  const status = await fetch(url).then((res) => res.status, () => 0);
  if (status !== 200) {
    throw new Error(`${name} did not answer at [${url}] (status [${status}]). ${fix}`);
  }
}

// Runs before the tests, not after, so the last run's organizations, users and screenshots stay around to look at.
// It checks that the stack is up, then removes what earlier runs left in the app database and in FusionAuth:
// everything whose cloud id or email starts with the e2e prefix.
export default async function setup(): Promise<void> {
  // Node only trusts the mkcert root CA when it is named at startup, which `npm test` does.
  if (!process.env.NODE_EXTRA_CA_CERTS) {
    throw new Error('NODE_EXTRA_CA_CERTS is not set, so Node will not trust the local certificate. Run the suite with `latte e2e` or `npm test`, not `npx playwright test`.');
  }

  await answers('FusionAuth', `${AUTH}/api/status`, 'Start it with `docker compose up -d` in src/main/fusionauth.');
  await answers('Mailpit', `${MAILPIT}/api/v1/info`, 'Start it with `docker compose up -d` in src/main/fusionauth.');
  await answers('The app', `${APP}/health`, 'Start it with `latte run`. A 502 means Caddy is up and the app is not.');

  rmSync(fileURLToPath(new URL('../screenshots', import.meta.url)), { recursive: true, force: true });

  // Members and deployments go with their organization.
  sql(`DELETE FROM organizations WHERE cloud_id LIKE :'prefix' || '%';`, { prefix: PREFIX });

  const headers = { Authorization: kickstart('apiKey'), 'Content-Type': 'application/json' };
  const res = await fetch(`${AUTH}/api/user/search?queryString=${encodeURIComponent(PREFIX)}&numberOfResults=200`, { headers });
  const users = ((await res.json()) as { users?: { id: string; email?: string }[] }).users ?? [];
  for (const user of users) {
    if (user.email?.startsWith(PREFIX) && user.email.endsWith(EMAIL_DOMAIN)) {
      await fetch(`${AUTH}/api/user/${user.id}?hardDelete=true`, { method: 'DELETE', headers });
    }
  }
}
