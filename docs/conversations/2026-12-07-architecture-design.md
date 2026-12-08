# Conversation: architecture design document

| Item | Value |
|---|---|
| Date | 2026-12-07 |
| Time | 17:40 to 21:26 |
| Messages from Brian | 13 |
| Left out | Tool calls, tool results, research agent reports, and automatic system messages |

---

## Brian, 17:40:20

Let's create an architecture document and diagram for how FusionAuth Free Cloud will work.

This can be a markdown file in the design directory.

First, the network layout needs to be diagramed out. We'll want to use Cloudfront SaaS Manager. This allows us to provision TLS certificates for custom domains that the user might want to use.

You can learn about how FusionAuth requires proxies to handle SNI verification here: https://fusionauth.io/docs/cloud/operate/configure-proxy

Let's current use best practices for AWS networking to ensure security, reliability, and performance.

From there, the network points to EKS where there will be one node per customer that is a container running FusionAuth using the Docker image. This will be configured to point to a single large RDS instance that will host separate databases for each customer. This RDS will be multi-az.

FusionAuth will use database search mode, so no OpenSearch service will be required.

Our FusionAuth Free Cloud infrastructure will only run in us-east-1 to start.

Make the diagram using mermaid or a similar diagram language.

---

## Claude, 17:42:03

Proxy requirements are read. CloudFront SaaS Manager research is still running; I'll write the document when it reports.

Research is done; I'm checking one detail on certificate attachment, then writing the document.

Document is written; I'm fixing one diagram label, then I'm done.

The document is ready for review: [2026-12-07-architecture-design.md](fusionauth-free-cloud/docs/design/2026-12-07-architecture-design.md)

I put it in `docs/design/` because the project's documentation rule names that directory. Nothing is committed, and I did not render the Mermaid diagrams to check them.

**Choices I made that you should check**

| Topic | Choice |
|---|---|
| "One node per customer" | One pod (one FusionAuth container) per customer, not one EC2 instance |
| Database engine | PostgreSQL |
| Origin | Internal ALB in private subnets, reached through a CloudFront VPC origin |
| Per-customer routing | An Envoy gateway in the cluster routes by `Host`, because an ALB allows only about 100 rules and target groups |
| SNI to origin | Origin domain is `{{cloudId}}.origin.fusionauth-free.cloud`, so SNI and `Host` name the customer and one wildcard cert covers everyone |
| Custom domain DNS | Customer creates a CNAME to `<cloudId>.fusionauth-free.cloud`, not to the CloudFront endpoint |

**Not confirmed**

Section 9 of the document lists seven items with a fallback for each. The two that matter most:

- AWS docs do not say whether a tenant parameter works in the origin domain name of a VPC origin. If it does not, the fallback is an internet-facing ALB locked to CloudFront.
- One RDS instance has a connection ceiling. Customers times pool size sets how many customers it can hold.

---

## Brian, 17:55:02

Since FusionAuth sometimes has a bunch of open connections to the database, do we need pg_bouncer in front of RDS to allow all the connections to exist if we have thousands of custoemr?

---

## Claude, 17:56:04

Yes. At thousands of customers you need PgBouncer, or the instance runs out of connections.

**FusionAuth pool defaults** (from its configuration reference)

| Setting | Default | Meaning |
|---|---|---|
| `database.minimum-idle` | 10 | Connections each instance holds open while idle |
| `database.maximum-pool-size` | 40 | Connections each instance can open under load |
| `database.idle-timeout` | 120 s | Idle time before an extra connection is closed |

**Connections without PgBouncer**

| Customers | Idle, defaults (10 each) | Idle, tuned to 1 each | Peak, tuned max of 5 each |
|---|---|---|---|
| 500 | 5,000 | 500 | 2,500 |
| 2,000 | 20,000 | 2,000 | 10,000 |
| 5,000 | 50,000 | 5,000 | 25,000 |

- RDS PostgreSQL sets `max_connections` to 5,000 at most by default (from memory, not checked today).
- You can raise it, but each connection is a server process that uses memory even when idle.
- Tuning FusionAuth alone works up to roughly 2,000 to 3,000 customers, with little room for bursts.

**What PgBouncer changes**

- PgBouncer keeps a separate pool per database and user, so customers never share connections.
- It still helps, because in transaction mode a database connection is held only while a transaction runs.
- An idle customer then holds zero RDS connections, so RDS connections track active transactions, not customer count.

**Requirements if we use it**

