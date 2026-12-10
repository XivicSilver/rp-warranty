---
name: doctrine-postgresql
description: Doctrine ORM 3 on PostgreSQL 18 - entities and relations, reviewed migrations that can roll back, indexes, N+1 queries, transactions and locking, large data sets. Use when changing an entity, a repository, a query or a migration in apps/api.
license: MIT
---

# Doctrine on PostgreSQL

## Rules

**Layers.** Entities live in `Domain`, repositories in `Infrastructure/Persistence`. A controller never sees the EntityManager; the application layer opens the transaction and flushes once.

**Migrations.**
- Every schema change is a migration, generated with `doctrine:migrations:diff`, read line by line, with a `down()` that works. Never `doctrine:schema:update --force`.
- Never edit a migration that has run anywhere but your machine.
- During a deploy the old and the new version run together, so expand first and contract in a later release: add the column, backfill, switch the code, then drop.
- Adding an index to a large table: `CREATE INDEX CONCURRENTLY`, in a migration of its own whose `isTransactional()` returns false.
- On a large table, add a constraint as `NOT VALID`, then validate it in a second step.

**Types.** Times as `datetimetz_immutable` (`timestamptz`), money as `decimal` (`numeric`), never float. Use `jsonb` only for data no query filters on.

**Concurrency.**
- Records people edit carry `#[ORM\Version]`; it is the value behind `If-Match`, and a mismatch answers 412.
- "Only one of these may exist" is a unique constraint, never a check followed by an insert.
- After a failed flush PostgreSQL has aborted the transaction and Doctrine has closed the EntityManager. Let the request end with an error; do not retry the flush.
- No HTTP call, e-mail or SQS message inside a transaction: dispatch a Messenger message on the PostgreSQL transport, or write an outbox row for AS400.

**Queries.**
- Lazy by default, never `fetch: 'EAGER'`. Fetch-join what the use case reads.
- Fetch-join at most one collection per query, because two multiply the rows; page such a query with Doctrine's `Paginator`.
- Lists read into DTOs with `SELECT NEW`.
- Every query for customer data filters by the user's customer numbers, taken from the session and never from the request.
- A new filter or sort column needs an index; check with `EXPLAIN (ANALYZE, BUFFERS)` on realistic data.
- Parameters are always bound.

**Bulk work.** Bulk DQL and DBAL skip Doctrine's listeners and the version column, so write the audit rows yourself.

## Where the references are wrong or do not apply

`references/` holds the original guides. Known problems:

- `transactions.md`: `$em->clear(User::class)` does not exist in ORM 3, and `clear()` does not reopen a closed EntityManager. The "Connection Lost" example does not work on DBAL 4 and could run a write twice: do not copy it.
- `fetch-modes.md`: `findAllWithRelations()` joins two collections in one query; see the rule above.
- `relations.md`: the part on several entity managers does not apply; we have one.
- `batch-processing.md`: `BATCH_SIZE` as a top-level `const` with `self::` is not valid PHP; make it a class constant. Calling `clear()` inside the loop without a `flush()` drops changes.

## References

- `references/migrations.md`, `references/relations.md`, `references/fetch-modes.md`, `references/transactions.md`
- `references/events.md`: listeners and callbacks
- `references/batch-processing.md`: large imports and exports
- `references/fixtures-foundry.md`: test data
