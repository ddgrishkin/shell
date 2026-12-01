# ADR-0004: Vite and Module Federation for client remotes

## Context

The platform needs a build path for framework-agnostic remotes. The approved plan prefers Vite and `@module-federation/runtime`, with a fallback to Rspack if the Vite plugin cannot load a remote reliably. The spike in `apps/spike-mf` answers four questions:

1. Does `@module-federation/vite` load a separately built remote in a Vite host?
2. Does React stay a singleton across the host and the remote?
3. Does `mount` and `unmount` work in a real browser?
4. Do development and production preview behave the same way?

## Decision

Use Vite 8.3.8 with `@module-federation/vite` 1.25.0 for client remotes. Use `@module-federation/runtime` 2.9.4 in the host. Share React and React DOM with `singleton: true`.

The host points at the remote `remoteEntry.js`, not at `mf-manifest.json`. In this version the Vite plugin emits `remoteEntry.js` and federated type artifacts, but it does not emit `mf-manifest.json` by default.

Disable federated type generation with `dts: false` in the spike. The host otherwise tries to download `@mf-types.zip` from the remote dev server and logs a 404. Type sharing belongs in `@ddgrishkin/contracts`, not in generated Module Federation declarations.

## Evidence

The Playwright test in `apps/spike-mf/host/tests/spike.spec.ts` uses the system Chrome channel and checks all four questions:

| Check                            | Development | Production preview |
| -------------------------------- | ----------- | ------------------ |
| Remote mounted                   | pass        | pass               |
| React singleton                  | pass        | pass               |
| Counter increments inside remote | pass        | pass               |
| Unmount removes remote DOM       | pass        | pass               |
| Console errors                   | none        | none               |
| Remote load time                 | 48 ms       | 44 ms              |

Commands:

```bash
npm run test:e2e -w @ddgrishkin/spike-mf-host
npm run build -w @ddgrishkin/spike-mf-remote
npm run build -w @ddgrishkin/spike-mf-host
npm run test:e2e:preview -w @ddgrishkin/spike-mf-host
```

The load time is a localhost measurement with warm caches. It proves the runtime path, not network performance.

## Consequences

- `RemoteEntry` in `@ddgrishkin/contracts` must carry the actual entry URL and its kind. The current `manifestUrl` field is too narrow. PR-07 should introduce `entryUrl` plus `entryType: 'remoteEntry' | 'manifest'`, and the registry should store the artifact the build actually produces.
- `mf-manifest.json` is not guaranteed by the Vite plugin. If the platform wants manifest-based metadata, integrity, or version discovery, the build must add a manifest step or use `@module-federation/enhanced` with Rspack for remotes. The fallback is still viable.
- Federated DTS is disabled for now. The host must either serve `@mf-types.zip` or keep DTS off. Cross-remote types flow through `@ddgrishkin/contracts`.
- Vite 8 uses Rolldown. The plugin works, but the output is Rolldown-specific. Host and remote must stay on the same Vite major until the plugin documents otherwise.
- The spike does not test CDN latency, SRI, CSP, multiple simultaneous remotes, non-React frameworks, or SSR. Those remain for PR-09, PR-14, and PR-15.

## Revisit when

- `@module-federation/vite` emits `mf-manifest.json` by default or documents a stable manifest option;
- `typescript-eslint` and the React plugins support the current TypeScript and ESLint majors;
- a remote needs SSR, in which case the server build path needs a separate ADR.
