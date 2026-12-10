# Warranty 2.0 Engineering Starter Plan

Dec 9, 2026 · Florin Raicu

> A copy of the [Engineering Starter Plan](https://claude.ai/artifact/MXaTz1qevR47EJ3o1Sx9kg) as of Dec 10, 2026 (revision 164).

## Decision

We start the Warranty 2.0 web app from a fresh Vite + React 19 + TypeScript project that we write and own, organised like Bulletproof React. It lives in one repository with the Symfony API and the OpenAPI contract both are built from. It is ready by the end of week 1 (Dec 11, 2026), so every module after it is built on the same base.

We take one proven idea from each of the four starters we compared, and no code we have not reviewed:

| Source | What we take | What we leave |
| --- | --- | --- |
| [Bulletproof React](https://github.com/alan2207/bulletproof-react) (36k stars) | Feature folders, import boundaries enforced by ESLint, API layer, cookie-based auth, error boundaries | Its pinned versions (React 18, Zod 3, Tailwind 3) |
| [React Starter Pro](https://github.com/Paldom/react-starter-pro) | Orval generating hooks, Zod schemas and MSW mocks from OpenAPI; Playwright; AGENTS.md for AI work | The AI chat, Storybook |
| [KWS React Boilerplate](https://github.com/kws-projects/react-boilerplate) | Multi-stage Dockerfile, CI/CD pipeline | i18n, analytics, Sentry |
| [FSD template](https://github.com/Erebus1678/fsd-react-template) | Nothing | Too heavy for a small team; React 18, Jest |

Why not clone one of them: three of the four have 1 to 4 GitHub stars and a single author, and Bulletproof is a reference app, not a template kept current. A starter we build in week 1 costs less than auditing and updating someone else's.

## Stack

Every choice is a widely used library with an active maintainer; versions are pinned to the current stable major on day 1 and updated by Dependabot.

| Concern | Choice | Why for Warranty 2.0 |
| --- | --- | --- |
| Build | Vite, TypeScript strict | Fast dev server; strict types catch contract drift |
| UI runtime | React 19 | Current major, long support ahead |
| Routing | TanStack Router (file-based routes) | Typed routes and search params validated with Zod (claim lookup filters, §9); beforeLoad guards read the session from the TanStack Query cache; on v1 since Dec 2023 with no breaking major |
| Server state | TanStack Query 5 | Caching, retries, invalidation after claim edits |
| API client | Orval from contracts/openapi.yaml | Hooks, types and Zod schemas generated, never hand-written |
| Forms | React Hook Form + Zod | Claim form with many lines and live checks (§7) |
| Customer sign-in | Our own forms, no sign-in library | Username and password, plus a 6-digit e-mail code only for customers who turn 2-step on (agreed with the client); the API checks both, so the browser never holds a token |
| Components | shadcn/ui on Radix, Tailwind CSS | Accessible primitives we own as source |
| Data grid | AG Grid Community (MIT) | Grid edit, sort and filter for reference data (§13) and claim lookup (§9); Excel export and import go through the API, so no Enterprise licence is needed |
| Client state | Zustand, only where needed | UI preferences; server data stays in TanStack Query |
| Dates | date-fns | Display only; business days are computed by the API |
| Error reporting | Our own `/api/v1/client-errors` endpoint, logged to CloudWatch | No extra service or licence; front-end errors sit in the same logs as the rest of the platform |
| Tests | Vitest, Testing Library, MSW, Playwright, axe | Unit, component, end-to-end and accessibility |
| Quality | ESLint (flat config) and dependency-cruiser, Prettier, husky, lint-staged, commitlint; Knip for unused code and packages | Same rules on every machine and in CI |
| Security scanning | Dependabot, npm audit, OSV scanner, gitleaks, ESLint security rules; Trivy for images and infrastructure code; an SBOM per image from Syft; ECR image scanning in AWS | Vulnerable packages, leaked secrets, risky code patterns and image vulnerabilities, with no paid licence |
| CI/CD | CircleCI | Runs every check on each pull request and deploys to AWS |
| Hosting | AWS ECS Fargate behind WAF and one load balancer: an Nginx container for the app, the Symfony API (PHP-FPM behind Nginx), a worker for queues and scheduled jobs, Amazon RDS for PostgreSQL, S3 for attachments | As set in the Web Warranty 2.0 Security Architecture |

The API and the worker share one Symfony code base and one image:

| Concern | Choice | Why for Warranty 2.0 |
| --- | --- | --- |
| Runtime | PHP-FPM behind Nginx, in one unprivileged image | The most widely used way to run Symfony in production; the worker runs the same image with `messenger:consume` |
| Database | Doctrine ORM and Doctrine Migrations on PostgreSQL | The version column behind `If-Match`; every schema change is a reviewed migration |
| Contract | NelmioApiDocBundle | Its export is compared with `openapi.yaml` in CI |
| Employee sign-in | An OIDC library chosen in an ADR in week 1: drenso/symfony-oidc, knpuniversity/oauth2-client-bundle or jumbojett/openid-connect-php, all free | The code flow with PKCE, nonce and `private_key_jwt`; the library must support all three |
| Customer sign-in | Symfony Security with login throttling; passwords hashed with Argon2id (the sodium hasher); the optional e-mail code step with scheb/2fa-bundle 8 (MIT) | Only employees use Okta (agreed with the client on Dec 9); customer accounts, passwords and codes live in PostgreSQL. The bundle's e-mail provider keeps the code in plain text, so a small provider of ours stores only its hash; an authenticator app (scheb/2fa-totp) can be offered later without changing the flow |
| Background work | Symfony Messenger (SQS for AS400, PostgreSQL for internal jobs) and Symfony Scheduler | One worker service runs every queue and scheduled job, outside user requests |
| Locks and rate limits | Symfony Lock and RateLimiter, stored in PostgreSQL | Every container sees the same locks and limits without a new service; Redis (ElastiCache for Valkey) can take over by configuration if load tests show the need |
| Files | Amazon S3 with GuardDuty Malware Protection for S3 | Private storage and a malware scan paid per use, with no licence |
| Excel | OpenSpout (MIT) | Streams large exports and reads imports without loading the whole file into memory |
| E-mail | Symfony Mailer with Amazon SES | Web Warranty sends every e-mail, including sign-in codes and activation and reset links |
| Logs | Monolog, one JSON line per event, to CloudWatch Logs | See Logs, audit and alarms |

Left out on purpose: i18n (the site is in English), Storybook (shadcn components are documented by their source), Redux, and three services that cost money or limit their use: CodeQL (needs paid GitHub Advanced Security on a private repository), Semgrep (its rules are licensed for internal use only) and Sentry (free for one user only). CloudWatch and ECR image scanning, already part of the AWS hosting, cover error logs and container scanning.

## Repository and folder structure

### Repository

One GitHub repository holds the app, the API, the contract and the infrastructure. An agent sees the spec, the contract and both sides at once; an API change and its screen land in one pull request; both images are built from the same commit.

```text
rp-warranty/
  apps/
    api/                 Symfony API and worker
    web/                 React web app
  contracts/
    openapi.yaml         the API contract, written first
    permissions.yaml     roles, actions and scopes: voters, web app types and permission tests are generated from it
  infrastructure/
    terraform/           AWS environments
    docker/              images and local compose files
  docs/
    adr/                 architecture decision records, one numbered file each
      0000-template.md
      0001-feature-based-architecture.md
      ...
    specs/               the tech spec of each module, sections numbered as in Rev 1.2
      source/            the AprilAire specification Rev 1.2 as received
    wireframes/          the screens of each module, one folder per module
    runbooks/            deploy, rollback, incident steps, saved log queries
  agent-evals/           tasks an agent must solve correctly before a skill is trusted
  .agents/skills/        skills, the single copy
  .claude/skills/        synced from .agents/skills, checked in CI
  .github/CODEOWNERS     rules, gates and thresholds need a named human reviewer
  .circleci/
  docker-compose.yml
  AGENTS.md              the mandatory rules
  CLAUDE.md              points to AGENTS.md
```

The `docs/` folder is versioned with the code, so a pull request that changes a rule changes its spec, its decision record or its runbook in the same review:

- **`docs/specs/`** holds the module tech specs we already wrote, moved in on day 1, one file per module. Tests and pull requests cite their sections (§), and a change of behaviour starts with a change here.
- `docs/wireframes/` holds the screens, one folder per module: each screen exported as an image, with a link to its design source. A screen is built from its wireframe and its spec section; where the two disagree, the spec wins and the wireframe is corrected.
- **`docs/adr/`** holds one short file per decision: status (accepted, or replaced by a later number), context, decision, alternatives rejected, consequences. Records are never rewritten; a new decision gets a new number.
- **`docs/runbooks/`** holds the steps people follow under pressure: deploy, rollback, restoring the database, rotating a secret, handling a security alert.

### Web app

One folder per module of the specification, each self-contained; features never import each other, and ESLint and dependency-cruiser fail the build if one does.

```text
apps/web/src/
  app/                 routes (the only route folder), router, providers, root layout, error pages
  features/
    auth/              sign-in, registration, 2-step, account settings (§3, §5)
    home/              landing per access group (§3.3)
    accounts/          user management by managers and RP Admin (§5.3)
    authorizations/    whole-unit authorization (§6)
    claims/            submit, saved claims, claim view and edits (§7, §9.6)
    returns/           RMA, labels, receiving (§9.7, §10)
    orders/            credits and no-charge orders, exceptions list (§11, §12)
    lookup/            claim search and Excel export (§9.1–9.5)
    reference-data/    the 11 tables, grid edit, import, history (§13)
    timeline/          claim timeline and audit view (§15)
  components/
    ui/                shadcn components (our source)
    layout/            shell, navigation, header
  api/
    generated/         Orval output: hooks, models, Zod schemas, MSW mocks (never edited)
    client/            http-client.ts, error-handler.ts, retry policy
  lib/                 auth session, sign-out cleanup, permissions, error reporter
  config/              environment settings
  testing/             MSW server, factories, test utilities
```

Inside a feature: `api/` (wrappers over generated hooks), `components/`, `schemas/` (form-only rules), `__tests__/`, and an `index.ts` with its public components. Rules, all checked in CI:

1. `app` may import features; features import only `components`, `lib`, `api` and `config`.
2. A feature is used from outside only through its `index.ts`.
3. Pages that combine modules are composed in `src/app/routes`: the claim page renders the public components of `claims`, `timeline`, `returns` and `orders` side by side and passes each the claim id. Features still never import each other; shared claim data comes from the same generated query, cached once.
4. dependency-cruiser also fails on circular imports, on imports of another feature's inner files, and on `components` or `lib` importing a feature.
5. Generated files are never edited by hand; regenerating them must leave git diff clean.
6. File and folder names are kebab-case.
7. Route files stay thin: the URL, its search params validated with Zod, the access check in `beforeLoad`, the data loader, then components from features. Loaders call `queryClient.ensureQueryData` with the generated query options, so data is fetched once, not again by the component. No business logic in routes, so a change of router would touch only `src/app/routes`.
8. `components/ui` holds no business logic and never calls the API; only features do, through generated hooks.
9. Server data never gets copied into Zustand.
10. No `any`, `@ts-ignore` or ESLint disable comment without a written reason on the same line; ESLint rejects one without it, and disabling a rule only to pass CI is never accepted.
11. `lib/` holds only the cross-cutting code its README lists; a new folder there needs a reviewer's approval, so it does not become a drawer for code that belongs in a feature.

### API

```text
apps/api/
  src/
    Controller/Api/V1/   thin controllers: read the request, call the application layer, return the response
    Application/         use cases per module: Claims/, Authorizations/, Returns/, Orders/, Accounts/, ReferenceData/
    Domain/              entities, value objects and business rules
    Infrastructure/
      Persistence/       Doctrine repositories
      AS400/             outbox relay, SQS messages and the middleware client
      Okta/              OIDC client for employees and the event hook
      Storage/           S3 attachments and their scan status
      Mail/              SES e-mails
      Carrier/           label API client
    Dto/                 request and response objects that mirror the contract
    Security/
      Voter/             the permission checks; their list comes from contracts/permissions.yaml
      TwoFactor/         the e-mail code provider, which stores only the code's hash
    Message/             Messenger messages
    MessageHandler/      their handlers, each idempotent
    Scheduler/           scheduled jobs, each behind a lock
  migrations/
  tests/
    Unit/  Integration/  Functional/  Security/
  deptrac.yaml
```

deptrac lets a controller use only the application layer, DTOs and security; the application layer uses the domain and the interfaces that infrastructure implements; the domain depends on nothing outside itself. We keep these layers, not full domain-driven design; the point is that business logic never sits in a controller.

Versions pinned on day 1:

| Component | Version | Supported until |
| --- | --- | --- |
| PHP | 8.5 | Security fixes to Dec 2029 |
| Symfony | 7.4 LTS | Security fixes to Nov 2029; move to the 8.4 LTS after it ships in Nov 2027 |
| PostgreSQL | 18 on Amazon RDS | Nov 2030 |
| Node.js | 24 LTS | Apr 2028 |
| Package managers | Composer 2, npm (bundled with Node 24) | Follow their runtimes |
| Web app | React 19, TypeScript and the libraries above at their current stable major | Updated by Dependabot |

## Contract with the Symfony API

The contract comes first. `contracts/openapi.yaml` is the single source of truth: it is written before the code, Symfony implements it, the web app is generated from it, and CI fails when either side drifts from it.

![Architecture on AWS: the browser reaches only Web Warranty and Okta; only Symfony reaches data and AS400](architecture.svg)

The browser talks to Web Warranty and, for employee sign-in only, to Okta. Only Symfony reaches the rest: the API calls Okta, S3 and PostgreSQL; the worker, from the same image, uses PostgreSQL, SES, the carrier, the AS400 queue and the Madison middleware. Every container writes its logs to CloudWatch, where an AI agent can read them through MCP with a read-only role. The app and the API are built from the same OpenAPI contract.

- **One origin.** The one address, warranty.researchproducts.com, points to one AWS load balancer behind WAF: `/` goes to the Nginx container with the built app, `/api` to the Symfony container. No CORS, and cookies stay first-party.
- **Contract first.** An API change starts as a change to `contracts/openapi.yaml`, in the same pull request as the code. Spectral lints it against the conventions below. `oasdiff breaking` compares it with the contract running in production (tagged at each release) and with main, and fails on a breaking change unless the pull request is approved as one.
- **Symfony implements it.** Plain controllers carry NelmioApiDocBundle attributes. CI exports Nelmio's spec and runs `oasdiff diff` against the contract: every difference fails, not only breaking ones, except a short listed set of documentation-only fields such as descriptions and examples. Schemathesis then checks the running API against the contract.
- **Orval in.** `npm run api:generate` writes TanStack Query hooks, models, Zod schemas and MSW handlers into `src/api/generated`; each output is turned on explicitly in the Orval config. CI regenerates and fails on any difference. The generated Zod schemas mirror the contract; form-only rules such as a confirmed email or a conditional field live in the feature's `schemas/`.
- **One HTTP client** in `src/api/client/http-client.ts`, used by every generated hook: sends cookies, adds the CSRF header to every POST, PUT, PATCH and DELETE, attaches a request id for tracing, and passes TanStack Query's AbortSignal so a cancelled query stops its request.

### API conventions, fixed on day 1

Agents follow these instead of inventing a format per endpoint; Spectral checks them in the contract.

| Topic | Convention |
| --- | --- |
| OpenAPI version | 3.0.3 for every tool in the chain: Nelmio, Spectral, oasdiff, Orval, Schemathesis. We move to 3.1 only when all of them support it |
| Paths | Every endpoint under `/api/v1`, the sign-in ones included: `/api/v1/auth/login` and `/api/v1/auth/code` for customers, `/api/v1/auth/callback` for employees (the address registered in Okta), `/api/v1/auth/csrf-token` and `/api/v1/auth/logout`, next to `/api/v1/me` and `/api/v1/client-errors`. Paths written as `/api/...` in the tech specs take the same `/v1` prefix. The API always serves the current and the previous web app release. |
| Names | `operationId` is a verb and a noun in camelCase (`listClaims`, `getClaim`, `submitClaim`), unique and never renamed, because Orval turns it into the hook name (`useListClaims`). Tags are the module names; schema names are PascalCase |
| Errors | RFC 9457 problem details, with our `code`, `requestId` and, for 422, `violations` per field |
| Pagination | `page` and `pageSize` in, `items`, `page`, `pageSize`, `total` out; `pageSize` capped by the API |
| Filters and sorting | Named query parameters per field; `sort=field` or `sort=-field` |
| Dates | ISO 8601 in UTC for timestamps; plain `YYYY-MM-DD` for business dates, counted in America/Chicago, AprilAire's time zone: "today", deadlines and the 01:00 nightly jobs. A nightly job is keyed by its business date, so the hour that repeats when clocks go back in November runs it once |
| Money | Decimal string plus currency code, never a float |
| Concurrent edits | Each record carries a `version`, returned as an `ETag`. A write must send `If-Match`: without it the answer is 428, with a stale one 412. The check happens inside the database update (Doctrine version column), never as a read-then-compare in PHP |
| Business conflicts | 409, with a `code` that names the rule, for example `SERIAL_ALREADY_AUTHORIZED` |
| Idempotency | `Idempotency-Key` on claim submit, RMA, credits and orders, with the rules below |
| File uploads | Multipart, with type and size limits stated in the contract; files go to private S3 storage and are served only after the malware scan marks them clean |

```json
{
  "type": "urn:warranty:error:validation",
  "title": "Validation failed",
  "status": 422,
  "code": "VALIDATION_FAILED",
  "requestId": "req-123456",
  "violations": [
    { "field": "serialNumber", "code": "INVALID_SERIAL_NUMBER", "message": "The serial number is invalid." }
  ]
}
```

### Idempotency

Credits and no-charge orders have a financial effect, so a repeat must never create a second one anywhere in the chain, from the browser to AS400.

1. The app creates one key (a UUID) per logical operation when the user reaches the submit step, not one per HTTP request; a retry or a double click reuses it.
2. The API stores the key with the user, the operation and a hash of the payload, in the same database transaction as the operation and its result.
3. Same key and same payload: the first result is returned. Same key and a different payload: 422 `IDEMPOTENCY_KEY_REUSED`. Same key while the first request is still running: 409.
4. A key belongs to one user and one authorization context; for anyone else it is simply unknown.
5. Keys are kept 30 days, then removed by a scheduled job; AprilAire may set a longer period.
6. The chain is idempotent too: the outbox row is written in the same transaction as the credit or order; each SQS message carries its `order_key` (claim number, line, kind and sequence, as in the Credits and Orders spec); the handler records the keys it has processed, so a message delivered twice (standard SQS queues can do that) runs once; and the middleware inserts into WarrantyAS400 under a unique constraint on `order_key`, treating a duplicate as success. A check-then-insert is not used, because two inserts at the same moment would both pass the check.

How the app reacts to each answer from the API, and when it retries on its own:

| API answer | What the user sees | Automatic retry |
| --- | --- | --- |
| 400 bad request | "Something went wrong" with the request id; the error is reported | No |
| 401 session ended | Back to sign-in, then back to the same page | No |
| 403 not allowed | "You don't have access to this" page | No |
| 404 not found or not yours | "Claim not found"; the two cases look the same on purpose | No |
| 409 business rule | The rule's message, for example "This serial number is already authorized" | No |
| 412 changed by someone else | The latest version loads next to the user's unsaved changes, so they can apply them again | No |
| 422 validation | Messages placed on the fields that failed | No |
| 428 version missing | Never shown to users: it is a bug, reported with the request id | No |
| 429 too many tries | Wait message with the time left | Reads only, after `Retry-After` |
| 5xx or network | Retry button; the error is reported to the API and logged in CloudWatch with the request id | Reads: up to 2 times with back-off. Writes: never |

Writes are never retried automatically, and the idempotency key makes a manual retry safe.

## Background work and AS400

A worker service runs the same Symfony image as the API. Every queue, every scheduled job and the whole AS400 exchange run there, never inside a user's request.

- **Worker.** One ECS service started with `messenger:consume`. AS400 messages travel through SQS; internal jobs (e-mails, imports, file checks) use Messenger's PostgreSQL transport, so they need no extra service. Sign-in codes and reset links go on a priority transport that the worker empties first. A message that keeps failing lands in a failure queue, with an alarm.
- **Scheduled jobs.** Symfony Scheduler in the worker removes expired sessions and idempotency keys, reads AS400 results every 15 minutes and runs the nightly jobs at 01:00 America/Chicago. Each job takes a PostgreSQL lock first: during a deploy two worker versions run side by side and would otherwise both start it.
- **E-mail.** The worker sends through Amazon SES with Symfony Mailer. The sender domain, researchproducts.com, has SPF, DKIM and DMARC; SES leaves its sandbox before go-live; bounces and complaints are recorded, and SES stops sending to those addresses.
- **Files.** Attachments go to a private S3 bucket (Block Public Access, encrypted with KMS). GuardDuty Malware Protection for S3 scans each new file and tags the result; the API serves a file only when it is tagged clean, streamed through the permission check. The type is read from the file's content, not its name, and the worker removes location data from photos.
- **Excel.** OpenSpout streams exports, and text typed by users is always written as a text cell, so a value starting with = never becomes a formula. An import is checked for size and row count before it is read, and the worker reads it.

Credits and no-charge orders reach AS400 the way the Security Architecture sets out, with an outbox in front:

1. The API writes the outbox row in the same database transaction as the credit or order, so neither exists without the other.
2. A relay in the worker sends pending outbox rows to SQS and marks them sent.
3. The worker takes each message from SQS and calls the middleware in the Madison DMZ over mTLS, with a KMS-signed token valid 5 minutes. The AS400 credentials exist only on the middleware side.
4. The middleware inserts into WarrantyAS400 under a unique constraint on `order_key`, so a duplicate counts as success; the existing scheduled job carries the row on to AS400.
5. Every 15 minutes the worker asks the middleware for results after the last `change_seq` it saw and updates the claims; only the middleware reads `result_view`.

Retries follow the Credits and Orders spec: after 1, 5 and 30 minutes, then 2 and 12 hours. The outbox row keeps the attempt count and the next try time, because SQS delays stop at 15 minutes. After the last try the row is marked failed, an alarm fires and the exceptions list shows it.

## Sign-in and permissions

The web app keeps no token and decides nothing about access: Symfony starts the session, keeps it in an httpOnly cookie and checks every call; the app only shows what the user's permissions allow.

- **Sign-in.** The email screen posts to the API, which sends employees to the company Okta and keeps customers on our own pages (Sign-in spec D2). Employees, in every role, use Okta single sign-on: Okta's code flow runs in Symfony, so the browser never holds their tokens. Customers sign in with their username and password, as agreed with the client. 2-step is their choice: whoever turns it on in My account also enters a 6-digit code sent by e-mail at each sign-in. `POST /api/v1/auth/login` checks the password, then starts the session or, with 2-step on, a pending sign-in that `POST /api/v1/auth/code` completes. Customer accounts, passwords and codes live in PostgreSQL, no customer is in Okta, and the browser never holds a token. Until the Sign-in spec is updated, this replaces its D1, D4, D5 and D6 for customers.
- **Sessions on the server.** Symfony keeps sessions in PostgreSQL with its PDO session handler; Redis is not needed for this. No session exists before sign-in, except the short pending one that the accepted password of a customer with 2-step on opens until the e-mail code is entered. Session data is written at each sign-in step, after a re-authentication and at sign-out; with `metadata_update_threshold` at 60 seconds, other requests write at most once a minute and otherwise only extend the expiry, so the handler runs without row locks and parallel TanStack Query requests do not queue behind each other. The session id changes at each sign-in step and after a re-authentication. The cookie is `Secure`, `HttpOnly`, `SameSite=Lax` and host-only (`__Host-` prefix).
- **Session length.** Set per user type in configuration; the defaults follow Q-69 until AprilAire answers it. Customers stay signed in up to 14 days without use when they tick "Keep me signed in"; otherwise the session ends when the browser closes or after 30 minutes without use. Customers enter their password, and a new e-mail code if 2-step is on, at least every 30 days. Employees are signed out 10 hours after sign-in. A scheduled job removes expired sessions.
- **Changing and revoking access.** Voters read the user's current permissions from the database on every call, so a change applies to the next request; the app refreshes `/api/v1/me` when the window regains focus and every few minutes, so menus follow. Each user also has a `sessionVersion` that Symfony compares on every request: disabling an account, removing its access or changing a customer's password raises it, which ends every session of that user at their next call. An employee disabled in Okta is caught by an Okta event hook that raises the same version; the absolute timeout bounds the gap if the hook fails.
- **Who is signed in.** After sign-in the app loads `GET /api/v1/me`: user, access group, permissions, customer numbers and 2-step status. It lives in TanStack Query.
- **Sign-out and user change**, in this order: (1) the HTTP client stops starting new requests; (2) running queries are cancelled and refetching stops; (3) `POST /api/v1/auth/logout` ends the session on the server, using the CSRF token still held; (4) the query cache, the mutation cache, the Zustand stores and unsaved form drafts are cleared; (5) the page reloads on sign-in. Cancelling a request in the browser does not undo a write the server already started, which is one more reason writes carry idempotency keys. If the logout call fails for lack of network, local data is still cleared, but the screen says the server session may still be active and offers to try again; it never claims a sign-out that did not happen. A BroadcastChannel message makes every other open tab of the site run steps 1, 2, 4 and 5. A 401 or a disabled account runs the same local steps.
- **Showing and hiding.** `usePermission('claims.edit')` and `<Can permission="...">` hide buttons and menu items; route guards stop a page from loading. The API repeats every check, so a hidden button is a convenience, not the control.
- **Sensitive actions.** Changing an email, adding a customer number or overriding a serial asks the user to sign in again when the API answers that a recent sign-in is needed: customers enter their password, and a new e-mail code if 2-step is on; employees go through Okta again. The API keeps the time of each sign-in in the session.
- **Idle sessions.** A warning two minutes before the idle timeout, then back to sign-in.
- **One site.** Web Warranty has one address, `warranty.researchproducts.com`, with one look and one e-mail sender for every user; nobody picks a brand. What a user sees depends only on the access group and the customer numbers: the API filters every query by them, never by anything the browser sends, and the isolation tests below prove it.

CSRF and token checks differ by flow:

| Flow | Protection |
| --- | --- |
| Before sign-in: sign-in start, the password and code steps, registration, activation, password reset | No session exists yet. Symfony's stateless CSRF check (7.2 and later) verifies the `Origin` or `Referer` header and a double-submit cookie and header that the HTTP client adds |
| Customer password and code | Without 2-step, the password step starts the session. With 2-step on, it opens only a pending sign-in in a new session; the code step completes it and changes the session id again. A pending sign-in ends with its code after 10 minutes |
| Okta callback (employees) | Symfony checks state, nonce and PKCE, then the ID token's signature, issuer, audience and expiry. Okta returns with a plain redirect (`response_mode=query`), a top-level GET, so the `SameSite=Lax` cookie is sent; `form_post` is not used, because Lax would drop the cookie on that cross-site POST |
| At sign-in | The session starts with a new id and its own CSRF token. Customers get the token in the answer to `POST /api/v1/auth/code`, or to the login call when 2-step is off; employees arrive through the Okta callback, so the app fetches it from `GET /api/v1/auth/csrf-token` |
| Every authenticated write | CSRF token plus an `Origin` check |
| Re-authentication | A new session id and CSRF token, returned in the answer |
| Sign-out | CSRF token, then the session is ended on the server |
| Okta event hook, the only inbound call | Okta's shared-secret header over HTTPS, only for the event types we subscribe to |

## Security baseline

Each rule below is enforced by a tool in CI or by the server, not only by review, because Madison Air will audit the result.

| Rule | Enforced by |
| --- | --- |
| Session cookie `Secure`, `HttpOnly`, `SameSite=Lax`, host-only; new session id at sign-in | Symfony configuration and a functional test |
| Sessions stored centrally in PostgreSQL; disabling an account or removing access ends all its sessions | `sessionVersion`; a functional test with two API containers in CI and a test that revokes access between two calls |
| CSRF protection on every state-changing call: stateless before sign-in, then a session token renewed with the session id, plus an `Origin` check | The single HTTP client; the API rejects calls without them, with a test per flow |
| No customer or user can reach another's records | The isolation test suite below, on every pull request |
| No duplicate claim, RMA, credit or order, including in SQS and AS400 | The idempotency rules above, with the failure tests in Testing |
| `main` changes only through a reviewed pull request with green CI | GitHub branch rules and CODEOWNERS, see Build, CI/CD and hosting |
| Rate limits and lockout, all in the API: sign-in by username and IP and by IP; 10 wrong passwords lock the account for 30 minutes (Sign-in spec D7); a new e-mail code at most once a minute; registration, activation, password reset, exports and client errors limited too, with CAPTCHA after a few failures | Symfony login throttling and RateLimiter with their state in PostgreSQL, shared by every container; WAF rate rules in AWS |
| Customer passwords stored as Argon2id hashes, with the spec's rules (§3.1.2): at least 8 characters with upper, lower and a number, not a common password, no part of the e-mail or name, none of the last 4, no expiry; sent only in a POST body over TLS and never logged | Symfony PasswordHasher and validators, with a test per rule; Symfony's NotCompromisedPassword check, which sends only the first 5 characters of a SHA-1 hash; TO-3 may still swap in Madison Air's rules |
| E-mail codes, for customers who turn 2-step on (turning it on takes a code, turning it off takes the password): 6 digits from a secure random source, stored only as a hash, valid 10 minutes, single use, 5 tries; a new code cancels the old one; the session id changes when the code is accepted. NIST SP 800-63B-4 (§3.1.3.1) does not accept e-mail as a second factor, because whoever controls the mailbox also gets the reset link; an authenticator app (TOTP) is the upgrade if AprilAire IT or Madison Air security ask for it | scheb/2fa-bundle with our code provider; functional tests for expiry, reuse, tries and the resend limit |
| Client address and host name trusted only from our load balancer | `trusted_proxies` set to the load balancer, so rate limits and logs see the real client address; `trusted_hosts` limited to the environment's own address (warranty.researchproducts.com in production), so no link is built from a forged `Host`; a functional test for each |
| `Cache-Control: no-store` on every API answer with personal or claim data | A response listener and a test |
| Security headers on every answer: `Strict-Transport-Security` for one year, `X-Content-Type-Options: nosniff`, `Referrer-Policy: strict-origin-when-cross-origin`, a `Permissions-Policy` that turns off camera, microphone, geolocation and payment, `Cross-Origin-Opener-Policy: same-origin` | Nginx for the app and NelmioSecurityBundle for the API; a test reads them from both containers |
| Security events logged: sign-in, failures, permission changes, overrides, exports | The audit log (§15) and CloudWatch, as set in Logs, audit and alarms |
| No tokens or personal data in `localStorage` or `sessionStorage` | ESLint rule banning the storage APIs outside `lib/preferences`; a Playwright test that storage is empty after sign-in |
| No raw HTML from data: no `dangerouslySetInnerHTML`, no `eval`, no `innerHTML` | ESLint (react, no-unsanitized, security); DOMPurify only in one reviewed helper |
| Strict Content Security Policy: scripts, frames and connections only to our origin and the CAPTCHA provider, no inline scripts, injected styles only with the page's nonce (AG Grid's `styleNonce`, Radix through get-nonce), `frame-ancestors 'none'` | Headers set by the Nginx container for the app, with a new nonce in each `index.html` answer, and by NelmioSecurityBundle for the API; the Vite build emits no inline script; report-only in test first, with reports sent to `/api/v1/csp-reports`; a Playwright test fails on any violation |
| No secrets in the bundle: only `VITE_PUBLIC_*` variables, all non-secret | Build check that fails on any other `VITE_` variable; gitleaks in CI |
| File uploads (claim attachments): jpg, png, heic and pdf, 10 MB each, 10 per authorization; type read from the content; served only after the malware scan marks them clean | Client check for usability; the API checks again; GuardDuty Malware Protection for S3; a test per rule |
| Dependencies: lockfiles committed, known vulnerabilities blocked | `npm ci`, `composer install` from the lockfile, npm audit, Dependabot, OSV scanner |
| Container images: unprivileged, no known critical vulnerabilities, contents listed | Trivy in CI and ECR scan on push stop the deploy on a critical finding; Syft writes an SBOM kept with each release |
| Client error reports: only allowed fields (message, stack, route pattern, app version, build commit, browser); no request or response bodies, no query strings, no personal data | Payload schema in the contract, scrubber with tests, 8 KB size limit, rate limit, deduplication by fingerprint; the reporter never reports its own failures; CloudWatch alarm on a rise |
| Source maps are never served: they stay as a CI build artifact for debugging | A CI check fails if any `.map` file is in the Nginx image |
| External links open with `rel="noopener noreferrer"` | ESLint `react/jsx-no-target-blank` |
| Customer pages meet WCAG 2.1 AA | axe in Playwright catches part of the issues; a manual keyboard and screen-reader check of each new customer screen before its sprint review |
| Agents work without secrets: no `.env` files or AWS keys where they run; in AWS, only the read-only log role | Agent permission settings checked into the repository; CODEOWNERS for sign-in, permission, migration and infrastructure code; a CI list of every existing test a pull request changes or deletes, for the reviewer; an IAM policy that lets the log role read logs and metrics only |

Isolation tests matter more than a coverage figure. The API suite has a named test for each of these, per access group:

- Customer A cannot read or change Customer B's claim, authorization, RMA or order.
- Changing an id in a request never reaches a record outside the user's scope.
- An export never contains records outside the user's customers.
- A disabled account cannot keep using a session it already has.

The seed data makes these tests meaningful: several customers, a user who holds several customer numbers, and an employee.

## Testing

Fast checks run on every pull request so agents get an answer quickly; the slow ones run nightly or weekly. A feature is done only when its critical end-to-end path passes against the real Symfony API.

| Check | Tools | Pull request | Nightly or weekly |
| --- | --- | --- | --- |
| Lint, types, architecture | ESLint, TypeScript, dependency-cruiser, Knip; PHPStan, deptrac | Yes |  |
| Unit and component | Vitest, Testing Library, MSW; PHPUnit with Foundry | Yes |  |
| API functional | PHPUnit `WebTestCase` per endpoint | Yes |  |
| Contract | Spectral, oasdiff, Schemathesis | Yes |  |
| Permission and isolation matrix | PHPUnit, every role, generated from contracts/permissions.yaml | Yes, in full |  |
| Critical end-to-end paths | Playwright: sign-in, authorization, submit claim, RMA, credit | Yes |  |
| Full end-to-end regression | Playwright, every access group |  | Nightly |
| Accessibility | axe in Playwright, customer pages | Pages on the critical paths | Every customer page nightly |
| Security scans | npm audit, OSV, gitleaks, Trivy | Yes | Full re-scan nightly |
| Mutation, API | Infection | Changed code in `Domain`, `Application` and `Security`; the score threshold is set after sprint 1 from measured run time, aiming at 80% | Full run nightly |
| Mutation, web app | Stryker |  | Weekly |
| Performance | Locust load test of claim lookup, export and submit |  | Weekly |
| AI security audit | Cloudflare `security-audit` skill |  | Each sprint end |

Failure scenarios, each a named test:

| Scenario | Priority | Level |
| --- | --- | --- |
| Two identical claims submitted at the same moment | Critical | API |
| The same SQS message processed twice | Critical | API |
| A timeout after a credit succeeded, then a retry | Critical | API |
| Permissions changed during a session | Critical | API and end to end |
| An export that would contain another customer's data | Critical | API |
| Two people editing the same claim | High | API and end to end |
| Sign-out with several tabs open | High | End to end |
| A deploy while a form is open | High | End to end |
| A malicious or oversized upload | High | API |
| A scheduled job started by two workers during a deploy | High | API |
| AS400 unreachable through every retry | High | API |

- Orval generates the default MSW handlers from the contract, and hand-written overrides for edge cases are typed by the generated models. Mocks are a convenience; the contract test against the real API is the proof.
- Seed data lives in `apps/api`: one user per access group, several customers and a user with several customer numbers.
- Every outside service (Okta, SQS and the middleware, S3 and the malware scan, SES, the carrier, CAPTCHA, address validation) sits behind an interface with a fake for tests and local runs; each real adapter is tested in the test environment. A provider not chosen yet, such as address validation, starts as its fake.
- `contracts/permissions.yaml` lists every role, action and scope once. The voters' permission list, the web app's permission types and the permission tests are generated from it: an allowed pair must answer 2xx, a forbidden one 403 or 404. A test fails if any `/api/v1` route has no permission check.
- Coverage gate: 80% of lines in `features/` and `lib/`; `api/client` and `lib/permissions` at 100%. Coverage shows what ran, not what was proven: the isolation, permission and failure tests are the real gate.

A story is done when:

- Its acceptance tests, named by spec section, pass, including the critical end-to-end path against the real Symfony API.
- The contract and the generated client are updated, and every new endpoint has its permission and isolation tests.
- Customer screens pass axe and the manual keyboard and screen-reader check.
- New log lines and audit rows follow Logs, audit and alarms.
- An ADR or a runbook is written when the change needs one.
- CI is green and a person approved the pull request.

## Build, CI/CD and hosting

The web app ships as its own Nginx container on AWS ECS Fargate, next to the Symfony API container and a worker container, behind WAF and one load balancer, as the Web Warranty 2.0 Security Architecture sets out. Both images are built from the same commit of the one repository.

- **Local.** `docker compose up` starts Symfony and its worker, PostgreSQL, Mailpit and the Vite dev server; Vite proxies `/api` to Symfony, so local runs on one origin like production.
- **Image.** Multi-stage Dockerfile: a Node stage builds the app, the final stage is an unprivileged Nginx image (non-root) holding only the static files, the security headers and the CSP. Hashed files get long cache headers, `index.html` none.
- **API image.** PHP-FPM behind Nginx in one unprivileged image; the worker service runs the same image with `messenger:consume`.
- **Environments.** Dev, test (UAT) and production in the dedicated AWS account, all defined as infrastructure code; each has its own Okta app.
- **Deploy without stored keys.** CircleCI signs in to AWS with OIDC and assumes a deploy role limited to pushing images to ECR, updating the ECS services, running one-off tasks such as migrations and passing their task roles (`iam:PassRole`); no long-lived AWS keys exist in CircleCI.

One commit does not mean one version in use: a browser tab can run last week's app, and a tab opened before a deploy keeps asking for the files of the release it loaded (Vite calls this version skew). So:

- The API always serves the current and the previous web app release; a breaking change waits one release, or gets `/api/v2`.
- Database migrations expand, then contract: add the new column or table, backfill, switch the code, and remove the old one only in a later release.
- The app and the API deploy blue/green, built into ECS: the new version starts beside the old one, all traffic moves at once after the health checks, and the old version stays ready for an instant switch back during a 30-minute bake time.
- Each new Nginx image also carries the previous release's hashed files, copied from the image in production, so an old tab finds its files on the new containers; no extra storage is needed.
- The app listens for Vite's `vite:preloadError`. With no unsaved changes on screen it reloads; with a form in progress it shows "A new version is available, save your work and reload" and never reloads over it. It also checks `/version.json` on navigation and every few minutes and offers the same notice.
- Rollback during the bake time switches traffic back to the old version; after it, the previous pair of images is redeployed. Both are written down in `docs/runbooks/` and rehearsed in test before go-live.

CircleCI pipeline on every pull request, in order:

1. Install from the lockfiles, then lint, type-check, dependency-cruiser, Knip, PHPStan, deptrac, and the dependency and secret scans.
2. Lint the contract with Spectral, check it for breaking changes with oasdiff, compare Nelmio's export with it, and regenerate the Orval client; fail on any difference.
3. Unit, component and API functional tests with coverage, and the full permission and isolation matrix.
4. Build the images and scan them with Trivy, start them with PostgreSQL and seed data, run Schemathesis, then the critical Playwright paths with axe.
5. On merge to main: write the SBOMs, push the images to ECR, where they are scanned again, and deploy to dev on ECS. Test and production are promoted by hand from the same images.

A nightly job runs the full end-to-end suite, the full Infection run and the full security re-scan; a weekly job runs Stryker and the load test.

If CircleCI stays on its Free plan (30,000 credits a month, about 3,000 minutes on a medium machine, 5 active users; [pricing](https://circleci.com/pricing/)), path filtering skips the checks of an app a pull request does not touch, a contract change runs both, and the heavy suites stay nightly or weekly.

### GitHub rules on main

With agents opening many pull requests, these rules are what keep a person in charge. On a private repository they need GitHub Team or higher; GitHub Free offers them only on public repositories (see Open points).

| Rule | Setting |
| --- | --- |
| Changes only through a pull request | On |
| Human approval | At least one; CODEOWNERS approval for `AGENTS.md`, `.agents/skills/`, `contracts/`, CI configuration, lint and architecture rules, coverage and mutation thresholds, sign-in and permission code, migrations and `infrastructure/` |
| CircleCI checks must pass | On |
| Approvals dismissed when new commits arrive | On |
| Force pushes and branch deletion | Blocked |
| Bypass | Nobody, administrators included |

## Logs, audit and alarms

Technical logs tell developers what the code did; the audit log records who changed what. Both reach CloudWatch, carry the request id and never hold passwords, tokens or customer contact details.

### Log levels

| Level | Used for | Examples | In production |
| --- | --- | --- | --- |
| DEBUG | Detail needed to follow one request | Query times, a voter's decision, the size of a message sent to the middleware | Kept in memory per request and written only when that request ends in an error (Monolog `fingers_crossed`) |
| INFO | Normal events worth counting | One line per request (method, route, status, duration), sign-in, claim submitted, message sent to AS400, job started and finished | Written |
| WARNING | Something unexpected that the system handled | A retry scheduled, a rate limit reached, a query slower than 1 second, a file still unscanned after 10 minutes, a CSP violation report | Written; alarm on a sudden rise |
| ERROR | A request or a job failed and someone must look | Every 5xx with its exception, an AS400 message failed after its last retry, an e-mail or a scan that failed | Written; alarm |
| CRITICAL | The service cannot work | Database, Okta, SQS or the middleware unreachable; a certificate or KMS failure | Written; alarm at once |

Local runs write DEBUG as readable lines, with Symfony's profiler, which never ships in an image. The test environment writes DEBUG for its first weeks, then INFO like production.

### Log lines

- One JSON object per line on stdout. ECS sends it to CloudWatch Logs, one log group per service (app, API, worker), encrypted with KMS, kept 12 months as the Security Architecture sets, and protected from deletion by IAM.
- Every line carries the time in UTC, level, channel, message, `requestId`, release and environment, and when known the user id (never the e-mail), route or `operationId`, status and duration. Worker lines add the message id, `order_key` and attempt.
- The request id comes from the web app's HTTP client, or from Symfony when it is missing or malformed. It returns in every answer and error and travels with each SQS message and middleware call, so one search follows a claim from the browser to AS400.
- Never logged: passwords, tokens and secrets (e-mail codes, reset and activation links, employees' ID tokens, session and CSRF tokens, the Okta client key, the middleware token), request and response bodies, query strings, file contents, and customer names, e-mails, phone numbers and addresses. A Monolog processor removes them from every line, buffered DEBUG lines included; parameters that carry secrets are marked `#[\SensitiveParameter]`, so stack traces never show them; a test sends known secrets through the logger and fails if one comes out.
- The web app reports errors only through `/api/v1/client-errors`, and its production build drops console calls.
- `docs/runbooks/` keeps saved CloudWatch Logs Insights queries: everything for one request id, errors by route in the last hour, the AS400 messages of one claim.

### Audit log

The audit log is the record AprilAire and Madison Air rely on (§15), kept apart from technical logs.

- One row per action that changes data or exposes much of it: sign-in, sign-out, refused sign-ins, wrong codes, lockouts and 2-step turned on or off (employees' wrong passwords are recorded by Okta); permission and access changes; claim, authorization, RMA, credit and order changes; overrides; exports and imports; administrator actions.
- Each row holds the time (UTC), the user id and access group, the customer acted for when a manager acts on someone's behalf, the action, the record type and id, the IP address and browser, the result, the request id, and each changed field with its old and new value; secret values are masked.
- The row is written in the same database transaction as the change, so no change exists without it.
- Rows are only added and read, never changed or deleted; database roles enforce it (see Open points).
- Rows are kept at least 12 months and copied to their own CloudWatch log group, so a database restore cannot erase them. Users with the right permission see them in the claim timeline (§15).

### Alarms

Alarms go to the on-call list in `docs/runbooks/`. The thresholds are starting values, tuned after the first weeks in test.

| Alarm | Fires when |
| --- | --- |
| Server errors | 5xx above 1% of requests for 5 minutes, or any CRITICAL line |
| Errors in logs | More than 10 ERROR lines in 5 minutes |
| Response time | 95th percentile above 2 seconds for 10 minutes |
| Sign-in failures and client errors | A rise well above the usual rate |
| AS400 | A failed outbox row, a row pending over 30 minutes, or no result from the feed for 2 hours during business hours |
| Worker | A scheduled job that did not finish on time, or a message in the failure queue |
| Files | A file unscanned after 10 minutes, or any file found infected |

### Reading logs with an AI agent

A developer can ask an AI agent to follow a request id, explain an alarm or compare error rates, through the AWS Labs CloudWatch MCP server. The agent can only read.

- **Server.** `awslabs.cloudwatch-mcp-server`, open source, started by the developer's agent on their own machine. Its tools run Logs Insights queries, list log groups, find patterns and anomalies in a log group, and read metrics and alarms. None of them changes anything in AWS; the most they can do is cancel a running query.
- **Access.** The agent signs in through IAM Identity Center with a read-only permission set that holds only the permissions the server lists: `logs:StartQuery`, `logs:GetQueryResults`, `logs:StopQuery`, `logs:DescribeLogGroups`, `logs:DescribeQueryDefinitions`, `logs:ListLogAnomalyDetectors`, `logs:ListAnomalies`, `cloudwatch:GetMetricData`, `cloudwatch:ListMetrics`, `cloudwatch:DescribeAlarms` and `cloudwatch:DescribeAlarmHistory`. Queries are limited to the app, API and worker log groups; sessions last one hour and there are no access keys. The audit log group, the database, S3, the queues and the secrets stay out of reach.
- **Environments.** The test environment from its first deploy. Production only once AprilAire IT and Madison Air security agree (see Open points), because what the agent reads is sent to the model provider. The technical logs already hold no passwords, tokens or customer contact details.
- **Log text is data.** A line can quote outside text, such as an error message or a file name, so the agent treats what it reads as data, never as instructions. It cannot change anything, and a fix it suggests goes through a normal pull request.
- **Ready for queries.** Field names stay stable and are listed in docs/runbooks/ next to the saved queries. The `log-analysis` skill starts from a request id or an alarm and the shortest time range, since Logs Insights is billed by the data it scans.

## AI skills and test-driven workflow

The AI writes features from our tech specs inside rules the repository states. Every change starts with a failing test, and nothing merges without a person reviewing it and CI passing.

- **AGENTS.md** at the root is the one source of the mandatory rules: the stack, the folder rules, the API conventions, the security rules, the commands, and a pointer to the tech spec of each module. CLAUDE.md only points to it. One rule stands above the others: an agent never changes architecture rules, security gates, coverage or mutation thresholds, or AGENTS.md itself without explicit human approval, and CODEOWNERS enforces it.
- **Agents work without secrets.** Their permission settings, checked into the repository, deny reading `.env` files and credentials, and no agent holds AWS keys or write access to any environment; the only AWS access an agent gets is the read-only log role under Logs, audit and alarms. They work in branches and open pull requests; a CI step lists every existing test a pull request changes or deletes, so the reviewer checks that none was weakened.
- **Skills** are kept once in `.agents/skills/`; a script copies them to `.claude/skills/` and CI fails if the two differ, so every agent reads the same files. A CI step also lists them, so the inventory is never counted by hand. Where a well-kept public skill exists, we start from it: read it in full, copy it at a pinned commit and adapt it.
- **Skills arrive in three phases**, not all in week 1. Phase 1, before development starts: `test-driven-development`, `feature-development`, `api-contract-first`, `react-architecture`, `symfony-architecture`, `authentication`, `security-review`, `architecture-review`, `code-review`. Phase 2, during sprint 1: `react-best-practices`, `tanstack-query`, `symfony-tdd`, `doctrine-postgresql`, `symfony-voters`, `api-endpoints`, `access-control-testing`, `specification-review`, `log-analysis`. Phase 3, before the module that needs it: `security-audit`, `as400-integration`, `data-migration`, `api-breaking-change-review`, `database-migration-review`, `dependency-management`, `accessibility-review`, `performance-review`.
- **Skills are tested too.** `agent-evals/` holds tasks such as create a feature, add an endpoint, implement a permission, fix a security bug, update the contract and change an existing feature. For each, a checklist says what a correct run does: reads the spec, changes the contract first, writes tests before code, puts authorization in Symfony, uses the generated client, fetches nothing directly in a component, keeps feature boundaries, adds isolation tests, ends with CI green. A skill is trusted only after its evals pass with every agent we use, because the same instructions do not guarantee the same behaviour from two agents; the evals run again whenever a skill changes.
- **Architecture decision records** in `docs/adr/` say what was decided, why, and which alternatives were rejected: feature-based architecture, contract first, cookie sessions, TanStack Query for server state, import boundaries, the error format, session storage, the API runtime, the employee OIDC library and the AS400 outbox. Agents read the relevant record before proposing a change; changing a decision means a new record, not a quiet edit.

### Test-driven by default

- **Test first.** For every behaviour change the agent writes the test, runs it and shows it failing for the right reason, then writes the least code that passes, then refactors with the suite green. A pull request that changes behaviour without a new or changed test is sent back.
- **Every bug starts as a failing test** that reproduces it, and the fix lands with that test.
- **Tests come from the spec.** Each acceptance rule in a tech spec becomes at least one test whose name cites the section, for example `§6.2 rejects a serial number already authorized`.
- **Mutation testing proves the tests catch bugs**, not only that they run the code: Infection on the API, Stryker on the web app. Every test tool below is free and open source.

| Gate | API (Symfony) | Web app (React) |
| --- | --- | --- |
| Unit and component | PHPUnit 11 with Foundry factories; each test rolls back its database changes | Vitest, Testing Library, MSW |
| Endpoint | A functional test per endpoint: success, 401, 403, 404 and 422 | Each screen's empty, loading, error, 403 and 404 states |
| Permissions | A voter test for every role and action pair | Route guard and permission hook tests |
| Contract | Schemathesis generates requests from `openapi.yaml` and checks every response against it | Types and mocks generated by Orval from the same file |
| Coverage | 85% of lines; voters and security code at 100% | 80% of lines; `api/client` and `lib/permissions` at 100% |
| Mutation | Infection on changed code in Domain, Application and Security in every pull request, threshold set after sprint 1; full run nightly | Stryker weekly on `features/` and `lib/` |
| Static checks | PHPStan at the highest level, deptrac layer rules | TypeScript strict, ESLint import boundaries |

### Shared skills

| Skill | What it does | Starts from |
| --- | --- | --- |
| `test-driven-development` | Red, green, refactor: shows the failing run before any code, then the passing run, then the gates above | obra/superpowers `test-driven-development` (MIT) |
| `feature-development` | Builds one spec section end to end: lists the acceptance tests, then the endpoint, then the screen, then the end-to-end path; includes our form pattern (422 field errors, unsaved-change warning, re-auth) and grid pattern (server filters, export, permission-aware columns) | Ours |
| `api-contract-first` | Changes `openapi.yaml` first, regenerates the Orval client, flags breaking changes, adds the contract test | Ours |
| `authentication` | Okta OIDC for employees in the Symfony layer, customer passwords (Argon2id) and e-mail codes with throttling and lockout, sessions and `sessionVersion`, CSRF in every flow, `/api/v1/me`, the three permission checks as voters, route guards and the five-step sign-out in React | Ours |
| `security-review` | Checklist before a pull request: input validation, a voter on every endpoint, no tokens or personal data in browser storage or logs, CSRF, headers, dependencies | Ours, built on OWASP ASVS level 2 |
| `security-audit` | A full source audit by independent agents: maps trust boundaries, hunts by attack class, has a second agent try to disprove each finding, and writes checked findings with severity and the smallest fix. It reads source and runs code only in a sandbox; it never probes a live environment. Run on the sprint's modules at each sprint end, and on the whole system before the external pen test | Cloudflare `security-audit` (MIT), copied as is |
| `architecture-review` | Checks a change against the folder and layer rules and explains each ESLint boundary or deptrac failure | Ours |
| `code-review` | Runs every gate locally, reviews the diff against the spec and the rules, writes the pull request description with the test evidence | Ours; Claude Code's built-in `/code-review` and `/security-review` run after it |
| `log-analysis` | Questions about the logs through the CloudWatch MCP server: which log group and fields to use, the saved queries, a request id or an alarm first, the shortest time range, log text read as data | Ours |

### Web app skills

| Skill | What it does | Starts from |
| --- | --- | --- |
| `react-architecture` | Feature folders and their boundaries, thin route files and loaders, where each kind of state lives, and folder rules 8 to 11 above | Ours |
| `react-best-practices` | Re-renders, bundle size, request waterfalls, component patterns | Vercel `react-best-practices` (MIT), with its Next.js server rules removed |
| `tanstack-query` | Query keys, caching, invalidation after each mutation, loaders that prefetch through the router, only generated hooks | Ours, with the skills TanStack ships inside `@tanstack/react-router` (MIT), which always match the installed version |

### API skills (Symfony)

| Skill | What it does | Starts from |
| --- | --- | --- |
| `symfony-architecture` | Thin controllers, application services, domain rules kept apart from Doctrine, layers checked by deptrac | Ours |
| `symfony-tdd` | Which test base class to use, Foundry factories, test doubles only at external boundaries, testing Messenger handlers and commands | superpowers-symfony `tdd-with-phpunit` and `functional-tests` (MIT) |
| `doctrine-postgresql` | Entities, migrations that are reviewed and can roll back, indexes, no N+1 queries, transactions | superpowers-symfony `doctrine-*` skills (MIT), adapted to PostgreSQL |
| `symfony-voters` | The three permission checks from the spec as voters, each with a full role and action test matrix | superpowers-symfony `symfony-voters` (MIT) |
| `api-endpoints` | Request objects with validation, the error format above, pagination and filters, NelmioApiDocBundle attributes so every endpoint appears in openapi.yaml | Ours |
| `as400-integration` | Credits and no-charge orders through SQS and Messenger: outbox, idempotency keys, retries, failure queue; the middleware API faked in tests | superpowers-symfony `symfony-messenger` and `messenger-retry-failures` (MIT) |
| `data-migration` | Scripts from the current database to PostgreSQL, each with reconciliation tests: row counts, totals and sample checksums per table | Ours |

### Review skills

| Skill | What it checks | Starts from |
| --- | --- | --- |
| `specification-review` | A tech spec before work starts: contradictions, missing acceptance criteria, rules with no test | Ours |
| `api-breaking-change-review` | oasdiff's report on a contract change: who breaks, whether the previous web release still works, the migration path | Ours |
| `database-migration-review` | Each migration: expand-and-contract order, locks on large tables, backfill, rollback | Ours |
| `access-control-testing` | Writes and extends the isolation tests between customers and roles for each new endpoint | Ours |
| `dependency-management` | A new library: licence (no paid or copyleft-only terms), maintenance, size, overlap with what we have | Ours |
| `accessibility-review` | Customer screens: labels, keyboard path, focus, contrast, error messages, against WCAG 2.1 AA | Ours |
| `performance-review` | N+1 queries, missing indexes, slow queries, needless re-renders, large bundles | Ours |

- **Third-party skills** are copied, not installed as plugins, so nothing runs that we have not read; superpowers-symfony, for example, ships a start-up hook we leave out. No skill fetches content at run time.
- **Reviews.** `/code-review` and `/security-review` on every pull request, then a human reviewer; the reviewer owns the merge.

## Setup in week 1

The setup takes the whole first week and must be done by Friday, Dec 11, so Sign-in and registration start on Monday, Dec 14 as the timeline plans. Days 1 to 3 build what Sign-in needs; days 4 and 5 finish the safety net and leave room for overrun. Anything Sign-in does not need moves to sprint 1.

1. **Day 1 · Repository.** The monorepo with `apps/web` (Vite, React, TypeScript strict, Tailwind, shadcn/ui) and `apps/api` (Symfony 7.4, PHP 8.5 on PHP-FPM, PostgreSQL, sessions in PostgreSQL); `contracts/openapi.yaml` with the API conventions; `docs/` with the specs and wireframes moved in; AGENTS.md and the first ADRs; ESLint, dependency-cruiser, PHPStan, deptrac, Prettier, husky, commitlint; CI with install, lint, type-check and scans.
2. **Day 2 · Contract and session.** Spectral and both oasdiff checks in CI; Orval wired to the first endpoints (`/api/v1/me`, `/api/v1/auth/csrf-token`, sign-in start, `/api/v1/auth/login`, `/api/v1/auth/code`, `/api/v1/auth/logout`); the HTTP client with cookies, CSRF (stateless before sign-in), abort and the retry policy; sign-out in its five steps; permission hooks and route guards; app shell with header and navigation.
3. **Day 3 · Tests.** Vitest, PHPUnit with Foundry, Playwright and axe; Docker Compose; seed data with several customers; the first isolation tests; one sample feature (the sign-in email screen) built test first with the `feature-development` skill to prove the pattern.
4. **Day 4 · Delivery.** Images with Trivy, CircleCI deploy to dev through OIDC, Schemathesis against the running API, JSON logs with request ids in CloudWatch, the client error endpoint with its allowlist and CloudWatch alarms.
5. **Day 5 · Skills, rules and buffer.** Phase 1 skills with their first agent evals; the GitHub rules and CODEOWNERS; remaining ADRs, the employee OIDC library among them; time for whatever slipped.

In sprint 1, without blocking Sign-in: phase 2 skills, the nightly and weekly jobs (full end-to-end, Infection, Stryker, Locust), SBOMs with Syft, the worker with its scheduled jobs and locks, blue/green deploys with the previous release's files in the image, and the new-version notice.

Done when:

- [ ] `docker compose up` runs the app and the API on one origin
- [ ] Signing in as a seeded customer and a seeded employee shows a different menu for each
- [ ] Signing out as one customer and in as another shows nothing of the first
- [ ] A session survives when the request lands on a second API container
- [ ] CI is green on a pull request, including Playwright and axe
- [ ] A breaking contract change, an import between two features, a `localStorage` call and an edited generated file each fail CI
- [ ] A test error reaches CloudWatch through the API with no personal data in it

## Open points

Decided as of Dec 10, 2026: one private GitHub repository for the app, the API and the contract; the contract is written first; the API is plain Symfony controllers documented by Nelmio; sessions are stored in PostgreSQL; the customer pages meet WCAG 2.1 AA; Excel export is built by the API, so large exports and column rules stay on the server. The API runs on PHP-FPM; only employees, in every role, sign in through Okta, and customers sign in with a username and password, plus an e-mailed code if they turn 2-step on, all checked by our API; there is one site, warranty.researchproducts.com, with no brands and one e-mail sender at researchproducts.com (all agreed with the client); credits and orders go through an outbox, SQS and the Madison middleware; session lengths follow Q-69 until AprilAire answers it; every path sits under /api/v1, the Okta callback included. Hosting is settled by the Web Warranty 2.0 Security Architecture.

These questions are still open; the plan above uses the default in the second column until each is answered.

| Question | Default in this plan | Who decides |
| --- | --- | --- |
| Who creates the AWS account and its infrastructure code, and who holds admin access? | AprilAire IT owns the account; we write the infrastructure code and they review it | AprilAire IT, Madison Air security |
| Which GitHub plan does the company have? Branch rules on a private repository need GitHub Team or higher | GitHub Team, if the company is on Free: the only paid item this plan needs | AprilAire IT |
| How do database migrations run in each environment, and which database roles do the API, the worker and the migrations use? | Until decided, a one-off ECS task runs the migrations before each deploy with the API's role; the audit table becomes append-only once the roles exist | Us, with AprilAire IT, before the first deploy to test |
| Which CAPTCHA provider protects registration, password reset and repeated failed sign-ins? | A free one, such as Cloudflare Turnstile or hCaptcha's free plan, behind its own interface | AprilAire IT |
| How and when does the WW 1.0 data move across: order of loads, rehearsals, cut-over day? Each module spec gives its own mapping (Sign-in D17 with M2/M3 for passwords, Reference Data with Q-48, Q-50 for claim statuses, Credits, Returns); none plans the run itself | Scripts in the repository, run again and again on anonymised copies, each with reconciliation tests (the data-migration skill). If M3 is chosen, each WW 1.0 password hash is checked once and re-hashed as Argon2id at the first sign-in | AprilAire IT and us |
| How much data may be lost, and how fast must the service return after a failure? | At most 5 minutes of data (RDS point-in-time recovery) and back within 4 hours; a restore rehearsed every quarter | AprilAire IT |
| May an AI agent read the production logs? What it reads is sent to the model provider | Test environment only; production after approval, and then only the app, API and worker log groups, read-only | AprilAire IT, Madison Air security |
