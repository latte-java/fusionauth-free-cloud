# FusionAuth Free Cloud architecture

Status: draft for review. Region: `us-east-1` only. CloudFront and Route 53 are global.

## 1. Summary

| Layer    | Choice                                                                          |
|----------|---------------------------------------------------------------------------------|
| DNS      | Route 53 public zone `fusionauth-free.cloud`                                    |
| Edge     | CloudFront SaaS Manager: one multi-tenant distribution, one tenant per customer |
| Names    | One durable DNS name per customer that never changes. The cloud id and custom domains point at it |
| TLS      | ACM in `us-east-1`. One cert for `*.fusionauth-free.cloud` and `*.durable.fusionauth-free.cloud`. CloudFront-managed cert per custom domain |
| Firewall | AWS WAF (v2) on the multi-tenant distribution. Shield Standard                  |
| Origin   | Internal ALB in private subnets, reached through a CloudFront VPC origin        |
| Compute  | EKS. One FusionAuth node per customer: one pod, one container, official Docker image |
| Database | One RDS PostgreSQL Multi-AZ instance. One database and one role per customer. Pods connect directly, with no connection pooler |
| Search   | FusionAuth database search. No OpenSearch                                       |

## 2. Network layout

```mermaid
flowchart TB
  client(["Browser or API client"])
  internet(["Internet: SMTP, webhooks, identity providers"])

  subgraph edge["AWS edge (global)"]
    r53["Route 53<br/>fusionauth-free.cloud"]
    cg["Connection group<br/>routing endpoint"]
    waf["AWS WAF + Shield Standard"]
    tenant["Distribution tenants<br/>one per customer<br/>domains + durableId parameter"]
    mtd["Multi-tenant distribution<br/>behaviors, policies, function"]
    acm["ACM us-east-1<br/>wildcard cert + managed certs"]
  end

  subgraph vpc["VPC 10.0.0.0/16, us-east-1, 3 AZs"]
    igw["Internet gateway"]

    subgraph pub["Public subnets"]
      nat["NAT gateways<br/>one per AZ"]
    end

    subgraph app["Private app subnets"]
      alb["Internal ALB<br/>HTTPS 443<br/>cert *.origin.fusionauth-free.cloud"]
      vpce["VPC endpoints<br/>ECR, S3, STS, Logs, Secrets Manager"]
      subgraph eks["EKS cluster"]
        gw["Gateway pods (Envoy)<br/>route by Host"]
        p1["FusionAuth pod<br/>acme"]
        p2["FusionAuth pod<br/>globex"]
        p3["FusionAuth pod<br/>..."]
      end
    end

    subgraph data["Private data subnets (no internet route)"]
      rds[("RDS PostgreSQL<br/>primary")]
      standby[("RDS standby<br/>second AZ")]
    end
  end

  client -- "1. DNS lookup" --> r53
  client -- "2. HTTPS with SNI" --> cg
  cg --> tenant
  tenant --> mtd
  waf -.- mtd
  acm -.- tenant
  mtd -- "3. VPC origin, HTTPS<br/>SNI + Host = durableId.origin.fusionauth-free.cloud" --> alb
  alb -- "4. HTTPS" --> gw
  gw -- "5. HTTP 9011" --> p1
  gw --> p2
  gw --> p3
  p1 -- "6. PostgreSQL TLS 5432" --> rds
  p2 --> rds
  p3 --> rds
  rds -. "synchronous replication" .-> standby
  p1 -. "outbound only" .-> nat
  nat --> igw
  igw --> internet
```

### 2.1 Subnets

| Tier         | CIDR per AZ (a / b / c)                          | Holds                              | Default route         |
|--------------|--------------------------------------------------|------------------------------------|-----------------------|
| Public       | `10.0.0.0/24`, `10.0.1.0/24`, `10.0.2.0/24`      | NAT gateways only                  | Internet gateway      |
| Private app  | `10.0.32.0/19`, `10.0.64.0/19`, `10.0.96.0/19`   | Internal ALB, EKS nodes, pods, VPC endpoints | NAT gateway in the same AZ |
| Private data | `10.0.16.0/24`, `10.0.17.0/24`, `10.0.18.0/24`   | RDS                                | None (local only)     |

