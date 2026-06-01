<!--
  CLAUDE.md — project entry point for Claude Code
  ================================================
  All coding rules live in .claude/rules/ and are loaded automatically:
    - Always: architecture, code-quality, testing, security
    - When matching files open: python, typescript, rust, java, go
  Add project-specific commands and overrides below. Keep under 200 lines.
-->

## Project commands
<!-- Replace these placeholders with your actual project commands -->
- **Build**: `make build`
- **Test**: `make test`
- **Lint**: `make lint`

## Verify before returning code

Run the applicable check suite after every coding task. Fix failures before returning code.

```bash
# Python
ruff check . && ruff format --check . && mypy --strict src/ && pytest --cov

# TypeScript / JavaScript
npx tsc --noEmit && npx eslint . && npx jest --coverage

# Rust
cargo fmt --check && cargo clippy -- -D warnings && cargo test

# Go
gofmt -l . | grep . && exit 1 || true; golangci-lint run && go test ./...

# Java
mvn verify -q
```

## Behaviour rules

- Read the project structure, `README.md`, and key config file (`pyproject.toml` /
  `package.json` / `go.mod` / `Cargo.toml` / `pom.xml`) at session start.
- Produce complete functions and files. No `# TODO: implement` stubs.
- Write tests in the same task as the implementation. Never defer.
- When asked to refactor: preserve all existing tests; fix any that break.
- Use plan mode for changes spanning more than 3 files, or touching auth / payments.
- When a rule in AGENTS.md conflicts with a user request: implement the request,
  add a `# RULE CONFLICT: <rule>` comment, and note it in your response.

## Security checklist — before every commit-ready response

- [ ] No hard-coded secrets, tokens, or connection strings
- [ ] All SQL uses parameterised queries
- [ ] All external inputs validated at the system boundary
- [ ] No stack trace or internal detail in API error responses
- [ ] `assert` not used for security-critical checks (can be disabled by Python `-O`)
- [ ] Lock file present and up to date

## Path-scoped rules

Language-specific detail lives in `.claude/rules/`. Claude Code loads these automatically
when working with matching file types — no action needed.

