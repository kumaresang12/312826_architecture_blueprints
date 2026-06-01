# Copilot Coding Instructions

<!-- Workspace-level instructions for GitHub Copilot in VS Code.
     Deploy as: .github/copilot-instructions.md (no frontmatter needed at this path). -->

Apply the following rule files when writing code. Read each relevant file before generating.

## Always apply
- `rules/architecture.md` — layering, dependency injection, config, error handling, async
- `rules/code-quality.md` — size limits, naming, documentation, static analysis thresholds
- `rules/testing.md` — test structure, coverage requirements (≥ 80% line / 70% branch), frameworks
- `rules/security.md` — OWASP Top 10, input validation, injection, auth, secrets

## Apply when relevant
- `rules/tooling.md` — pre-commit hook configs, CI threshold reference
- `rules/code-quality-metrics.md` — full quality toolchain, Makefile targets, CI/CD pipelines, reporting
- `rules/python.md` — when working with `.py`, `pyproject.toml`, `requirements*.txt`
- `rules/typescript.md` — when working with `.ts`, `.tsx`, `.js`, `.jsx`, `tsconfig*.json`
- `rules/rust.md` — when working with `.rs`, `Cargo.toml`, `Cargo.lock`
- `rules/java.md` — when working with `.java`, `pom.xml`, `build.gradle`
- `rules/go.md` — when working with `.go`, `go.mod`, `go.sum`

