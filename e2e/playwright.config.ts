import { defineConfig } from '@playwright/test';
import { INSTANCE_TIMEOUT, PROVISIONING } from './lib/env';

// Runs against the local stack as it is: FusionAuth and Mailpit from src/main/fusionauth, the local PostgreSQL, and
// the app (`latte run`), all behind Caddy at fusionauth-free-cloud.test and the names under it. Nothing is started
// here, because FusionAuth takes too long to boot for a test run to own it. The setup step checks that each one
// answers before any test starts.
export default defineConfig({
  testDir: './tests',
  globalSetup: './lib/setup.ts',
  globalTeardown: './lib/teardown.ts',
  fullyParallel: false,
  workers: 1,
  retries: 0,
  // A real instance is created and deleted when the app's provisioning is on, and each can take minutes.
  timeout: PROVISIONING ? 180_000 + 2 * INSTANCE_TIMEOUT : 180_000,
  expect: { timeout: 15_000 },
  reporter: [['list']],
  use: {
    viewport: { width: 1280, height: 800 },
    trace: 'retain-on-failure',
  },
});
