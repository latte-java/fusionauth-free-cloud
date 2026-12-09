import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// Local settings, read from the files the stack itself reads, so the walk-through can't drift from it. The kickstart
// values are development-only seeds. They are used by the tests and never printed.
const kickstartFile = fileURLToPath(new URL('../../src/main/fusionauth/kickstart/kickstart.json', import.meta.url));
const configFile = fileURLToPath(new URL('../../src/main/resources/config.properties', import.meta.url));

const variables = (JSON.parse(readFileSync(kickstartFile, 'utf8')) as { variables: Record<string, string> }).variables;
const properties: Record<string, string> = {};
for (const line of readFileSync(configFile, 'utf8').split('\n')) {
  const match = /^([A-Za-z0-9_.]+)=(.*)$/.exec(line.trim());
  if (match) {
    properties[match[1]] = match[2];
  }
}

/** A variable from kickstart.json, such as the API key or a seeded user's password. */
export function kickstart(name: string): string {
  const value = variables[name];
  if (!value) {
    throw new Error(`Missing variable [${name}] in kickstart.json`);
  }
  return value;
}

/** A setting from the app's config.properties. */
export function config(name: string): string {
  const value = properties[name];
  if (!value) {
    throw new Error(`Missing setting [${name}] in config.properties`);
  }
  return value;
}

export const APP = kickstart('appURL');
export const AUTH = config('fusionauth.issuer');
export const CLIENT_ID = config('fusionauth.clientId');
export const MAILPIT = 'https://mail.fusionauth-free-cloud.test';
// Everything a run creates starts with this, which is how cleanup finds it.
export const PREFIX = 'e2e-';
export const EMAIL_DOMAIN = '@example.test';