- Each pod takes one VPC IP address. The app subnets give about 24,000 addresses.
- Turn on VPC CNI prefix delegation so nodes can hold more pods.
- Nothing customer-facing sits in a public subnet.

### 2.2 Security groups

| Group     | Inbound                                                                 | Outbound                          |
|-----------|-------------------------------------------------------------------------|-----------------------------------|
| ALB       | 443 from `CloudFront-VPCOrigins-Service-SG` (only our distributions)    | Gateway port to the node group    |
| EKS nodes | Gateway port from the ALB group. Node-to-node and control plane traffic | 5432 to RDS group. 443 to VPC endpoints. Internet through NAT |
| RDS       | 5432 from the EKS node group                                            | None                              |
| Endpoints | 443 from the EKS node group                                             | None                              |

### 2.3 Other network controls

| Control             | Setting                                                              |
|---------------------|----------------------------------------------------------------------|
| VPC flow logs       | On, sent to S3                                                       |
| EKS API endpoint    | Private only. Admin access through SSM or a VPN                      |
| Instance metadata   | IMDSv2 required, hop limit 1, so pods cannot read node credentials   |
| AWS API traffic     | Through VPC endpoints, not the NAT gateways                          |
| Access logs         | CloudFront logs and ALB logs to S3                                   |
| Audit and detection | CloudTrail and GuardDuty (including EKS and RDS protection)          |

## 3. Edge: CloudFront SaaS Manager

### 3.1 Objects

| Object                    | Count            | Holds                                                                                  |
|---------------------------|------------------|----------------------------------------------------------------------------------------|
| Multi-tenant distribution | 1                | Origin, cache behavior, policies, WAF web ACL, wildcard cert, the `durableId` parameter |
| Connection group          | 1 (default)      | The routing endpoint (`dXXXX.cloudfront.net`). IPv6 on                                 |
| Distribution tenant       | 1 per customer   | Domains (durable name, cloud id name, custom domains), `durableId` value, managed certs |

Default quota is 1,000,000 tenants per account and 100 domains per tenant.

### 3.2 Multi-tenant distribution settings

