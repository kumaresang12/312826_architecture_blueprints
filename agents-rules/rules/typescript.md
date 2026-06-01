# TypeScript / JavaScript — language-specific rules

## Toolchain (must pass before code is returned)

```bash
npx tsc --noEmit                      # type checking — zero errors
npx eslint . --ext .ts,.tsx,.js,.jsx  # lint — zero errors
npx prettier --check .                # format — zero diffs
npm audit --audit-level=moderate      # CVE scan — zero moderate/high/critical
npx jest --coverage                   # tests — ≥ 80% line, ≥ 70% branch
```

Reference `tsconfig.json` (strict mode required):
```json
{
  "compilerOptions": {
    "strict": true,
    "noImplicitAny": true,
    "strictNullChecks": true,
    "noUncheckedIndexedAccess": true,
    "exactOptionalPropertyTypes": true,
    "noPropertyAccessFromIndexSignature": true
  }
}
```

Reference `.eslintrc` (key rules):
```json
{
  "extends": ["eslint:recommended", "plugin:@typescript-eslint/strict", "plugin:security/recommended"],
  "rules": {
    "complexity": ["error", 10],
    "max-lines-per-function": ["error", { "max": 40, "skipBlankLines": true, "skipComments": true }],
    "max-params": ["error", 5],
    "no-console": "error"
  }
}
```

## TypeScript-specific coding rules

- `strict: true` in `tsconfig.json` is non-negotiable. Never use `// @ts-ignore` except
  to work around a genuine type-system bug — comment why when you do.
- Never use `any`. Use `unknown` for values of unknown type; narrow before use.
- Prefer `zod` schemas at API / service boundaries for runtime input validation.
- All `async` functions must `await` I/O. Never mix callbacks and Promises.
- Never store authentication tokens in `localStorage` — use `HttpOnly` cookies.
- Use `const` by default. Use `let` only when reassignment is required. Never `var`.
- Prefer named exports over default exports (improves refactor-ability).
- Typed error objects: define `class AppError extends Error { constructor(message: string, public readonly code: string) }` rather than throwing plain strings.

## Testing (Jest / Vitest)

- Test file: `src/__tests__/<module>.test.ts` or `src/<module>.test.ts`.
- `describe` block per class/module. `it` / `test` per behaviour.
- Mock external I/O with `jest.mock(...)` or `vi.mock(...)`. Never hit real APIs in unit tests.
- Use `@testing-library/react` for React component tests — test behaviour, not implementation.
- Coverage threshold in `jest.config.ts`:
  ```ts
  coverageThreshold: { global: { lines: 80, branches: 70 } }
  ```
