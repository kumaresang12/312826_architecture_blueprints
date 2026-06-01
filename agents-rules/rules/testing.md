# Testing

## Always write tests alongside implementation
Never defer tests. Tests are part of the same task as the implementation.
Never reduce existing test coverage.

## Structure
- **Arrange-Act-Assert** with a blank line separating each phase.
- One logical assertion per test.
- Test names: `test_<function>_<scenario>_<expected_result>`
- Tests must be independent. No shared mutable state. No ordering dependencies.
- Unit tests: no I/O. Mock all external dependencies with fakes/stubs.

## Coverage requirements
- Line coverage: **≥ 80%**
- Branch coverage: **≥ 70%**

## What must always be tested
- All public service and repository methods.
- All error paths and exception handlers.
- All input validation logic.
- All domain state transitions.
- All security-relevant paths (auth checks, input sanitisation).
- Edge cases: empty inputs, null/None, max-length values, concurrent access.

## Test types
- **Unit**: single function/class in isolation. No I/O. Fast (< 1 ms each).
- **Integration**: real infrastructure via `testcontainers`. Tagged separately. Not run on every commit.
- No E2E tests in the standard CI pipeline — run in a scheduled job.

## Frameworks
| Language | Unit | Integration | Coverage |
|---|---|---|---|
| Python | `pytest` | `testcontainers-python` | `pytest-cov --cov-fail-under=80` |
| TypeScript | `jest` / `vitest` | `testcontainers` | `coverageThreshold: {lines:80, branches:70}` |
| Rust | `#[test]` | `testcontainers-rs` | `cargo tarpaulin --fail-under 80` |
| Java | JUnit 5 + AssertJ | Testcontainers | JaCoCo ≥ 80% line / 70% branch |
| Go | `testing` + `testify` | `testcontainers-go` | `go test -cover` ≥ 80%; `-race` for goroutines |
