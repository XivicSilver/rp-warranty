---
name: react-best-practices
description: React performance and component patterns for the web app - re-renders, bundle size, request waterfalls, JavaScript hot paths. Use when writing, reviewing or refactoring React code in apps/web.
license: MIT
---

# React best practices

48 rules, grouped by how much they usually matter. Read the one that fits the problem; do not apply all of them to every component. They come from Vercel's guide, without what needs Next.js, server rendering or SWR.

## Our rules come first

- **Data.** Server data comes only from the hooks Orval generates, through TanStack Query. A rule that shows `fetch` in a component or an effect shows the timing, not the place: put the call in a loader or a generated hook. `isPending` from the query is the loading state.
- **Storage.** No `localStorage` or `sessionStorage` outside `lib/preferences`, and never a token or personal data in either.
- **HTML.** No `dangerouslySetInnerHTML`, no inline script.
- **Feature boundaries.** A feature is used from outside only through its `index.ts`, with named exports.
- **Measure first.** Leave a micro-optimisation (`js-*`, `advanced-*`) alone unless a profile or a real list size calls for it.

## 1. Request waterfalls: critical

- `async-parallel`: Promise.all() for independent calls
- `async-dependencies`: start each call as early as it can start
- `async-defer-await`: await only in the branch that needs it
- `async-cheap-condition-before-await`: check cheap conditions first

## 2. Bundle size: critical

- `bundle-dynamic-imports`: React.lazy for heavy components
- `bundle-barrel-imports`: no barrels, except a feature's `index.ts`
- `bundle-analyzable-paths`: literal import paths
- `bundle-conditional`: load a module when its feature is used
- `bundle-preload`: preload on hover or focus

## 3. Re-renders: medium

- `rerender-no-inline-components`: no component defined inside another
- `rerender-derived-state-no-effect`: derive during render, not in an effect
- `rerender-move-effect-to-event`: interaction logic in event handlers
- `rerender-functional-setstate`: functional setState for stable callbacks
- `rerender-defer-reads`: do not subscribe to state used only in a callback
- `rerender-derived-state`: subscribe to a derived boolean
- `rerender-dependencies`: primitive effect dependencies
- `rerender-lazy-state-init`: pass a function to useState for a costly value
- `rerender-memo`: extract costly work into a memoized component
- `rerender-memo-with-default-value`: hoist non-primitive defaults
- `rerender-simple-expression-in-memo`: no useMemo for simple primitives
- `rerender-split-combined-hooks`: split hooks with independent dependencies
- `rerender-transitions`: startTransition for non-urgent updates
- `rerender-use-deferred-value`: keep the input responsive
- `rerender-use-ref-transient-values`: refs for values that change often

## 4. Rendering: medium

- `rendering-conditional-render`: ternary, not `&&`, when the value can be 0
- `rendering-content-visibility`: for long lists
- `rendering-activity`: Activity for show and hide
- `rendering-hoist-jsx`: static JSX outside components
- `rendering-animate-svg-wrapper`: animate the wrapper, not the SVG
- `rendering-svg-precision`: shorter SVG coordinates

## 5. Browser events: low to medium

- `client-passive-event-listeners`: passive scroll and touch listeners

## 6. JavaScript: low to medium

- `js-tosorted-immutable`: toSorted() instead of sort(), which changes props and state
- `js-index-maps`, `js-set-map-lookups`: Map and Set for repeated lookups
- `js-batch-dom-css`: no layout thrashing
- `js-cache-function-results`, `js-cache-property-access`, `js-combine-iterations`, `js-early-exit`, `js-flatmap-filter`, `js-hoist-regexp`, `js-length-check-first`, `js-min-max-loop`, `js-request-idle-callback`

## 7. Advanced: low

- `advanced-use-latest`, `advanced-effect-event-deps`: useEffectEvent
- `advanced-event-handler-refs`: event handlers in refs
- `advanced-init-once`: start the app once per load

Each rule is `rules/<name>.md`, with a wrong and a right example.
