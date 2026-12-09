import { readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

// Local settings, read from the files the stack itself reads, so the walk-through can't drift from it. The values are
// for local development only. They are used by the tests and never printed.
const composeFile = fileURLToPath(new URL('../../src/main/fusionauth/docker-compose.yml', import.meta.url));
const terraformFile = fileURLToPath(new URL('../../src/main/fusionauth/terraform/local/main.tf', import.meta.url));
const configFile = fileURLToPath(new URL('../../src/main/resources/config.properties', import.meta.url));

const compose = readFileSync(composeFile, 'utf8');
const terraform = readFileSync(terraformFile, 'utf8');
const properties: Record<string, string> = {};
for (const line of readFileSync(configFile, 'utf8').split('\n')) {
  const match = /^([A-Za-z0-9_.]+)=(.*)$/.exec(line.trim());
  if (match) {
    properties[match[1]] = match[2];
  }
}

/** The local default of a variable in docker-compose.yml, which is written as `NAME: ${NAME:-default}`. */
export function composeDefault(name: string): string {
  const value = new RegExp(`^\\s*${name}: \\$\\{${name}:-(.*)\\}\\s*$`, 'm').exec(compose)?.[1];
  if (!value) {
    throw new Error(`Missing default for [${name}] in docker-compose.yml`);
  }
  return value;
}

/** A value that the local Terraform root gives FusionAuth, which is written as `name = "value"`. */
export function terraformValue(name: string): string {
  const value = new RegExp(`^\\s*${name}\\s*=\\s*"(.*)"\\s*$`, 'm').exec(terraform)?.[1];
  if (!value) {
    throw new Error(`Missing value [${name}] in terraform/local/main.tf`);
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

export const API_KEY = composeDefault('KICKSTART_API_KEY');
export const APP = terraformValue('app_url');
export const AUTH = config('fusionauth.issuer');
export const CLIENT_ID = config('fusionauth.clientId');
export const MAILPIT = 'https://mail.fusionauth-free-cloud.test';
// Everything a run creates starts with this, which is how cleanup finds it.
export const PREFIX = 'e2e-';
export const EMAIL_DOMAIN = '@example.test';
