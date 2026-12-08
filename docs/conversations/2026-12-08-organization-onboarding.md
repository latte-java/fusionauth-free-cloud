# Conversation: organization onboarding

| Item | Value |
|---|---|
| Date | 2026-12-08 |
| Time | 10:43 to 11:17 |
| Messages from Brian | 5 |
| Left out | Tool calls, tool results, research agent reports, and automatic system messages |

---

## Brian, 10:43:36

After the user comes back from FusionAuth from logging in or registering, we need to check if they belong to an organization. If they don't, they are forced to create one, including providing a `cloud_id`. After this form is submitted, they are taken to a page that shows the progress of their deployment in steps:

1. Creating your isolated database
2. Creating your isolated server
3. Starting up FusionAuth
4. Done!


We'll write the code to create the deployment next.

---

## Claude, 10:44:39

Still reading the web framework to see how forms, middleware, and tests work. No code written yet.

Research is done. Starting the code now: schema change first, then the pages.

The schema and model are in. Writing the services, controllers, and pages now.

The code compiles. Writing the tests now.

All 129 tests pass. Checking that the new tests fail when the code is broken, then checking the pages in the browser.

The full flow works in the browser. Cleaning up the test data I made in the dev database.

The flow is built on branch `feat/organization-onboarding`. All 129 tests pass and I walked it through in the browser. Nothing is committed.

Nothing advances a deployment yet, so the progress page stays on step 1 until the deployment code exists.

```mermaid
flowchart TD
  login["Back from FusionAuth: /account/"] --> hasOrg{"Belongs to an organization?"}
  hasOrg -- No --> form["/account/organizations/new"]
  form -- "Valid submit" --> progress["/account/deployment/progress"]
  form -- "Invalid submit" --> form
  hasOrg -- Yes --> done{"Deployment done?"}
  done -- No --> progress
  done -- Yes --> home["Account home"]
  progress -- "Polls /account/deployment/status every 2 seconds" --> done
```

## What changed

| Part | Where |
|------|-------|
| Organization and deployment checks | [OrganizationSecurity.java](src/main/java/org/lattejava/fafc/security/OrganizationSecurity.java) |
| Form: organization name and `cloud_id` | [OrganizationController.java](src/main/java/org/lattejava/fafc/controller/OrganizationController.java), [new.jte](web/templates/pages/organizations/new.jte) |
| Progress page and JSON status | [DeploymentController.java](src/main/java/org/lattejava/fafc/controller/DeploymentController.java), [progress.jte](web/templates/pages/deployment/progress.jte) |
| Polling script | [DeploymentProgress-0.1.0.js](web/static/js/DeploymentProgress-0.1.0.js) |
| Where the deployment code goes next | `create` in [DeploymentService.java](src/main/java/org/lattejava/fafc/service/DeploymentService.java) |
| New `deployments` table | [0.1.1.sql](src/main/resources/db/0.1.1.sql) |
| Routes | [Main.java](src/main/java/org/lattejava/fafc/Main.java) |

## Decisions I made

- **Deployment state is stored in a new `deployments` table**, one row per organization. The states are `CREATING_DATABASE`, `CREATING_SERVER`, `STARTING_FUSIONAUTH`, and `DONE`. Submitting the form inserts the row in the first state.
- **One organization per user through this form.** A user who already has one is sent to the account home page.
- **Any membership counts as belonging**, including a pending invitation.
- **The home page now shows the real cloud id and creation date** instead of the `acme` placeholder.
- **When the deployment is done**, the page marks all four steps done, then goes to the account home page after about a second.

## To see it

The app is running in the browser pane, logged in as the test user, on the form. To move the progress page forward by hand:

```bash
PGPASSWORD=dev psql -h 127.0.0.1 -U dev -d fusionauth_free_cloud -c "UPDATE deployments SET state = 'CREATING_SERVER'"
```

---

## Brian, 11:10:26

commit

---

## Claude, 11:10:31

All of these are from this work, so I'm committing them together.

Committed as `7e23fbc` on `feat/organization-onboarding`. The working tree is clean.

It is not pushed and not merged into `main`.

---

## Brian, 11:10:51

complete the branch

---

## Claude, 11:11:32

- Squash commit: `cdbf2ae` on `main`, pushed.
- Branch `feat/organization-onboarding` deleted. It was never on the remote.
- No simulators were deleted.

---

## Brian, 11:16:46

ll

---

## Brian, 11:17:14

Update the timesheet and export any conversations that are missing from the conversations folder.
