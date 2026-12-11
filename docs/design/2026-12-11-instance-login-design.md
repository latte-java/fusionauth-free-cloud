# Instance login

How a customer logs in to the admin pages of their FusionAuth instance for the first time, and every time after.

The architecture is in [2026-12-07-architecture-design.md](2026-12-07-architecture-design.md). Section numbers such as "architecture 7.1" point there.

## 1. Summary

A customer logs in to their instance with their FusionAuth Free Cloud account. The instance has an identity provider that points at the account FusionAuth (`auth.fusionauth-free.cloud`). The customer never sets a password in the instance.

| Decision                         | Choice                                                                                        |
|----------------------------------|-----------------------------------------------------------------------------------------------|
| How the instance is first set up | A kickstart file creates the API key, the admin user and the identity provider. The account app makes no call to the instance while it is created |
| Who the customer logs in with    | The account FusionAuth, through an OpenID Connect identity provider in the instance           |
| OAuth client                     | One application per customer in the account FusionAuth                                        |
| Instance user                    | Created by kickstart, registered for the FusionAuth admin application with the `admin` role   |
| Linking                          | Link on email. Do not create the user if they do not exist                                    |
| "Open" button in the account app | Links to `/admin/?idp_hint=<provider id>` on the instance. CloudFront functions carry the hint over to the admin login, so the customer is logged in with no login page and no click |
| Registration by the provider     | Off. The provider is enabled for the FusionAuth admin application, with "Create registration" off |
| Identity provider id             | The same UUID in every instance, so the `idp_hint` is always the same                         |
| API key afterwards               | Stays in the instance. It can call every API, but it cannot manage API keys                   |
| Where the API key is stored      | The `deployments` table of the account app, encrypted with a key from Secrets Manager         |
| Who gets an admin user           | Every `ACTIVE` member of the organization, owner or contributor                               |
| Customer's application           | Requires a registration. The account app registers each member with it                        |
| Repair                           | A "Repair login" button on the account home page                                              |
| Deployments made before this     | Deleted and created again                                                                     |

## 2. Parts

```mermaid
flowchart LR
  user(["Customer"])
  subgraph platform["Platform"]
    app["Account app"]
    auth["Account FusionAuth<br/>auth.fusionauth-free.cloud"]
    db[("Account database<br/>deployments.api_key")]
  end
  subgraph instance["Customer instance: acme.fusionauth-free.cloud"]
    key["API key<br/>(from kickstart)"]
    idp["Identity provider<br/>(from kickstart)"]
    admin["Admin user<br/>(from kickstart)"]
  end

  app -- "1. Create application" --> auth
  app -- "2. Kickstart file and its values" --> instance
  app --- db
  user -- "Log in" --> idp
  idp -- "OpenID Connect" --> auth
  idp -. "links by email" .-> admin
```

| Part                 | Where                   | Count          | Created by                     |
|----------------------|-------------------------|----------------|--------------------------------|
| Application          | Account FusionAuth      | 1 per customer | Account app, while provisioning |
| Kickstart file       | Kubernetes ConfigMap    | 1 per customer, all the same | Account app, while provisioning |
| Kickstart values     | Pod variables. The secret ones come from a Secret | 1 set per customer | Account app, while provisioning |
| API key              | Instance                | 1 per customer | Kickstart, when the pod first starts |
| Admin users          | Instance                | 1 per `ACTIVE` member | Kickstart for the user who created the organization. The account app, with the API key, for the others (section 5) |
| Identity provider    | Instance                | 1 per customer | Kickstart, when the pod first starts |

## 3. Account FusionAuth: one application per customer

