---
name: api-contract-first
description: Changes contracts/openapi.yaml before any code, regenerates the web app's client, catches breaking changes and proves the API matches. Use whenever an endpoint, a request or response field, an error code, a query parameter or a status code is added, changed or removed, when the web app needs data the API does not give yet, or when Spectral, oasdiff, Orval or Schemathesis fails.
---

# The contract comes first

`contracts/openapi.yaml` is the single source of truth. Symfony implements it, the web app is generated from it, and CI fails when either drifts. So the contract changes first, in the same pull request as the code.

## Steps

1. Start from the "Endpoints" section of the module's spec.
2. Edit `contracts/openapi.yaml`. If the endpoint needs a new permission, edit `contracts/permissions.yaml` too.
3. Lint it with Spectral. Run `oasdiff breaking` against `main` and against the contract in production (the last release tag).
4. Run `npm run api:generate` in `apps/web` and commit what it writes. Never edit `src/api/generated` by hand: the next run would undo it.
5. Write the endpoint's failing functional test, then the endpoint, with its NelmioApiDocBundle attributes. Set `operationId` in them: Nelmio's own default is another name.
6. Compare Nelmio's export with the contract (`oasdiff diff`: any difference fails), then run Schemathesis against the running API. When they differ, decide which one is wrong; do not copy the export over the contract.

Use the scripts in `package.json`, `composer.json` and `.circleci/`. If one does not exist yet, say so; do not skip the check in silence.

## Conventions

| Topic | Rule |
| --- | --- |
| Version | OpenAPI 3.0.3, so `nullable: true`, not `type: [string, "null"]` |
| Paths | Written in full, `/api/v1/...`, as Nelmio exports them |
| `operationId` | Verb and noun in camelCase (`listClaims`, `getClaim`, `submitClaim`). Unique and never renamed: it becomes the hook's name, `useListClaims` |
| Tags, schemas | Tags are module names; schema names are PascalCase |
| Lists | `page` and `pageSize` in; `items`, `page`, `pageSize`, `total` out; `pageSize` has a maximum |
| Filters, sorting | One named query parameter per field; `sort=field` or `sort=-field`, from a listed set of fields |
| Dates | Timestamps in UTC (`date-time`); business dates as `YYYY-MM-DD` (`date`), counted in America/Chicago |
| Money | A decimal string plus a currency code, never a number |
| Request bodies | `additionalProperties: false`; `maxLength` on every string and `maxItems` on every array |
| Files | Multipart, with the accepted types and the size limit stated |

A module spec may ask for something else. Claim lookup does: it searches by `POST` and pages by key, so that filters stay out of the address (LD10, LD20). Ask before you write such an exception into the contract.

## Errors

Every error is RFC 9457 problem details with `code` and `requestId`, plus `violations` on a 422. List every answer an operation can give, because Schemathesis fails on one the contract does not name.

| Answer | When |
| --- | --- |
| 400 | the request cannot be read |
| 401 | no session |
| 403 | the user may not do this |
| 404 | no such record, or not one of the user's: the same answer for both |
| 409 | a business rule, named by the `code` (`SERIAL_ALREADY_AUTHORIZED`), or a request with the same idempotency key still running |
| 412, 428 | `If-Match` is stale, or missing |
| 422 | a field is not valid, or `IDEMPOTENCY_KEY_REUSED` |
| 429 | too many tries, with `Retry-After` |

## Two patterns to keep

- **Records people edit.** The read returns an `ETag`; the write requires `If-Match`.
- **Claim submit, RMA, credits and orders.** The write requires an `Idempotency-Key`. Same key and same payload: the first result again. Same key, another payload: 422. First one still running: 409. Keys belong to one user and last 30 days.

```yaml
/api/v1/claims/{claimId}:
  get:
    operationId: getClaim
    tags: [claims]
    summary: One claim with its lines
    parameters:
      - $ref: '#/components/parameters/ClaimId'
    responses:
      '200':
        description: The claim
        headers:
          ETag:
            $ref: '#/components/headers/ETag'
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/Claim'
      '401':
        $ref: '#/components/responses/Unauthorized'
      '403':
        $ref: '#/components/responses/Forbidden'
      '404':
        $ref: '#/components/responses/NotFound'
```

## Breaking changes

After a deploy some browsers still run the previous release, so the API serves both. A change breaks the older app when it:

- removes or renames a path, an operation, a parameter or a field;
- makes an optional request field required, or a required response field optional;
- narrows what a request accepts: a smaller limit, a removed value, another type;
- adds a value to a list of values in a response, which the older app cannot show.

Do it in two releases: add the new form beside the old one now, remove the old one after the next release is out. If that cannot work, it needs `/api/v2`. Never approve a breaking change yourself: put it at the top of the pull request and ask.
