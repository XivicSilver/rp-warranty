---
name: security-checklist
description: The security check of a change before its pull request - access and isolation, input, output, browser storage, logs, files, money, dependencies. Use before opening or updating any pull request, after adding an endpoint, form, upload, export, query, log line or dependency, and whenever someone asks whether a change is safe. Checks one change; a full audit is security-audit.
---

# Security checklist

Madison Air audits the result against OWASP ASVS level 2, so each answer needs evidence. Go through the diff (`git diff main...HEAD`), not your memory of it. Answer every line that applies with the test or the file that proves it. "Looks fine" is not an answer.

## Access

- [ ] Every new `/api/v1` route has a permission check, and the test that lists routes without one is green.
- [ ] Every query for customer data filters by the user's customer numbers, taken from the session.
- [ ] The isolation tests exist for this endpoint, per access group:
  - customer A cannot read or change customer B's claim, authorization, RMA or order;
  - a changed id reaches nothing outside the scope, in the path, the body or a filter;
  - an export or a count holds nothing from outside;
  - a disabled account's open session stops working.
- [ ] 403 for an action not allowed, 404 for a record that is not theirs. The message does not say it exists.
- [ ] Nothing the API should work out is taken from the request: price, status, claim type, customer number, role.
- [ ] Fields a group may not see are left out by the API, in lists, details and exports alike.

## Input

- [ ] Every body goes through a DTO with constraints; unknown fields refused; sizes limited.
- [ ] Every SQL value is bound. A sort field comes from a fixed list, since a column name cannot be bound.
- [ ] No user value builds a file path, a URL the server calls, a redirect or an e-mail header.
- [ ] Uploads: jpg, png, heic and pdf (unless the spec says otherwise), 10 MB, 10 per authorization; type read from the content; stored privately; served only after the malware scan, through a permission check.
- [ ] Public endpoints (sign-in, registration, reset, client errors) and exports have a rate limit.

## Output

- [ ] No `dangerouslySetInnerHTML`, `innerHTML`, `eval` or inline script. The Content Security Policy is not loosened.
- [ ] `Cache-Control: no-store` on answers with personal or claim data; the security headers are still there.
- [ ] Errors are problem details, with no stack trace, SQL or server name.
- [ ] Text typed by users goes to Excel as a text cell, so a value that starts with `=` is never a formula.
- [ ] Links in e-mails use the configured address, never the `Host` header.

## Sign-in and sessions

- [ ] If the change touches any of it: the tests in `authentication` pass.
- [ ] Every write carries the CSRF token; no `GET` changes data.

## The browser

- [ ] No `localStorage` or `sessionStorage` outside `lib/preferences`; never a token or personal data in either.
- [ ] No personal data in the address.
- [ ] Only `VITE_PUBLIC_*` variables, none of them secret. No source maps in the image.

## Logs and audit

- [ ] Every change of data, override, export and import writes an audit row in the same transaction.
- [ ] No passwords, codes, tokens, links, request or response bodies, query strings, names, e-mails, phones or addresses in a log line. Secret parameters carry `#[\SensitiveParameter]`.

## Money and AS400

- [ ] Claim submit, RMA, credits and orders use the idempotency key, with a test for two requests at once and for a retry after a timeout.
- [ ] "Only one may exist" is a unique constraint, or a lock taken before the check. Never a check and then an insert.

## Dependencies and configuration

- [ ] A new package is needed, maintained, and has a free licence; the lockfile is committed; npm audit and OSV are clean.
- [ ] No secret in the diff, the tests or the history (gitleaks).
- [ ] No gate, threshold, security header or permission was loosened to get a green run.

## Report

Put this in the pull request. List only what applies; a problem you could not fix goes first.

| Check | Result | Evidence |
| --- | --- | --- |
| Isolation: customer B's authorization | Pass | `AuthorizationIsolationTest::otherCustomerGets404` |
| Rate limit on export | **Problem** | no limiter on `exportClaims`; not fixed because ... |

If you find a hole that is already on `main`, tell a person before writing it in a pull request or an issue.
