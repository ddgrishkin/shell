# @ddgrishkin/config-eslint

Shared flat ESLint configuration.

```js
// eslint.config.js
import { libraryConfig, testConfig } from '@ddgrishkin/config-eslint';

export default [...libraryConfig, ...testConfig];
```

## Presets

| Preset          | For                                                                        |
| --------------- | -------------------------------------------------------------------------- |
| `baseConfig`    | any TypeScript project                                                     |
| `libraryConfig` | published packages; blocks imports from applications and package internals |
| `reactConfig`   | React with hooks and accessibility rules                                   |
| `nodeConfig`    | Node.js globals                                                            |
| `testConfig`    | Vitest rules for test files                                                |

The base preset includes TypeScript, import graph checks, type-only imports, and Prettier compatibility. It does not run type-aware rules yet; those arrive with the app packages.