| Item | Setting |
|---|---|
| Pool mode | `transaction`. Session mode gives no saving |
| Prepared statements | PgBouncer 1.21 or later with `max_prepared_statements`, or `prepareThreshold=0` in the JDBC URL |
| Customer logins | `auth_query`, so there is no per-customer user file |
| Per-customer pool | Small `default_pool_size`, `min_pool_size = 0`, short `server_idle_timeout` |
| Deployment | Several replicas in EKS across AZs, because PgBouncer is single-threaded and every customer depends on it |
| FusionAuth pods | Still lower `DATABASE_MINIMUM_IDLE` and `DATABASE_MAXIMUM_POOL_SIZE` |

**Not confirmed**

- FusionAuth's docs say nothing about connection poolers. Transaction mode breaks session features such as advisory locks, so FusionAuth must be tested behind PgBouncer.
- RDS Proxy looks like a poor fit: it also pools per user and needs credentials registered for each database user. I did not check its current quotas.

---

## Brian, 17:58:48

FusionAuth captures locks when running database migrations. I think those are database level locks. Will that be an issue?

---

## Claude, 17:59:15

It depends on how the lock is held. I do not know which kind FusionAuth uses, so this needs one test.

| Lock type | Example | Works in PgBouncer transaction mode? |
|---|---|---|
| Held inside one transaction | `SELECT ... FOR UPDATE`, `LOCK TABLE`, `pg_advisory_xact_lock` | Yes. The connection stays pinned until commit |
| Held by the session, across transactions | `pg_advisory_lock` | No |

**What goes wrong with a session lock**

- The lock is taken on one RDS connection.
- Later statements, including the unlock, can go to a different RDS connection.
- The unlock does nothing, and the lock stays on the first connection until PgBouncer closes it.

**How much it matters here**

- Each customer database has one FusionAuth pod, so no second node competes for the lock during a normal start.
- The risk is a restart soon after a migration: the new pod can wait on the leftover lock and hang at startup.
- A rolling update briefly runs two pods on one database. Use the `Recreate` deployment strategy so that never happens.

**How to find out**

Run a migration against PostgreSQL with `log_statement = 'all'` and search the log for `pg_advisory_lock` and for any `SET` statements outside a transaction.

**If it is a session lock**

| Option | Cost |
|---|---|
| Run migrations through a direct RDS connection, then switch the pod back to PgBouncer | Two restarts per upgrade |
| Apply the FusionAuth migration SQL from the provisioner, directly against RDS, before starting the new image | The provisioner owns upgrades |
| Set `server_reset_query_always = 1` with a reset query that calls `pg_advisory_unlock_all()` | Clears leaked locks, but the lock no longer protects anything during the migration |

---

## Brian, 18:00:14

Check the FusionAuth docs quick and see if it has any information about migrations and locks.

---

## Claude, 18:00:26

The docs search is running. I'll report what it finds when it finishes.

The docs confirm the lock but not its type. FusionAuth staff comments on GitHub give the type: it is a session lock, the kind that does not work in PgBouncer transaction mode.

