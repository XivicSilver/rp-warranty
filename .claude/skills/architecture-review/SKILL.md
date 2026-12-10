---
name: architecture-review
description: Checks a change against the folder and layer rules, and explains and fixes ESLint boundary, dependency-cruiser, Knip, PHPStan and deptrac failures. Use when one of these checks fails, before a pull request that adds or moves files or imports, when someone asks where code should live, or when tempted to disable a rule.
---

# Architecture review

The rules are in `react-architecture` and `symfony-architecture`; the reasons are in `docs/adr/`. This skill checks a change against them.

## Steps

1. List the changed files: `git diff --name-status main...HEAD`.
2. Run the checks for the app they are in. Web app: ESLint, TypeScript, dependency-cruiser, Knip. API: PHPStan, deptrac.
3. Explain and fix each failure, with the table below.
4. Read the diff for what the tools cannot see.
5. Report: what was wrong, which rule, what you did. If nothing was wrong, say only that.

## What a failure means

| The check says | Usually | Fix | Not a fix |
| --- | --- | --- | --- |
| A feature imports another feature | Two modules share data or a piece of screen | Same generated hook in both; or move it to `components/`; or compose both in `src/app/routes` | Re-exporting it through `lib/` |
| An import of a feature's inner file | Something public was not exported | Export it from the feature's `index.ts`, if it really is public | A longer relative path |
| `components` or `lib` imports a feature | Business meaning got into shared code | Move that code into the feature, or pass what it needs as props | Moving the feature's code into `lib/` |
| A circular import | Two files that are one, or a shared piece with no home | Move the shared piece to a third file below both | A dynamic import to hide the loop |
| Knip: unused export or package | Left over from an earlier try | Delete it | An entry in the ignore list |
| deptrac: `Controller` uses `Domain` or `Infrastructure` | A business rule or a query in a controller | Move it into a use case | Passing the repository through the constructor |
| deptrac: `Application` uses `Infrastructure` | The use case calls an adapter directly | Add an interface in `Application`; the adapter implements it | An interface beside the adapter |
| deptrac: `Domain` uses anything | The rule needs data, the time or a service | Let the use case fetch it and pass it in | Injecting a service into an entity |
| PHPStan on `mixed` | Data from outside with no type | Read it into a DTO or a value object at the edge | `@var`, or a cast to make it quiet |
| TypeScript on generated code | The contract and the code disagree | Fix the contract, then regenerate | `as` or `any` |

## What the tools cannot see

- A business rule in a controller, a route, a component or an SQL query.
- The same rule written twice: once in the browser as the truth, once in the API.
- Server data copied into Zustand or `useState`.
- A thin wrapper, an interface or an option with one use and no reason.
- A use case that calls another use case, so two transactions nest.
- A name that differs from the spec's word for the same thing.
- A decision that contradicts an ADR.

## When the rule seems wrong

Sometimes it is. Still, do not disable it, add a baseline or an ignore entry, or edit the rule's configuration: an agent never changes architecture rules, gates or thresholds without a person's explicit yes, and CODEOWNERS will stop it anyway. Say which rule, what it blocks, and what you would change. If the person agrees, the change is a new ADR from `docs/adr/0000-template.md`, in its own pull request.