| Setting                  | Value                                                                                   |
|--------------------------|-----------------------------------------------------------------------------------------|
| Application id           | The organization's id. No new column is needed, and creating it again is safe           |
| Name                     | `Instance <cloudId> (<durableId>)`                                                      |
| Client secret            | Created by the account FusionAuth. The account app reads it back each time it deploys the pod, and stores it only in the kickstart Secret (section 4) |
| Authorized redirect URLs | `https://<cloudId>.fusionauth-free.cloud/oauth2/callback` and `https://<durableId>.durable.fusionauth-free.cloud/oauth2/callback` |
| Enabled grants           | `authorization_code`                                                                    |
| Require registration     | Yes. The account app registers each `ACTIVE` member with the application (section 5)    |
| Signing keys and lambda  | The tenant's defaults. The provider reads `email` from the userinfo endpoint, with the `openid email` scope |

- Each customer has their own application because the instance's admin can read the provider's client secret. A shared application would give every customer the same secret.
- The account app's API key in the account FusionAuth (`fusionauth_api_key.app` in `src/main/fusionauth/terraform/configuration/fusionauth.tf`) can only search users today. It gains `GET`, `POST`, `PUT` and `DELETE` on `/api/application`, and `GET`, `POST` and `DELETE` on `/api/user/registration`.
- A change of cloud id (architecture 3.5) and a custom domain (architecture 7.3) each add a redirect URL to the application. Neither is built yet. They must update the application when they are.
- The application is created before the pod is deployed, because kickstart needs its client id and secret.
- The registration is needed because the instance links on email. Without it, if a member's account were deleted, anyone could register that email in the account FusionAuth and log in to the instance as that member.
- Deleting an instance (architecture 7.2) deletes the application, before the organization is deleted.

## 4. Kickstart

The kickstart file is the same for every customer. It reads the customer's values from the pod's variables. It creates the API key, then the admin user, then the identity provider.

```json
{
  "variables": {
    "identityProviderId": "<one fixed UUID, the same in every instance>"
  },
  "apiKeys": [
    {
      "key": "#{ENV.KICKSTART_API_KEY}",
      "description": "FusionAuth Free Cloud uses this key to set up and repair the login of this instance. Do not delete it."
    }
  ],
  "requests": [
    {
      "method": "POST",
      "url": "/api/user/registration",
      "body": {
        "user": {
          "email": "#{ENV.KICKSTART_ADMIN_EMAIL}"
        },
        "registration": {
          "applicationId": "3c219e58-ed0e-4b18-ad48-f4f92793ae32",
          "roles": ["admin"]
        },
        "skipVerification": true
      }
    },
    {
      "method": "POST",
      "url": "/api/identity-provider/#{identityProviderId}",
      "body": {
        "identityProvider": {
          "type": "OpenIDConnect",
          "name": "FusionAuth Free Cloud",
          "enabled": true,
          "buttonText": "Log in with FusionAuth Free Cloud",
          "linkingStrategy": "LinkByEmailForExistingUser",
          "oauth2": {
            "authorization_endpoint": "#{ENV.KICKSTART_ACCOUNT_URL}/oauth2/authorize",
            "token_endpoint": "#{ENV.KICKSTART_ACCOUNT_URL}/oauth2/token",
            "userinfo_endpoint": "#{ENV.KICKSTART_ACCOUNT_URL}/oauth2/userinfo",
            "client_id": "#{ENV.KICKSTART_CLIENT_ID}",
            "client_secret": "#{ENV.KICKSTART_CLIENT_SECRET}",
            "scope": "openid email"
          },
          "applicationConfiguration": {
            "3c219e58-ed0e-4b18-ad48-f4f92793ae32": {
              "enabled": true,
              "createRegistration": false
            }
          }
        }
      }
    }
  ]
}
```

| Variable                        | Value                                                              | From                 |
|---------------------------------|--------------------------------------------------------------------|----------------------|
| `FUSIONAUTH_APP_KICKSTART_FILE` | `/usr/local/fusionauth/kickstart/kickstart.json`                   | `deployment.yaml`    |
| `KICKSTART_API_KEY`             | 64 random letters and digits                                       | Secret `fusionauth-kickstart` |
| `KICKSTART_ADMIN_EMAIL`         | The email of the user who created the organization                 | `deployment.yaml`    |
| `KICKSTART_ACCOUNT_URL`         | The address of the account FusionAuth, `https://auth.fusionauth-free.cloud` | `deployment.yaml` |
| `KICKSTART_CLIENT_ID`           | The id of the customer's application (section 3)                   | `deployment.yaml`    |
| `KICKSTART_CLIENT_SECRET`       | The client secret of the customer's application                    | Secret `fusionauth-kickstart` |