| Setting                 | Value                                                                               |
|-------------------------|-------------------------------------------------------------------------------------|
| Origin type             | VPC origin (the internal ALB)                                                       |
| Origin domain name      | `{{durableId}}.origin.fusionauth-free.cloud`                                        |
| Origin protocol         | HTTPS only, TLS 1.2 or later                                                        |
| Viewer protocol         | Redirect HTTP to HTTPS                                                              |
| Viewer TLS policy       | TLS 1.2 or later. SNI only (the only mode multi-tenant distributions support)       |
| HTTP versions           | HTTP/2 and HTTP/3 to viewers. HTTP/1.1 to the origin (FusionAuth rejects HTTP/1.0)  |
| Allowed methods         | All                                                                                 |
| Cache policy            | `CachingDisabled`. FusionAuth pages and API responses must never be cached          |
| Origin request policy   | `AllViewerExceptHostHeader`. Sends all headers, cookies, and query strings          |
| Response headers policy | `Strict-Transport-Security`, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`. Do not set `X-Frame-Options`; FusionAuth sends it |
| Viewer request function | Sets `X-Forwarded-Host` and `X-Forwarded-Server` (section 3.4)                      |
| WAF web ACL             | AWS managed rule groups (IP reputation, known bad inputs, core rules), plus a rate limit per IP. Start the core rules in count mode |

### 3.3 SNI

SNI is needed on both sides of CloudFront.

| Connection            | SNI value                                  | Why                                                                             |
|-----------------------|--------------------------------------------|---------------------------------------------------------------------------------|
| Client to CloudFront  | The cloud id name, the durable name, or a custom domain | CloudFront uses SNI to find the tenant and its certificate. Clients without SNI fail |
| CloudFront to the ALB | `<durableId>.origin.fusionauth-free.cloud` | CloudFront checks the ALB certificate against the origin domain name. The wildcard cert `*.origin.fusionauth-free.cloud` matches every customer |

- The viewer `Host` header is not forwarded. If it were, the ALB would need a certificate for every custom domain.
- The origin `Host` header names the customer, so the gateway can route on it.
- A customer who runs their own proxy in front of their instance must send SNI and `Host` set to their durable name or cloud id name. This is the same rule FusionAuth Cloud documents.

### 3.4 Forwarded headers

FusionAuth needs these headers to build correct URLs and to see the real client address.

| Header               | Value                 | Set by                                          |
|----------------------|-----------------------|-------------------------------------------------|
| `X-Forwarded-Host`   | Host the client asked for | CloudFront function                         |
| `X-Forwarded-Server` | Host the client asked for | CloudFront function                         |
| `X-Forwarded-For`    | Client IP, then proxies   | CloudFront adds the client IP. ALB appends  |
| `X-Forwarded-Proto`  | `https`               | ALB                                             |
| `X-Forwarded-Port`   | `443`                 | ALB                                             |

```js
function handler(event) {
  var request = event.request;
  var host = request.headers.host.value;
  request.headers['x-forwarded-host'] = {value: host};
  request.headers['x-forwarded-server'] = {value: host};
  return request;
}
```

- The same function, and the viewer-response function, also carry the `idp_hint` of the "Go to your instance" link to FusionAuth's login request. See section 7.1 of `2026-12-11-instance-login-design.md`.
- The function always overwrites `X-Forwarded-Host`. A client cannot inject a host name into FusionAuth links.
- The gateway must pass all `X-Forwarded-*` headers through unchanged.
- FusionAuth's trusted proxy list must cover the VPC CIDR and CloudFront, so it reads the client IP from `X-Forwarded-For`.

### 3.5 Names and DNS

Each customer has three names. Examples in this document shorten the durable id to `q7x2m4k9`.

| Name          | Example                                   | Can it change?      | Purpose                                                        |
|---------------|-------------------------------------------|---------------------|----------------------------------------------------------------|
| Durable name  | `q7x2m4k9.durable.fusionauth-free.cloud`  | Never. Never reused | The one name all of a customer's other names point at          |
| Cloud id name | `acme.fusionauth-free.cloud`              | Yes                 | The address the customer uses by default                       |
| Origin name   | `q7x2m4k9.origin.fusionauth-free.cloud`   | Never               | CloudFront to the ALB. Customers never see it                  |

- The durable id is 32 random lowercase letters and digits, the same form FusionAuth Cloud uses. The account app creates it at registration.
- Everything internal is keyed by the durable id, not the cloud id: the distribution tenant, origin name, namespace, database, and role.

**Records**

| Record                                       | Type  | Target                                         | Count                                  |
|----------------------------------------------|-------|------------------------------------------------|----------------------------------------|
| `*.durable.fusionauth-free.cloud`            | CNAME | Connection group routing endpoint              | 1                                      |
| `<durableId>.durable.fusionauth-free.cloud`  | CNAME | Another connection group's routing endpoint    | Only for a customer moved off the default group |
| `*.fusionauth-free.cloud`                    | CNAME | Connection group routing endpoint              | 1                                      |
| `acme.fusionauth-free.cloud`                 | CNAME | `<durableId>.durable.fusionauth-free.cloud`    | 1 per customer                         |
| `*.origin.fusionauth-free.cloud`             | Private or public record, see section 9 | Internal ALB | 1                                      |
| `auth.acme.com` (customer's zone)            | CNAME | `<durableId>.durable.fusionauth-free.cloud`    | 1 per custom domain                    |

```mermaid
flowchart LR
  custom["auth.acme.com<br/>(customer DNS)"] -- CNAME --> durable["q7x2m4k9.durable.fusionauth-free.cloud<br/>(durable name)"]
  cloud["acme.fusionauth-free.cloud<br/>(cloud id name)"] -- CNAME --> durable
  durable -- "wildcard CNAME" --> endpoint["dXXXX.cloudfront.net<br/>(routing endpoint)"]
  cloud -. "wildcard CNAME, until the cloud id's own record has spread" .-> endpoint
