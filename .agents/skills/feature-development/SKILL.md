---
name: feature-development
description: Builds one section of a Warranty 2.0 spec from end to end, in order - acceptance tests, contract, endpoint, screen, end-to-end path. Use for any request to build, add, change, fix or continue a feature, screen, form, grid, endpoint or business rule in this repository, or that names a module or a section (§), even when it mentions only the API or only the screen. Start here; it says which other skills to use and when.
---

# Building a feature

A feature is one section of a spec, delivered in one pull request: contract, API, screen and tests together. If the section is too big for one pull request, propose how to split it before you start.

## 1. Read first

1. `docs/specs/README.md` to find the module, then `docs/specs/<module>.md`: the decisions, and everything about your section (data, flow, endpoints, controls). `<module>-functional.md` says the same in plain language.
2. The images in `docs/wireframes/<module>/`.
3. In `docs/engineering-plan.md`: the API conventions and the security baseline.
4. The code that is already there. Follow its patterns.

The parts of a spec about WW 1.0 ("What it does today, and what is wrong with it") list faults. They are not requirements.

**When two sources disagree**

| About | Follow |
| --- | --- |
| What the product does: rules, statuses, who may do what | the module spec |
| How it is built: API conventions, sessions, folders, hosting | the engineering plan |
| How a screen looks | the wireframe, unless the spec says otherwise |

Two differences are already settled by this table: a path the spec writes as `/api/...` is `/api/v1/...`, and a stale version answers 412, not 409. Any other contradiction: ask.

**When the spec is not final.** In the decisions tables, "Spec", "AprilAire", "Decided" and "Given" are settled. "Proposed" is our own idea: build it and say so in the pull request. If the section depends on an open question (Q-xx), look it up in `docs/specs/open-questions.md`. Build to "How we apply it" if the question has one, otherwise to "Our assumption", and name the question in the pull request. Stop and ask when there is no assumption, or when a wrong guess would be hard to undo: the data model, money, or what a user may see.

A change of behaviour starts in the spec, in the same pull request as the code.

## 2. List the acceptance tests

Before any code, write the list of tests and show it. Every rule of the section becomes at least one test whose name cites the section: `§6.2 rejects a serial number already authorized`. For each rule, think of:

- it holds, it is broken, and the exact limit;
- a user who may not do it, and another customer's record;
- two people, or two clicks, at the same moment;
- an outside service that does not answer.

## 3. Build in this order

Each step is test first (`test-driven-development`) and ends green.

| Step | Skills |
| --- | --- |
| Contract | `api-contract-first` |
| API | `symfony-architecture`, `symfony-tdd`, `symfony-voters`; `doctrine-postgresql` for the schema and queries; `as400-integration` for credits and orders |
| Screen | `react-architecture`, `react-best-practices` |
| End to end | Playwright against the real API, if the section is on a critical path: sign-in, authorization, submit claim, RMA, credit |
| Checks | `architecture-review`, `security-checklist`, then `pull-request` |

Anything about sign-in, sessions or permissions also needs `authentication`.

## Forms

- React Hook Form with Zod. Take field rules from the generated schemas; keep rules that only the form has (confirm the e-mail, a field shown only sometimes) in the feature's `schemas/`.
- The browser's checks are a convenience: the API repeats every one. What the spec says the API computes (claim type, return required, status) is shown, never sent.
- **422:** put each `violations` entry on its field and move the focus to the first. One that matches no field goes above the form. Nothing the user typed is lost.
- **412:** load the latest version next to the user's unsaved changes, so they can apply them again. Never overwrite either.
- **Unsaved changes:** warn before leaving the page or closing the tab. Do not keep drafts in browser storage.
- **Submit:** disable the button while it runs. On claim submit, RMA, credits and orders, create one `Idempotency-Key` when the user reaches the submit step and reuse it for every retry.
- **Sensitive actions** (see `authentication`) may ask the user to sign in again. Employees leave the page to do it, so ask before they fill in the form, not after.

## Grids

- AG Grid Community only; never import `ag-grid-enterprise`. The server-side row model, the set filter, row grouping and Excel export are Enterprise features.
- The API filters, sorts and pages. The grid shows the page it got, with its own sorting and filtering off.
- Filters, sort and page live in the route's search params, so that Back and a shared link work. Personal data never goes in the address.
- The API leaves out the columns a user may not see. Hiding a column in the browser protects nothing.
- The API builds the export, with the same filters, scope and columns as the list.

## What the screen does with each answer

`src/api/client` handles most of them once, for every screen. A feature handles only 404, 409, 412 and 422.

| Answer | The user sees |
| --- | --- |
| 400, 428 | "Something went wrong" with the request id. Both are our bugs, and are reported |
| 401 | sign-in, then the same page again |
| 403 | "You don't have access to this" |
| 404 | "Claim not found", the same for a record that is not theirs |
| 409 | the message of the rule, chosen by the error's `code` |
| 412, 422 | see Forms |
| 429 | how long to wait |
| 5xx, network | a Retry button |

Only reads are retried automatically: up to twice with back-off on 5xx, and after `Retry-After` on 429. A write never is, because the first try may have succeeded.

## Done when

- [ ] Every acceptance test passes, including the critical end-to-end path against the real API.
- [ ] The contract and the generated client are updated.
- [ ] Each new endpoint has its permission tests and its isolation tests.
- [ ] Each new screen has its loading, empty, error, 403 and 404 states.
- [ ] Customer screens pass axe. The manual keyboard and screen-reader check is a person's job: say that it is still to do.
- [ ] Log lines and audit rows follow the plan's "Logs, audit and alarms".
- [ ] An ADR or a runbook is written if the change needs one.
- [ ] CI is green and a person has approved the pull request.
