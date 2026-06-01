# Security

## Never generate
- Hard-coded secrets, API keys, passwords, or tokens anywhere in code or config files.
- SQL assembled by string concatenation — parameterised queries only.
- `catch (e: any)` or `except Exception` that discards errors silently.
- API responses containing stack traces, internal paths, or schema details.
- JWT validation that accepts `alg: none`.
- `localStorage` usage for authentication tokens — use `HttpOnly` cookies.
- `assert` for security-critical checks in Python (disabled by `-O`).
- Passwords stored as plaintext or reversible encryption (bcrypt / argon2 only).

## Input validation (OWASP A03)
- Validate type, length, format, range, and allowed values for all external inputs at the system boundary.
- Allowlist approach: define what is valid; reject everything else.
- Schema libraries: `pydantic` (Python), `zod` (TS), Bean Validation (Java), `go-playground/validator` (Go), `serde` (Rust).

## Injection (OWASP A03)
- SQL: parameterised queries / prepared statements exclusively.
- Shell commands: never pass user input to the shell. Use library calls.
- Log injection: sanitise user-controlled values before logging (strip newlines, control chars).

## Authentication and sessions (OWASP A07)
- JWTs: validate `alg`, `iss`, `aud`, `exp`, `nbf` on every request. Use RS256/ES256.
- Sessions: `HttpOnly`, `Secure`, `SameSite=Strict` cookies.
- Never log tokens. Never include tokens in URLs.

## Secrets and sensitive data (OWASP A02)
- Secrets from environment variables or a secrets manager only.
- Fail startup if required secrets are missing. No default fallbacks.
- Never log passwords, tokens, credit card numbers, or PII.

## Dependencies (OWASP A06)
- CVE scan on every build. Fail on CVSS ≥ 7.0.
- Pin all versions. Commit lock files (`poetry.lock`, `package-lock.json`, `Cargo.lock`, `go.sum`).

## Authorisation (OWASP A01)
- Check authorisation for every data-access and mutation operation — in the service layer.
- Never implement allow-all fallbacks. Principle of least privilege.

## Flagging
Add `# SECURITY: requires human review` on crypto choices, auth token handling,
and file path construction from user input.