```

- The wildcard record `*.fusionauth-free.cloud` makes a new cloud id name resolve at once. A Route 53 change takes up to about a minute to reach every name server, and creating an instance does not wait for that. The cloud id's own record wins over the wildcard once it has spread, and both lead to the same CloudFront.
- Because of the wildcard, a cloud id that no customer holds still resolves. CloudFront has no tenant for it and answers with an error. A name with a record of its own, such as the platform's own pages, is not affected.
- Route 53 allows 10,000 records per hosted zone by default. Request an increase before that many customers exist.
- Some cloud ids are reserved: `origin` and `durable`, which the platform uses, and names that a visitor would take for the platform's own pages, such as `www`, `account`, `login`, and `status`. The list is `OrganizationValidator.RESERVED_CLOUD_IDS`.
- The app only creates the record of a cloud name. It never replaces a record that is already there.

**What the durable name allows**

| Change                                   | What we do                                                                 | What the customer does |
|------------------------------------------|----------------------------------------------------------------------------|------------------------|
| Move a customer to another connection group | Add one record for their durable name                                   | Nothing                |
| Change a cloud id                        | Add the new name to the tenant and to DNS, then remove the old one         | Nothing in DNS. Custom domains keep working |
| Delete a customer                        | Remove their tenant and records. The durable id is never issued again      | Nothing                |
| Give a released cloud id to a new customer | Safe. Old custom domains point at a dead durable name, not at the cloud id | Nothing              |

## 4. Request flow

```mermaid
sequenceDiagram
  participant C as Client
  participant CF as CloudFront + WAF
  participant ALB as Internal ALB
  participant GW as Gateway (Envoy)
  participant FA as FusionAuth pod (acme)
  participant DB as RDS

  C->>CF: HTTPS, SNI and Host = auth.acme.com
  CF->>CF: Find tenant by domain, pick cert, run WAF rules
  CF->>CF: Function sets X-Forwarded-Host = auth.acme.com
  CF->>ALB: HTTPS over VPC origin, SNI and Host = q7x2m4k9.origin.fusionauth-free.cloud
  ALB->>GW: HTTPS, adds X-Forwarded-Proto and X-Forwarded-Port
  GW->>FA: HTTP 9011, routed by Host
  FA->>DB: SQL over TLS, database fa_q7x2m4k9
  DB-->>FA: Rows
  FA-->>C: Response, back through the same path, not cached
