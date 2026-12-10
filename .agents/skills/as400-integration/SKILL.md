---
name: as400-integration
description: Sending credits and no-charge orders to AS400 through the outbox, SQS, Messenger and the Madison middleware - idempotency, retries, failure handling, tests with a fake. Use when changing anything in the outbox, the worker, SQS messages or the middleware client.
license: MIT
---

# AS400 integration

The Credits and Orders spec in `docs/specs/` is the source. A mistake here pays a customer twice or not at all.

## The path

1. The API writes the outbox row in the same transaction as the credit or order.
2. The relay in the worker sends pending rows to SQS and marks them sent.
3. The worker takes the message and calls the middleware over mTLS, with a KMS-signed token valid 5 minutes.
4. The middleware inserts into WarrantyAS400 under a unique constraint on `order_key`. A duplicate counts as success.
5. Every 15 minutes the worker asks the middleware for results after the last `change_seq` and updates the claims.

## Rules

- Never call the middleware from a user's request, and never send to SQS from the API: only the outbox row.
- The message carries the outbox row's id and its `order_key` (claim number, line, kind and sequence), never an entity.
- SQS may deliver twice. The handler records the keys it has processed, under a unique constraint, and returns quietly on a repeat.
- `order_key` is fixed when the row is written. Never build it from a time, an attempt number or anything that changes between tries.
- The outbox row holds the retry schedule (attempt count and next try time): after 1, 5 and 30 minutes, then 2 and 12 hours. Messenger's `retry_strategy` cannot hold it, because SQS delays stop at 15 minutes.
- After the last try the row is marked failed, an alarm fires, and the exceptions list shows it.
- A timeout means "unknown", not "failed": try again with the same `order_key`.
- A request the middleware rejects as invalid is not retried: throw `UnrecoverableMessageHandlingException`.
- Logs carry the `order_key` and the request id, never the token or the payload.

## Tests

The middleware sits behind an interface with a fake. Named tests:

- the same SQS message processed twice gives one order;
- a timeout after the middleware accepted, then a retry, gives one order;
- the middleware unreachable through every try: row failed, alarm, exceptions list;
- the transaction rolls back: no outbox row;
- two workers during a deploy: the relay and the results job each run once.

## Where the references do not apply

`references/` holds the original guides. Skip in them:

- Redis and AMQP transports: ours are SQS for AS400 and PostgreSQL for internal jobs;
- several buses: one is enough. The example that routes messages to a bus is also wrong, since routing names transports;
- the idempotency key built from `updatedAt`: see `order_key` above;
- anything marked Symfony 8.1, `forceRetry` included: we run 7.4 LTS.

## References

- `references/messenger.md`: messages, handlers, transports, the worker
- `references/retry-failures.md`: exception types, the failure queue and its commands
