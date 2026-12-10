---
name: react-architecture
description: Where code goes in the web app - feature folders and their import rules, thin route files and loaders, where each kind of state lives, the one HTTP client. Use whenever you create, move or change a file in apps/web, add a screen, route, component or hook, decide where state belongs, or two features need the same thing.
---

# How the web app is organised

One folder per module of the spec. A feature can be changed, tested or removed without touching another, and ESLint and dependency-cruiser fail the build when that stops being true.

## Where code goes

| You are writing | It goes in |
| --- | --- |
| A URL, its guard and its loader | `src/app/routes/` |
| A page that shows several modules | `src/app/routes/`, from the features' public components |
| A screen, a form or a hook of one module | `src/features/<module>/` |
| A button, dialog or table with no business meaning | `src/components/ui/` |
| The shell, header or navigation | `src/components/layout/` |
| Session, sign-out, permissions, error reporting | `src/lib/`, only what its README lists |
| An HTTP call | nowhere: use a hook from `src/api/generated/` |
| A setting | `src/config/` |
| A test helper, a factory or an MSW override | `src/testing/` |

Features: `auth`, `home`, `accounts`, `authorizations`, `claims`, `returns`, `orders`, `lookup`, `reference-data`, `timeline`. A new one needs a person's yes. Inside a feature: `api/` (wrappers over generated hooks), `components/`, `schemas/` (rules only the form has), `__tests__/` and `index.ts`.

## Import rules

| From | May import |
| --- | --- |
| `app` | features, through their `index.ts`, and everything below |
| `features/x` | its own files, `components`, `lib`, `api`, `config` |
| `components`, `lib`, `api` | never a feature; `components/ui` never the API either |

No circular imports. File and folder names are kebab-case, except where the router decides (`$claimId.tsx`, `__root.tsx`). `index.ts` lists named exports, and only what other folders use.

**When two features need the same thing:**

- the same data: both call the same generated hook; TanStack Query fetches it once;
- the same piece of screen: move it to `components/` if it has no business meaning, otherwise compose the features in the route;
- one changes what the other shows: invalidate the generated query key from `src/api/generated`. No import is needed.

## Routes stay thin

A route file holds the URL, the search params, the access check, the loader and the components. Nothing else, so that changing the router would touch only `src/app/routes`.

```tsx
// src/app/routes/claims/$claimId.tsx
export const Route = createFileRoute('/claims/$claimId')({
  validateSearch: claimSearchSchema,
  beforeLoad: ({ context }) => requirePermission(context, Permission.ClaimLookup),
  loader: ({ context, params }) =>
    context.queryClient.ensureQueryData(getGetClaimQueryOptions(params.claimId)),
  component: ClaimPage,
});

function ClaimPage() {
  const { claimId } = Route.useParams();
  return (
    <>
      <ClaimDetails claimId={claimId} />
      <ClaimReturns claimId={claimId} />
      <ClaimTimeline claimId={claimId} />
    </>
  );
}
```

Each component calls the generated hook itself and gets the data the loader put in the cache. Permission names come from the types generated from `contracts/permissions.yaml`.

## Where state lives

| State | Where |
| --- | --- |
| Anything the API gave us | TanStack Query, and nowhere else: no copy in Zustand or `useState` |
| Filters, page, sorting, the open tab | the URL, as search params checked with Zod |
| A form being filled in | React Hook Form |
| The signed-in user and permissions | the `/api/v1/me` query |
| Interface preferences | Zustand; `lib/preferences` if they must survive a reload |
| Anything one component needs | `useState` |

If it can be computed from something above, compute it while rendering.

## Rules

- **Data.** One HTTP client, `src/api/client/http-client.ts`, under every generated hook: it adds the cookie, the CSRF header and the request id. No `fetch` or `axios` anywhere else, or the call has none of them.
- **Access.** Hiding a button with `<Can>` or `usePermission` is a convenience. The API decides.
- **Business dates.** `YYYY-MM-DD` is a day, not a moment: `new Date('2026-12-10')` shows Dec 9 in the United States. Use `parseISO` from date-fns, and only to display. The API computes deadlines and business days.
- **Money** arrives as a decimal string: format it, never calculate with it.
- **No `any`, `@ts-ignore` or ESLint disable** without the reason on the same line, and never only to pass CI.
- **Screens for customers** meet WCAG 2.1 AA: every field has a label, everything works from the keyboard, focus is visible, an error is linked to its field.

## Tests

Vitest, Testing Library and MSW, test first. Find elements the way a user does, by role and label. Cover the loading, empty, error, 403 and 404 states. Coverage: 80% of lines in `features/` and `lib/`; 100% in `api/client` and `lib/permissions`.

A check fails and you do not see why: `architecture-review`.
