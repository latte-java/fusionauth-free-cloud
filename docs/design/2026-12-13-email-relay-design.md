# Email relay

How each customer instance sends email out of the box, without one customer being able to harm another or see another's credentials.

The architecture is in [2026-12-07-architecture-design.md](2026-12-07-architecture-design.md). Section numbers such as "architecture 5.4" point there. The kickstart file and the stored API key are in [2026-12-11-instance-login-design.md](2026-12-11-instance-login-design.md), called "login" below.

## 1. Summary

Every instance sends email through a relay that the platform runs in the cluster. Each instance has its own username and password for the relay. The relay sends through Amazon SES, with one SES tenant per customer. No AWS credential ever reaches an instance.

| Decision                          | Choice                                                                                          |
|-----------------------------------|-------------------------------------------------------------------------------------------------|
| Email provider                    | Amazon SES, one account, one Region                                                             |
| Isolation of reputation           | One SES tenant and one configuration set per customer. SES pauses a tenant on its own findings  |
| What the instance talks to        | A Postfix relay in the cluster, on port 587 with STARTTLS                                       |
| Instance credentials              | Username is the durable id. Password is random, made by the account app                         |
| Who checks the password           | Dovecot, as the login service of Postfix, against the account database                          |
| Where the credentials are stored  | Two new columns of `deployments`: the password encrypted, and a salted hash of it               |
| What the relay reads              | One view, `smtp_logins`, with a database role that can read nothing else                        |
| How a new customer is added       | The account app writes the two columns while provisioning. The relay is not reloaded            |
| Sender address                    | `<cloud id>@mail.fusionauth-free.cloud`. The relay rejects any other                            |
| SES headers                       | A milter removes any `X-SES-*`, `Sender` and `Return-Path` header the instance sends and adds the tenant and configuration set of the login |
| Limits per customer               | The same milter counts recipients per login and rejects over the limit: 20 a minute, 500 a day  |
| Relay's SES credential            | One IAM user, used only by the relay                                                            |
| How the instance gets its settings | The kickstart file sets the email settings of the default tenant                               |
| Instances made before this        | Left alone. They keep the email settings they have                                              |
| TLS to the relay                  | A certificate that the relay signs itself. The kickstart file tells the instance to trust the relay by name |
| Customer's own SMTP server        | Still allowed. The customer can replace the settings in their instance                          |

Not in this design: sending from a customer's own domain through the relay, and a page that shows a customer their email volume.

## 2. Parts

```mermaid
flowchart LR
  subgraph platform["Platform"]
    app["Account app"]
    db[("Account database<br/>deployments, view smtp_logins")]
  end
  subgraph instance["Customer instance namespace"]
    fa["FusionAuth pod"]
  end
  subgraph relay["Namespace: mail-relay"]
    postfix["Postfix"]
    dovecot["Dovecot (login checks only)"]
    milter["Milter"]
  end
  ses["Amazon SES<br/>tenant per customer"]

  app -- "1. Create tenant and configuration set" --> ses
  app -- "2. Write password columns" --> db
  app -- "3. Kickstart values" --> instance
  fa -- "SMTP 587, username and password" --> postfix
  postfix --> dovecot
  postfix --> milter
  dovecot -- "read" --> db
  milter -- "read" --> db
  postfix -- "SMTP 587, IAM credential" --> ses
```

| Part                     | Where                    | Count                 | Created by                          |
|--------------------------|--------------------------|-----------------------|-------------------------------------|
| Domain identity `mail.fusionauth-free.cloud` | SES      | 1                     | Terraform                           |
| IAM user for the relay   | IAM                      | 1                     | Terraform                           |
| Relay (Postfix, Dovecot, milter) | EKS, namespace `mail-relay` | 2 pods         | `deploy-relay.sh`                   |
| Database role `mail_relay` | RDS, account database  | 1                     | `deploy-relay.sh` (section 4.2)     |
| View `smtp_logins`       | Account database         | 1                     | Migration                           |
| SES tenant               | SES                      | 1 per customer        | Account app, while provisioning     |
| SES configuration set    | SES                      | 1 per customer        | Account app, while provisioning     |
| Relay username and password | `deployments` row     | 1 per customer        | Account app, while provisioning     |
| Email settings           | Default tenant of the instance | 1 per customer  | Kickstart, when the pod first starts |

