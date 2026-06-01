# AGENTS.md — Coding Standards

All rules live in the `rules/` directory. Read the relevant files before writing code.

## Always apply
| File | What it covers |
|---|---|
| `rules/architecture.md` | Layering, DI, config, error handling, async |
| `rules/code-quality.md` | Size limits, naming, docs, static analysis thresholds |
| `rules/testing.md` | Structure, coverage requirements, frameworks |
| `rules/security.md` | OWASP Top 10, input validation, auth, secrets |

## Apply when relevant
| File | When to apply |
|---|---|
| `rules/tooling.md` | Setting up pre-commit hooks or CI; threshold reference |
| `rules/code-quality-metrics.md` | Setting up full quality toolchain, Makefile targets, CI/CD pipelines |
| `rules/python.md` | Any `.py`, `pyproject.toml`, `requirements*.txt` file |
| `rules/typescript.md` | Any `.ts`, `.tsx`, `.js`, `.jsx`, `tsconfig*.json` file |
| `rules/rust.md` | Any `.rs`, `Cargo.toml`, `Cargo.lock` file |
| `rules/java.md` | Any `.java`, `pom.xml`, `build.gradle` file |
| `rules/go.md` | Any `.go`, `go.mod`, `go.sum` file |

## Tool integrations
- **Claude Code** — `.claude/rules/` files are thin pointers; loaded automatically by Claude
- **Cursor** — `.cursor/rules/*.mdc` files are thin pointers; loaded by glob/always rules
- **GitHub Copilot** — `.github/copilot-instructions.md` lists all rule files to apply

All tool-specific files contain text references only. The rule content lives in `rules/`.