```

## 5. Compute: EKS

### 5.1 Cluster

| Item             | Choice                                                                             |
|------------------|------------------------------------------------------------------------------------|
| Nodes            | Private app subnets, spread over 3 AZs, autoscaled (Karpenter)                     |
| Pod networking   | VPC CNI with prefix delegation and network policy enforcement                      |
| Load balancing   | AWS Load Balancer Controller binds the ALB target group to gateway pod IPs         |
| Gateway          | Envoy Gateway (Kubernetes Gateway API), 3 or more replicas, one per AZ at least    |
| AWS access       | EKS Pod Identity, least privilege per controller                                   |
| Secrets          | Kubernetes Secrets, created by the account app. EKS secret encryption with KMS     |
| Images           | FusionAuth image mirrored to ECR by `src/main/scripts/mirror-fusionauth.sh`, pulled through the ECR VPC endpoint. A DaemonSet keeps the image on every node, so a new customer pod starts without a pull |

The ALB does not route per customer. An ALB allows about 100 rules and 100 target groups, so the gateway does the per-customer routing.

`src/main/scripts/install-gateway.sh` installs the AWS Load Balancer Controller, Envoy Gateway, and the gateway. Its manifests are in `src/main/kubernetes`.

| Gateway detail      | Choice                                                                                          |
|---------------------|-------------------------------------------------------------------------------------------------|
| Listener            | HTTPS on port 443, which Envoy Gateway serves on container port 10443, the target group's port   |
| Listener host name  | None. The ALB sends no server name to a target, and its health check asks for the pod's IP. A request for a host with no HTTPRoute gets a 404, which the health check counts as healthy |
| Certificate         | Self-signed, made by the install script and kept in a cluster Secret. The ALB does not check a target's certificate |
| Routes              | Only namespaces labeled `app.kubernetes.io/managed-by: fusionauth-free-cloud` may add an HTTPRoute |
| Envoy pods          | 3, one per zone, behind a ClusterIP Service. A TargetGroupBinding registers their IPs in the ALB target group |
| Controller scope    | The AWS Load Balancer Controller only registers targets. Its Ingress, Service, WAF, Shield, and Gateway API features are off |

### 5.2 Per-customer objects

All are created in one namespace per customer, `fa-<durableId>`.

| Object         | Purpose                                                                               |
|----------------|---------------------------------------------------------------------------------------|
| Deployment     | 1 replica of `fusionauth/fusionauth-app`. CPU and memory requests and limits set      |
| Service        | ClusterIP on port 9011                                                                |
| HTTPRoute      | Host `<durableId>.origin.fusionauth-free.cloud` to the Service                          |
| NetworkPolicy  | See section 5.4                                                                       |
| Secret         | Database password. The account app creates the password and stores it nowhere else    |
| Secret         | `fusionauth-kickstart`: the first admin's email, the instance's API key, and the client secret of the instance's application in the account FusionAuth |
| ConfigMap      | `fusionauth-kickstart`: the kickstart file, which reads its values from the pod's environment |
| ResourceQuota  | Caps what the namespace can use                                                       |

Probes use `GET /api/status` on port 9011.

### 5.3 FusionAuth container settings

| Variable                      | Value                                                              |
|-------------------------------|--------------------------------------------------------------------|
| `DATABASE_URL`                | `jdbc:postgresql://<rds-endpoint>:5432/fa_<durableId>?sslmode=require` |
| `DATABASE_USERNAME`           | `fa_<durableId>`                                                     |
| `DATABASE_PASSWORD`           | From the Kubernetes secret                                         |
| `SEARCH_TYPE`                 | `database`                                                         |
| `FUSIONAUTH_APP_RUNTIME_MODE` | `production`                                                       |
| `FUSIONAUTH_APP_SILENT_MODE`  | `true`, so the pod creates and upgrades its schema without a prompt |
| `DATABASE_MINIMUM_IDLE`       | `1`                                                                |
| `DATABASE_MAXIMUM_POOL_SIZE`  | `3`                                                                |
| `DATABASE_MAX_LIFETIME`       | `1800000` (30 minutes)                                             |
| `FUSIONAUTH_APP_MEMORY`       | `96M`                                                              |
| `FUSIONAUTH_APP_ADDITIONAL_JAVA_ARGS` | `-XX:TrimNativeHeapInterval=60000 -XX:TieredStopAtLevel=1` |
| `MALLOC_ARENA_MAX`            | `2`                                                                |
| `FUSIONAUTH_APP_KICKSTART_FILE` | `/usr/local/fusionauth/kickstart/kickstart.json`, mounted from the ConfigMap |
| `KICKSTART_ACCOUNT_URL`       | The address of the account FusionAuth                              |
| `KICKSTART_CLIENT_ID`         | The id of the organization, which is the id of its application in the account FusionAuth |
| `KICKSTART_ADMIN_EMAIL`, `KICKSTART_API_KEY`, `KICKSTART_CLIENT_SECRET` | From the kickstart Secret |

| Resource | Request | Limit   |
|----------|---------|---------|
| Memory   | 256 MiB | 512 MiB |
| CPU      | 100m    | None, because FusionAuth needs a full core for a short time when it starts |

- `DATABASE_URL` is the RDS endpoint. Nothing sits between the pod and RDS.
- Section 6.3 explains the three pool values.
- No root database credentials are given to the pods.
- FusionAuth runs the kickstart file once, when its database is empty. `2026-12-11-instance-login-design.md` covers what it creates.

### 5.4 Pod isolation

| Direction | Allowed                                                                              |
|-----------|--------------------------------------------------------------------------------------|
| Inbound   | Port 9011 from the gateway namespace only                                            |
| Outbound  | DNS. RDS on 5432. Internet, except `10.0.0.0/16` and `169.254.169.254`               |

- Customer pods cannot reach each other.
- The outbound rule stops a customer from pointing a webhook or SMTP setting at our internal network.

## 6. Database: RDS

### 6.1 Instance

| Item        | Choice                                                                          |
|-------------|---------------------------------------------------------------------------------|
| Engine      | PostgreSQL                                                                      |
| Deployment  | One Multi-AZ instance. Synchronous standby in a second AZ, automatic failover   |
| Placement   | Private data subnets. Not publicly accessible                                   |
| Size        | 64 GiB of memory or more, so `max_connections` reaches 5,000 (section 6.3)      |
| Storage     | gp3, storage autoscaling on, encrypted with a KMS key                           |
| Transport   | `rds.force_ssl = 1`                                                             |
| Backups     | Automated, with point-in-time recovery. Deletion protection on                  |
| Monitoring  | Performance Insights and Enhanced Monitoring                                    |
| Admin login | Stored in Secrets Manager with rotation. Used only by the provisioner           |

