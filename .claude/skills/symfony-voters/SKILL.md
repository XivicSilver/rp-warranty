---
name: symfony-voters
description: Permission checks as Symfony voters, with a full role and action test matrix. Use when adding or changing an endpoint, a permission, a role or any access rule in apps/api.
license: MIT
---

# Permission checks as voters

The permission checks come from the Sign-in spec in `docs/specs/`. The list of roles, actions and scopes is `contracts/permissions.yaml`, and the voters' list is generated from it.

## Rules

- Change `contracts/permissions.yaml` first, then regenerate. Never type a permission name by hand in a voter.
- Every `/api/v1` route has a check (`#[IsGranted]` or `denyAccessUnlessGranted()`), unless it is one of the few public sign-in routes. A test fails on a route without one.
- Two questions, both answered on the server: may this access group do this action, and does this record belong to one of the user's customer numbers?
- Read the permissions from the database on each call, so that a change applies to the next request. Nothing the browser sends decides access.
- Deny by default. Not allowed to do the action: 403. A record outside the user's scope: 404, the same as one that does not exist.
- A voter decides and nothing else: no writes, no HTTP calls.
- With Symfony's default `affirmative` strategy, one voter that grants beats another that denies. So one voter makes the whole decision for a subject, role and scope together.
- Filtering a list is the query's job, not the voter's: see `doctrine-postgresql`.
- Changes here need a CODEOWNERS review.

## Tests

- Every role and action pair: an allowed one answers 2xx, a forbidden one 403 or 404.
- For each endpoint that takes an id: customer A cannot read or change customer B's record.
- A permission taken away between two calls: the second call is refused.
- Voters have 100% line coverage.

## Where the reference does not apply

In `references/voters.md`, do not copy:

- `$vote?->extraData['author_id'] = ...`: PHP does not allow an assignment through `?->`. Vote reasons are for our logs and are never sent in the answer;
- the super-admin shortcut: every role gets its access from `contracts/permissions.yaml`.

## References

- `references/voters.md`: how a voter is built, caching, strategies