## 3. SES

### 3.1 Shared objects

| Object                 | Setting                                                                                      |
|------------------------|----------------------------------------------------------------------------------------------|
| Domain identity        | `mail.fusionauth-free.cloud`, with DKIM. It covers every address at that domain              |
| MAIL FROM domain       | `bounce.mail.fusionauth-free.cloud`, so SPF lines up with the sender domain                  |
| DNS records            | The three DKIM CNAME records, the MX and SPF records of the MAIL FROM domain, and a DMARC record |
| Account                | Out of the SES sandbox, with a daily quota well above the sum of the per-customer limits     |

`mail.` is a domain of its own so that a cloud id can never be an address at `fusionauth-free.cloud` itself, such as `billing@fusionauth-free.cloud`.

### 3.2 Per-customer objects

All three are named after the durable id, so the name never changes and is never reused.

| Object                   | Name            | Notes                                                              |
|--------------------------|-----------------|--------------------------------------------------------------------|
| Tenant                   | The durable id  | Reputation policy `Standard`: SES pauses the tenant on a high-severity finding |
| Configuration set        | The durable id  | Associated with the tenant                                         |
| Association of the identity | —            | The shared domain identity is associated with the tenant           |

SES rejects a send when the identity or the configuration set in it is not associated with the tenant in it. A paused tenant fails only its own sends.

- SES accepts a send that names no tenant. Nothing in SES forces a tenant, so the milter is the only thing that ties a message to its customer.
- For about a minute after a configuration set is created, SES can refuse to associate it ("not an SES resource"). The app tries again until it works.

### 3.3 The relay's credential

- One IAM user. Its policy allows `ses:SendRawEmail` on the domain identity and on configuration sets, only from an address at the mail domain, and nothing else.
- SES SMTP passwords come from an IAM user's access key and cannot come from a role's temporary credentials, so this is a long-lived key. It is in the Terraform state, and `deploy-relay.sh` copies it into the Secret `mail-relay`, which only the relay pods read.
- The IAM condition key `ses:TenantName` does not apply to SMTP sends. The relay, not IAM, is what ties a login to a tenant (section 5.3).

## 4. Credentials

### 4.1 Columns and view

Migration `0.3.0.sql`:

| Column                           | Holds                                                                                   |
|----------------------------------|-----------------------------------------------------------------------------------------|
| `deployments.smtp_password`      | The password, encrypted the same way as `api_key` (login 4.5). Used to run provisioning again |
| `deployments.smtp_password_hash` | `{SSHA256}` followed by Base64 of the SHA-256 of the password and a 16-byte salt, then the salt. This is a form Dovecot reads |

Both are null until provisioning first reaches the step that makes them.

```sql
CREATE VIEW smtp_logins AS
  SELECT d.durable_id                                   AS username,
         d.smtp_password_hash                           AS password,
         o.cloud_id || '@mail.fusionauth-free.cloud'    AS sender
  FROM deployments d
  JOIN organizations o ON o.id = d.organization_id
  WHERE d.smtp_password_hash IS NOT NULL
    AND d.state <> 'DELETING';
```

- A view, not a table, so there is nothing to keep in step. A deleted organization, a deployment that is being deleted, and a changed cloud id all show at once.
- The password is 32 random characters, so a salted SHA-256 is enough. A slow hash would add cost to every login for no gain.

### 4.2 The relay's database role

| Item       | Setting                                                                                     |
|------------|---------------------------------------------------------------------------------------------|
| Role       | `mail_relay`, with `CONNECT` on the account database and `SELECT` on `smtp_logins` only     |
| Password   | Random, made once by `deploy-relay.sh` and kept only in the Secret `mail-relay`             |
| Created by | `deploy-relay.sh`, with the RDS admin login, the same way `deploy-app.sh` creates the app's role |
| Limit      | `CONNECTION LIMIT 10`                                                                       |

The role cannot read `deployments`, so it cannot read the encrypted password or the encrypted API key.

## 5. The relay

### 5.1 Kubernetes objects

