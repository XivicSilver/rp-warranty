---
title: Dynamic Imports for Heavy Components
impact: CRITICAL
impactDescription: directly affects TTI and LCP
tags: bundle, dynamic-import, code-splitting, react-lazy
---

## Dynamic Imports for Heavy Components

Use `React.lazy` inside a `Suspense` boundary for a large component that the first render does not need, such as AG Grid. TanStack Router already splits the code of each route.

**Incorrect (the grid is part of the page's chunk):**

```tsx
import { ClaimGrid } from './claim-grid'

function LookupPanel({ rows }: { rows: ClaimRow[] }) {
  return <ClaimGrid rows={rows} />
}
```

**Correct (the grid loads on demand):**

```tsx
import { lazy, Suspense } from 'react'

const ClaimGrid = lazy(() =>
  import('./claim-grid').then(m => ({ default: m.ClaimGrid }))
)

function LookupPanel({ rows }: { rows: ClaimRow[] }) {
  return (
    <Suspense fallback={<Skeleton />}>
      <ClaimGrid rows={rows} />
    </Suspense>
  )
}
```
