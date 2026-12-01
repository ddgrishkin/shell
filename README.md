# meta-ssr

Monorepo for the host platform that loads framework-agnostic Module Federation remotes.

The original brief lives in [host/PLAN.md](host/PLAN.md).

## Requirements

- Node 24 or newer
- npm 11 or newer

## Toolchain

Build and typecheck use TypeScript 7 through the `typescript7` alias. ESLint uses TypeScript 6 because typescript-eslint 8 does not load the TypeScript 7 compiler API. See [docs/adr/0003-typescript-toolchain.md](docs/adr/0003-typescript-toolchain.md).

## Commands

| Command               | What it does                                            |
| --------------------- | ------------------------------------------------------- |
| `npm run quality`     | typecheck, lint, tests, and build for affected packages |
| `npm test`            | unit tests through Turborepo                            |
| `npm run build`       | build every package through Turborepo                   |
| `npm run format`      | format the repository with Prettier                     |
| `npm run lint:staged` | format staged files through lint-staged                 |
| `npm run changeset`   | record a version change                                 |

## Git hooks

Husky installs a `pre-commit` hook from the root `prepare` script on `npm install`. The hook runs `npm run syncpack:fix`, `npm run lint:staged`, `npm test`, `npm run typecheck`, and `npm run lint`. Staged files are formatted by lint-staged, which reads [`.lintstagedrc.json`](.lintstagedrc.json).

## Packages

| Package                         | Responsibility                                |
| ------------------------------- | --------------------------------------------- |
| `@ddgrishkin/contracts`         | shared schemas, types, errors, and validators |
| `@ddgrishkin/config-typescript` | shared TypeScript presets                     |
| `@ddgrishkin/config-eslint`     | shared flat ESLint configuration              |
| `@ddgrishkin/config-prettier`   | shared Prettier configuration                 |
