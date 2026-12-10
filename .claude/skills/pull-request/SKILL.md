---
name: pull-request
description: Gets a change ready for review - runs every gate locally, reviews the diff against the spec and the rules, and writes the pull request description with the test evidence. Use when a feature or fix seems finished, when asked to check, review or wrap up your own work, before opening or updating a pull request, and when CI fails on one. Runs before Claude Code's built-in /code-review and /security-review.
---

# Preparing a pull request

A person owns the merge, and reads your description before the code. The aim is that they can trust it: everything you claim was run, and everything you are unsure of is said.

## 1. Run the gates

Use the scripts in `package.json`, `composer.json` and `.circleci/`. Run what the change touches, and both apps if the contract changed. If a gate does not exist yet or cannot run on this machine, write that down; a gate that did not run is not a pass.

| | API | Web app |
| --- | --- | --- |
| Static | PHPStan at the highest level, deptrac | ESLint, TypeScript, dependency-cruiser, Knip |
| Tests | PHPUnit; 85% of lines, 100% for voters and security | Vitest; 80% of lines, 100% for `api/client` and `lib/permissions` |
| Mutation | Infection on changed `Domain`, `Application` and `Security` | weekly, not here |
| Contract | Nelmio's export against the contract, Schemathesis | Spectral, `oasdiff breaking`, Orval leaves no diff |
| End to end | | Playwright on the critical paths, with axe |
| Safety | OSV, gitleaks, Trivy | npm audit, OSV, gitleaks |

When one fails, fix the cause. Never weaken a test, a threshold or a rule to get a green run; if a test looks wrong, say why and ask.

## 2. Review your own diff

Read all of `git diff main...HEAD` as if someone else had written it.

- **Against the spec.** Open the section. Is every rule of it in the code, and in a test that names it? Is there anything in the code that the spec does not ask for?
- **Against the rules.** `architecture-review`, then `security-checklist`.
- **The tests.** For each one, what change to the code would make it fail? If you cannot say, it proves nothing.
- **What is missing.** The refused case, the empty list, two users at once, the service that does not answer, the screen while it loads.
- **What should not be there.** Debug output, commented-out code, unrelated changes, a generated file edited by hand, a secret.

Then run the built-in `/code-review` and `/security-review`, and deal with what they find: fix it, or say in the pull request why not. They know code, not our spec, so they do not replace the steps above.

## 3. Write the description

Short, in plain English, for a reviewer who knows the project but not this change. Leave out a section with nothing in it, except "Not run".

```markdown
## What and why
Spec: docs/specs/<module>.md §x.y
<two or three sentences: what a user can now do, or what was wrong>

## Please look at
<a breaking contract change; a migration; sign-in or permission code; any rule or gate touched>
<existing tests changed or deleted, each with the reason>

## Assumptions
<"Proposed" decisions and open questions (Q-xx) this builds on>

## Evidence
| Spec | Test | Failed first | Passes |
| --- | --- | --- | --- |
| §6.2 | rejects a serial number already authorized | yes | yes |

<the security checklist's table>
<a screenshot of each changed screen>

## Not run
<each gate or manual check that was not run, and why>
```

List changed or deleted tests with `git diff --name-status main...HEAD`, including a test edited inside a file that stays.

## 4. Hand it over

Open or update the pull request only when a person asked for it. Work on a branch, never on `main`. Do not approve, merge, dismiss a review or resolve a reviewer's comment for them.

**When CI fails:** read the log of the first failing step, reproduce it locally, fix the cause, and add a test if it was a bug. If the same step passes on a second run with no change, the test is unreliable: say so, do not just re-run until it is green.
