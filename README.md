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

## Creating instances in AWS

`ProvisioningService` creates a FusionAuth instance when an organization is created. It is off by default, and then a
deployment stays on its first step.

```mermaid
flowchart LR
  db["1. Database and role<br/>RDS, over JDBC"] --> k8s["2. Namespace, Secret, Deployment,<br/>Service, policies<br/>EKS"] --> wait["3. Wait for<br/>FusionAuth"] --> cf["4. Tenant<br/>CloudFront"] --> dns["5. Cloud id CNAME<br/>Route 53"]
```

The app must run where it can reach the RDS instance and the private EKS API, and as the IAM role
`fafc-account-app`. `src/main/terraform/app.tf` gives that role to the service account `account-app` in the namespace
`account-app`.

Set these in the environment or in `~/.config/latte/fusionauth-free-cloud/config.properties`, never in the project.
`tofu output` in `src/main/terraform` prints the values.

| Setting                                        | Value                                                        |
|------------------------------------------------|--------------------------------------------------------------|
| `provisioning.enabled`                         | `true`                                                       |
| `provisioning.aws.region`                      | `us-east-2`                                                  |
| `provisioning.cloudfront.connectionGroupId`    | Output `connection_group_id`                                 |
| `provisioning.cloudfront.distributionId`       | Output `distribution_id`                                     |
| `provisioning.database.secretARN`              | Output `db_admin_secret_arn`. The admin username and password are read from this secret for every instance |
| `provisioning.database.url`                    | `jdbc:postgresql://<db_endpoint>/postgres?sslmode=require`   |
| `provisioning.fusionauth.image`                | The line that `mirror-fusionauth.sh` prints                  |
| `provisioning.kubernetes.certificateAuthority` | Output `cluster_certificate_authority`                       |
| `provisioning.kubernetes.cluster`              | Output `cluster_name`                                        |
| `provisioning.kubernetes.url`                  | Output `cluster_endpoint`                                    |
| `provisioning.route53.zoneId`                  | Output `zone_id`                                             |

Optional settings:

| Setting                                    | Default                | Purpose                                             |
|--------------------------------------------|------------------------|-----------------------------------------------------|
| `provisioning.claimSeconds`                | `120`                  | How long an app process keeps its claim on an instance without renewing it. If the process stops, another one takes the work over after this long |
| `provisioning.database.instanceURL`        | `provisioning.database.url` | The JDBC URL that instances use to reach the database server. Set it when the app reaches the server at another address, such as a tunnel |
| `provisioning.database.username`, `provisioning.database.password` | None | The admin login, when no secret is named. For a local PostgreSQL |
| `provisioning.kubernetes.gatewayName`      | None                   | The gateway that routes to instances. Without it no HTTPRoute is created, and nothing outside the cluster reaches an instance |
| `provisioning.kubernetes.gatewayNamespace` | `envoy-gateway-system` | The only namespace allowed to call an instance      |
| `provisioning.kubernetes.vpcCIDR`          | `10.0.0.0/16`          | Instances may reach this range only for the database |
| `provisioning.pollIntervalMilliseconds`    | `2000`                 | Wait between checks of a pod, a tenant, or a DNS change |
| `provisioning.retryIntervalMilliseconds`   | `30000`                | How often the app looks for unfinished work, and the wait before the first new try of work that failed |
| `provisioning.timeoutSeconds`              | `900`                  | Longest wait for each of those                      |

The Kubernetes objects are the manifests in `src/main/resources/kubernetes`.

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

Copy a FusionAuth version from Docker Hub to ECR, then set `provisioning.fusionauth.image` to the line it prints:

```bash
src/main/scripts/mirror-fusionauth.sh 1.72.0
```

When the app starts, it applies a DaemonSet that keeps that image on every node, so a new instance starts without
pulling it.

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
