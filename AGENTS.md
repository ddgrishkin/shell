# AGENTS.md

Starter guide for people and coding agents who work in this repository. It records the defaults we agree on today. It will change as the project grows.

Treat this file as a living contract. When a rule stops matching reality, change the rule in the same pull request that changes the reality. When you make a decision this file cannot answer, add the answer here or write an ADR.

## How to use this document

- Read this file before your first change.
- Read the `README.md` of the package you touch.
- Read [`docs/adr/`](docs/adr/) before you change a toolchain or architecture decision.
- Load the matching skill from [`.sourcecraft/skills/`](.sourcecraft/skills/) when one exists.
- Follow this order of precedence: tool configuration, then an accepted ADR, then this file, then local habit.

## Project at a glance

| Area            | Value                                                                  |
| --------------- | ---------------------------------------------------------------------- |
| Product         | Host platform that loads framework-agnostic Module Federation remotes  |
| Repository      | npm workspaces monorepo with `apps/*` and `packages/*`                 |
| Build           | Turborepo                                                              |
| Language        | TypeScript, ESM only                                                   |
| Runtime         | Node 24 or newer                                                       |
| Package manager | npm 11 or newer, `engine-strict=true`                                  |
| Versioning      | Changesets with `main` as the base branch                              |
| CI              | GitHub Actions, [`.github/workflows/pr.yml`](.github/workflows/pr.yml) |

Published packages use the `@ddgrishkin/*` scope. The root [`README.md`](README.md) holds the current package list.

## Repository layout

| Path                   | Purpose                                    |
| ---------------------- | ------------------------------------------ |
| `apps/`                | Deployable applications and spikes         |
| `packages/`            | Shared libraries and configuration presets |
| `docs/adr/`            | Architecture decision records              |
| `.changeset/`          | Pending version changes                    |
| `.github/workflows/`   | CI pipelines                               |
| `.sourcecraft/skills/` | Skills that guide agents and contributors  |

Follow these boundary rules:

- Packages never import from applications. ESLint enforces this in [`library.js`](packages/config-eslint/library.js).
- Import another package through its public entrypoint. Never reach into `src` or `dist`. ESLint enforces this.
- Keep the dependency graph acyclic. `import-x/no-cycle` enforces this.
- Share cross-package types through a contracts package. Do not rely on generated Module Federation declarations. See [ADR-0004](docs/adr/0004-module-federation-build.md).

## Getting started

Install the locked dependency tree and run the full check:

```bash
npm ci
npm run quality
```

Use the root scripts in [`package.json`](package.json). Do not invent commands.

| Command                  | What it does                                           |
| ------------------------ | ------------------------------------------------------ |
| `npm run quality`        | Typecheck, lint, coverage, and build through Turborepo |
| `npm run typecheck`      | Typecheck every package                                |
| `npm run lint`           | Lint every package                                     |
| `npm test`               | Run unit tests                                         |
| `npm run coverage`       | Run unit tests with coverage                           |
| `npm run test:e2e`       | Run end-to-end tests                                   |
| `npm run build`          | Build every package                                    |
| `npm run format`         | Format the repository with Prettier                    |
| `npm run format:check`   | Check formatting without writing                       |
| `npm run syncpack:check` | Check dependency version consistency                   |
| `npm run changeset`      | Record a version change                                |
| `npm run clean`          | Remove build output, caches, and `node_modules`        |

Target one workspace with the `-w` flag, for example `npm run test -w @ddgrishkin/config-eslint`.

## Development principles

### Start from the boundary

- Define the public contract before you write the implementation.
- Keep the public surface small. Export only what a caller needs.
- Treat an exported type, function, or schema as an API. Change it on purpose.
- Prefer a new small module over a new flag on an existing one.

### Keep types honest

- The repository runs strict TypeScript with `noUncheckedIndexedAccess`, `noImplicitOverride`, and `verbatimModuleSyntax`.
- Do not use `any`, `as`, a non-null assertion, or `@ts-expect-error` without a written reason next to it.
- Model invalid states out of existence. Prefer a discriminated union to a bag of optional fields.
- Use `import type` for type-only imports. ESLint enforces this.
- Validate data that crosses a process, network, or package boundary. Infer types from the schema so the runtime check and the type stay together.

### Prefer explicit and small

