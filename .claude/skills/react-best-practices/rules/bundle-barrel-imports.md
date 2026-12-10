---
title: Avoid Barrel File Imports
impact: HIGH
impactDescription: slow dev start and builds, code from modules the page does not use
tags: bundle, imports, tree-shaking, barrel-files, performance
---

## Avoid Barrel File Imports

A **barrel file** is an entry point that re-exports other modules (an `index.ts` full of `export * from './module'`). Importing one name from it can load every module behind it.

**One exception, by our own rule:** a feature is used from outside only through its `index.ts`. Keep that file to named exports of the feature's public components, never `export *`, and add no other barrels inside the feature.

**Incorrect (a barrel inside a feature):**

```tsx
// features/claims/components/index.ts
export * from './claim-form'
export * from './claim-grid'

// features/claims/components/claim-page.tsx
import { ClaimForm } from '.'
```

**Correct (direct import inside the feature):**

```tsx
// features/claims/components/claim-page.tsx
import { ClaimForm } from './claim-form'
```

**Libraries:** Vite pre-bundles packages and drops unused named exports of packages that ship ES modules, so `import { Check } from 'lucide-react'` is fine. For a package without ES modules, import the module you need by its own path, if the package ships types for it.
