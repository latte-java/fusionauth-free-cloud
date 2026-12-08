# Conversation: clickable prototype

| Item | Value |
|---|---|
| Date | 2026-12-07 |
| Time | 17:09 to 17:23 |
| Messages from Brian | 2 |
| Left out | Tool calls, tool results, research agent reports, and automatic system messages |

---

## Brian, 17:09:43

I want to write a clickable prototype using HTML, CSS, and Javascript for the FusionAuth Free Cloud project. Put the prototype in the `fusionauth-free-cloud/design/prototype` directory. The prototype should include these items:

1. A registration page that mimics the look and feel of the login/registration page that FusionAuth uses (you can pull the CSS from the production system at `login.fusionauth.io`)
2. The registration workflow collects the user's email and password on the first step
3. The second step collects the user's preferred cloud id. A cloud id is the third piece of a DNS name where the rest of the DNS is `fusionauth-free.cloud`. For example, a cloud id of `acme` would result in a DNS name of `acme.fusionauth-free.cloud`.
4. This completes the registration and takes the user to their account. This page should mimic the look and feel of `account.fusionauth.io`. You'll need the HTML and CSS for that, so I exported the main account page to the directory `fusionauth-free-cloud/design/account.fusionauth.io` as a web archive
5. The main page of the account should show the user their cloud id and provide them a button to go to their FusionAuth Free Cloud instance.


Feel free to mock up whatever you think makes this look good. Take liberties when anything is not clear. Don't ask me any questions. Just implement it and let me know when it is done.

---

## Claude, 17:11:44

Assets are copied from the export and `login.fusionauth.io`. Now writing the pages.

All pages are written. Checking them in the browser now.

Two fixes: the welcome banner shows when it should be hidden, and the mobile menu needs the production positioning.

The prototype is done and is in `fusionauth-free-cloud/design/prototype`. I clicked through the full flow in the browser at desktop and phone widths, and it works with no console errors.

Start at [index.html](fusionauth-free-cloud/design/prototype/index.html). It is open now in the Browser pane at `http://localhost:8765`.

```mermaid
flowchart LR
  A[index.html<br>Email + password] --> B[cloud-id.html<br>Choose cloud id]
  B --> C[Creating your instance]
  C --> D[account.html<br>Cloud id + button]
  D --> E[instance.html<br>Stand-in for the instance]
  D -- Logout --> F[login.html]
  F --> D
```

| Page | What it does |
|---|---|
| [index.html](fusionauth-free-cloud/design/prototype/index.html) | Step 1. Collects email and password, with the 12 to 256 character password rule. |
| [cloud-id.html](fusionauth-free-cloud/design/prototype/cloud-id.html) | Step 2. Collects the cloud id, previews the DNS name, and runs a mock availability check. |
| [account.html](fusionauth-free-cloud/design/prototype/account.html) | Shows the cloud id, instance URL, and a "Go to your instance" button. |
| [instance.html](fusionauth-free-cloud/design/prototype/instance.html) | Mock of the instance login, since `*.fusionauth-free.cloud` does not exist yet. |
| [login.html](fusionauth-free-cloud/design/prototype/login.html) | Copy of the production login page. Logout lands here. |

Things I made up:

- **Cloud id rules:** 3 to 30 characters; lowercase letters, numbers, and hyphens; starts with a letter; ends with a letter or number.
- **Taken ids:** `account`, `admin`, `api`, `app`, `auth`, `cloud`, `demo`, `fusionauth`, `login`, `test`, and `www` report as taken and offer three alternatives.
- **Prefill:** the cloud id is suggested from the email domain (`dev@acme.test` gives `acme`).
- **Account page extras:** a "Free Cloud" plan panel, a "Get started" checklist, a one-time welcome banner, and a "Restart prototype" link in the sidebar footer.
- **Stubbed links:** social login, forgot password, and the other sidebar items show a "Not part of this prototype" message.

Other notes:

- The CSS, fonts, and images are local copies from your export and from `login.fusionauth.io`, so the prototype works offline.
- Everything I added on top of the production styles is in [prototype.css](fusionauth-free-cloud/design/prototype/css/prototype.css).
- State is kept in the browser's local storage. The password is never stored.
- I added `.claude/launch.json` in `latte-java` so the Browser pane can serve the prototype. The pages also open directly from disk.

---

## Brian, 17:23:19

Stop the app

---

## Claude, 17:23:27

The prototype server on port 8765 is stopped.