- Give each module one reason to change.
- Write the direct version first. Add abstraction when a second caller proves the shape.
- Subtract before you add. Delete the old path when the new path replaces it.
- Avoid hidden global state and import-time side effects.
- Keep functions pure where the domain allows it. Push effects to the edge.

### Handle errors on purpose

- Throw for programmer errors and broken invariants.
- Return a typed result for failures the caller must handle.
- Never swallow an error. Add context and rethrow, or handle it and say why.
- Keep error messages specific and free of secrets.

### Depend on less

- Add a dependency only when the platform cannot reasonably own the code. Record the reason in the pull request.
- Keep one version of a dependency across workspaces. `npm run syncpack:check` enforces this.
- Resolve internal packages from the workspace with `*`.
- Commit `package-lock.json`.

### Configure from the environment

- Read configuration from environment variables and validate it at startup.
- Never commit secrets, tokens, or private keys.
- Do not put credentials in tests, fixtures, logs, or screenshots.

## Code style and tooling

Prettier is the source of truth for formatting. The settings live in [`.prettierrc.json`](.prettierrc.json) and [`config-prettier`](packages/config-prettier/index.js):

- single quotes
- trailing commas
- 100 character print width
- semicolons

ESLint is the source of truth for correctness rules. The base preset in [`base.js`](packages/config-eslint/base.js) enforces:

- no import cycles, duplicate imports, or self imports
- inline type imports
- `eqeqeq` with strict equality
- `prefer-const`
- no unused variables, with `_` as the intentional ignore prefix
- `console.warn` and `console.error` only

Additional conventions:

- Name files in kebab case, for example `contract-error.ts`.
- Name types and components in PascalCase and functions in camelCase.
- Match the casing and structure of the files around you.
- Write comments that explain why. Do not narrate what the code already says.
- Do not leave commented-out code or debug output in a change.

## Testing

- Every behavior change ships with a test.
- Fix a bug by adding a failing test first, then make it pass.
- Test behavior through the public API. Do not assert private implementation details.
- Place unit tests in `tests/` unless the package already colocates them.
- Use Vitest for unit and integration tests. Use Playwright for browser and Module Federation flows.
- Keep tests deterministic. Use fake timers instead of sleeps. Do not call the real network.
- Name a test after the behavior it proves, not after the function it calls.
- Cover the failure path, not only the happy path.
- Set coverage thresholds in `vitest.config.ts`. The shared library baseline is 100% for lines, functions, branches, and statements. Do not lower a threshold to land a change. Add tests or agree on an exclusion in review.

| Check            | Command            |
| ---------------- | ------------------ |
| Unit tests       | `npm test`         |
| Coverage         | `npm run coverage` |
| End-to-end tests | `npm run test:e2e` |

## Documentation

- Write repository documentation in English to match the README and the ADRs.
- Apply the [`technical-writing`](.sourcecraft/skills/technical-writing/SKILL.md) skill to docs, pull request descriptions, and commit messages.
- Pick one Diátaxis mode per document: tutorial, how-to, reference, or explanation. Split the document instead of mixing modes.
- Give every package a `README.md` that states its responsibility, public API, and scripts.
- Update the docs in the same pull request as the code.
- Keep commands and snippets runnable. Use real paths and real symbol names.

Write an ADR when a change affects a toolchain, a build system, a public API break, a deployment topology, or a dependency with broad impact. Number ADRs in sequence as `NNNN-kebab-title.md` and follow the structure of [ADR-0003](docs/adr/0003-typescript-toolchain.md).

## Review

The author prepares the change:

- Keep the pull request to one logical change.
- Write a description a reviewer can read in under a minute. State the problem, the change, the risk, and the verification.
- Link the issue and the relevant ADR.
- Review your own diff before you request a review.
- Keep generated files out of the diff, or call them out in the description.
- Do not mix a refactor with a behavior change.
- Add a changeset when a published package changes.

The reviewer checks the change:

- Check that the behavior solves the stated problem.
- Check package boundaries, error paths, tests, and docs.
- Ask a question when intent is unclear. Do not demand a rewrite for a matter of taste.
- Prefix a non-blocking suggestion with `nit:`. State blocking feedback as blocking.
- Approve when the change is correct and mergeable, not when it is perfect.