### 4.1 API key

| Item             | Choice                                                                                          |
|------------------|-------------------------------------------------------------------------------------------------|
| Key value        | Created by the account app before the pod is first deployed, and stored encrypted in `deployments.api_key` (section 4.5) |
| Permissions      | None listed, which FusionAuth treats as every endpoint                                          |
| Key manager      | Not set, so the key cannot create, read, change or delete API keys                              |

- The key is first in the file. If a later request fails, the account app can still reach the instance to fix it.

### 4.2 Admin user

- The user has no password. FusionAuth allows that from version 1.59.0 ([FusionAuth/fusionauth-issues#484](https://github.com/FusionAuth/fusionauth-issues/issues/484)). The user logs in through the identity provider only.
- The instance has no SMTP at first, so "Forgot password" sends nothing. That is fine, because the user does not need a password.
- The admin user exists as soon as FusionAuth answers, so a visitor never sees the setup wizard.
- The account app knows the email when the customer creates the organization. Provisioning that starts again later (architecture 7.1) has no current user, so it reads the owner's email from the account FusionAuth, as `UserService.emails` does today.

### 4.3 Identity provider

- The id is one fixed UUID, the same in every instance. Ids only need to be unique inside one instance. The "Open" link (section 7) uses it as the `idp_hint`.
- The three endpoints are written out. With the issuer alone, FusionAuth would have to fetch the account FusionAuth's discovery document while the pod is still starting.
- The provider never creates a user and never creates a registration. Only a user that kickstart, the account app (section 5), or the instance's own admin has created and registered can get in.
- The first login links the instance user to the account user by email. Later logins use the link, so a later change of email in the account does not break the login.

### 4.4 Delivery

- The file is a ConfigMap named `fusionauth-kickstart` in the customer's namespace, mounted at `/usr/local/fusionauth/kickstart`. It holds no secret.
- The API key, the client secret and the admin's email are in a Secret named `fusionauth-kickstart`. The email is there because an email can hold characters that are not safe in a manifest, and a Secret holds Base64.
- The id of the FusionAuth admin application is written in the file. It is the same in every FusionAuth.
- The API key is stored before the pod is deployed. Provisioning that starts again uses the stored key and never makes a second one. Kickstart only runs on an empty database, so a second key would never reach the instance.
- The ConfigMap, the Secret and the variables stay after the first start. FusionAuth skips kickstart on a database that has data.
- The account FusionAuth already gets its API key the same way (`src/main/kubernetes/auth.yaml`).

### 4.5 Encrypting the stored API key

The key can do everything in a customer's instance, so the account database never holds it as plain text.

| Item            | Choice                                                                                   |
|-----------------|------------------------------------------------------------------------------------------|
| Cipher          | AES-256-GCM, with a new random 12-byte nonce for every value                             |
| Encryption key  | 32 random bytes in a Secrets Manager secret that Terraform creates                       |
| Setting         | `provisioning.apiKey.secretARN`. The app reads the secret once, when it is first needed  |
| Local setting   | `provisioning.apiKey.encryptionKey` holds the key itself when no secret is named. For local runs and tests |
| Stored value    | Base64 of the nonce followed by the cipher text                                          |
| Bound to        | The organization's id, as the additional data, so a value copied to another row does not decrypt |

## 5. Members

Every `ACTIVE` member of the organization, owner or contributor, is an admin of the instance. Each member needs two things:

| What                                   | Where              | Why                                                    |
|----------------------------------------|--------------------|--------------------------------------------------------|
| A registration with the customer's application | Account FusionAuth | The application requires it (section 3)        |
| A user with the `admin` role on the FusionAuth admin application | Instance | The provider links to it by email and never creates one (section 4.3) |

| Event                                   | Account FusionAuth              | Instance                                       |
|-----------------------------------------|---------------------------------|------------------------------------------------|
| The organization is created             | Register the creator, before the pod is deployed | Kickstart creates the user      |
| A member accepts an invitation (`MembershipService.acceptInvitation`) | Register the member | Create the user, with the API key |
| A member leaves or is removed (`leave`, `remove`) | Delete the registration | Delete the user, with the API key          |
| A member's role changes (`changeRole`)  | Nothing                         | Nothing. Both roles are admins of the instance |
| The instance is deleted                 | Delete the application, which deletes its registrations | Nothing. The instance is gone |

- The account app calls the instance at its durable name, `https://<durableId>.durable.fusionauth-free.cloud`, with the API key in the `Authorization` header. The durable name works from wherever the account app runs, and needs no change to the pod's NetworkPolicy (architecture 5.4).
- The user is created the same way as in kickstart: `POST /api/user/registration`, with the email and no password.
- While the instance is created, the account app only calls it for members other than the first owner, after the DNS step. Kickstart creates the first owner. A failure of these calls does not fail the creation.
- The test-only setting `provisioning.instance.url` replaces the address of every instance in these calls.
- The registration is deleted before the member row is. If the account FusionAuth does not delete it, the member is not removed.
- The call to the account FusionAuth is the one that decides access. A removed member cannot log in through the provider once their registration is gone, even if the call to the instance failed.
- A failed call to the instance does not undo the membership change. It is logged, and "Repair login" (section 8) fixes it.
- A member who joins while the instance is still being created is registered and made an admin by the creation itself, which reads the members when it runs.

## 6. Provisioning changes

```mermaid
sequenceDiagram
  participant A as Account app
  participant AF as Account FusionAuth
  participant ADB as Account database
  participant K as EKS API
  participant I as Instance

  A->>ADB: Store a new API key, if the deployment has none
  Note over A: Create the tenant and the database (unchanged)
  A->>AF: Create the application, if missing. Read its client secret
  A->>AF: Read the owner's email
  A->>K: Apply the namespace objects, with the kickstart file and its values
  K-->>A: Pod ready
  Note over I: Kickstart has created the API key, the admin user and the identity provider
  Note over A: Wait for the tenant, create the CNAME (unchanged)
  A->>ADB: State = DONE
```

| Change                | Detail                                                                                          |
|-----------------------|-------------------------------------------------------------------------------------------------|
| States                | No new state. The application is created in the `CREATING_SERVER` step, before the pod is deployed |
| New column            | `deployments.api_key TEXT`, encrypted (section 4.5). Null only until provisioning first runs                      |
| Migration             | A new file in `src/main/resources/db`. It adds the column                                       |
| Kubernetes            | New templates `kickstart-config-map.yaml` and `kickstart-secret.yaml`. `deployment.yaml` gains the volume, the mount and the six variables |
| New service           | `org.lattejava.fafc.service.provisioning.LoginProvisioner`: the application and registrations of section 3, and the instance calls of sections 5 and 8 |
| `MembershipService`   | Calls the new service on the events of section 5                                                |
| New route             | `POST /account/deployment/repair-login`, for owners (section 8)                                 |
| New setting           | `provisioning.apiKey.secretARN`, and the Secrets Manager secret in Terraform (section 4.5)      |
| Existing deployments  | Deleted and created again before this is released. Kickstart does not run on a database that has data, so they could never get the API key |
| `ProvisioningService` | Creates the application before `cluster.deploy`, and deletes it in `delete`                     |
| Terraform             | The account app's API key gains the application and registration endpoints (section 3)          |
| Edge functions        | The two rules of section 7.1, in `src/main/terraform/edge.tf`                                   |
| Account home page     | The "Open" button links to `https://<cloudId>.fusionauth-free.cloud/admin/?idp_hint=<provider id>` |

- Every call can be run again, like the other steps.
- The account app does not check that kickstart worked. See section 9, item 1.

## 7. Logging in

FusionAuth's admin pages start their own login, with their own `state` and PKCE values, and do not pass `idp_hint` on. So the edge carries the hint from the `/admin/` request over to the login request that the admin pages build.

```mermaid
sequenceDiagram
  participant U as Browser
  participant A as Account app
  participant CF as CloudFront functions
  participant I as Instance
  participant AF as Account FusionAuth

  U->>A: Click "Open" on the account home page
  A-->>U: Link to https://acme.fusionauth-free.cloud/admin/?idp_hint=<provider id>
  U->>CF: GET /admin/?idp_hint=<provider id>
  CF->>I: The same request
  I-->>CF: 302 /oauth2/authorize, with state and PKCE
  CF-->>U: The same answer, plus the cookie fafc-idp-hint
  U->>CF: GET /oauth2/authorize, with the cookie
  CF->>I: The same request, plus idp_hint from the cookie
  I-->>U: 302 to the account FusionAuth. The login page is skipped
  U->>AF: Authorize. Already logged in, so no form
  AF-->>I: Code, at /oauth2/callback
  I->>AF: Exchange the code, read the email
  I->>I: Find the user by email, or by the link
  I-->>U: Admin pages
```

### 7.1 The CloudFront functions

Both functions exist already in `src/main/terraform/edge.tf`. Each gains one rule.

| Function                          | When                                                                                  | What it does                                              |
|-----------------------------------|---------------------------------------------------------------------------------------|-----------------------------------------------------------|
| `content_type` (viewer response)  | The request was for `/admin/` and had an `idp_hint` that is a UUID                    | Adds the cookie, with the hint as its value, to the answer |
| `forwarded_host` (viewer request) | The path is `/oauth2/authorize`, the cookie holds a UUID, `client_id` is the FusionAuth admin application, and the request has no `idp_hint` | Adds `idp_hint=<cookie value>` to the query string, then passes the request on |

| Cookie attribute | Value               | Why                                                              |
|------------------|---------------------|------------------------------------------------------------------|
| Name             | `fafc-idp-hint`     |                                                                  |
| Value            | The `idp_hint` of the `/admin/` request | It is a provider id. It holds no secret      |
| `Max-Age`        | `60`                | Long enough for the redirects. The form comes back after it ends |
| `Path`           | `/oauth2/authorize` | The browser sends it to that one path only                       |
| Other            | `Secure; HttpOnly; SameSite=Lax` |                                                     |

Viewer response, added to `content_type`:

```js
var UUID = /^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$/;

var hint = event.request.querystring.idp_hint;
if (event.request.uri === '/admin/' && hint && UUID.test(hint.value)) {
  response.cookies['fafc-idp-hint'] = {value: hint.value, attributes: 'Max-Age=60; Path=/oauth2/authorize; Secure; HttpOnly; SameSite=Lax'};
}
```

Viewer request, added to `forwarded_host`:

```js
var ADMIN_CLIENT_ID = '3c219e58-ed0e-4b18-ad48-f4f92793ae32';

var query = request.querystring;
var cookie = request.cookies['fafc-idp-hint'];
if (request.uri === '/oauth2/authorize' && cookie && UUID.test(cookie.value) && !query.idp_hint &&
    query.client_id && query.client_id.value === ADMIN_CLIENT_ID) {
  query.idp_hint = {value: cookie.value};
}
```

- The link is a real FusionAuth address with FusionAuth's own parameter. No path is taken from the instance, and there is no extra redirect.
- If a later FusionAuth version passes `idp_hint` on from `/admin/` by itself, the two rules are removed and the link stays the same.
- The functions hold no provider id. The id comes from the link, and it is the same in every instance (section 4.3).
- Anyone can write such a link with any id. That gives them nothing: `idp_hint` can already be sent to `/oauth2/authorize` directly, and an id that names no provider shows the login page.
- The account app keeps no state about this. The link is always the same.
- The customer is already logged in to the account FusionAuth, so they see no form and no click.
- FusionAuth is not changed, so the customer cannot break this, and a FusionAuth upgrade does not affect it.
- It works on a custom domain, because the functions run for every name of the tenant.
- A customer who opens `/admin/` without the parameter has no cookie. They see the login page with the form and the "Log in with FusionAuth Free Cloud" button. An admin that the customer made with a password logs in there.
- The account app and the account FusionAuth are served by the same distribution and the same functions. The rules apply to them too, and do no harm there: the account FusionAuth has no provider, so a hint shows its login page.
- The local stack has no customer instances and no CloudFront, so none of this runs there. It is tested in production.

## 8. What the customer can break, and "Repair login"

The customer is an admin of their instance. They can see and change everything in it.

| What they do                               | Result                                   | Repair                                                        |
|--------------------------------------------|------------------------------------------|---------------------------------------------------------------|
| Delete or change the identity provider     | The login button is gone or fails        | "Repair login"                                                |
| Delete a member's user or registration     | The provider finds no user to link       | "Repair login"                                                |
| Delete the API key                         | The account app can no longer repair     | None. The button reports that the key is gone                 |
| Create other admins with a password        | Works. They log in with the form         | None needed                                                   |

"Repair login" is a button on the account home page, for owners. It makes the instance match what the account app holds. Kickstart does not run again, so every step uses the API key.

| Step | What it does                                                                                     |
|------|--------------------------------------------------------------------------------------------------|
| 1    | Creates the customer's application in the account FusionAuth if it is missing, and reads its client secret |
| 2    | Registers every `ACTIVE` member with that application. It deletes no registration: a member's registration is deleted when they leave or are removed (section 5) |
| 3    | Creates or replaces the identity provider in the instance, with the body of section 4            |
| 4    | For every `ACTIVE` member, creates the instance user and the admin registration if either is missing |

- Every step can be run again.
- It never deletes a user in the instance. The customer may have made admins of their own.

## 9. Items to confirm before building

These come from memory of FusionAuth's behavior, not from a test. The local stack has no customer instances, so they are tested in production.

| # | Item                                                                                              | Fallback                                                        |
|---|---------------------------------------------------------------------------------------------------|-----------------------------------------------------------------|
| 1 | What FusionAuth does when a kickstart request fails: whether it stops, and whether the pod still becomes ready. Kickstart does not run again on a database that has data | After the pod is ready, the account app reads the provider with the API key, and creates what is missing |
| 2 | Whether FusionAuth skips its login page when `idp_hint` is on the authorize request of the admin application. Test this first, by adding the parameter by hand in a browser | The customer clicks the provider button on the login page |
| 3 | Whether the distribution passes the changed query string to FusionAuth, and that the cached answers of `/oauth2/authorize` do not mix requests with and without the hint | Change the cache and origin request policies of that path |
| 4 | That the instance's pod can reach `auth.fusionauth-free.cloud` for the token exchange. The pod may reach the internet but not the VPC (architecture 5.4), and the name leads to CloudFront | Allow the pod to reach the gateway for that host |
| 5 | No longer open. The file holds the id `3c219e58-ed0e-4b18-ad48-f4f92793ae32` and no variable for it | None needed |
| 6 | The exact field names of the two kickstart requests, against the FusionAuth version in use        | None needed                                                     |
| 8 | That the registration request creates the user with no `password` and no `sendSetPasswordEmail`, on the FusionAuth version in use | Kickstart sets a random password from a pod variable, which the account app does not store |
| 7 | Whether an admin of the instance can read the value of the API key in the admin pages             | None needed. They are an admin already                          |

- Item 2 is confirmed, on 2026-12-11: on the local FusionAuth, an `idp_hint` added by hand to the authorize request of the admin application sent the browser straight to the provider. The fallback is not needed.