| Object         | Details                                                                                       |
|----------------|-----------------------------------------------------------------------------------------------|
| Namespace      | `mail-relay`                                                                                  |
| Deployment     | 2 pods, each with two containers: `relay` (Postfix and Dovecot, image from `src/main/relay`) and `milter` (the account app's image, started with the main class `MilterMain`). Spread over two nodes |
| Service        | `smtp.mail-relay.svc.cluster.local`, port 587                                                 |
| Secrets        | `mail-relay`: the SES SMTP credential, the database login and the limits. `mail-relay-tls`: the certificate |
| NetworkPolicy  | In: port 587 from instance namespaces only. Out: DNS, RDS on 5432, and the SES SMTP endpoint on 587 |

Postfix keeps its queue on the pod's own disk. Mail that SES has not yet accepted is lost if the pod is lost. The email is password resets and verifications, which the user can ask for again.

### 5.2 Postfix and Dovecot

| Setting                               | Value                                                                          |
|---------------------------------------|--------------------------------------------------------------------------------|
| Port                                  | 587 only. Login required, and only after STARTTLS                              |
| Login checks                          | `smtpd_sasl_type = dovecot`. Dovecot runs only its login service, with an SQL lookup on `smtp_logins` |
| Recipients                            | Any. This is a relay for logged-in clients only                                |
| Next hop                              | `relayhost` is the SES SMTP endpoint of the Region, port 587, TLS required, with the IAM user's SMTP credential |
| Message size                          | 1 MB                                                                           |
| Recipients per message                | 5                                                                              |
| Retry                                 | Give up after 1 hour. A late password reset is of no use                       |

Dovecot keeps the answer of a lookup for 60 seconds. A new login works at once unless it was tried in the last minute. A removed login can still log in for up to a minute, and the milter, which keeps its own answer for 60 seconds, then refuses its messages.

When SES refuses a message, Postfix logs the reason and removes the message. The bounce notice that Postfix writes is
thrown away, not sent. The sender address has no mailbox, and SES reports bounces itself.

### 5.3 The milter

The milter is part of the account app's code (package `org.lattejava.fafc.relay`). Postfix reaches it over TCP on the pod's loopback address, port 8891, and gives it the login name of each message. For each message the milter does this, in order:

1. Reads the login's `sender` from `smtp_logins`. It keeps the answer for 60 seconds.
2. Rejects the message unless the envelope sender is that address, and the message has exactly one `From` header whose one address is that address.
3. Counts each recipient against the login's limits and rejects the message when over (section 5.4).
4. Removes every header whose name starts with `X-SES-`, and every `Sender` and `Return-Path` header.
5. Adds `X-SES-TENANT` and `X-SES-CONFIGURATION-SET`, both set to the login name.

Postfix accepts nothing while it cannot reach the milter, and the milter answers with a temporary error while it cannot read the database.

Step 4 matters because FusionAuth lets an admin add their own email headers. Without it a customer could name another customer's tenant.

The check on the `From` header matters because the shared identity covers every address at the domain. SES would accept `other@mail.fusionauth-free.cloud` from any customer.

### 5.4 Limits

| Limit                        | Value                        | On reaching it                                |
|------------------------------|------------------------------|-----------------------------------------------|
| Recipients per login per minute | 20                          | Temporary error. FusionAuth can try again     |
| Recipients per login per day | 500                          | Temporary error until the next UTC day        |

- Each pod counts in memory and enforces half of each limit, since there are two pods. The counts are lost when a pod restarts. This is good enough to stop one customer from using up the account's quota.
- The limits are settings of the relay, the same for every customer.

### 5.5 TLS

FusionAuth checks the certificate of the SMTP server. The cluster has no cert-manager, so the relay does not use a public certificate.

| Item        | Choice                                                                                           |
|-------------|--------------------------------------------------------------------------------------------------|
| Name        | `smtp.mail-relay.svc.cluster.local`, the name of the Service. The app setting `provisioning.email.host` |
| Certificate | Signed by the relay itself, made once by `deploy-relay.sh`, good for ten years, in the Secret `mail-relay-tls` |
| Trust       | The kickstart request sets the tenant's extra SMTP property `mail.smtp.ssl.trust` to the relay's name, so the instance accepts the certificate of that host only |

The connection is encrypted but the relay is not proven to be the relay. The network policy of the instance already limits port 587 to the `mail-relay` namespace.

## 6. The instance

### 6.1 Kickstart

One more request in the kickstart file (login 4), before the others. It sits between two marker lines, and the app leaves it out when the email setting is off:

```json
{
  "method": "PATCH",
  "url": "/api/tenant/#{FUSIONAUTH_TENANT_ID}",
  "body": {
    "tenant": {
      "emailConfiguration": {
        "host": "#{ENV.KICKSTART_SMTP_HOST}",
        "port": 587,
        "security": "TLS",
        "username": "#{ENV.KICKSTART_SMTP_USERNAME}",
        "password": "#{ENV.KICKSTART_SMTP_PASSWORD}",
        "defaultFromEmail": "#{ENV.KICKSTART_SMTP_SENDER}",
        "defaultFromName": "#{ENV.KICKSTART_SMTP_SENDER_NAME}",
        "properties": "mail.smtp.ssl.trust=#{ENV.KICKSTART_SMTP_HOST}"
      }
    }
  }
}
```

| Variable                      | Value                                   | From                   |
|-------------------------------|-----------------------------------------|------------------------|
| `KICKSTART_SMTP_HOST`         | The relay's name                        | Deployment manifest    |
| `KICKSTART_SMTP_USERNAME`     | The durable id                          | Deployment manifest    |
| `KICKSTART_SMTP_PASSWORD`     | The relay password                      | The kickstart Secret   |
| `KICKSTART_SMTP_SENDER`       | `<cloud id>@mail.fusionauth-free.cloud` | Deployment manifest    |
| `KICKSTART_SMTP_SENDER_NAME`  | The organization's name, without quotes, backslashes and control characters | The kickstart Secret, because it can hold characters that are not safe in a manifest |

### 6.2 Issuer and email templates

The kickstart file also does this:

| Request                         | When            | What                                                                         |
|---------------------------------|-----------------|------------------------------------------------------------------------------|
| `PATCH` the tenant's `issuer`   | Always, first   | `https://<cloud id>.fusionauth-free.cloud`, from the variable `KICKSTART_URL` |
| `POST` three email templates    | With email only | Forgot password, set up password, email verification. Each has an HTML and a text version |
| The email request above         | With email only | It also names the three templates and turns email verification on            |

- The templates follow the ones FusionAuth ships, in the look of the account site. They are files of the kickstart ConfigMap, which the kickstart file includes.
- Every link in them starts with `${tenant.issuer}`.
- Email verification is on because FusionAuth drops the verification template from a tenant that has it off. The first admin is created with `skipVerification`.

### 6.3 Network policy

The instance's policy (architecture 5.4) gets one more outbound rule: TCP 587 to the `mail-relay` namespace. Everything else in the VPC stays blocked.

## 7. Provisioning changes

### 7.1 Create

```mermaid
flowchart TD
  a["CREATING_DATABASE: database and role"] --> b["CREATING_SERVER"]
  b --> c["Create application in the account FusionAuth"]
  c --> d["New: create SES tenant and configuration set, associate them and the identity"]
  d --> e["New: make the relay password, or read the stored one. Write both columns"]
  e --> f["Deploy the namespace with the kickstart values"]
  f --> g["STARTING_FUSIONAUTH and on, as today"]
```

| Step                    | Safe to run again because                                                              |
|-------------------------|----------------------------------------------------------------------------------------|
| SES tenant and configuration set | "Already exists" is treated as done                                           |
| Relay password          | Made once. A later run decrypts `smtp_password` and reuses it, as with the API key. The kickstart file runs only once, so a new password on a later run would never reach the instance |

No new deployment state. Both new steps are part of `CREATING_SERVER`.

Email is on when the app setting `provisioning.email.identityARN` is set. Without it the app makes no SES objects and no password, and the kickstart file has no email request.

### 7.2 Delete

Two more steps in the delete workflow (architecture 7.2), after the instance's database is dropped:

1. Delete the two associations, the SES tenant and the configuration set. "Not found" is treated as done.
2. Nothing for the login: the view leaves out a deployment in `DELETING`, so the login stops working when the delete starts.

### 7.3 Code

| Change                                           | Where                                                             |
|--------------------------------------------------|-------------------------------------------------------------------|
| New `EmailProvisioner`: the SES calls            | `org.lattejava.fafc.service.provisioning`                         |
| Call it, make and store the password             | `ProvisioningService`                                             |
| The relay login (`SMTPLogin`)                    | `Kickstart`, `ClusterProvisioner`, `kickstart-secret.yaml`, `deployment.yaml`, `kickstart-config-map.yaml` |
| Outbound rule                                    | `network-policy.yaml`                                             |
| Columns and view                                 | `src/main/resources/db/0.3.0.sql`                                 |
| The milter                                       | `org.lattejava.fafc.relay`. `app.sh` runs it when `APP_MAIN` names `MilterMain` |
| SES identity, DNS records, IAM user, ECR repository, the app role's new SES permissions | `src/main/terraform/email.tf` |
| Relay image and manifest                         | `src/main/relay`, `src/main/kubernetes/mail-relay.yaml`, applied by `src/main/scripts/deploy-relay.sh` |

The account app's role gains `ses:CreateTenant`, `ses:DeleteTenant`, `ses:CreateConfigurationSet`, `ses:DeleteConfigurationSet`, `ses:CreateTenantResourceAssociation` and `ses:DeleteTenantResourceAssociation`.

## 8. What the customer can do, and failures

| Event                                              | Result                                                                             |
|----------------------------------------------------|------------------------------------------------------------------------------------|
| Customer reads their relay password                | They can only send as their own address, within their own limits                   |
| Customer changes the sender address                | The relay rejects the message. FusionAuth shows the error in its email test        |
| Customer adds an `X-SES-TENANT` header             | The milter removes it                                                              |
| Customer changes or clears the email settings      | Email stops or goes through their own server. Nothing sets the platform's settings again |
| Customer sends a burst                             | Their login is limited. Others are not affected                                    |
| Customer's mail bounces or draws complaints        | SES pauses their tenant. The relay passes the SES error back. Others are not affected |
| Account database is down                           | Logins fail. The instances are on the same server, so they are down too            |
| One relay pod is down                              | The Service sends connections to the other pod                                     |
| SES is down or the account is paused               | Postfix holds mail for up to 1 hour, then drops it                                 |

**Instances made before this** are left alone. They have no SES objects and no relay login, and keep the email settings they have.

**Not built yet:** an alarm when SES pauses a tenant, and an alarm on the account's bounce and complaint rates.

## 9. What was checked

| # | Item                                                                                       | Result                                                                 |
|---|--------------------------------------------------------------------------------------------|------------------------------------------------------------------------|
| 1 | One domain identity can be associated with many tenants                                    | Yes. Tested in the SES sandbox                                         |
| 2 | SES ties a tenant to its configuration set                                                 | Yes. A send that names one tenant and another tenant's set is refused  |
| 3 | A send with no tenant                                                                      | SES accepts it. The milter always adds the tenant                      |
| 4 | SES accepts `X-SES-TENANT` together with `X-SES-CONFIGURATION-SET` over SMTP               | Yes. Tested with the relay's login. SES also refuses another tenant's set, an unknown tenant, and a sender outside the mail domain |
| 5 | The kickstart request and `mail.smtp.ssl.trust` on FusionAuth 1.72.0                       | Works. Tested locally: FusionAuth sent through the relay to Mailpit    |
| 6 | The relay's login checks, sender checks, header changes and limits                         | Work. Tested locally with a real Postfix, Dovecot and milter           |
| 7 | The cost of an SES tenant                                                                  | $0.005 a month each                                                    |
| 8 | The account is out of the SES sandbox                                                      | Not yet. In the sandbox SES sends only to verified addresses, 200 a day |
| 9 | The SES tenant quota (10,000 by default) is raised before the customer count nears it      | To do when needed                                                      |

## 10. Sources

- [SES tenants](https://docs.aws.amazon.com/ses/latest/dg/tenants.html)
- [SES SMTP credentials](https://docs.aws.amazon.com/ses/latest/dg/smtp-credentials.html)
- [Controlling access to SES](https://docs.aws.amazon.com/ses/latest/dg/control-user-access.html)
- [Actions and condition keys for SES](https://docs.aws.amazon.com/service-authorization/latest/reference/list_amazonses.html)
- [Actions and condition keys for SES v2](https://docs.aws.amazon.com/service-authorization/latest/reference/list_amazonsimpleemailservicev2.html)
