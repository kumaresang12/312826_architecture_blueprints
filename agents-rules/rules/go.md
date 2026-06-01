# Go — language-specific rules

## Toolchain (must pass before code is returned)

```bash
gofmt -l . | grep . && exit 1 || true   # format — must output nothing
golangci-lint run                        # lint — zero issues
gosec ./...                              # security lint — zero high-severity
govulncheck ./...                        # CVE scan — zero known vulnerabilities
go test -coverprofile=coverage.out ./...
go tool cover -func=coverage.out | grep total | awk '{if ($3+0 < 80) {print "below 80%"; exit 1}}'
```

Reference `.golangci.yml`:
```yaml
linters:
  enable: [errcheck, gosimple, govet, ineffassign, staticcheck, unused,
           gosec, gocyclo, godot, exhaustive]
linters-settings:
  gocyclo:
    min-complexity: 10
```

## Go-specific coding rules

- Always handle errors. Never assign an error to `_` unless you have explicitly documented
  why it cannot occur and there is no meaningful recovery.
- Return errors; do not panic in library code. `panic` is acceptable only in `main` for
  startup failures.
- Define domain error types as exported values or structs:
  `var ErrNotFound = errors.New("not found")` — enables `errors.Is` / `errors.As` checks.
- Use `context.Context` as the first parameter of every function that does I/O or may be
  cancelled. Never store a context in a struct.
- Concurrency: prefer channels for communication, mutexes for state protection. Document
  goroutine ownership and lifetime. Always ensure goroutines can exit.
- No `init()` functions in production code — they make dependency order implicit and
  testing harder.
- Interfaces: define them at the point of use (consuming package), not at the point of
  implementation. Keep interfaces small (1–3 methods).
- Use `table-driven tests` as the standard pattern for unit tests.

## Testing

- Test file: `<package>_test.go` in the same directory.
- External test package (`package foo_test`) for black-box testing of a package's public API.
- Use `testify/assert` and `testify/require` for readable assertions.
  Use `require` when a failure should abort the test immediately.
- Use `testcontainers-go` for integration tests requiring a real DB or message broker.
- Race detector: run `go test -race ./...` for any code that uses goroutines.