### 6.2 Per-customer isolation

| Item        | Rule                                                                                 |
|-------------|--------------------------------------------------------------------------------------|
| Database    | `fa_<durableId>`, owned by the customer role                                           |
| Role        | `fa_<durableId>`, random password, can connect to its own database only                |
| Public role | `REVOKE CONNECT ON DATABASE fa_<durableId> FROM PUBLIC`                                |
| Connections | `CONNECTION LIMIT 10` on each role (section 6.3)                                     |
| Admin role  | Is made a member of each customer role. RDS only lets the admin create a database for a role it is a member of |

### 6.3 Connections: direct to RDS, no pooler

Pods connect straight to the RDS endpoint. There is no PgBouncer and no RDS Proxy.

**Connections per customer**

FusionAuth runs 2 connection pools. Both use the same pool settings, so every pool value counts twice.

| Setting                         | Per pool | Per customer |
|---------------------------------|----------|--------------|
| `database.minimum-idle`         | 1        | 2 idle       |
| `database.maximum-pool-size`    | 3        | 6 at peak    |
| Migration lock connection       |          | 1, only while a migration runs |

The FusionAuth defaults are 10 idle and 40 maximum per pool. Left alone, 1,000 customers would hold 20,000 idle connections.

**Capacity of one instance**

| Item                                   | Value                                              |
|----------------------------------------|----------------------------------------------------|
| Planning limit                         | About 1,000 customers per instance                 |
| Idle connections at that limit         | 2,000                                              |
| RDS default `max_connections`          | `LEAST(DBInstanceClassMemory / 9531392, 5000)`     |
| `max_connections` on a 64 GiB instance | 5,000                                              |
| Room for bursts                        | About 3,000 connections                            |
| Customers that can peak at once        | About 750 (each adds 4 over its idle 2)            |

**Why this works**

- Free tier customers are idle most of the time. An idle customer holds 2 connections.
- 2,000 idle connections use 40% of the instance's connection limit.
- Three quarters of all customers would have to peak in the same moment to fill the instance.
- The role limit stops one customer from taking more than 10 connections, so one busy customer cannot fill the instance.
- A customer who hits the role limit gets errors alone. Other customers are not affected.

**Why not PgBouncer**

| Reason                 | Detail                                                                                      |
|------------------------|---------------------------------------------------------------------------------------------|
| Not proven             | FusionAuth's docs do not mention any pooler. The one staff suggestion says to test first    |
| Migration lock         | FusionAuth takes `PG_ADVISORY_LOCK`, a session lock. PgBouncer transaction mode breaks it   |
| No sharing             | PgBouncer pools per database and user, so customers could never share connections           |
| Extra shared component | Every customer would depend on it                                                           |
| Not needed             | The numbers above fit without it                                                            |

Direct connections keep the migration lock working as FusionAuth designed it. Rolling updates stay safe.

**Guardrails**

| Guardrail                    | Setting                                                    | Purpose                                                    |
|------------------------------|------------------------------------------------------------|------------------------------------------------------------|
| Role limit                   | `CONNECTION LIMIT 10`                                      | 6 for the running pod. 4 spare for a replacement pod starting during a rolling update (2 idle, 1 lock) |
| Connection lifetime          | `database.max-lifetime` of 30 minutes                      | The default is 240 seconds. That is about 8 new TLS logins per second for 2,000 connections. 30 minutes is about 1 per second |
| Alarm                        | CloudWatch `DatabaseConnections` above 3,500 (70%)         | Warns before the instance is full                          |
| Provisioning stop            | The account app stops placing customers on an instance at the planning limit | Keeps the idle total at 2,000         |

## 7. Workflows

The account app in this repository is the provisioner. Where it runs is not covered here.

### 7.1 New customer

