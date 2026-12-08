# FusionAuth Free Cloud

The account app for FusionAuth Free Cloud. Users register and log in with FusionAuth, then manage their Free Cloud
instance.

## Running locally

Start FusionAuth:

```bash
cd src/main/fusionauth
cp .env.template .env
docker compose up -d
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
| App                 | http://localhost:8080        |
| Database            | `jdbc:postgresql://127.0.0.1:5432/fusionauth_free_cloud` |
| FusionAuth          | http://localhost:9017        |
| Mailpit             | http://localhost:8027 (every email FusionAuth sends lands here) |
| FusionAuth admin    | `admin@fusionauth.io` / `password` |
| Ordinary user       | `test@fusionauth.io` / `password`  |

To apply a kickstart change, recreate FusionAuth with `docker compose down -v && docker compose up -d`.

### Themes

Kickstart creates the `FusionAuth Free Cloud` theme next to FusionAuth's default theme and assigns it to the tenant.

| Theme                 | Kickstart variable | Looks like                                                        |
|-----------------------|--------------------|-------------------------------------------------------------------|
| FusionAuth Free Cloud | `advancedThemeId`  | Split login and registration pages, account pages in the app shell |
| FusionAuth (default)  | `defaultThemeId`   | The stock FusionAuth pages                                         |

To switch, set `tenant.themeId` in `src/main/fusionauth/kickstart/kickstart.json` to `#{advancedThemeId}` or
`#{defaultThemeId}` and recreate FusionAuth.

The theme is four files in `src/main/fusionauth/kickstart/theme`. Every other template is copied from the default theme.

| File                  | What it is                                                                                |
|-----------------------|-------------------------------------------------------------------------------------------|
| `helpers.ftl`         | The default helpers template with the layout macros changed. Its header lists which ones.  |
| `oauth2Authorize.ftl` | The default login template with its own heading and registration link.                     |
| `oauth2Error.ftl`     | The error page, with a neutral panel and the JSON error body behind a toggle.              |
| `stylesheet.css`      | FusionAuth's color and font variables, the split layout, and the account shell.             |

The theme loads its images from the app at the `appURL` kickstart variable, so the app must be running for them to show.

## Targets

| Task                         | Command               |
|------------------------------|-----------------------|
| Compile and JAR              | `latte build` (runs `codegen` first) |
| Run the tests                | `latte test` (FusionAuth and PostgreSQL must be running) |
| Run the browser walk-through | `latte e2e` (FusionAuth, Mailpit, PostgreSQL and the app must be running) |
| Run the web server           | `latte run`           |
| Build `build/bundle`         | `latte bundle`        |
| Recreate the main database   | `latte main-database` |
| Recreate the test database   | `latte test-database` (`latte test` runs it) |
| Regenerate the jOOQ classes  | `latte codegen`       |

## Browser walk-through

`e2e/` holds a Playwright suite that registers a user, chooses a cloud id, logs out and back in, and resets a password
through the email, in a real browser against the local stack. It saves a screenshot of every page to `e2e/screenshots`.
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
| `FUSIONAUTH_ISSUER`       | `fusionauth.issuer`       |
| `FUSIONAUTH_CLIENTID`     | `fusionauth.clientId`     |
| `FUSIONAUTH_CLIENTSECRET` | `fusionauth.clientSecret` |

## Configuration

Settings are read in this order:

1. Environment variables
2. `~/.config/latte/fusionauth-free-cloud/config.properties`
3. `src/main/resources/config.properties`

Tests read `src/test/resources/config.properties` before the two files, so they always use the
`fusionauth_free_cloud_test` database.
