# @ddgrishkin/config-typescript

Shared TypeScript presets. Extend a preset from a package or application:

```json
{
  "extends": "@ddgrishkin/config-typescript/library.json",
  "compilerOptions": {
    "noEmit": true
  },
  "include": ["src", "tests"]
}
```

## Presets

| Preset         | For                                       |
| -------------- | ----------------------------------------- |
| `base.json`    | any TypeScript project                    |
| `library.json` | published packages that emit declarations |
| `react.json`   | React applications and components         |
| `node.json`    | Node.js tools and servers                 |

Every preset keeps strict mode, `noUncheckedIndexedAccess`, `verbatimModuleSyntax`, and declaration output on.
