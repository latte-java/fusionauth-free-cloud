import { rmSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { APP, AUTH, MAILPIT } from './env';
import { cleanup } from './cleanup';

async function answers(name: string, url: string, fix: string): Promise<void> {
  const status = await fetch(url).then((res) => res.status, () => 0);
  if (status !== 200) {
    throw new Error(`${name} did not answer at [${url}] (status [${status}]). ${fix}`);
  }
}

// Runs before the tests. It checks that the stack is up, then removes the last run's screenshots, and whatever a run
// that was stopped early left behind (see cleanup.ts). The screenshots of the latest run stay around to look at.
export default async function setup(): Promise<void> {
  // Node only trusts the mkcert root CA when it is named at startup, which `npm test` does.
  if (!process.env.NODE_EXTRA_CA_CERTS) {
    throw new Error('NODE_EXTRA_CA_CERTS is not set, so Node will not trust the local certificate. Run the suite with `latte e2e` or `npm test`, not `npx playwright test`.');
  }

  await answers('FusionAuth', `${AUTH}/api/status`, 'Start it with `docker compose up -d` in src/main/fusionauth.');
  await answers('Mailpit', `${MAILPIT}/api/v1/info`, 'Start it with `docker compose up -d` in src/main/fusionauth.');
  await answers('The app', `${APP}/health`, 'Start it with `latte run`. A 502 means Caddy is up and the app is not.');

  rmSync(fileURLToPath(new URL('../screenshots', import.meta.url)), { recursive: true, force: true });

  await cleanup();
}
