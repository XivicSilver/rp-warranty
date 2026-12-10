<!-- Generated on 2026-12-10 from artifacts/ww2-signin-register-tech.html (published page: https://claude.ai/artifact/VE7t6bqAKx8WASeBTyjb2r). -->

Web Warranty 2.0 · sign-in and registration · technical

# Sign-in and registration: how it is built

**Customers** have their own Web Warranty account: the e-mail is the user name, and Web Warranty stores the password (as an Argon2id hash), the 2-step settings and every one-time token in its own database. No customer is in Okta. They use only Web Warranty pages and receive only Web Warranty e-mails. **Employees** sign in with single sign-on through the company Okta. The app is a React front end with one REST API (Symfony) behind `/api` on one site on rpfilter.com, with no brand on the site. Customer accounts, Okta for employees and the single site were decided by AprilAire on 2026-12-10. This page is the technical companion to [Warranty 2.0 Sign-in & Register](sign-in-functional.md).

Source: AprilAire Warranty System Specification Rev. 1.2 · p.N = PDF page · API paths as in the Engineering Starter Plan (`/api/v1`) · Prepared 2026-11-24 · updated 2026-12-10 · Draft, local

1 · Decisions

## What is decided and what is proposed

| # | Decision | Status |
| --- | --- | --- |
| D1 | Customer accounts live in Web Warranty: user name = e-mail, password stored only as an Argon2id hash, 2-step settings and one-time tokens, all in the Web Warranty database (PostgreSQL). No customer is in Okta; §3.1.1 p.6 now applies to employees only. | AprilAire 2026-12-10 |
| D2 | Customers see only Web Warranty pages, on the one site on rpfilter.com. There is no brand on the site. | AprilAire 2026-12-10 |
| D3 | Web Warranty sends every customer e-mail (activation, reset, 2-step code, e-mail change) through its own mail service (Symfony Mailer with Amazon SES), from one sender. | AprilAire 2026-12-10 |
| D4 | Web Warranty creates, hashes, checks and expires the 2-step e-mail code; an authenticator app uses a TOTP secret that Web Warranty stores encrypted. The 2-step rule itself is unchanged: optional for customers, required for Business Customer Administrators, e-mail code or authenticator app ([Q-68](open-questions.md#Q-68), pending Mike's confirmation). | AprilAire 2026-12-10 rule: Pending AprilAire |
| D5 | Customer sign-in and 2-step are our own React forms posting to the API. `POST /api/v1/auth/login` checks the password (Symfony Security with login throttling), then starts the session or, with 2-step on, a pending sign-in that `POST /api/v1/auth/code` completes (scheb/2fa-bundle, with a small provider of ours that stores only the code's hash). The password reaches our API, so it is kept out of every store and log (section 10). | AprilAire 2026-12-10 |
| D6 | The account becomes active when the customer sets the password. Until then the profile is pending and cannot sign in. | Proposed |
| D7 | After 10 failed sign-ins Web Warranty locks the account; it unlocks itself after 30 minutes. No unlock e-mail. | Proposed |
| D8 | Nothing secret is stored in clear: passwords as Argon2id hashes, codes and one-time tokens as hashes, TOTP secrets encrypted. None of them is ever logged. | Proposed |
| D9 | Employees sign in through the company Okta with single sign-on (OpenID Connect code flow with PKCE, run on the server); they see the company sign-in page. AprilAire confirmed Okta ([Q-78](open-questions.md#Q-78)). | AprilAire 2026-12-10 |
| D10 | The Web Warranty app in the company Okta is assigned to every employee of the three domains. | Decided 2026-11-24 |
| D11 | Employee registration is the first sign-in plus a short profile page; no confirmation e-mail and no password. | Decided 2026-11-24 |
| D12 | Supervisor, BSM Manager and Engineer wait for an Admin's approval (AprilAire, Q-12); they start with the team's base group. | Decided 2026-11-24 base group: Proposed |
| D13 | Employee sign-out ends only the Web Warranty session. | Decided 2026-11-24 |
| D14 | React front end and one REST API in Symfony, as set in the Engineering Starter Plan. | Given |
| D15 | Variant A: the site serves the API under `/api` through a reverse proxy, so pages and API share one origin; the API runs in a private network. | Decided 2026-11-24 |
| D16 | After sign-in the API keeps its own server-side session (stored in PostgreSQL) in an HttpOnly cookie, not a JWT: one API, modest traffic, and access must end at once on sign-out, removal, group change or leaving. Employees' Okta tokens are not used to call the API. | Decided 2026-11-24 |
| D17 | All WW 1.0 users and data are migrated to WW 2.0; nobody registers again. | Decided 2026-11-24 |

<a id="architecture"></a>
2 · Architecture

## React in front, one REST API behind /api on one site

One site on rpfilter.com serves the React app and the API under the same address: `warranty.rpfilter.com/` for pages and `warranty.rpfilter.com/api` for the API (exact address on rpfilter.com to be set). There are no brand addresses (AprilAire, 2026-12-10). A reverse proxy sends each path to the right place, so for the browser everything is one origin: no CORS, and the session cookie reaches the API on its own. The API runs in a private network and can only be reached through the proxy.

![Diagram](sign-in-diagram-1.png)

### Hosting layout (variant A)

| Part | Setting |
| --- | --- |
| Address | One site on rpfilter.com: `warranty.rpfilter.com` (exact address on rpfilter.com to be set). No brand addresses or brand portals (AprilAire, 2026-12-10). The WW 1.0 address answers with a 301 redirect to it. |
| Routing | `/api/*` goes to the API; every other path to the React build, with `index.html` as fallback for app routes. The `/api` prefix is either kept or stripped, the same way in the proxy and the API. |
| Where the API runs | Anywhere the proxy can reach: same host, another server, containers. Private network, no public address. |
| Headers from the proxy | `X-Forwarded-For` gives the client IP (used by login throttling, limits and audit); `X-Forwarded-Proto` the scheme. Trusted only when they come from the proxy (Symfony `trusted_proxies`). Links in e-mails are built from the configured site address, never from the `Host` header. |
| Okta address | Employee callback `https://warranty.rpfilter.com/api/v1/auth/callback`, registered in the company Okta. Customers never reach Okta. |
| Development | The React dev server proxies `/api` to the local API: the same single-origin model, no CORS. |

<a id="one-site"></a>
### One site, no brand

| Part | Rule | Status |
| --- | --- | --- |
| The site | One site on rpfilter.com, with one look, one e-mail sender and one support contact (800-334-6011 and one support e-mail, still to be named, [Q-71](open-questions.md#Q-71)). Replaces §3.2.4 p.7 and its brand addresses ([Q-75](open-questions.md#Q-75)). | AprilAire 2026-12-10 |
| No brand choice | No brand picker, no brand asked at or after sign-in (Fig. 3 p.7), nothing about brands in the session, no hand-over between addresses ([Q-09](open-questions.md#Q-09), [Q-76](open-questions.md#Q-76)). | AprilAire 2026-12-10 |
| Who sees what | Only the access group and the customer numbers decide which claims and authorizations a user sees; §9 and §6 never filter by brand ([Q-74](open-questions.md#Q-74)). One account per person ([Q-77](open-questions.md#Q-77)). | AprilAire 2026-12-07 |
| Claim line brand (§7.2.9.17) p.74–75 | Brand dropdown on the claim line (§7.2.9.17); AprilAire said this is the only place a brand may appear (2026-12-10). Whether it is shown is still to confirm ([Q-79](open-questions.md#Q-79)). Proposed: prefilled from the product line's brand (§13.4.1.1, §13.5.1.1), and the Product Line and Model lists filtered by the chosen brand. The brand is stored on each line, so one claim can hold several brands. | AprilAire 2026-12-10 behaviour: Proposed |
| Notices and serial list | Login notices (§14.1.2) are not aimed at a brand, and the serial-required list (§14.2.3.2) p.99 shows every product, not filtered by brand. | AprilAire 2026-12-10 |

<a id="customer-flows"></a>
3 · Customers: flows

## Every customer flow, with the calls it makes

The first page asks only for the e-mail. React compares the domain with the employee domain list kept by RP Admin (§5.1.2.1.3) p.53, served by the API. Employee domains go to the employee flows in section 5; every other address stays on the customer flows below. That check reads the text only.

USER customer's browser, React app

WW Web Warranty API

DB Web Warranty database

MAIL e-mail service

ERP AS400 and address validation

<a id="flows"></a>
<a id="F1"></a>
F1

### Register (§5.1.2)

A new customer clicks Register on the site.

1. USER

   Fills in the form: e-mail, customer type, customer # or street address, name, phone (§5.1.2) p.52–55, and submits with the CAPTCHA.
2. WW

   Checks CAPTCHA and rate limits. Refuses employee domains (they go to the employee sign-in).
3. DB

   E-mail must be new among Web Warranty accounts. If an active account has it: the "already registered" pop-up, worded as one warranty account per person (Q-77), then the Login page (§5.1.2.1.2.1). A removed account does not block it: the old profile stays as history and registration goes on (AprilAire, Q-73).
4. ERP

   Distributor or reseller: customer # looked up in `rpclib/oepsh01` and confirmed by the user (§5.1.2.3); no further check beyond the activation e-mail (AprilAire, Q-15; follow-up asked). Homeowner or installer: address validated, customer # from the AprilAire IT script (§5.1.2.4).
5. DB

   Saves the profile as pending, without a password, with every field in its own column and the customer # + ZIP association (§5.1.2.13–14) p.55.
6. WW

   Creates an activation token (256-bit random, SHA-256 stored, 72 h) and cancels any earlier one.
7. MAIL

   Sends "Activate your account" with `https://warranty.rpfilter.com/activate?t=…` (§5.1.2.8).
8. USER

   Sees "Check your e-mail", with "send again" (new token, at most 3 per hour).

**Pending until activated** (D6): no password yet, no sign-in. Pending profiles never activated are deleted after 30 days.

<a id="F2"></a>
F2

### Activate and set the password (§5.1.2.9)

The customer opens the activation link.

1. USER

   React opens `/activate?t=…`, sends the token to `POST /api/v1/auth/activation/start` and replaces the address with a clean one.
2. WW

   Checks the token hash, expiry and that it is unused; keeps it in a short-lived server-side context. React shows "Choose a password" with the rules.
3. USER

   Enters and confirms the password; React posts it to `POST /api/v1/auth/activation/complete` with the CSRF header.
4. WW

   Checks the password rules (section 9); a refusal comes back as a readable message and the token stays valid.
5. DB

   Stores the Argon2id hash, sets the profile active and the access group from the customer type (§5.1.2.10–11) p.55, marks the token used, writes the audit entry.
6. WW

   Starts the session at once (TO-4). A Business Customer Administrator is first asked to set up 2-step (F4), since it is required for that group (Q-68).

**Web Warranty sends nothing** at this step. The password passes once through our API and only its hash is kept; it is never logged.

<a id="F3"></a>
F3

### Sign in (§3.2.1.1)

Any later visit.

1. USER

   Enters the e-mail. React checks the domain against the employee list from `GET /api/v1/auth/domains`; a customer address shows the password field.
2. USER

   Posts e-mail and password to `POST /api/v1/auth/login` (double-submit CSRF cookie and header, `Origin` checked).
3. WW

   Login throttling per user name and IP; checks the Argon2id hash; the profile must be active and not locked. Ten failures in a row lock it for 30 minutes (D7).
4. WW

   2-step off: starts the session with a new ID and returns the CSRF token. 2-step on: opens a pending sign-in in a new session (10 minutes) and asks for the code.
5. MAIL

   2-step by e-mail: sends "Your sign-in code" (6 digits, valid 10 minutes). With an authenticator app nothing is sent.
6. USER

   Types the code; React posts it to `POST /api/v1/auth/code`.
7. WW

   Checks the code (hash, expiry, at most 5 tries), completes the sign-in with a new session ID, loads access group and customer numbers and opens Home (§3.3.1) p.8.

**One message** for wrong e-mail, wrong password and lockout. Sign-out ends the Web Warranty session; there is no other session to end.

<a id="F4"></a>
F4

### Turn on 2-step (§3.1.3)

From My account; required for BCA (proposed, Q-68).

1. USER

   Chooses 2-step in My account and enters the password again if the last sign-in is older than 15 minutes.
2. WW

   E-mail code: sends a code to confirm the address. Authenticator app: creates a TOTP secret and shows its QR code on our page.
3. USER

   Types the code from the e-mail or the app.
4. DB

   Turns 2-step on (the TOTP secret stored encrypted); starts a new session ID.
5. MAIL

   Sends "2-step turned on".

**Turning it off** needs the password and a code and deletes the factors; a BCA cannot turn it off. A manager or RP Admin can reset it.

<a id="F5"></a>
F5

### Forgot password (§3.2.2.1)

"Forgot password?" on the sign-in page.

1. USER

   Enters the e-mail with the CAPTCHA.
2. WW

   Always answers "If this address has an account, we sent a link". Only for an active profile: reset token (256-bit, hash stored, 60 min), earlier ones cancelled.
3. MAIL

   Sends "Reset your password" with `https://warranty.rpfilter.com/reset?t=…`.
4. USER

   Opens the link and enters a new password on our page.
5. DB

   Checks the rules and the last 4 passwords, stores the new Argon2id hash, unlocks the account if locked and raises `sessionVersion`, so every session ends; marks the token used and writes the audit entry.
6. MAIL

   Sends "Your password was changed".

**Web Warranty performs the reset.** §3.2.2.1 names Okta, but customers are not in Okta (AprilAire, 2026-12-10).

<a id="account-changes"></a>
### Account changes (§5.3) p.56–57

| Change | What Web Warranty does | In the database |
| --- | --- | --- |
| Change own password (§5.3.3) | Page with old and new password, posted to the API; password again checked. Revokes the other sessions. E-mail "password changed". | New Argon2id hash, last 4 kept for the reuse check, `sessionVersion` raised |
| Manager resets a password (§5.3.10) | Starts flow F5 at step 3 on the customer's behalf. The manager never sees a password. | Reset token only, until the customer sets the password |
| Manager adds a user (§5.3.7) | Creates the profile with the manager's customer number, then F1 from step 6: activation e-mail, F2. | Pending profile, no password |
| Manager removes a user (§5.3.8) | Profile inactive, all sessions revoked. History keeps the name. | Status inactive, `sessionVersion` raised |
| E-mail change approved by RP Admin (§5.3.13) | Updates the profile, revokes sessions, e-mails the old and the new address (§5.3.13.3.1). | User name and e-mail changed together |
| Reset someone's 2-step | From Account Management, by the customer's manager or RP Admin. E-mail "2-step turned off". A BCA is asked to set it up again at the next sign-in. | 2-step factors deleted |

<a id="employees"></a>
4 · Employees: set-up

## Single sign-on through the company Okta

Employees are recognised by their e-mail domain and sent to the company Okta (confirmed by AprilAire on 2026-12-10, [Q-78](open-questions.md#Q-78)) with a standard OpenID Connect sign-in (authorization code with PKCE). They see the company sign-in page they already know. The Web Warranty API is the confidential client, keeps no password and holds only the profile and the access group.

![Diagram](sign-in-diagram-2.png)

### What AprilAire IT sets up in the company Okta

| Setting | Value | Status |
| --- | --- | --- |
| App | OIDC web app "Web Warranty", grant authorization code, PKCE required, client authentication `private_key_jwt` (we send the public key), scopes `openid profile email`. The org authorization server is enough: Web Warranty needs only the ID token. | Proposed |
| Redirect addresses | `https://warranty.rpfilter.com/api/v1/auth/callback`, plus the test addresses. No sign-out redirect: sign-out ends only our session. | Proposed |
| Dashboard tile | Initiate login address `https://warranty.rpfilter.com/api/v1/auth/start`, so the tile starts a normal sign-in. | Proposed |
| Tenant | The company Okta, confirmed by AprilAire ([Q-78](open-questions.md#Q-78)). We assumed `aprilaire.okta.com` for all three domains; AprilAire IT gives the issuer per environment. | AprilAire 2026-12-10 |
| Who is assigned | Every employee of aprilaire.com, researchproducts.com and rpfilter.com (§5.1.1.1) p.52. Being assigned only lets a person in; what they can do comes from their access group. | Decided 2026-11-24 |
| Sign-in rules | Company password and MFA. How often MFA is asked again follows the company rule; proposed at most once per working day for this app. | Company rule |
| Event Hook | `user.lifecycle.deactivate` and `user.lifecycle.suspend` to `/api/v1/okta/events`, with a secret authorization header; Okta's one-time verification answered by our endpoint. | Proposed |
| Hand-over | Issuer and client ID per environment; test employee accounts for every internal access group. | – |
| Optional | Read-only API access (`okta.users.read`) for a nightly check of deactivated employees (TO-5). | To decide |

5 · Employees: flows

## Sign-in, first sign-in, approval, sign-out, leaving

Register and Sign in start the same flow for employees. The confirmation e-mail and password steps (§5.1.2.8–9) p.55 do not apply, because the company Okta has already verified the person (our reading).

USER employee's browser

WW Web Warranty API

CORP company Okta

MAIL e-mail service

IT AprilAire IT

<a id="eflows"></a>
<a id="E1"></a>
E1

### Employee already signed in to the company Okta

The usual case: signed in to another company app earlier today.

1. USER

   Enters the company e-mail on the first page.
2. WW

   Domain is on the employee list (§5.1.2.1.3) p.53. Redirects to the company Okta `/oauth2/v1/authorize` (from `/api/v1/auth/start`) with client ID, the site's redirect address, `response_type=code`, `scope=openid profile email`, state, nonce, PKCE S256 and `login_hint`. State, nonce and verifier sit in a short-lived signed cookie.
3. CORP

   Finds a valid session, the app assigned and the rules met. Shows nothing and redirects to `/api/v1/auth/callback` with a code.
4. WW

   Checks state, exchanges the code with `private_key_jwt`, checks the ID token (signature, issuer = company Okta, audience, expiry, nonce) and that the e-mail domain is an employee domain.
5. WW

   Finds the profile by issuer + `sub`, requires it active, refreshes name and e-mail from the token, loads the access group, starts the session (10 h) and opens Home (§3.3.1) p.8.

**Dashboard tile:** `/api/v1/auth/start` runs the same flow. A token Web Warranty did not ask for is refused.

<a id="E2"></a>
E2

### Employee not yet signed in

First thing in the morning, or a new device.

1. USER

   Enters the company e-mail.
2. WW

   Redirects as in E1.
3. CORP

   Shows the company sign-in page: company password, then MFA as the company rule says.
4. WW

   Callback, checks and session as in E1.

**The new company session** also signs the employee in to the other company apps.

<a id="E3"></a>
E3

### First sign-in ("Register")

No profile yet for this issuer + sub. Register on the first page leads here too (§3.2.3).

1. USER

   Signs in through E1 or E2.
2. WW

   Looks for a profile created in advance (§5.3.7, or imported from WW 1.0) with the same e-mail, not yet linked, and `email_verified` true. Found: links issuer + sub and opens Home.
3. WW

   Otherwise shows "Complete your profile": name and e-mail from the token, read only; phone (§5.1.2.6); Employee Responsibility (§5.1.2.12) without "Web Warranty Administration" p.54–55.
4. WW

   Tech Support, BSM Crawl Space, Inspector, Receiving: group at once (§5.1.2.11). Supervisor, BSM Manager, Engineer: base group plus a pending request for an Admin (Q-12). Logistics is not offered (Q-13).
5. MAIL

   For a pending request: e-mail to the approvers, with a link to Account Management.

**No confirmation e-mail and no password** for employees. Our reading of §5.1.2.8–9.

<a id="E4"></a>
E4

### Approving a manager role

An approver opens the request.

1. USER

   The approver opens Pending requests in Account Management; signs in again if the last sign-in is older than 15 min.
2. WW

   Approve: the access group changes, effective at the employee's next request. Refuse: the employee keeps the base group; the reason is stored.
3. MAIL

   E-mail to the employee with the answer.
4. WW

   Audit entry: who asked, who decided, when.

**AprilAire, Q-12:** an Admin approves. Which admin is a follow-up.

<a id="E5"></a>
E5

### Employee signs out

Sign out in the Web Warranty menu.

1. USER

   Clicks Sign out.
2. WW

   Revokes the refresh token and the session cookie. Does not end the company Okta session.
3. WW

   Shows the first page.

**Decided 2026-11-24:** ending the Okta session would sign the employee out of every company app. The next Sign in is silent again (E1).

<a id="E6"></a>
E6

### Employee leaves the company

IT deactivates or suspends the company Okta account.

1. IT

   Deactivates the employee in the company Okta.
2. CORP

   Blocks every new sign-in and calls `/api/v1/okta/events` with the secret header.
3. WW

   Checks the header in constant time, finds the profile by issuer + sub, revokes every session and marks the profile inactive. Claims and history keep the name.

**If a hook is missed** , the person still cannot sign in again, and the open session ends within 10 h at most; a nightly check closes that gap if IT grants read access (TO-5).

### Who approves a manager role (AprilAire: an Admin, Q-12)

| Responsibility (§5.1.2.12) | Group at once | After approval | Approvers (§5.3.6) p.57 |
| --- | --- | --- | --- |
| AprilAire Tech Support · BSM Crawl Space · Inspector · Receiving | TS · BSM · INS · REC | – | none |
| AprilAire Tech Support Supervisor | TS | TSA | RP Admin; any TSA too, if the follow-up says so |
| BSM Crawl Space Manager | BSM | BSMA | RP Admin; any BSMA too, if the follow-up says so |
| Engineer | INS | ENG | RP Admin; any ENG too, if the follow-up says so |
| Web Warranty Administration | Not in the dropdown at self-registration; only an RP Admin can give it (§5.1.2.12.9.1) p.55 |   |   |
| Logistics | Removed from the dropdown: AprilAire deleted §5.1.2.12.8 ([Q-13](open-questions.md#Q-13)) |   |   |

The "group at once" column is our proposal: the employee can work while waiting, with the access of the same team without management rights. Requests open for 14 days remind the approvers. AprilAire wrote "Admin will need to approve access"; whether that is only RP Admin or also the administrator of the area is a follow-up ([Q-12](open-questions.md#Q-12)).

### Account changes for employees (§5.3)

| Change | How |
| --- | --- |
| Password (§5.3.3, §5.3.10) | Company process. Web Warranty shows no password pages to employees. |
| Name, e-mail (§5.3.13) | Taken from the company Okta at every sign-in. No change request to support for employees (our reading). |
| Phone | Edited in Web Warranty. |
| Added in advance (§5.3.7) | A manager or RP Admin creates the profile with e-mail and access group; it is linked at the first sign-in. |
| Moved to another group (§5.3.11) | In Web Warranty only; applies at the next request. |
| Removed (§5.3.8) | Profile inactive and sessions revoked. The company Okta account belongs to IT and is not touched. |

<a id="api-security"></a>
6 · API security

## How every REST call is protected

Okta signs in employees only; customers are signed in by the API itself, against their Web Warranty account. After that, every call is protected by the API: its own session, its own permission checks. React never holds a token; the browser sends the session cookie on its own.

| Control | What exactly | Status |
| --- | --- | --- |
| Session | Random 256-bit session ID in the cookie `__Host-ww_session`: Secure, HttpOnly, SameSite=Lax, Path=/. The session itself is stored on the server in PostgreSQL (Symfony PDO session handler) with user, start, last use, IP and browser. Revoked at once on sign-out, removal, password change or reset, e-mail change, group change and leaver events. A JWT was considered and not chosen (D16); it could replace the session later without changes in React, since it would travel in the same cookie. | Decided 2026-11-24 |
| Session length | Employees: 10 h after sign-in. Customers: up to 14 days without use with "Keep me signed in", otherwise until the browser closes or 30 minutes without use; password (and code if 2-step is on) at least every 30 days (Q-69 defaults). New session ID at every sign-in step and after any change of access group. | Proposed |
| Creating a session: customers | `POST /api/v1/auth/login` with e-mail and password: Symfony Security with login throttling per user name and per IP, Argon2id check, profile must be active and not locked, e-mail not on an employee domain. 2-step off: the session starts with a new ID and its CSRF token comes back in the answer. 2-step on: a pending sign-in in a new session (ends after 10 minutes), completed by `POST /api/v1/auth/code`, which changes the session ID again. | AprilAire 2026-12-10 |
| Creating a session: employees | `/api/v1/auth/start` and `/api/v1/auth/callback`: authorization code with PKCE, state and nonce; code exchanged server to server with `private_key_jwt`; issuer must be the company Okta (flows E1–E2). The app then fetches its CSRF token from `GET /api/v1/auth/csrf-token`. | Proposed |
| Who may call what | Every endpoint declares which access groups may use it; anything not declared is refused. Checked in the API on every call, never only by hiding buttons in React. | Proposed |
| Which data | Customers see only records of their own customer numbers; managers only the users they manage (§5.3.6) p.57; RP Admin everything. Every record fetched by ID is checked against that scope, so changing an ID in the address shows nothing. | Proposed |
| CSRF | No change of data on GET. Every POST, PUT, PATCH and DELETE carries an anti-CSRF token in a header (`X-CSRF-Token`), and the `Origin` header must be the site's own. SameSite=Lax on top. | Proposed |
| CORS | None: the API sends no `Access-Control-Allow-Origin`, so other sites cannot call it with the user's cookie. | Proposed |
| Input | Every request body validated against a schema; size limits; unknown fields refused. Uploads (receipts §5.1.2.4.4, override pictures §6.4.2): type and size checked, virus-scanned, stored privately and served only through an endpoint that checks permissions. | Proposed |
| Output | JSON only; errors without stack traces, with a reference number; `Cache-Control: no-store` on `/api`; `X-Content-Type-Options: nosniff`. | Proposed |
| React side | Content Security Policy without inline scripts; no raw HTML from user data (`dangerouslySetInnerHTML`); React keeps only the CSRF token, in memory. An injected script could not read the HttpOnly cookie, and the CSP makes injection hard in the first place. | Proposed |
| Limits | Per IP and per user at the proxy and in the API; stricter on `/api/v1/auth/*`, registration, resend and forgot password. | Proposed |
| Outgoing calls | To the company Okta (code exchange for employees, `private_key_jwt`), to the ERP, address validation and the e-mail service. Keys and passwords in a secret vault, per environment. | Proposed |
| Audit | Request ID, user, action and result for every change of data; sign-ins and access changes as in section 10. Never logged: passwords, codes, tokens, cookies. | Proposed |
| Checklist | OWASP ASVS level 2 as the test list; dependency scanning in every build; Symfony Security rather than hand-written checks. | Proposed |

7 · Data

## What is stored where

| What | Customers: all in the Web Warranty database | Employees |
| --- | --- | --- |
| Identity | User name = e-mail, name, phone, customer type, customer number(s), business or street address, receipt (§5.1.2.13–14) p.55 | Issuer + Okta user ID; name and e-mail refreshed from the company Okta at each sign-in; phone and responsibility in Web Warranty |
| Password | Argon2id hash, plus the last 4 hashes for the reuse rule (§3.1.2) p.6 | None in Web Warranty: the company password is in the company Okta, owned by IT |
| Second step | 2-step on or off; TOTP secret encrypted; e-mail codes as hashes, 10 minutes | Company MFA in Okta |
| Status | Pending, active or inactive; failed-attempt count and locked-until; access group; `sessionVersion` | Active or inactive; access group; pending approval request; `sessionVersion` |
| One-time tokens | Activation and reset: SHA-256 hash, expiry, used-at | – |
| Sessions and audit | Server-side sessions in PostgreSQL; audit log 12 months (proposed) |   |

No password, code or token is stored in clear or written to a log: passwords as Argon2id hashes, codes and one-time tokens as hashes, TOTP secrets encrypted (D8).

8 · E-mails

## Templates, senders and links

One template per e-mail and one sender for the whole site; no brand variants. The wording and the sender name are still to agree with AprilAire ([Q-70](open-questions.md#Q-70)). Links point only to the site.

| E-mail | Trigger | Link | Built by |
| --- | --- | --- | --- |
| Activate your account | F1 submit, §5.3.7 add user, resend | `/activate?t=…`, 72 h, single use | WW |
| Reset your password | F5, §5.3.10 | `/reset?t=…`, 60 min, single use | WW |
| Your password was changed | F5, §5.3.3 | none; "contact support" text | WW |
| 2-step turned on / off | F4, factor reset | none | WW |
| E-mail address changed | §5.3.13.3.1, to old and new address | none | WW |
| Your sign-in code | F3 with 2-step by e-mail, F4 set-up | none; 6 digits, valid 10 minutes, once | WW |

Every e-mail is built and sent by Web Warranty (Symfony Mailer with Amazon SES), from one sender domain with SPF, DKIM and DMARC.

9 · Customer account rules

## What Web Warranty enforces for customer accounts

Customers are not in Okta (AprilAire, 2026-12-10), so the rules §3.1.2–3.1.3 p.6 give for Okta are applied by Web Warranty itself.

| Setting | Value | Status |
| --- | --- | --- |
| Password policy | At least 8 characters, 1 uppercase, 1 lowercase, 1 symbol or 1 number (applied as written, now that we check it ourselves), the last 4 passwords not reused, no expiry (§3.1.2) p.6. Also refused: common or leaked passwords, and the e-mail or name inside the password (our reading). | Spec + our reading |
| Hashing | Argon2id (Symfony's sodium hasher); a hash made with older settings is renewed at the next sign-in. | AprilAire 2026-12-10 |
| Lockout | 10 failed attempts lock the account; it unlocks itself after 30 minutes (D7). Symfony login throttling also limits attempts per IP. The lockout is never revealed: the same message as a wrong password. | Proposed |
| Second step | E-mail code (6 digits, valid 10 minutes, used once, at most 5 tries, only its hash stored) or authenticator app (TOTP, RFC 6238, Google or Microsoft Authenticator). No SMS or voice. Optional for customers, required for every BCA ([Q-68](open-questions.md#Q-68), pending Mike). | Proposed |
| Self-service | Accounts are created only through registration (F1) or by a manager (§5.3.7); passwords are set only through activation (F2) or reset (F5); unlock is automatic. | Proposed |
| Notifications | Web Warranty sends "password changed", "2-step turned on / off" and "e-mail address changed" itself. | AprilAire 2026-12-10 |
| Staff access | Nobody can read a password or a code; RP Admin and managers can only start a reset or remove 2-step. | Proposed |

10 · Sign-in security

## Controls for customer sign-in and registration

Customer passwords are checked by our own server (D1, D5), so the first rows are about keeping them out of every store and log.

| Control | What exactly |
| --- | --- |
| Passwords in transit and at rest | Sign-in, activation, reset and change of password post the password to our API only as a POST body over TLS 1.2+ with HSTS. It is compared with or turned into an Argon2id hash and then dropped: never stored in clear, never in URLs, never cached, never logged (request-body logging off on these routes, error reports scrubbed). |
| One-time tokens | 256-bit random, only the SHA-256 hash stored, single use, 72 h for activation and 60 min for reset. A new token cancels the old one; a password change cancels all. On opening, the token moves from the address into the server session and the page redirects to a clean address; `Referrer-Policy: no-referrer`. |
| Who has an account | One message for wrong e-mail, wrong password and locked account. Forgot password and resend activation answer the same for any address. The "already registered" message is required on the form (§5.1.2.1.2.1.1) p.53, so it sits behind CAPTCHA and a rate limit. Its wording explains that each person has one warranty account ([Q-77](open-questions.md#Q-77)). |
| Bots and floods | CAPTCHA on register, resend, forgot password and after a few failed sign-ins. Rate limits per IP and per e-mail on every public endpoint, behind a web application firewall. |
| Guessing passwords | Web Warranty lockout after 10 failures (D7), login throttling per IP, common-password check, 2-step where on. |
| Real client IP | The API reads the client IP from `X-Forwarded-For` only when it comes from the proxy, so throttling, limits and the audit log see the customer's real address. |
| Session | Server-side session in an HttpOnly cookie, revoked on password change, reset, e-mail change, removal or 2-step reset; details in section 6. |
| Sensitive actions | Password again (and 2-step if on) when the last sign-in is older than 15 min, before changing the password, turning 2-step off, or managing users. |
| CSRF, framing, scripts | Anti-CSRF token on every form; `frame-ancestors 'none'`; Content Security Policy limited to our domains and the CAPTCHA provider; `Cache-Control: no-store` on account pages. |
| Phishing | E-mails only from the agreed sender domain with SPF, DKIM and DMARC (quarantine or reject); links only to the site; no attachments. |
| Keys and secrets | Okta client key (employees), the key that encrypts TOTP secrets, e-mail service and CAPTCHA secrets in a secret vault, separate per environment, rotated yearly or at once after a leak or staff change. |
| Audit | Register, activate, sign-in success and failure (time, IP, browser), lockout, reset requested and done, password changed, 2-step changes, manager actions. Kept 12 months. Never logged: passwords, codes, tokens, cookies. |
| Okta unavailable | Only employee sign-in is affected: it shows "temporarily unavailable, try again shortly". Customer sign-in and registration do not depend on Okta. |
| Employees: issuer tied to the door | An employee-domain e-mail is accepted only in a token from the company Okta; the customer registration form refuses employee domains. Internal access groups can be held only by company Okta identities. |
| Employees: sign-in | Authorization code with PKCE, state and nonce, `private_key_jwt`, full ID token checks, exact redirect addresses. No Web Warranty password for employees. Sensitive actions send them back to the company Okta with `max_age`, which asks for MFA again. |
| Employees: Event Hook | Secret header compared in constant time, Okta's verification answered, acts only on known users, answers at once and works in the background. |
| Employees: manager roles | TSA, BSMA and ENG only after approval (D12); Web Warranty Administration only from an RP Admin. |
| Before go-live | Tests for every rule above, including tokens reused or expired, enumeration answers, lockout and CSRF; an outside penetration test of these pages. |

11 · WW 1.0 users

## Moving today's users ([Q-51](open-questions.md#Q-51))

All WW 1.0 users and data are migrated (D17). Today's accounts live in Sitefinity; the spec describes only new registration (§5.1.2) p.52–55. The open part is the password.

| Option | How | For and against |
| --- | --- | --- |
| M2 · "Set your password" e-mail | Profiles imported with customer numbers and access groups; each customer gets an activation e-mail and runs F2. | No new forms. Every customer must act before their next claim. |
| M3 · Keep the old password | Profiles imported with the WW 1.0 hash. At the first sign-in on our form, our server checks the password against that hash; if it matches, Web Warranty stores a new Argon2id hash and deletes the old one. Customers notice nothing. | Smoothest. Needs the WW 1.0 password hashes and their format. Customers who never sign in get the M2 e-mail later. |

Proposed: M3, then M2 for those who have not signed in after a set period. With the accounts in Web Warranty (D1), M3 needs no outside service: the password arrives on our own form and our own server checks it.

**Employees** need no password move: their WW 1.0 profiles are imported as profiles created in advance, with the access group from the role mapping ([Q-56](open-questions.md#Q-56)), and linked at their first company sign-in (E3).

12 · Spec mapping

## Each requirement and where it is met

| Spec | Requirement | Met by |
| --- | --- | --- |
| §3.1.1 p.6 | Okta manages access | Employees: company Okta (D9, [Q-78](open-questions.md#Q-78)). Customers: Web Warranty accounts (D1, AprilAire 2026-12-10) |
| §3.1.2 p.6 | Okta default password policy | The same rules, checked by Web Warranty (section 9); "1 symbol or 1 number" applied as written |
| §3.1.3 p.6 | Ability to turn on 2-factor | F4, Web Warranty 2-step (e-mail code or authenticator app) |
| §3.2.1.1 p.7 | Use Okta for login | Employees: company Okta (E1–E2). Customers: F3, password checked by Web Warranty (AprilAire, 2026-12-10) |
| §3.2.2.1 p.7 | Use Okta for reset password | Customers: F5, done by Web Warranty (AprilAire, 2026-12-10). Employees: company IT |
| §3.2.3.1 p.7 | Register opens the §5.1.2 form | F1 |
| §3.2.4 p.7 | Landing page address and brand addresses | One site on rpfilter.com; no brand addresses (AprilAire, 2026-12-10, [Q-75](open-questions.md#Q-75)) |
| §3.2, Fig. 3 p.7 | Brand picker after login | Not built: no brand on the site (AprilAire, 2026-12-10, [Q-09](open-questions.md#Q-09)) |
| §5.1.2.1–5.1.2.6 p.53–54 | E-mail, customer type, customer # or address, name, phone | F1 steps 1–4 |
| §5.1.2.8 p.55 | Confirmation e-mail with a registration link | F1 step 7: our activation e-mail |
| §5.1.2.9 p.55 | User sets a password | F2 on our page, stored as an Argon2id hash |
| §5.1.2.10–11 p.55 | Create the account; access group by customer type | F2 steps 3–5 |
| §5.1.2.15 p.55 | E-mail as user ID | Customers: user name = e-mail in Web Warranty. Employees: linked by issuer + Okta user ID |
| §5.3.3–5.3.13 p.57 | Password, add, remove, reset, e-mail change | Customers: section 3. Employees: section 5. |
| §5.1.2.1.3 p.53 | Employee domains go to the employee path | Domain check on the first page; company Okta (E1–E3) |
| §5.1.2.5–6 p.54 | Employee name and phone | Name from the company Okta; phone on the profile page (E3) |
| §5.1.2.8–9 p.55 | Confirmation e-mail, set password | Not for employees: the company Okta verified them (our reading) |
| §5.1.2.11–12 p.55 | Group from Employee Responsibility | E3, with approval for three responsibilities (D12) |
| §5.1.2.12.9.1 p.55 | Web Warranty Administration only via RP Admin | Not offered at self-registration |

13 · Open points

## What still needs an answer

| # | Point | Proposal |
| --- | --- | --- |
| [Q-11](open-questions.md#Q-11) | Which Okta holds customers, and its licence | **Settled (AprilAire, 2026-12-10):** none; customer accounts live in Web Warranty. |
| [Q-15](open-questions.md#Q-15) | Proving a registrant works for the customer number | **Answered:** e-mail verification only. Follow-up: may we require a ship-to ZIP and notify the BCA? |
| [Q-51](open-questions.md#Q-51) | WW 1.0 password hashes from Sitefinity, so migrated users keep their password | M3, then M2 (section 11) |
| [Q-60](open-questions.md#Q-60) | One customer number across all brands | Yes: one customer number per customer for every brand |
| [Q-77](open-questions.md#Q-77) | One account per person, for customers and employees | **Answered: yes.** |
| TO-3 | Password rules: §3.1.2 or Madison Air's (PH1) p.6 | AprilAire IT confirms |
| TO-4 | Sign the customer in straight after activation (F2 step 6)? | Yes |
| [Q-09](open-questions.md#Q-09) | Who sees the brand picker, how long the choice lasts, what "RP Corporation" means | **Settled (AprilAire, 2026-12-10):** no brand on the site, so no picker. |
| [Q-75](open-questions.md#Q-75) | Separate web addresses per brand | **Answered (2026-12-10):** one site on rpfilter.com. |
| [Q-76](open-questions.md#Q-76) | Where a brand choice takes the user | **Settled (2026-12-10):** there is no brand choice on the site. |
| [Q-78](open-questions.md#Q-78) | Which company sign-in holds the employees of every brand | **Answered (2026-12-10):** the company Okta. |
| [Q-79](open-questions.md#Q-79) | The claim line brand | A Brand dropdown on the claim line is the only place a brand may appear (2026-12-10); whether it is shown is still to confirm. Proposed: prefilled from the product line. |
| [Q-74](open-questions.md#Q-74) | Whether a brand shows only its own claims and authorizations | **Answered:** no filter; customers see all their claims, employees are not limited by brand. |
| [Q-12](open-questions.md#Q-12) | Approval for internal roles | **Answered:** an Admin approves. Follow-up: RP Admin only, or also the area administrator? |
| TO-5 | Read-only API access to the company Okta for a nightly leaver check | Ask AprilAire IT; without it the Event Hook alone applies |
| TO-6 | People with a company e-mail but no company Okta account (contractors, other Madison Air divisions) | AprilAire IT says whether they get a company account or register as customers with another address |
| [Q-13](open-questions.md#Q-13) [Q-56](open-questions.md#Q-56) | Logistics deleted from the spec (answered); which WW 1.0 users become TSA or RP Admin | Q-56 tracked in the AprilAire Rebuild document |

TO-n are technical points from this page, not yet in Warranty 2.0 Open Questions. This page replaces the earlier Warranty 2.0 Okta Sign-in and Sign-in & Access pages. Updated 2026-12-10 after AprilAire's decisions: customer accounts moved from Okta into Web Warranty, employees stay on the company Okta, and the site is one site on rpfilter.com without brands.