Open items for this section: required approvals, `CODEOWNERS`, and the merge strategy.

## Git hooks

Husky installs the `pre-commit` hook through the root `prepare` script, so `npm install` and `npm ci` wire it up. The hook runs, in order:

1. `npm run syncpack:fix`, then stages the `package.json` files it rewrites.
2. `npm run lint:staged`, which formats staged files with Prettier.
3. `npm test`.
4. `npm run typecheck`.
5. `npm run lint`.

Rules:

- Keep the hook fast. A check that only makes sense for the whole repository belongs in CI.
- Do not bypass the hook with `--no-verify` except to recover from a broken tool, and fix the cause in the same change.
- Add a staged-file task to `.lintstagedrc.json`, not to the hook script.

## Commits and changesets

- Keep one logical change per commit.
- Write the subject in the imperative mood, under about 72 characters, with no trailing period.
- Explain why in the body when the reason is not obvious.
- Do not commit build output, coverage, secrets, or editor files.
- Record a version change with `npm run changeset` when a published package changes.
- Choose the semver level by impact on callers: patch for fixes, minor for compatible additions, major for breaking changes.
- An internal-only change usually needs no changeset. When unsure, add one.

## CI, release, and deployment

The pull request workflow runs these steps:

1. `npm ci`
2. `npm run syncpack:check`
3. `npm run format:check`
4. `npm run quality`

Rules:

- CI must pass before merge. Do not skip or silence a check to land a change.
- Cut releases from `main` and tag the released commit.
- Apply pending changesets with `npm run version-packages`.
- Publish with `npm run release`. Packages publish to npm as public.
- Review the lockfile diff in a dependency change.

Deployment for applications is not defined yet. Before the first deployment, document the environments, the promotion flow, the rollback path, and the smoke test in this section.

## Refactoring

- Refactor in a separate pull request from a behavior change.
- Add characterization tests before you move code that lacks tests.
- Move callers to the new API, then delete the old API in the same change.
- Delete dead code. Do not comment it out.
- Keep a public API change deliberate. A breaking change needs a major changeset and a migration note.
- Prefer subtraction before addition.
- Stop when the goal is met. Do not widen the scope of a refactor.

## Performance and observability

- Measure before you optimize. State the baseline and the target in the pull request.
- Keep the host bundle small. Do not pull a dependency into the host when a remote can own it.
- Do not block the first render on remote metadata.
- Use `console.warn` and `console.error` until a structured logger exists.
- Do not log secrets or personal data.

Open items for this section: the logging, tracing, and metrics stack.

## Working with AI agents

- Read this file and the matching skill before you act.
- Keep the change inside the task scope.
- Check `package.json` before you run a command. Do not invent scripts, flags, or packages.
- Run the narrowest check that proves the change, then run `npm run quality` before you finish.
- Report what you ran and what you did not run.
- Run `npm run format` instead of rewriting unrelated files by hand.
- Say when you cannot verify a claim.

## Definition of done

- [ ] The behavior matches the request and the linked issue.
- [ ] Tests cover the new behavior and the failure paths.
- [ ] `npm run quality` passes.
- [ ] `npm run format:check` and `npm run syncpack:check` pass.
- [ ] Docs and ADRs are updated.
- [ ] A changeset is added when a published package changes.
- [ ] The change has no secrets, debug output, or dead code.
- [ ] The pull request description states the risk and the verification.

## Open decisions

This template is intentionally incomplete. Settle these items and replace each one with a rule:

- Branch naming and commit message format.
- Required approvals, `CODEOWNERS`, and merge strategy.
- Coverage targets for applications and end-to-end suites.
- Deployment environments, promotion flow, and rollback.
- Logging, tracing, and metrics stack.
- Node and dependency upgrade cadence.
- Ownership of `.sourcecraft/skills/` and the list of mandatory skills.

## Skills

Skills are located inside [`.sourcecraft/skills/`](.sourcecraft/skills/). Load the skill that matches the task before you start. Current examples:

- [`technical-writing`](.sourcecraft/skills/technical-writing/SKILL.md) for docs, pull request descriptions, and commit messages.
- [`typescript-best-practices`](.sourcecraft/skills/typescript-best-practices/SKILL.md) for TypeScript changes.
- [`tdd`](.sourcecraft/skills/tdd/SKILL.md) for test-first work.
