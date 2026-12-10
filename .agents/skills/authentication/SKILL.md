---
name: authentication
description: Sign-in, sessions and permissions in Warranty 2.0 - Okta for employees, passwords and optional e-mail codes for customers, server-side sessions, CSRF, lockout, /api/v1/me, voters, route guards, sign-out. Use whenever a change touches sign-in, sign-out, registration, activation, passwords, 2-step, sessions, cookies, CSRF, access groups, permissions, re-authentication or the Okta event hook, in the API or in the web app.
---

# Sign-in, sessions and permissions

Sources: `docs/specs/sign-in.md` (flows F1 to F5 for customers, E1 to E6 for employees), `docs/specs/access-groups.md`, `docs/specs/account-management.md`, and "Sign-in and permissions" in `docs/engineering-plan.md`. A CODEOWNER reviews every change here.

## Who signs in how

| | Employees, in every role | Everyone else |
| --- | --- | --- |
| Identity | the company Okta | an account in our PostgreSQL |
| Sign-in | OpenID Connect, run by Symfony | e-mail and password, checked by Symfony |
| Second step | Okta's | an e-mailed 6-digit code, only for a user who turned 2-step on |
| Password | never in our system | Argon2id hash |

An address on an employee domain is refused by the customer sign-in, registration and reset, on the server. A customer is never in Okta. The browser never holds a token. There is one site and no brands, at `warranty.researchproducts.com` in production; code reads the address from configuration, never from the request's `Host`.

## The calls

| Call | What it does |
| --- | --- |
| `POST /api/v1/auth/login` | checks the password, then starts the session or, with 2-step on, a pending sign-in of 10 minutes |
| `POST /api/v1/auth/code` | checks the e-mailed code and completes the pending sign-in |
| `GET /api/v1/auth/start`, `GET /api/v1/auth/callback` | the employee's trip to Okta and back |
| `GET /api/v1/auth/csrf-token` | the CSRF token of the current session |
| `POST /api/v1/auth/logout` | ends the session |
| `GET /api/v1/me` | user, access group, permissions, customer numbers, 2-step status |
| `POST /api/v1/okta/events` | Okta's event hook |

## Customers

- **Same answer** for a wrong e-mail, a wrong password and a locked account. When the account does not exist, hash a dummy password anyway, so that the time taken does not tell. Forgot password and resend activation answer the same for every address.
- **Lockout.** 10 wrong passwords lock the account for 30 minutes. Limits by username and IP, and by IP alone, sit on top.
- **Count in the database, in one statement.** Sessions run without row locks, so two requests at once would both read "4 tries". Use `UPDATE ... SET tries = tries + 1 WHERE tries < 5` and check the number of rows it changed. Use up a code or a link the same way (`WHERE used_at IS NULL`). Never keep a counter in the session.
- **Codes.** 6 digits from `random_int`, valid 10 minutes, single use, 5 tries, a new one at most once a minute, and a new one cancels the old. Store a keyed hash (HMAC with a secret that is not in the database): a plain hash of 6 digits is guessed at once.
- **Links.** 256 random bits, stored as a SHA-256 hash, single use. Activation lasts 72 hours, reset 60 minutes. A new link cancels the old one; a password change cancels all. On opening, move the token into the session and redirect to a clean address.
- **2-step is the customer's choice**, in every access group, Business Customer Administrators included, and only by e-mailed code: no authenticator app. Turning it on takes a code; turning it off takes the password and a code (flow F4).
- **Password rules**: §3.1.2, as listed in `sign-in.md`. One test per rule.

## Employees

- Code flow with PKCE, state, nonce and `private_key_jwt`. Check the ID token's signature, issuer, audience, expiry and nonce. Link the account by issuer and Okta user id, never by e-mail.
- `response_mode=query`. With `form_post` the browser would not send our `SameSite=Lax` cookie.
- Okta's tokens are dropped after sign-in. Internal access groups belong only to Okta identities; TSA, BSMA and ENG wait for an administrator's approval.
- Sign-out ends our session only.
- **Event hook.** Compare the shared secret in constant time, answer Okta's verification request, act only on known users, and only on the event types we subscribe to. It raises `sessionVersion`; it never changes anything else.

## Sessions

- In PostgreSQL, through Symfony's PDO handler without row locks, `metadata_update_threshold` at 60 seconds. Cookie `__Host-ww_session`: `Secure`, `HttpOnly`, `SameSite=Lax`, `Path=/`, no `Domain`.
- No session before sign-in, except the pending one. A new id and CSRF token at every sign-in step, after re-authentication, and when the access group changes.
- Lengths come from configuration, per user type (Q-69): customers 14 days without use if they tick "Keep me signed in", otherwise browser close or 30 minutes, and the password at least every 30 days; employees 10 hours. The server enforces them, not the cookie's date. "Keep me signed in" is a longer session, not Symfony's `remember_me` cookie, which would live outside the session table.
- **`sessionVersion`.** Each user has one, and every request compares it. Disabling the account, removing access, or changing the password or the e-mail raises it, which ends all their sessions at the next call. A user who changes their own password stays signed in where they did it.

## CSRF

| Moment | Protection |
| --- | --- |
| Before sign-in | Symfony's stateless check: `Origin` or `Referer`, plus the double-submit cookie and header |
| Okta callback | state, nonce, PKCE |
| Every write after sign-in | the session's token in `X-CSRF-Token`, plus `Origin` |
| Okta event hook | the shared secret |

No `GET` changes data. No CORS headers.

## Permissions

Three checks, on the server, on every call, read from the database each time so that a change applies to the next request:

1. May this access group do this? An endpoint that declares nothing is refused. Otherwise 403.
2. Is the record within the user's customer numbers? Otherwise 404, as if it did not exist.
3. When the record is a user: does this manager manage that user (§5.3.6)? Otherwise 404. Nobody changes their own group or removes themselves.

`contracts/permissions.yaml` lists every role, action and scope. The voters, the web app's types, the tests and the seed of `access_group_permission` (Home spec, HM4) come from it. How to write one: `symfony-voters`.

**Sensitive actions** (the password, 2-step, an e-mail, a customer number, managing users, a serial override) need a sign-in from the last 15 minutes: customers type the password, and a code if 2-step is on; employees go through Okta again with `max_age`.

## In the web app

- `GET /api/v1/me` is a TanStack Query, refreshed when the window gets focus and every few minutes. It is the only copy of who the user is.
- `beforeLoad` guards routes; `usePermission` and `<Can>` hide buttons. All three are conveniences.
- After sign-in, return only to a path on this site: an address from outside is an open redirect.
- Warn two minutes before the idle limit.
- **Sign-out, in this order:** (1) the HTTP client stops new requests; (2) cancel running queries and refetching; (3) `POST /auth/logout`; (4) clear the query cache, the mutation cache, the Zustand stores and unsaved forms; (5) reload on sign-in. A BroadcastChannel message makes the other tabs do 1, 2, 4 and 5; a 401 does the same here. If the call in step 3 fails, still clear, but say the session may still be active and offer to try again.

## Tests

In `tests/Security`, 100% of lines, each named by its section or rule:

- each flow, with and without 2-step; each password rule;
- a code or link that is expired, reused, replaced, or tried six times, also by two requests at once;
- lockout, and the same answer for all three failures;
- the session id changes at each step; a disabled account and a changed password end a session already open;
- a write without the token, or from another `Origin`, is refused, for each row of the CSRF table;
- a session works on a second API container;
- signing out as one customer and in as another shows nothing of the first; sign-out with several tabs open.
