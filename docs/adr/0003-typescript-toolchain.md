# ADR-0003: TypeScript 7 for build, TypeScript 6 for ESLint

## Context

The platform targets TypeScript 7. `typescript-eslint` 8.74 refuses to run against TypeScript 7.0 and declares a peer range of `>=4.8.4 <6.1.0`. The TypeScript 7 package exposes a new compiler CLI and unstable compiler APIs, not the TypeScript 6 API that `typescript-eslint` loads.

Installing TypeScript 7 as the only compiler makes `npm install` fail on the peer range and makes `eslint` throw before reading a single file.

## Decision

- Build and typecheck use TypeScript 7 through the `typescript7` npm alias. Package scripts call `node ../../node_modules/typescript7/lib/tsc.js`.
- Lint uses the top-level `typescript` 6.0.3 so `typescript-eslint` can load the compiler API it supports.
- `@ddgrishkin/config-typescript` contains the presets consumed by the TypeScript 7 compiler.
- `@ddgrishkin/config-eslint` declares a TypeScript 6 peer until `typescript-eslint` supports TypeScript 7.

## Consequences

- The compiler and the linter see different TypeScript versions. A syntax or type feature accepted by the TypeScript 7 compiler but rejected by the TypeScript 6 parser fails lint. This is the safe direction: the compiler remains authoritative.
- `npm install` stays clean without `--legacy-peer-deps`.
- ESLint stays on 9 because `eslint-plugin-react`, `eslint-plugin-jsx-a11y`, and `eslint-plugin-vitest` do not declare ESLint 10 support yet.
- When `typescript-eslint` supports TypeScript 7.1 or newer, remove the alias, point scripts back to `tsc`, and raise the peer range.

## Verification

`npm run typecheck`, `npm run build`, and `npm run lint` pass. `node ../../node_modules/typescript7/lib/tsc.js --version` reports 7.x, while `node -p "require('typescript').version"` reports 6.0.3.
