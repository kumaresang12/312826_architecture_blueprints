# Code Quality

## Size limits
- Maximum **40 lines** per function (excluding blanks and comments). Refactor when exceeded.
- Maximum cyclomatic complexity: **10**. Refactor when exceeded.
- Maximum parameters: **5**. Use a parameter object/dataclass when exceeded.
- Maximum file size: **500 lines**. Split into submodules when exceeded.

## Naming
- Intention-revealing names. No single-letter variables outside loop counters.
- Booleans: prefix `is_` / `has_` / `can_` / `should_`.
- Functions name one action: `fetch_user_by_id`, not `get_data`.
- No abbreviations except universally understood ones (`id`, `url`, `http`).

## Documentation
- Docstring / JSDoc on every new public function, method, and class.
- Comments explain *why*, not *what*. No commented-out code in committed files.

## Static analysis thresholds

| Language | Linter | Formatter | Types | Coverage (line / branch) |
|---|---|---|---|---|
| Python | `ruff` — 0 errors | `ruff format` | `mypy --strict` — 0 errors | ≥ 80% / 70% |
| TypeScript | `eslint` — 0 errors | `prettier` | `tsc --noEmit` — 0 errors | ≥ 80% / 70% |
| Rust | `clippy -D warnings` — 0 | `cargo fmt` | (type system) | ≥ 80% |
| Java | `checkstyle` — 0 | google-java-format | — | ≥ 80% / 70% |
| Go | `golangci-lint` — 0 | `gofmt` | `go vet` | ≥ 80% |

All languages: `gitleaks` — 0 secrets. Dependency CVEs — fail on CVSS ≥ 7.0.

## Never generate
- Functions longer than 40 lines.
- `# TODO: implement` stubs in non-scaffolding tasks.
- Code that will fail lint or type checks.
- Commented-out production code.
