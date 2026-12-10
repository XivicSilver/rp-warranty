---
name: symfony-architecture
description: Where code goes in the Symfony API and worker - thin controllers, use cases, domain rules, infrastructure behind interfaces, and the transaction, audit, error and logging patterns. Use whenever you create, move or change a PHP class in apps/api, add an endpoint, a business rule, a Messenger handler, a scheduled job or a call to an outside service.
---

# How the API is organised

Business rules must be readable and testable without HTTP, the database or AS400. So they sit in the middle, and everything else depends on them. These are plain layers, not full domain-driven design: no command or query bus, no abstraction without a second use.

## Layers

| Layer | Holds | May use |
| --- | --- | --- |
| `Controller/Api/V1` | read the request, check access, call one use case, return the answer | `Application`, `Dto`, `Security` |
| `Application/<Module>` | one class per use case; the transaction; interfaces for what it needs from outside | `Domain` |
| `Domain` | entities, value objects, business rules, business errors | nothing |
| `Infrastructure` | implements those interfaces: Doctrine, S3, SES, Okta, SQS, the carrier | `Application`, `Domain` |
| `Dto` | request and response objects that mirror the contract | the view objects of `Application` |
| `MessageHandler`, `Scheduler` | thin, like controllers: they call one use case | `Application`, `Message` |

deptrac checks it. One exception: entities carry Doctrine's mapping attributes and `Collection`, and nothing else from Doctrine.

Put code by asking what would make it change:

- AprilAire changes a rule: `Domain`
- the steps of an operation change: `Application`
- the contract changes: `Dto`, `Controller`
- a supplier changes: `Infrastructure`

## One request, from end to end

```php
// Controller/Api/V1/AuthorizationController.php
#[Route('/api/v1/authorizations/{id}/restore', methods: ['POST'])]
#[IsGranted(Permission::AUTHORIZATION_RESTORE, subject: 'id')]   // generated from contracts/permissions.yaml
public function restore(string $id, #[CurrentUser] SignedInUser $user, RestoreAuthorization $restore): JsonResponse
{
    return $this->json(AuthorizationResponse::from($restore->handle($id, $user->id())));
}

// Application/Authorizations/RestoreAuthorization.php
public function handle(string $id, string $userId): AuthorizationView
{
    return $this->transaction->run(function () use ($id, $userId): AuthorizationView {
        $authorization = $this->authorizations->lock($id);            // an interface; SELECT ... FOR UPDATE behind it
        $authorization->restore($this->clock->now());                 // the rule (§6.8.2) is in Domain
        $this->audit->record($userId, 'authorization.restored', $id);

        return AuthorizationView::of($authorization);
    });
}
```

The names are examples: follow the code that exists. `restore()` throws `AuthorizationNotRestorable` when the rule says no, and nobody catches it here: one listener turns it into a 409.

## Rules

**Controllers.** No `if` about the business, no EntityManager, no `try/catch`. Never fill an entity straight from a request: a user could set a field you did not mean to open.

**Requests.**
- `#[MapRequestPayload]` with constraints on the DTO. Unknown fields are refused (`allow_extra_attributes: false`); a test proves the answer is a 422, not a 500.
- `#[MapQueryString]` answers 404 to a bad parameter by default: set `validationFailedStatusCode: 422`.

**Errors.** The domain throws an exception that carries the contract's `code`; one listener builds every problem-details answer. An exception's text or stack trace never reaches the user.

**Transactions.** The use case opens it and flushes once. The audit row is written in it, so there is no change without its record. Nothing slow or outside happens in it:
- an e-mail or a background job is a Messenger message on the PostgreSQL transport: a row saved with the change, or not at all;
- a credit or an order is an outbox row: see `as400-integration`.

**Numbers and dates.** Take the time from an injected clock, never `new \DateTime()`, so that deadlines can be tested. "Today" is the date in America/Chicago. Money is a decimal, never a float.

**Status changes.** A claim line's status changes in one place only: the `transition()` function of the Claim Processing spec (D2). Never set a status directly.

**Never trust the browser** for something the spec says the API works out: claim type, return required, status, or whose record it is.

**Lists.** The use case calls a query interface, with the user's customer numbers as an explicit argument. Its implementation reads into view objects, not entities.

**Outside services** (Okta, SQS and the middleware, S3, SES, the carrier, CAPTCHA, address validation): an interface, a real adapter and a fake. Each call has a timeout.

**Handlers and jobs.** The same message can come twice, so a handler changes nothing the second time. A message carries ids, not entities. A scheduled job takes a PostgreSQL lock first, because two workers overlap during a deploy; a nightly job is keyed by its business date.

**Logs.**
- INFO is a normal event worth counting, WARNING something handled, ERROR something a person must look at, CRITICAL the service cannot work. DEBUG is written only when the request fails.
- Use the user's id, never the e-mail. No passwords, codes, tokens, request or response bodies, query strings, or customer contact details.
- Mark a parameter that carries a secret `#[\SensitiveParameter]`.

## Related skills

`symfony-tdd` for the tests, `doctrine-postgresql` for entities, migrations and queries, `symfony-voters` for access checks. A deptrac failure you do not understand: `architecture-review`.