```mermaid
sequenceDiagram
  participant U as Customer
  participant A as Account app
  participant SM as Secrets Manager
  participant DB as RDS
  participant FA as Account FusionAuth
  participant K as EKS API
  participant CF as CloudFront
  participant R53 as Route 53

  U->>A: Register, pick cloud id "acme"
  A->>A: Create durable id q7x2m4k9
  A->>CF: CreateDistributionTenant, domains q7x2m4k9.durable.fusionauth-free.cloud and acme.fusionauth-free.cloud, durableId = q7x2m4k9
  A->>SM: Read the RDS admin login
  A->>DB: Create role and database fa_q7x2m4k9
  A->>FA: Create the instance's application, register the members with it
  A->>A: Create the instance's API key, store it encrypted
  A->>K: Create namespace fa-q7x2m4k9 and its objects, with the database password and the kickstart values in Secrets
  K-->>A: Pod ready (/api/status)
  CF-->>A: Tenant deployed
  A->>R53: Create CNAME acme.fusionauth-free.cloud to q7x2m4k9.durable.fusionauth-free.cloud
  A-->>U: Instance ready at https://acme.fusionauth-free.cloud
```

- The tenant is created first, because CloudFront takes longer to deploy it than every other step and it needs nothing from them. CloudFront deploys it while the database and the pod are made, and the account app waits for it only before it creates the CNAME.
- The account app waits for the pod and for the tenant, but not for the CNAME to spread. The wildcard record in section 3.5 answers for the cloud id name until it has.

- No certificate work is needed. The cert on the multi-tenant distribution covers both domains.
- The durable name needs no record of its own. The wildcard `*.durable.fusionauth-free.cloud` covers it.
- `org.lattejava.fafc.service.ProvisioningService` runs these steps in the background. Every step can be run again, so a deployment that failed or was interrupted starts again from the first step. That replaces the database password and restarts the pod.
- A timer starts unfinished work again. The wait doubles after each failure in a row, up to 15 minutes.
- Only one app process works on an instance at a time. A process claims the deployment in the database (`deployments.claimed_by`) and renews the claim while it works. If the process stops, the claim ends and another process takes the work over.
- The HTTPRoute is only created when the `provisioning.kubernetes.gatewayName` setting names a gateway.
- The API key and the application's client secret are kept when the steps run again, because FusionAuth only reads the kickstart file the first time it starts.

### 7.2 Delete an instance

An owner starts this with the "Delete instance" button on the account home page. The deployment is in the `DELETING` state until the last step ends.

```mermaid
sequenceDiagram
  participant U as Owner
  participant A as Account app
  participant R53 as Route 53
  participant CF as CloudFront
  participant K as EKS
  participant DB as RDS
  participant FA as Account FusionAuth
  U->>A: Delete instance
  A->>A: Deployment state = DELETING
  A->>R53: Delete the cloud id CNAME, if it points at this durable name
  A->>CF: Turn the tenant off
  CF-->>A: Deployed
  A->>CF: Delete the tenant
  A->>K: Delete the namespace
  K-->>A: Namespace gone
  A->>DB: DROP DATABASE, DROP ROLE
  A->>FA: Delete the instance's application
  A->>A: Delete the organization
```

- The names go first, so nothing sends a request to an instance that is partly gone. The pod goes before its database, so the database has no open connections.
- CloudFront only deletes a tenant that is turned off and deployed.
- Every step can be run again. A deletion that failed or was interrupted is started again by the same timer, under the same claim, as a creation (7.1).
- The organization is deleted last. The durable id is never issued again.

### 7.3 Custom domain

```mermaid
sequenceDiagram
  participant U as Customer
  participant A as Account app
  participant D as Customer DNS
  participant CF as CloudFront
  participant ACM as ACM

  U->>A: Add auth.acme.com
  A-->>U: Create CNAME auth.acme.com to q7x2m4k9.durable.fusionauth-free.cloud
  U->>D: Create the CNAME
  A->>D: Check the CNAME resolves
  A->>CF: UpdateDistributionTenant, add domain, managed certificate request (token host = cloudfront)
  CF->>ACM: Request HTTP-validated certificate
  ACM->>CF: GET http://auth.acme.com/.well-known/pki-validation/...
  CF-->>ACM: Validation token
  ACM-->>CF: Certificate issued
  A->>CF: Poll status, attach certificate to the tenant
  A-->>U: https://auth.acme.com is live
```

- CloudFront renews managed certificates.
- A tenant can have only one pending certificate request at a time.
- The domain serves HTTP only until the certificate is attached.

## 8. Failure handling

