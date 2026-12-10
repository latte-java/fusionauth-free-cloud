import { cleanup } from './cleanup';

// Runs after the tests, whether they passed or failed, so that no run leaves an organization, an instance or a user
// behind.
export default async function teardown(): Promise<void> {
  await cleanup();
}
