import { defineConfig } from '@playwright/test';

// Runs against the local stack as it is: FusionAuth and Mailpit from src/main/fusionauth, the local PostgreSQL, and
// the app (`latte run`), all behind Caddy at fusionauth-free-cloud.test and the names under it. Nothing is started
// here, because FusionAuth takes too long to boot for a test run to own it. The setup step checks that each one
// answers before any test starts.
export default defineConfig({
  testDir: './tests',
  globalSetup: './lib/setup.ts',
  fullyParallel: false,
  workers: 1,
  retries: 0,
  timeout: 180_000,
  expect: { timeout: 15_000 },
  reporter: [['list']],
  use: {
    viewport: { width: 1280, height: 800 },
    trace: 'retain-on-failure',
  },
});
