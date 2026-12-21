# FusionAuth Free Cloud

The account app for FusionAuth Free Cloud. Users register and log in with FusionAuth, then manage their Free Cloud
instance.

## One-time setup

The local stack is served over https at `fusionauth-free-cloud.test` and names under it. Caddy, in the docker stack,
terminates TLS with a certificate from [mkcert](https://github.com/FiloSottile/mkcert) and proxies to the app,
FusionAuth and Mailpit.

1. Install mkcert and OpenTofu:

   ```bash
   brew install mkcert nss opentofu
   ```

2. Point the local names at your machine. This needs your password, so an agent cannot run it for you:

   ```bash
   sudo sh -c 'echo "127.0.0.1 fusionauth-free-cloud.test auth.fusionauth-free-cloud.test mail.fusionauth-free-cloud.test" >> /etc/hosts'
   ```

3. Run the setup script. It installs the mkcert root CA into the system, Firefox and Java trust stores, creates the
   certificate in `src/main/fusionauth/certs`, and creates `src/main/fusionauth/.env`. It is safe to run again.

   ```bash
   src/main/fusionauth/setup.sh
   ```

`src/main/fusionauth/check-hosts.sh` checks step 2 by itself. When a name is missing it prints the command that adds
it and exits with 1. `latte check-hosts` runs it, and `latte run`, `latte test`, `latte e2e` and `latte fusionauth`
depend on that target, so they stop before doing anything else when a name is missing. `setup.sh` runs it as well.

Caddy listens on ports 80 and 443, so stop any other local stack that holds them before starting this one.

## Running locally

Start FusionAuth, Mailpit and Caddy:

```bash
cd src/main/fusionauth
docker compose up -d
```

Configure FusionAuth. This waits for FusionAuth to start, then creates the theme, the application and the users with
Terraform. See [FusionAuth configuration](#fusionauth-configuration):

```bash
latte fusionauth
```

Create the database. This needs a local PostgreSQL on `127.0.0.1:5432` with a `postgres` superuser. It drops and
recreates `fusionauth_free_cloud` and grants it to the `dev` role (password `dev`):

```bash
latte main-database
```

Start the app from the root of the project. It applies the SQL migrations in `src/main/resources/db` on startup:

```bash
latte run
```

| What                | Where                        |
|---------------------|------------------------------|
| App                 | https://fusionauth-free-cloud.test (`latte run` listens on port 8080, behind Caddy) |
| Database            | `jdbc:postgresql://127.0.0.1:5432/fusionauth_free_cloud` |
| FusionAuth          | https://auth.fusionauth-free-cloud.test       |
| Mailpit             | https://mail.fusionauth-free-cloud.test (every email FusionAuth sends lands here) |
| FusionAuth admin    | `admin@fusionauth.io` / `password` |
| Ordinary user       | `test@fusionauth.io` / `password`  |

### FusionAuth configuration

FusionAuth is configured with [OpenTofu](https://opentofu.org) and the FusionAuth Terraform provider, the same way
locally and in production.

| Where                                         | What it is                                                           |
|-----------------------------------------------|----------------------------------------------------------------------|
| `src/main/fusionauth/kickstart/kickstart.json` | Creates the API key on the first boot, and nothing else. Terraform cannot create the first key. It is a key manager, so that Terraform can create the account app's key with it |
| `src/main/fusionauth/terraform/configuration` | The theme, email template, tenant, application, roles and users. Shared by both roots |
| `src/main/fusionauth/terraform/local`         | The local values. `latte fusionauth` applies it                      |
| `src/main/fusionauth/terraform/production`    | The production values. Its secrets are variables without defaults    |
| `src/main/fusionauth/theme`, `email`          | The theme's templates and stylesheet, and the email templates        |

```mermaid
flowchart LR
  up["docker compose up -d"] --> ks["Kickstart<br/>creates the API key"] --> tf["latte fusionauth<br/>tofu apply"] --> ready["FusionAuth<br/>is configured"]
  change["Change a template<br/>or a .tf file"] --> tf
```

- A FusionAuth that first booted before the kickstart key was a key manager needs one step by hand, or Terraform
  fails with a 401 when it creates the account app's API key: log in to FusionAuth as its admin, open
  **Settings > API Keys**, edit the kickstart key, and turn on **Key manager**. This applies to production too.
- After changing the theme, an email template, or a `.tf` file, run `latte fusionauth` again. FusionAuth keeps
  running and keeps its users.
- To start over, recreate FusionAuth with `docker compose down -v && docker compose up -d`, then run
  `latte fusionauth`. Terraform notices that everything is gone and creates it again.
- Change FusionAuth's configuration in the `.tf` files, not in its admin UI. The next apply puts back whatever the
  files say.
- The API key comes from the `KICKSTART_API_KEY` variable of the FusionAuth container. `docker-compose.yml` gives it
  the local key as a default. Production sets its own.
- The Terraform state is a file next to each root, and git ignores it. The production state holds the production
  secrets.

The default tenant exists before Terraform runs, so each root imports it. The provider sends the whole tenant and
the whole application on every change, with its own default for each setting that the `.tf` files leave out. Where
its default differs from FusionAuth's, the files name the setting. After a FusionAuth or provider upgrade, read the
plan for the tenant and the application before applying it.

### Themes

Terraform creates the `FusionAuth Free Cloud` theme next to FusionAuth's default theme and assigns it to the tenant.

| Theme                 | In `configuration/fusionauth.tf` | Looks like                                           |
|-----------------------|----------------------------------|------------------------------------------------------|
| FusionAuth Free Cloud | `fusionauth_theme.main.id`       | Split login and registration pages, account pages in the app shell |
| FusionAuth (default)  | `local.default_theme_id`         | The stock FusionAuth pages                           |

To switch, set `theme_id` of `fusionauth_tenant.default` to one of them and run `latte fusionauth`.

The theme is five files in `src/main/fusionauth/theme`. Every other template is copied from the default theme.
The templates are styled with Tailwind classes that start with `fafc:`. See [Styles](#styles).

| File                  | What it is                                                                                |
|-----------------------|-------------------------------------------------------------------------------------------|
| `helpers.ftl`         | The default helpers template with the layout macros changed. Its header lists which ones.  |
| `oauth2Authorize.ftl` | The default login template with its own heading and registration link.                     |
| `oauth2Error.ftl`     | The error page, with a neutral panel and the JSON error body behind a toggle.              |
| `oauth2Register.ftl`  | The default registration template with its login link worded like the login page's.        |
| `stylesheet.css`      | Built by `latte css` from `src/main/tailwind/theme.css`. Do not edit it by hand.            |

The theme loads its images and fonts from the app at the `app_url` value of the Terraform root, so the app must be
running for them to show.

The login pages are served by `auth.fusionauth-free-cloud.test` and those files by `fusionauth-free-cloud.test`.
The Browser pane of the Claude desktop app blocks requests from one of these names to the other, so there the logo,
the hero image, the background pattern and the fonts are missing and the console shows `net::ERR_BLOCKED_BY_CLIENT`.
Nothing is wrong with the theme. Check it in Chrome or Safari, or in the walk-through's screenshots.

- FusionAuth names Inter as its font but does not serve it, and its icons are Font Awesome 4. `helpers.ftl` declares
  the app's Inter and Font Awesome 6 fonts, so the theme's pages look the same as the app's own pages.
- The theme's own icons carry the `fafc-icon` class, which draws them with Font Awesome 6. FusionAuth's own icons
  keep Font Awesome 4.
- A browser only uses a font from another site if the response allows it, so the app answers requests under
  `/static/fonts/` and `/static/webfonts/` with `Access-Control-Allow-Origin: *` (`FontCORS`).

The app's own pages that belong to the same flow use the JTE layout `web/templates/layout/split.jte`, which draws the
same branding panel, steps, and form as the theme's registration page. "Create your organization" is the second step,
and the page that waits for the instance to be created is the third.

| File                                 | What it is                                                              |
|--------------------------------------|-------------------------------------------------------------------------|
| `web/templates/layout/split.jte`     | The layout. `step` picks the active step, and `0` hides the steps        |
| `web/templates/layout/brand-panel.jte` | The branding panel                                                    |
| `web/templates/layout/stepper.jte`   | The steps: Account, Cloud id, Instance                                  |
| `web/static/js/LayoutFlip-0.1.0.js`  | The control that swaps the two halves                                   |

### Pages

| Path          | Needs a login | What it is                                                                  |
|---------------|---------------|-----------------------------------------------------------------------------|
| `/`           | No            | The brochure page. It tells a visitor what Free Cloud is and how to start   |
| `/build-time` | No            | The time it took to build this system, from `docs/timesheet.csv`            |
| `/register`   | No            | Starts a registration at FusionAuth. A logged in user is sent to the account |
| `/account/`   | Yes           | The account. A visitor that is not logged in is sent to the login page      |

The brochure page is `web/templates/pages/brochure.jte`. It has the look of the theme. Its "Get started" buttons lead to `/register` and its log in links to `/account/`. Logging out ends on the
brochure page.

Each public page has Open Graph tags, so a link to it shows as a card with a picture in a chat app or on a social site.

| Part       | Where                                                                                   |
|------------|-----------------------------------------------------------------------------------------|
| The tags   | `web/templates/layout/open-graph.jte`. The addresses in them are always at the production domain |
| The images | `web/static/images/og/<page>.png`, 1200 by 630, committed                               |
| The maker  | `e2e/og/images.mjs` takes a picture of `e2e/og/card.html` for each page                  |

The cost and build time images show figures that `latte og-images` reads from the running app. Run it again when the
timesheet or the cost model changes a figure on an image.

`/register` is the login start pointed at FusionAuth's registration page, `/oauth2/register`, which takes the same
request as the login page. `RegistrationStart` holds it.

### Styles

Every page is styled with [Tailwind](https://tailwindcss.com) 4 utility classes in its template. There is no
hand-written stylesheet for the app. The Tailwind project is `src/main/tailwind`.

| File                         | What it is                                                                        |
|------------------------------|-----------------------------------------------------------------------------------|
| `tokens.css`                 | The colors, fonts, shadows, and the brand background that both stylesheets share  |
| `app.css`                    | The app's stylesheet. It reads the classes in `web/templates` and `web/static/js` |
| `theme.css`                  | The theme's stylesheet. It reads the classes in the theme's `.ftl` files          |
| `fontawesome-6.7.2.min.css`  | Font Awesome, which the build puts into the app's stylesheet                      |

`latte css` builds two files, and both are committed, so `latte build`, the Docker image, and the FusionAuth
configuration need no Node.

| Built file                                           | Used by                                    |
|------------------------------------------------------|--------------------------------------------|
| `web/static/css/app.css`                             | Every page of the app                      |
| `src/main/fusionauth/theme/stylesheet.css`           | The FusionAuth theme, through Terraform    |

- Tailwind only writes the classes it finds in the templates. Run `latte css` after adding or changing a class, and
  commit the built files with the template.
- The Tailwind version is pinned to the one FusionAuth's own stylesheet is built with, so a class means the same in the
  app and in the theme.
- The theme's classes start with `fafc:`, as in `fafc:flex`. FusionAuth's pages load FusionAuth's own Tailwind
  stylesheet as well, and the prefix keeps the theme's classes from overriding FusionAuth's.
- `theme.css` also holds a few plain rules for markup that FusionAuth's built-in templates write, which cannot carry
  the theme's classes.
- A changed theme stylesheet reaches a running FusionAuth with `latte fusionauth`.

### FusionAuth admin UI

The admin UI of FusionAuth is restyled to look like the app. The work is done in a working copy of FusionAuth in
`.fusionauth`, which is not committed. The files that differ from the ones FusionAuth ships are committed as an
overlay, and the image of the customer instances copies the overlay over FusionAuth's files.

See the [mobile review checklist](src/main/fusionauth/admin-ui/README.md#mobile-review) for phone testing and the
Playwright checks for dialogs, field sizes and overflow.

| Part                            | Where                                                                          |
|---------------------------------|--------------------------------------------------------------------------------|
| The overlay                     | `src/main/fusionauth/admin-ui/web`. `collect.sh` writes it. Do not edit it     |
| The FusionAuth version          | `src/main/fusionauth/admin-ui/VERSION`                                         |
| The working copy                | `.fusionauth`, the extracted `fusionauth-app-<version>.zip` plus the overlay   |
| The templates                   | `.fusionauth/fusionauth-app/web/templates` and `web/control-templates`         |
| FusionAuth's shipped stylesheet | `.fusionauth/original/fusionauth-admin.css`, an untouched copy                 |
| The Tailwind input              | `src/main/tailwind/admin.css`                                                  |
| The built stylesheet            | `.fusionauth/fusionauth-app/web/static/css/entrypoints/fusionauth-admin.css`   |

```mermaid
flowchart LR
  setup["setup.sh<br/>fills .fusionauth"] --> edit["Edit in .fusionauth,<br/>with the watcher running"] --> collect["collect.sh<br/>writes the overlay"] --> commit["Commit"] --> build["build-fusionauth.sh<br/>pushes the image"] --> deploy["deploy-app.sh<br/>uses the image"]
```

On a new machine, from the project root:

1. Fill `.fusionauth`:

   ```bash
   src/main/fusionauth/admin-ui/setup.sh
   ```

2. Create its database in the local PostgreSQL:

   ```bash
   psql -d postgres -c "create role fusionauth login password 'fusionauth'" -c "create database fusionauth_admin_ui owner fusionauth"
   ```

3. Point it at that database, at ports 9031 and 9032, and at `src/main/fusionauth/admin-ui/kickstart.json`:

   ```bash
   perl -pi -e 's#^database\.url=.*#database.url=jdbc:postgresql://localhost:5432/fusionauth_admin_ui#; s#^fusionauth-app\.http\.port=.*#fusionauth-app.http.port=9031#' .fusionauth/config/fusionauth.properties
   ```

   ```bash
   printf '%s\n' fusionauth-app.http-local.port=9032 fusionauth-app.silent-mode=true "fusionauth-app.kickstart.file=$PWD/src/main/fusionauth/admin-ui/kickstart.json" >> .fusionauth/config/fusionauth.properties
   ```

4. Start it with the `admin-ui` entry of `.claude/launch.json`, or with `.fusionauth/fusionauth-app/bin/start.sh`.
   The first start creates the schema, and the kickstart creates `admin@fusionauth.io` and `test@fusionauth.io`,
   both with the password `password`.

5. Log in at http://localhost:9031/admin.

- `setup.sh` keeps `fusionauth.properties`, so steps 2 and 3 are done once.
- The ports are not FusionAuth's 9011 and 9012, so this FusionAuth can run next to any other local FusionAuth. The
  kickstart calls the API on the second port. When another FusionAuth holds that port, the calls reach it and fail
  with 401.
- The kickstart only runs on an empty database. To start over, stop this FusionAuth, drop and create
  `fusionauth_admin_ui` again, and start it.

| Task                                        | Command                                                          |
|---------------------------------------------|------------------------------------------------------------------|
| Fill `.fusionauth`, on a new machine or after pulling a changed overlay | `src/main/fusionauth/admin-ui/setup.sh` |
| Start this FusionAuth                       | `.fusionauth/fusionauth-app/bin/start.sh`, from the project root |
| Rebuild the stylesheet on every template change | `npm run watch:admin`, in `src/main/tailwind`                |
| Build the stylesheet once                   | `npm run build:admin`, in `src/main/tailwind`                    |
| Copy the changes into the overlay           | `src/main/fusionauth/admin-ui/collect.sh`                        |
| Move to another FusionAuth version          | `src/main/fusionauth/admin-ui/upgrade.sh 1.72.0`                 |

- `collect.sh` builds the stylesheet, then puts every file under `.fusionauth/fusionauth-app/web` that differs from
  FusionAuth's into the overlay. Run it before every commit of admin UI work.
- `setup.sh` and `upgrade.sh` stop if `.fusionauth` holds a change that the overlay does not, or if this FusionAuth
  is running.
- `upgrade.sh` merges FusionAuth's changes into each overlay file, and lists the files where both sides changed the
  same lines. Fix those in `.fusionauth`, check the tokens in `admin.css` against the new shipped stylesheet, then run
  `collect.sh`.
- The overlay cannot remove a file that FusionAuth ships.
- The files in the overlay are FusionAuth's. See `src/main/fusionauth/admin-ui/README.md`.

- FusionAuth ships its stylesheet built, without its Tailwind project. `admin.css` starts from the shipped file and
  adds the classes the templates use, the app's font, colors and shadows, and a few plain rules.
- The watcher does not see a change to `admin.css` itself. Restart it, or run `npm run build:admin`.
- A changed template shows within 10 seconds. FusionAuth checks its templates that often in the `development` runtime
  mode that `.fusionauth` runs in.
- Outside production the stylesheet's address changes on every page load, so a page always gets the latest build. A
  script's address only changes when `collect.sh` writes the overlay's hash into `admin.ftl`, so until then a changed
  script may need a hard reload.
- This FusionAuth runs at `http://localhost:9031` on the local PostgreSQL database `fusionauth_admin_ui`. Its settings
  are in `.fusionauth/config/fusionauth.properties`.
- The Inter fonts and the brand pattern are copies of the ones in `web/static`. They are part of the overlay.

## Targets

| Task                         | Command               |
|------------------------------|-----------------------|
| Compile and JAR              | `latte build` (runs `codegen` first) |
| Run the tests                | `latte test` (FusionAuth and PostgreSQL must be running) |
| Run the browser walk-through | `latte e2e` (FusionAuth, Mailpit, PostgreSQL and the app must be running) |
| Check the local names        | `latte check-hosts` (`run`, `test`, `e2e` and `fusionauth` depend on it) |
| Run the web server           | `latte run`           |
| Configure the local FusionAuth | `latte fusionauth` (FusionAuth must be running. Needs OpenTofu) |
| Build the stylesheets        | `latte css` (needs Node) |
| Make the share images        | `latte og-images` (the app must be running. Needs Node) |
| Build `build/bundle`         | `latte bundle`        |
| Recreate the main database   | `latte main-database` |
| Recreate the test database   | `latte test-database` (`latte test` runs it) |
| Regenerate the jOOQ classes  | `latte codegen`       |

## Browser walk-through

`e2e/` holds a Playwright suite that starts at the brochure page, registers a user, chooses a cloud id, logs out and
back in, and resets a password through the email, in a real browser against the local stack. It saves a screenshot of every page to `e2e/screenshots`.
It needs Node and is not part of `latte test`.

```bash
latte e2e
```

The first run installs the npm packages and Chromium. Each run deletes what earlier runs created: organizations whose
cloud id starts with `e2e-` and `e2e-…@example.test` users.

## Database

| Item            | Where                                                              |
|-----------------|--------------------------------------------------------------------|
| Migrations      | `src/main/resources/db/<semver>.sql`, applied in order on startup  |
| Generated code  | `src/main/java/org/lattejava/fafc/db/jooq` (do not edit by hand)   |
| jOOQ settings   | `src/main/jooq/codegen.xml`                                        |
| Data access     | `org.lattejava.fafc.db.DatabaseService`                            |

To change the schema:

1. Add a new, higher-versioned file to `src/main/resources/db`. Never edit a migration that has been applied. Its
   checksum is stored in the `versions` table and a changed file fails the next startup.
2. Run `latte codegen`. It builds the `fusionauth_free_cloud_schema` database from the migrations and regenerates the
   jOOQ classes.

## Creating instances in AWS

`ProvisioningService` creates a FusionAuth instance when an organization is created. It is off by default, and then a
deployment stays on its first step.

```mermaid
flowchart LR
  tenant["1. Create the tenant<br/>CloudFront"] --> db["2. Database and role<br/>RDS, over JDBC"] --> k8s["3. Namespace, Secret, Deployment,<br/>Service, policies<br/>EKS"] --> wait["4. Wait for<br/>FusionAuth"] --> cf["5. Wait for the tenant<br/>CloudFront"] --> dns["6. Cloud id CNAME<br/>Route 53"] --> done["Done"]
  wait --> setup["Show First Time Setup<br/>instance database, then<br/>start the pod again"] --> done
```

CloudFront takes longer to deploy a tenant than every other step, and the tenant needs nothing from them. So the app
creates the tenant first, CloudFront deploys it while the database and the pod are made, and the app only waits for
it at the end. If a later step fails, the tenant stays, and the next try finds it.

The app waits for the pod and for CloudFront to deploy the tenant. It does not wait for the cloud id CNAME to reach
every Route 53 name server, which takes up to about a minute. The zone has the wildcard record
`*.fusionauth-free.cloud` (`src/main/terraform/edge.tf`), which sends every cloud id name to the same CloudFront, so
the name resolves while the CNAME spreads. Without that wildcard, a visitor who opens a new instance early could get
"not found" from DNS, and their resolver would remember it.

The app must run where it can reach the RDS instance and the private EKS API, and as the IAM role
`fafc-account-app`. `src/main/terraform/app.tf` gives that role to the service account `account-app` in the namespace
`account-app`.

Set these in the environment or in `~/.config/latte/fusionauth-free-cloud/config.properties`, never in the project.
`tofu output` in `src/main/terraform` prints the values.

| Setting                                        | Value                                                        |
|------------------------------------------------|--------------------------------------------------------------|
| `provisioning.enabled`                         | `true`                                                       |
| `provisioning.apiKey.secretARN`                | Output `api_key_secret_arn`. The key that encrypts each instance's API key in the `deployments` table is read from this secret |
| `provisioning.aws.region`                      | `us-east-2`                                                  |
| `provisioning.cloudfront.connectionGroupId`    | Output `connection_group_id`                                 |
| `provisioning.cloudfront.distributionId`       | Output `distribution_id`                                     |
| `provisioning.database.secretARN`              | Output `db_admin_secret_arn`. The admin username and password are read from this secret for every instance |
| `provisioning.database.url`                    | `jdbc:postgresql://<db_endpoint>/postgres?sslmode=require`   |
| `provisioning.email.host`                      | The name of the email relay. Not needed: the default is `smtp.mail-relay.svc.cluster.local` |
| `provisioning.email.identityARN`               | Output `mail_identity_arn`. Without it, new instances get no email settings. See [Email relay](#email-relay) |
| `provisioning.fusionauth.image`                | The line that `build-fusionauth.sh` prints                   |
| `provisioning.kubernetes.certificateAuthority` | Output `cluster_certificate_authority`                       |
| `provisioning.kubernetes.cluster`              | Output `cluster_name`                                        |
| `provisioning.kubernetes.url`                  | Output `cluster_endpoint`                                    |
| `provisioning.license.secretARN`               | Output `license_secret_arn`. The FusionAuth license key of every new instance is read from this secret. See [License key](#license-key) |
| `provisioning.route53.zoneId`                  | Output `zone_id`                                             |

Provisioning also uses `fusionauth.apiKey` and `fusionauth.issuer`. The app creates one application in that FusionAuth
for each instance, and registers the members of the organization with it. The members log in to their instance with
it. See `docs/design/2026-12-11-instance-login-design.md`.

Optional settings:

| Setting                                    | Default                | Purpose                                             |
|--------------------------------------------|------------------------|-----------------------------------------------------|
| `provisioning.apiKey.encryptionKey`        | None                   | The key that encrypts each instance's API key, when no secret is named: 32 random bytes as Base64. For a local run |
| `provisioning.claimSeconds`                | `120`                  | How long an app process keeps its claim on an instance without renewing it. If the process stops, another one takes the work over after this long |
| `provisioning.database.instanceURL`        | `provisioning.database.url` | The JDBC URL that instances use to reach the database server. Set it when the app reaches the server at another address, such as a tunnel |
| `provisioning.database.username`, `provisioning.database.password` | None | The admin login, when no secret is named. For a local PostgreSQL |
| `provisioning.license.key`                 | None                   | The FusionAuth license key of every new instance, when no secret is named. For a local run. With neither, instances have no license |
| `provisioning.kubernetes.gatewayName`      | None                   | The gateway that routes to instances. Without it no HTTPRoute is created, and nothing outside the cluster reaches an instance |
| `provisioning.kubernetes.gatewayNamespace` | `envoy-gateway-system` | The only namespace allowed to call an instance      |
| `provisioning.kubernetes.vpcCIDR`          | `10.0.0.0/16`          | Instances may reach this range only for the database |
| `provisioning.pollIntervalMilliseconds`    | `2000`                 | Wait between checks of a pod, a tenant, or a deleted DNS record |
| `provisioning.retryIntervalMilliseconds`   | `30000`                | How often the app looks for unfinished work, and the wait before the first new try of work that failed |
| `provisioning.timeoutSeconds`              | `900`                  | Longest wait for each of those                      |

The Kubernetes objects are the manifests in `src/main/resources/kubernetes`.

### First Time Setup

A new instance shows FusionAuth's First Time Setup to its first admin. Kickstart always marks First Time Setup as
complete when it ends, and FusionAuth has no setting or API that changes that. So the app changes it in the
instance's own database, while the DNS steps run:

1. It waits for Kickstart to finish. Kickstart marks First Time Setup as complete after its last request.
2. It sets `firstTimeSetup.complete` to `false` in the JSON of the `data` column of FusionAuth's `instance` table.
3. It starts the pod again, because FusionAuth only reads that row when it starts, and waits for the new pod.
   Kubernetes starts the new pod before it stops the old one.

- This reaches into FusionAuth's database, which FusionAuth does not support. Check it after every change of
  `src/main/fusionauth/admin-ui/VERSION`. It was written against 1.72.0.
- If Kickstart never finishes, or the change fails, the error is logged and the instance is still created. It then
  shows no First Time Setup.
- If the pod cannot be started again, creation fails on the DNS step and is tried again like any other step.

### Failures and more than one app process

Creating and deleting run in the background. This is what keeps them safe and makes them finish:

| Case                                         | What the app does                                                              |
|----------------------------------------------|--------------------------------------------------------------------------------|
| A step fails                                 | The error is logged. A timer starts the work again from the first step. The wait doubles after each failure in a row, from `provisioning.retryIntervalMilliseconds` up to 15 minutes |
| A status check fails during a wait           | The check is tried again. The wait gives up after 5 failed checks in a row     |
| Two app processes run                        | A process claims a deployment in the database before it works on it (`deployments.claimed_by`), and renews the claim while it works. The other process skips it |
| The process that holds a claim stops         | It releases the claim when it shuts down. If it cannot, the claim ends after `provisioning.claimSeconds`, and the timer of another process takes the work over |
| The cloud name already has a DNS record      | The record is never replaced. Creation stops with an error unless the record already points at this instance |

### Deleting an instance

An owner deletes their instance with the "Delete instance" button on the account home page. The deployment moves to
the `DELETING` state, and the app removes everything in the background:

```mermaid
flowchart LR
  dns["1. Cloud id CNAME<br/>Route 53"] --> cf["2. Tenant: turn off, then delete<br/>CloudFront"] --> k8s["3. Namespace<br/>EKS"] --> db["4. Database and role<br/>RDS"] --> org["5. Organization<br/>account database"]
```

Every step can be run again. A deletion that failed or was interrupted is started again by the timer. The data in the
instance's database cannot be recovered. With provisioning off, the button only deletes the organization.

### FusionAuth image

The customer instances run FusionAuth with the restyled admin UI of `src/main/fusionauth/admin-ui`. Build that image
and push it to ECR, then set `provisioning.fusionauth.image` to the line it prints:

```bash
src/main/scripts/build-fusionauth.sh
```

- The tag is the FusionAuth version and a hash of the overlay, such as `1.70.1-0123456789ab`. Every change to the
  overlay gets a new tag, because a node never pulls a tag it already holds.
- `deploy-app.sh` works out the same tag, so run `build-fusionauth.sh` before it after every change to the overlay.
- The production FusionAuth of the account app runs the stock image. `mirror-fusionauth.sh <version>` copies that from
  Docker Hub to ECR.

When the app starts, it applies a DaemonSet that keeps that image on every node, so a new instance starts without
pulling it.

### License key

Every new instance gets the same FusionAuth license key. The kickstart file activates it when the instance first
starts.

```mermaid
flowchart LR
  sm["Secrets Manager<br/>fafc/license-key"] --> app["Account app<br/>reads it by ARN"] --> ks["Instance Secret<br/>fusionauth-kickstart"] --> env["Pod variable<br/>KICKSTART_LICENSE_ID"] --> file["kickstart.json<br/>licenseId"]
```

Terraform creates the secret without a value, so the key is in neither the repository nor the Terraform state. Set
the key once, and again to change it:

```bash
aws secretsmanager put-secret-value --secret-id fafc/license-key --secret-string <key>
```

- The app reads the secret for each new instance, so a new key is used without a deploy.
- While the secret has no value, instances are created without a license.
- The kickstart file only runs on an empty database, so an instance that already exists keeps the license it has.

### Gateway

A request reaches an instance through CloudFront, the internal ALB, and then the gateway, which picks the instance by
the host name. Install the gateway once for a cluster, with `helm` and `kubectl` pointed at the cluster:

```bash
src/main/scripts/install-gateway.sh
```

| Installed                    | Purpose                                                                          |
|------------------------------|----------------------------------------------------------------------------------|
| AWS Load Balancer Controller | Keeps the IP addresses of the gateway pods registered in the ALB target group     |
| Envoy Gateway                | Runs the gateway, and brings the Gateway API                                      |
| Gateway `fusionauth`         | Three Envoy pods, one per zone. The app adds one HTTPRoute to it for each instance |

Then set `provisioning.kubernetes.gatewayName` to `fusionauth`. The settings and manifests are in
`src/main/kubernetes`. To upgrade, change the version in the script and run it again.

### Production FusionAuth

The FusionAuth that the account app logs its users in with runs in the same cluster as the customer instances, at
`https://auth.fusionauth-free.cloud`.

| Part                        | Where                                                              |
|-----------------------------|--------------------------------------------------------------------|
| CloudFront tenant `auth`    | `src/main/terraform/edge.tf`                                       |
| Namespace `auth`: Deployment, Service, HTTPRoute, NetworkPolicy | `src/main/kubernetes/auth.yaml`   |
| Database and role `auth`, Secret `fusionauth`, ConfigMap `kickstart` | `src/main/scripts/install-auth.sh` creates them |
| Theme, tenant, application, admin user | `src/main/fusionauth/terraform/production`              |

```mermaid
flowchart LR
  tenant["tofu apply<br/>src/main/terraform"] --> install["install-auth.sh"] --> ks["Kickstart<br/>creates the API key"] --> tf["tofu apply<br/>terraform/production"]
```

1. Apply `src/main/terraform`, which creates the tenant.
2. Open the two SSM tunnels of [Running the app on your own machine](#running-the-app-on-your-own-machine), point
   `kubectl` at the cluster, and run:

   ```bash
   src/main/scripts/install-auth.sh
   ```

3. Create `src/main/fusionauth/terraform/production/terraform.tfvars`, which git ignores, with `admin_email`,
   `admin_password`, `api_key`, `app_api_key`, `client_secret`, `smtp_username` and `smtp_password`. `app_api_key` is a
   long random value that you make up. The API key is in the Secret:

   ```bash
   kubectl get secret fusionauth --namespace auth --output 'jsonpath={.data.api-key}' | base64 --decode
   ```

4. Run `tofu init` and `tofu apply` in `src/main/fusionauth/terraform/production`.

- Run the script again after changing `auth.yaml` or the FusionAuth version in the script. Run step 4 again after
  changing the theme, an email template, or a `.tf` file.
- Email is not set up. `smtp_username` and `smtp_password` are placeholders, so the forgot password email is not
  sent.
- The account app's `FUSIONAUTH_CLIENTSECRET` must be the `client_secret` of `terraform.tfvars`, and its
  `FUSIONAUTH_APIKEY` must be the `app_api_key`. `deploy-app.sh` reads both from that file.

### Production account app

The account app runs in the same cluster, at the bare domain, `https://fusionauth-free.cloud`.

| Part                        | Where                                                              |
|-----------------------------|--------------------------------------------------------------------|
| CloudFront tenant `app`, the bare domain's alias records, and the bare domain on the certificate | `src/main/terraform/edge.tf` |
| ECR repository `fusionauth-free-cloud/account-app` | `src/main/terraform/cluster.tf`                     |
| Namespace `account-app`: ServiceAccount, Deployment, Service, HTTPRoute, NetworkPolicy | `src/main/kubernetes/account-app.yaml` |
| Image, database and role `fusionauth_free_cloud`, Secret `account-app` | `src/main/scripts/deploy-app.sh` creates them |

```mermaid
flowchart LR
  bundle["latte bundle"] --> image["docker build<br/>push to ECR"] --> db["Database<br/>and role"] --> secret["Secret<br/>with the settings"] --> apply["kubectl apply<br/>and wait"]
```

Deploy, for the first time and after every change, with `kubectl` pointed at the cluster:

```bash
src/main/scripts/deploy-app.sh
```

- The script runs every step of the diagram. Run it after [Production FusionAuth](#production-fusionauth), because
  it reads the client secret from that `terraform.tfvars`.
- The script opens an SSM tunnel that is not open, and closes the ones it opened when it ends. It leaves a tunnel
  that was already open alone. `kubectl` still needs the `/etc/hosts` line of
  [Running the app on your own machine](#running-the-app-on-your-own-machine).
- The image tag is the git commit. Files that are changed but not committed add the time to the tag.
- Every setting of the app is an environment variable in the Secret `account-app`. The script writes the Secret
  from the outputs of `src/main/terraform`, and the pods are replaced when a setting changes.
- The AWS account is a "Project" account, and there the CloudFront API rejects a new certificate with
  `InvalidViewerCertificate`, on the distribution and on a tenant. When `tofu apply` replaces the distribution's
  certificate and fails with that error, choose the new certificate for the distribution in the CloudFront console,
  then run `tofu apply` again.
- Two pods run. See [Failures and more than one app process](#failures-and-more-than-one-app-process).

### Email relay

New instances send email through a relay in the cluster, which sends through Amazon SES. The design is in
[docs/design/2026-12-13-email-relay-design.md](docs/design/2026-12-13-email-relay-design.md).

| Part                        | Where                                                              |
|-----------------------------|--------------------------------------------------------------------|
| SES identity `mail.<domain>`, its DNS records, the relay's IAM user, ECR repository `fusionauth-free-cloud/mail-relay` | `src/main/terraform/email.tf` |
| Image of Postfix and Dovecot | `src/main/relay`                                                  |
| Mail filter                 | `org.lattejava.fafc.relay`, in the account app's image             |
| Namespace `mail-relay`: Deployment, Service `smtp`, NetworkPolicy | `src/main/kubernetes/mail-relay.yaml` |
| Image, database role `mail_relay`, Secrets `mail-relay` and `mail-relay-tls` | `src/main/scripts/deploy-relay.sh` creates them |

Deploy, for the first time and after every change to the relay or to the mail filter, with `kubectl` pointed at the
cluster:

```bash
src/main/scripts/deploy-relay.sh
```

- The script opens and closes the SSM tunnels the same way `deploy-app.sh` does.
- Run it after `deploy-app.sh`. The account app creates the view that the relay reads, and the mail filter runs the
  image that the account app runs.
- An instance may send to 20 recipients a minute and 500 a day. The two numbers are at the top of the script.
- Instances that were created before the relay are not changed.
- Until AWS takes the account out of the SES sandbox, SES sends only to verified addresses.

### Running the app on your own machine

The EKS API and the database are private. The app reaches them through SSM tunnels on the admin host, and logs in to
the cluster as your own IAM role.

1. Give your IAM role access to the cluster. Pass the role with its path:

   ```bash
   tofu apply -var 'developer_role_arns=["arn:aws:iam::<account>:role/<path>/<name>"]'
   ```

2. Install the AWS Session Manager plugin, and open one tunnel to the EKS API and one to the database. A tunnel
   closes after 20 idle minutes.

   ```bash
   aws ssm start-session --target <admin_instance_id> --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters host=<cluster endpoint host>,portNumber=443,localPortNumber=8443
   ```

   ```bash
   aws ssm start-session --target <admin_instance_id> --document-name AWS-StartPortForwardingSessionToRemoteHost --parameters host=<database host>,portNumber=5432,localPortNumber=15432
   ```

3. Add `127.0.0.1 <cluster endpoint host>` to `/etc/hosts`, so that the cluster's certificate still matches its
   name.
4. Change these settings in `~/.config/latte/fusionauth-free-cloud/config.properties`:

   | Setting                             | Value                                                             |
   |-------------------------------------|-------------------------------------------------------------------|
   | `provisioning.kubernetes.url`       | `https://<cluster endpoint host>:8443`                            |
   | `provisioning.database.url`         | `jdbc:postgresql://127.0.0.1:15432/postgres?sslmode=require`      |
   | `provisioning.database.instanceURL` | `jdbc:postgresql://<db_endpoint>/postgres?sslmode=require`        |

5. Add a profile to `~/.aws/config` that gets its keys from the AWS CLI. The AWS SDK for Java does not read an
   `aws login` session by itself, and the keys of that session last about 15 minutes. With this profile the SDK asks
   the CLI for new keys before the old ones expire.

   ```ini
   [profile fafc-local]
   credential_process = aws configure export-credentials --profile <your login profile> --format process
   region = <region>
   ```

6. Start the app with that profile:

   ```bash
   AWS_PROFILE=fafc-local latte run
   ```

## Docker image

```bash
latte bundle
docker build -t fusionauth-free-cloud .
```

The image reads its settings from environment variables:

| Variable                  | Setting                   |
|---------------------------|---------------------------|
| `DB_PASSWORD`             | `db.password`             |
| `DB_URL`                  | `db.url`                  |
| `DB_USERNAME`             | `db.username`             |
| `FUSIONAUTH_APIKEY`       | `fusionauth.apiKey`       |
| `FUSIONAUTH_ISSUER`       | `fusionauth.issuer`       |
| `FUSIONAUTH_CLIENTID`     | `fusionauth.clientId`     |
| `FUSIONAUTH_CLIENTSECRET` | `fusionauth.clientSecret` |

The provisioning settings follow the same rule: `provisioning.database.secretARN` is `PROVISIONING_DATABASE_SECRETARN`.

## Configuration

Settings are read in this order:

1. Environment variables
2. `~/.config/latte/fusionauth-free-cloud/config.properties`
3. `src/main/resources/config.properties`

Tests read `src/test/resources/config.properties` before the two files, so they always use the
`fusionauth_free_cloud_test` database.