| Fact | Source |
|---|---|
| In silent mode, the first node to connect locks the database until the migration ends | [Database migrations](https://fusionauth.io/docs/update/database-migrations#downtime-and-locking) |
| The docs never name the lock type, and never mention PgBouncer or any pooler | 89 docs pages and the release notes searched |
| PostgreSQL lock is `SELECT PG_ADVISORY_LOCK(9833609);` | Staff comments in [issue 849](https://github.com/FusionAuth/fusionauth-issues/issues/849) (2021) and [issue 2121](https://github.com/FusionAuth/fusionauth-issues/issues/2121) (2023) |
| The lock uses its own connection, opened outside the Hikari pool | Stack traces in the same issues |
| The lock connection uses the root credentials if set, otherwise the normal user | Issue 849 |

The staff comments are from 2021 and 2023, so the code may have changed since.

**What this means behind PgBouncer**

- The lock is taken on one RDS connection, and the unlock can land on another.
- The lock then stays held until PgBouncer closes that RDS connection.
- A pod that restarts inside that window can block at startup waiting for the lock.
- Customers cannot block each other, because advisory locks are per database.

**Ways to handle it**

| Option | Result |
|---|---|
| `server_reset_query_always = 1` with `server_reset_query = SELECT pg_advisory_unlock_all()` | The lock is dropped as soon as its statement ends. Nothing leaks, and the lock protects nothing |
| `Recreate` deployment strategy | Only one pod per database ever runs, so the lock is not needed |
| Short `server_idle_timeout` | Limits how long a leaked lock can last |
| Run upgrades on a direct RDS connection | The lock works as designed, at the cost of two restarts per upgrade |

I recommend the first two together. This still needs a test: run an upgrade through PgBouncer and confirm the pod starts cleanly twice in a row.

---

## Brian, 18:25:25

Are we certain that FusionAuth will work with PgBouncer? And if we reduce the initial pool to 1, which FusionAuth doubles because it has 2 pools that use the same setting, is it better to just go straight to RDS if we assume that a single RDS will only realistically handle 1,000 customers or so?

---

## Claude, 18:25:47

**Is PgBouncer certain to work?** No.

| Evidence | What it shows |
|---|---|
| FusionAuth docs | Nothing about PgBouncer or any pooler |
| Staff comment, GitHub issue 765 | Suggests PgBouncer once, with a "test and confirm" note |
| Forum topic 2352 | A user on PgBouncer session mode got HikariCP connection timeouts |
| Migration lock | Session advisory lock, which does not hold in transaction mode |

**Is direct RDS better at about 1,000 customers per instance?** Yes. The numbers fit without a pooler.

| Setting per pool | Per customer (2 pools) | 1,000 customers |
|---|---|---|
| `database.minimum-idle` = 1 | 2 | 2,000 idle |
| `database.maximum-pool-size` = 5 | 10 | 10,000, only if every customer peaks at once |

- RDS PostgreSQL defaults `max_connections` to memory / 9,531,392, capped at 5,000 (from memory, not checked today). A 64 GB instance reaches the cap.
- 2,000 idle connections leave about 3,000 for bursts.
- Going direct also removes the migration lock problem, the prepared statement question, and one shared component.

**Settings that make direct RDS safe**

| Setting | Value | Why |
|---|---|---|
| `DATABASE_MINIMUM_IDLE` | 1 | 2 idle connections per customer |
| `DATABASE_MAXIMUM_POOL_SIZE` | About 5 | Caps a customer at 10 |
| Role `CONNECTION LIMIT` | 2 × maximum pool size, plus 1 for the migration lock connection | One customer cannot use up the instance |
| `DATABASE_MAX_LIFETIME` | Raise from the 240 s default to about 30 minutes | At 240 s, 2,000 connections means about 8 new TLS logins per second on RDS |
| CloudWatch alarm on `DatabaseConnections` | About 70% of `max_connections` | Warns before the instance is full |

**Not confirmed**

- Memory used per idle connection on the chosen instance size. Measure it with 2,000 idle connections before fixing the 1,000-customer number.
- Whether FusionAuth runs well with a minimum idle of 1 per pool.

---

## Brian, 18:30:51

Update the doc to use direct RDS without PgBouncer and outline why it works.

---

## Claude, 18:31:55

Edits are in; I'm checking the document for leftover references to the old pooler text.

The document now uses direct RDS connections with no pooler: [2026-12-07-architecture-design.md](docs/design/2026-12-07-architecture-design.md). Nothing is committed.

| Section | Change |
|---|---|
| 1 Summary | Database row says pods connect directly |
| 5.3 Container settings | `DATABASE_MINIMUM_IDLE=1`, `DATABASE_MAXIMUM_POOL_SIZE=5`, `DATABASE_MAX_LIFETIME=1800000` |
| 6.1 Instance | 64 GiB of memory or more, so `max_connections` reaches 5,000 |
| 6.2 Isolation | `CONNECTION LIMIT 15` per role |
| 6.3 (new) | Connection numbers, why direct works, why not PgBouncer, guardrails |
| 9 Items to confirm | PgBouncer fallback removed; three items added |
| 10 Sources | FusionAuth configuration, migration docs, GitHub issue 849, RDS limits |

**Numbers the new section rests on**

| Item | Value |
|---|---|
| Idle connections per customer | 2 (minimum idle 1 × 2 pools) |
| Peak per customer | 10 |
| Planning limit | About 1,000 customers per instance |
| Idle total at that limit | 2,000 of 5,000 |
| Customers that can peak at once | About 375 |

**Choices I made that you should check**

- Role limit of 15: 10 for the running pod, plus 5 spare for a replacement pod starting during a rolling update.
- Connection lifetime of 30 minutes, up from the 240 second default, to cut new logins from about 8 per second to about 1.
- CloudWatch alarm at 3,500 connections.

**Not confirmed** (section 9, items 4, 8, 9)

- Memory used by 2,000 idle connections on the chosen instance size.
- Whether FusionAuth runs well with a minimum idle of 1 per pool.
- The lock statement comes from 2021 and 2023 staff comments, not the docs.

---

## Brian, 19:49:39

What's this role limit thing?

---

## Claude, 19:49:44

A role limit is a PostgreSQL setting that caps how many connections one database user can have open at once.

```sql
ALTER ROLE fa_acme CONNECTION LIMIT 15;
```

| Item | Detail |
|---|---|
| What it applies to | The customer's database user (`fa_acme`), which PostgreSQL calls a role |
| What happens at the limit | PostgreSQL rejects that user's next connection with a "too many connections for role" error |
| Who is affected | Only that customer. Other customers keep connecting |
| Who sets it | The account app, when it creates the customer's database and user |

**Why the document uses it**

- FusionAuth's pool size is set by an environment variable on the pod. The role limit is a second cap, enforced by the database itself.
- If a pod is misconfigured, or two pods for one customer run at the same time, that customer still cannot take more than 15 of the instance's 5,000 connections.

**Why 15**

| Use | Connections |
|---|---|
| Running pod at peak (2 pools × 5) | 10 |
| Replacement pod starting during a rolling update (2 idle, 1 migration lock) | 3 |
| Spare | 2 |

---

## Brian, 19:52:48

Let's set the max connections per customer at 3. Which will change the limit.

---

## Claude, 19:53:09

The document is updated: [2026-12-07-architecture-design.md](docs/design/2026-12-07-architecture-design.md). Nothing is committed.

I read "3" as the maximum pool size. With FusionAuth's two pools, that is 6 connections per customer at peak. A total of exactly 3 per customer is not possible, because both pools share one setting.

| Item | Before | Now |
|---|---|---|
| `DATABASE_MAXIMUM_POOL_SIZE` | 5 | 3 |
| Peak connections per customer | 10 | 6 |
| Role `CONNECTION LIMIT` | 15 | 10 |
| Customers that can peak at once | About 375 | About 750 |

**How the role limit of 10 is made up**

| Use | Connections |
|---|---|
| Running pod at peak (2 pools × 3) | 6 |
| Replacement pod starting during a rolling update (2 idle, 1 migration lock) | 3 |
| Spare | 1 |

---

## Brian, 20:26:21

What's the routing endpoint, origin endpoint, and do we need a durable DNS name for each customer?

---

## Claude, 20:26:36

**The three names**

| Name | Example | Count | What it does |
|---|---|---|---|
| Routing endpoint | `d111111abcdef8.cloudfront.net` | 1 for all customers | The CloudFront address of the connection group. Every customer domain resolves to it. CloudFront then reads the SNI name to pick the customer's tenant and certificate |
| Customer name | `acme.fusionauth-free.cloud` | 1 per customer | The address the customer uses. It is a domain on their distribution tenant |
| Origin endpoint | `acme.origin.fusionauth-free.cloud` | 1 per customer | The name CloudFront uses when it calls the internal ALB. It is sent as SNI and `Host`. The ALB's wildcard certificate matches it, and the gateway uses it to pick the customer's pod. Customers never see it |

```mermaid
flowchart LR
  A["auth.acme.com<br/>(customer DNS)"] -- CNAME --> B["acme.fusionauth-free.cloud<br/>(customer name)"]
  B -- "wildcard CNAME" --> C["d111111abcdef8.cloudfront.net<br/>(routing endpoint)"]
  C -- "CloudFront, tenant acme" --> D["acme.origin.fusionauth-free.cloud<br/>(origin endpoint)"]
  D --> E["Internal ALB, gateway, pod"]
```

**Do we need a durable DNS name per customer?**

Yes for the name, no for the DNS record.

| Question | Answer |
|---|---|
| Must `acme.fusionauth-free.cloud` stay the same forever? | Yes. Customers point their custom domain's CNAME at it, and FusionAuth URLs they have shared use it |
| Does each customer need their own DNS record? | No. One wildcard record, `*.fusionauth-free.cloud`, covers every customer name |
| Does each origin name need a DNS record? | No. One wildcard record, `*.origin.fusionauth-free.cloud`, covers them all |
| Why not point customers straight at the routing endpoint? | The endpoint changes if we move a customer to another connection group. With the customer name in between, the customer never edits DNS again |

**Consequences**

- A cloud id cannot be renamed.
- A deleted cloud id must not be given to a new customer. An old customer's leftover CNAME would point at the new customer, who could then claim that domain.

**Not confirmed** (section 9 of the document)

- Item 3: CloudFront may need one TXT record per customer in our zone to accept custom domains through the wildcard.
- Item 1: whether the per-customer origin name works with a VPC origin.

---

## Brian, 20:33:02

I think we should add a durable DNS name for each customer that they can point their DNS to and we can point their cloud id at. FusionAuth Cloud uses durable names like this: `abwivivmaii4lrvekvjeodugqp8hogeh.durable.fusionauth.io`.

---

## Claude, 20:34:19

The edge and DNS sections now use the durable name; I'm updating the compute, database, and workflow sections to match.

The durable name is in the document: [2026-12-07-architecture-design.md](docs/design/2026-12-07-architecture-design.md), mainly section 3.5. Nothing is committed, and I did not render the diagrams.

**Names per customer**

| Name | Example | Can it change? |
|---|---|---|
| Durable name | `q7x2m4k9.durable.fusionauth-free.cloud` (32 random characters in practice) | Never, and never reused |
| Cloud id name | `acme.fusionauth-free.cloud` | Yes |
| Origin name | `q7x2m4k9.origin.fusionauth-free.cloud` | Never |

**DNS records**

| Record | Target | Count |
|---|---|---|
| `*.durable.fusionauth-free.cloud` | Routing endpoint | 1 |
| `acme.fusionauth-free.cloud` | The customer's durable name | 1 per customer |
| `auth.acme.com` (customer's zone) | The customer's durable name | 1 per custom domain |

**Choices I made that you should check**

- Internal resources are keyed by the durable id, not the cloud id: the distribution tenant parameter, origin name, namespace, database, and role. You did not ask for this. Without it, changing a cloud id would mean renaming all of them.
- The wildcard `*.fusionauth-free.cloud` record is gone. Each cloud id gets its own CNAME, so a cloud id nobody holds does not resolve.
- The durable name is also a domain on the customer's tenant, so the shared certificate now covers `*.durable.fusionauth-free.cloud` too.
- `durable` is a reserved cloud id, along with `origin`.

**What changed from my last answer**

- A cloud id can now be renamed.
- A released cloud id can be given to a new customer safely, because custom domains point at the durable name.

**Not confirmed**

- Route 53's default of 10,000 records per hosted zone is from memory (section 9, item 10). One record per customer means this needs an increase before 10,000 customers.

---

## Brian, 21:21:26

We need to track our time on this project. Create a document in `docs` called `timesheet.md`. Add our time from today. My time is the time I spent typing to you. Your time is the total you spent building the prototype and design doc.

---

## Claude, 21:22:25

The timesheet is written: [timesheet.md](fusionauth-free-cloud/docs/timesheet.md). Nothing is committed.

| Task | Brian (minutes) | Claude (minutes) |
|---|---|---|
| Clickable prototype | 7 | 7 |
| Architecture design document | 12 | 16 |
| Timesheet request | 1 | Not counted |
| **Total** | **20** | **23** |

**How the numbers were made**

- Your time is an estimate. Typing time is not recorded anywhere, so I counted the characters in your messages (3,928) and divided by 200 characters per minute, which is 40 words per minute.
- My time is measured from the session records: from when each message arrived to the end of my work on it, including research agents.
- Both come from today's two session records for this project: the prototype session and this one.

**Choices you should check**

- The 40 words per minute typing speed. The file keeps the character counts, so the minutes can be recalculated.
- The prototype prompt (1,375 characters) is counted as typed, even if you wrote it in an editor first.
- My time on the design document includes the questions and answers about PgBouncer, role limits, and durable names.

---

## Brian, 21:25:35

Can I export conversations with you to markdown files?

---

## Claude, 21:25:49

Yes, but not in one step. The app has no direct markdown export that I know of.

| Way | What you get |
|---|---|
| The session menu's Export, which I can also run for you | A zip file in your Downloads folder with the conversation transcript, any subagent transcripts, and session metadata. I have not opened one, so I cannot say what format the transcript inside uses |
| I convert the session record to markdown | One `.md` file per session, saved where you choose |

**For the markdown conversion**

- The session records on this computer hold every message with its timestamp. I read them today to build the timesheet.
- I can choose what goes in: your messages, my replies, and with or without tool calls and research agent reports.
- Today's two project sessions are the prototype session and this one.

---

## Brian, 21:26:00

Yes, export both
