---
name: e2e-walkthrough
description: Run the Playwright walk-through of registration, cloud id selection, login and forgot password against the local stack, review the screenshots, and extend it. Use when asked to test a workflow end to end, to check pages after a theme, template or kickstart change, or before a person click-tests.
---

# End-to-end walk-through

`e2e/` holds a Playwright suite that walks the real workflows in a browser against the local stack and saves a screenshot of every page. It is the systematic check for anything a person would otherwise click through. It is Node, kept to that directory, and is not part of `latte test`.

## Before running

All of these must be up. The suite checks each one first and stops with the fix if one is missing.

- The local names resolve: `src/main/fusionauth/check-hosts.sh` exits with 0. If it does not, it prints a `sudo` command that adds them to `/etc/hosts`. Give that command to the person to run, because it needs their password. `src/main/fusionauth/setup.sh` must also have been run once on the machine (see "One-time setup" in the README).
- The docker stack in `src/main/fusionauth` (Caddy, FusionAuth, its database and search, Mailpit): `docker ps` shows five `fusionauth-free-cloud-*` containers. Caddy needs ports 80 and 443, so another local stack that holds them must be stopped first.
- The local PostgreSQL on `127.0.0.1:5432` with the `fusionauth_free_cloud` database (`latte main-database` creates it, and drops it first if it exists).
- The app on port 8080, started with `latte run` from the project root. It is a long-running server, so start it the way this environment runs servers (in the Claude desktop app, a `.claude/launch.json` entry that runs `latte run` on port 8080, started with the Browser pane's `preview_start`), not as a blocking shell command. Restart it after any Java change.
- `curl -s https://app.fusionauth-free-cloud.test/health` returns `OK`. A 502 means Caddy is up and the app is not.

## Run

`latte e2e` from the project root. One run takes under a minute. The first run on a machine installs the npm packages and Chromium.

To run it by hand, or one spec: `npm test` or `npm test -- tests/<spec>` in `e2e/`. Not `npx playwright test`, because the npm script is what makes Node trust the mkcert root CA.

The suite reads its settings from the files the stack reads: `kickstart.json` for the API key and addresses, and `src/main/resources/config.properties` for the database (`lib/env.ts`). Don't print values from them.

Each run first deletes what earlier runs made: organizations whose cloud id starts with `e2e-`, and `e2e-…@example.test` users in FusionAuth (`lib/setup.ts`). The latest run's data stays so it can be inspected.

## Review

- Judge the FusionAuth hosted pages from these screenshots, not from the Claude desktop app's Browser pane. The pane blocks the requests those pages make to `app.fusionauth-free-cloud.test` for the logo, hero image, background pattern and fonts (`net::ERR_BLOCKED_BY_CLIENT` in its console), so they look broken there when they are not.
- Screenshots are in `e2e/screenshots/`, numbered in the order the pages were seen. Read the ones a change could have touched, and always the FusionAuth hosted pages after a theme change.
- The last assertion fails on any script error, console error or 5xx response collected along the way. Treat each as a finding and trace it. Don't filter one out unless the step causes it on purpose.
- Soft assertions let the run continue past a failure, so one run reports every broken step.
- A passing run only says the path works. Looking at the screenshots is how layout and copy problems are found.

## What it covers

`tests/account-path.spec.ts`: the login page and its layout control, registration and its error state, the create organization form and its error state, the deployment progress page following the deployment to done, the account home, FusionAuth's account page, log out and back in, a wrong password, forgot password through the email and back to logged in, the OAuth error page and its details toggle, and phone-width shots.

Nothing creates an instance yet, so the spec moves the deployment along with SQL (`lib/db.ts`). Replace that step when deployment is real.

FusionAuth's account edit, two-factor and passkey pages need a license the local instance does not have, so they are not walked.

## Extending it

- Add a workflow as a new spec in `e2e/tests/`, or a step in the existing one if it needs the same person. Follow the `person()`, `logIn()` and `shot()` helpers' pattern.
- Emails come from Mailpit through `lib/mail.ts` (`clearMail`, `waitForLink`, `htmlView`). `waitForLink` takes links to ignore, for flows that send a second mail to the same address. The inbox is at https://mail.fusionauth-free-cloud.test.
- Everything a run creates must start with `e2e-` so cleanup finds it.
- A one-off probe (tracing an error, screenshotting an email) can be a temporary spec in `e2e/tests/`. Delete it afterwards. Running any spec triggers the cleanup.

## Changes to FusionAuth content

The theme and email templates live in `src/main/fusionauth/kickstart/`. Kickstart only runs on an empty database, so after editing them recreate FusionAuth, then rerun the walk-through:

```bash
docker compose --project-directory src/main/fusionauth down -v
```

```bash
docker compose --project-directory src/main/fusionauth up -d --wait
```

This wipes every local FusionAuth user. The app's database is separate and keeps its organizations, whose owners no longer exist, so run `latte main-database` as well if that matters.
