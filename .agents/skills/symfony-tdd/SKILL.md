---
name: symfony-tdd
description: How to test the Symfony API - which test base class, Foundry factories, database rollback, fakes at external boundaries, Messenger handlers and commands. Use when writing or changing any test in apps/api.
license: MIT
---

# Testing the Symfony API

The cycle is in the `test-driven-development` skill: failing test first. This skill says what kind of test.

## Choose the test

| What changes | Base class | Folder |
| --- | --- | --- |
| A business rule, a value object | `TestCase`, no kernel | `tests/Unit` |
| A repository, a service, a Messenger handler, a command | `KernelTestCase`, real container and real PostgreSQL | `tests/Integration` |
| An endpoint | `WebTestCase` | `tests/Functional` |
| Permissions, isolation between customers, sign-in | `WebTestCase` | `tests/Security` |

Use the cheapest one that can fail for the bug you have in mind.

## Rules

- PHPUnit 11 with attributes (`#[Test]`, `#[DataProvider]`, `#[CoversClass]`), never annotations.
- Each endpoint gets a success test plus 401, 403, 404 and 422. A record that belongs to another customer answers 404, the same as one that does not exist.
- Real database, real repositories. Each test rolls back its changes (DAMADoctrineTestBundle). Build the schema with the migrations, so the migrations are tested too.
- Test data comes from Foundry factories in `tests/Factory`, with only the required fields by default.
- Replace only what is outside the system: Okta, SQS and the middleware, S3 and the malware scan, SES, the carrier, CAPTCHA, address validation. Each has an interface and a fake; use the fake, not a mock built in the test.
- Sign in with `loginUser()`. Only the sign-in tests go through `/api/v1/auth/login`.
- Assert on the JSON body and its error code, not only on the status.
- Messenger: call the handler directly for its logic, and use the `in-memory://` transport to check what was sent. Deliver the same message twice: the second must change nothing.
- Voters and security code have 100% line coverage; the rest of the API has at least 85%.

## Where the references do not apply

`references/` holds the original guides. Skip in them:

- forms, DOM selectors and flash messages: this API answers JSON;
- anything marked Symfony 8.0 or 8.1: we run 7.4 LTS, so commands are tested with `CommandTester`;
- `createMock(EntityManagerInterface::class)`: use the real one;
- `doctrine:schema:create`: run the migrations.

## References

- `references/tdd-with-phpunit.md`: base classes, attributes, commands
- `references/functional-tests.md`: the test client, assertions, database rollback
- Foundry: `../doctrine-postgresql/references/fixtures-foundry.md`