| Failure                | Effect                                              | Recovery                                        |
|------------------------|-----------------------------------------------------|-------------------------------------------------|
| Customer pod crashes   | That customer is down for the restart time          | Kubernetes restarts it                          |
| Node fails             | Customers on that node are down until rescheduled   | Pods move to other nodes. Autoscaler adds a node |
| AZ fails               | About one third of customers restart in other AZs   | ALB, gateway, and NAT keep working in 2 AZs     |
| RDS primary fails      | All customers lose the database for 1 to 2 minutes  | Automatic failover to the standby               |
| Gateway pod fails      | None                                                | Other replicas take the traffic                 |
| Attack on one customer | WAF rate limits apply                               | Move the tenant to its own connection group, or give it its own web ACL |
| Region fails           | Full outage                                         | Out of scope for the first release              |

Each customer has one pod, so node maintenance causes a short outage per customer. This is accepted for a free tier.

## 9. Items to confirm before building

| # | Item                                                                                           | Fallback                                                                 |
|---|------------------------------------------------------------------------------------------------|--------------------------------------------------------------------------|
| 1 | AWS docs do not state that a `{{parameter}}` works in the origin domain name of a VPC origin. They state it only for standard origins. Test this first | Internet-facing ALB in public subnets. Lock it to CloudFront with the `com.amazonaws.global.cloudfront.origin-facing` prefix list and a secret origin header. `*.origin.fusionauth-free.cloud` becomes a public record |
| 2 | Whether CloudFront attaches a managed certificate to the tenant by itself after ACM issues it  | The account app attaches it, as drawn in section 7.3                      |
| 3 | Whether a custom domain that CNAMEs to a durable name, which the wildcard then CNAMEs to the routing endpoint, passes CloudFront's domain check without a `_cf-challenge` TXT record | The account app adds one TXT record per customer in our zone |
| 4 | Memory used by 2,000 idle connections on the chosen instance size. Measure it before fixing the planning limit of 1,000 customers | Larger instance, or a lower planning limit        |
| 5 | Customer-run proxies: the function overwrites their `X-Forwarded-Host`, so FusionAuth builds URLs with the `fusionauth-free.cloud` host | Keep the incoming value only when it is one of the tenant's registered domains |
| 6 | HTTP/3 on multi-tenant distributions is not listed as supported or unsupported                 | HTTP/2 only                                                               |
| 7 | Exact FusionAuth setting for trusted proxies, against the current FusionAuth version           | None needed                                                              |
| 8 | Whether FusionAuth runs well with a minimum idle of 1 per pool. The pool variable names in section 5.3 come from the docs' naming rule, not from a list | Raise minimum idle to 2 (4,000 idle connections at the planning limit) |
| 9 | The migration lock statement comes from FusionAuth staff comments on GitHub from 2021 and 2023, not from the docs | None needed with direct connections                   |
| 10 | The Route 53 default of 10,000 records per hosted zone was not checked against the current AWS quota page | Request an increase                                     |

- Item 1 is confirmed, on 2026-12-08: a request for `test1.fusionauth-free.cloud` reached its pod through the VPC origin, and the gateway matched it on the host `<durableId>.origin.fusionauth-free.cloud`. The fallback is not needed.

## 10. Sources

- FusionAuth Cloud proxy rules: https://fusionauth.io/docs/cloud/operate/configure-proxy
- FusionAuth proxy headers: https://fusionauth.io/docs/deploy/production/proxy-setup
- CloudFront multi-tenant distributions: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/distribution-config-options.html
- Tenant customization and parameters: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/tenant-customization.html
- Managed certificates: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/managed-cloudfront-certificates.html
- VPC origins: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/private-content-vpc-origins.html
- HTTPS to custom origins: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/using-https-cloudfront-to-custom-origin.html
- CloudFront quotas: https://docs.aws.amazon.com/AmazonCloudFront/latest/DeveloperGuide/cloudfront-limits.html
- FusionAuth pool settings: https://fusionauth.io/docs/reference/configuration
- FusionAuth migration locking: https://fusionauth.io/docs/update/database-migrations
- FusionAuth lock statement (staff comment): https://github.com/FusionAuth/fusionauth-issues/issues/849
- RDS `max_connections`: https://docs.aws.amazon.com/AmazonRDS/latest/UserGuide/CHAP_Limits.html
