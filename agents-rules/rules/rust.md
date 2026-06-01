# Rust — language-specific rules

## Toolchain (must pass before code is returned)

```bash
cargo fmt --check                     # format — zero diffs
cargo clippy -- -D warnings           # lint — zero warnings
cargo audit                           # CVE scan — zero known vulnerabilities
cargo test                            # all tests pass
cargo tarpaulin --fail-under 80       # coverage gate ≥ 80%
```

Recommended `Cargo.toml` lint config:
```toml
[lints.clippy]
pedantic = "warn"
unwrap_used = "deny"      # use ? or .expect("reason") instead
expect_used = "warn"
panic = "deny"
```

## Rust-specific coding rules

- Never use `.unwrap()` in production code. Use `?` to propagate errors or
  `.expect("descriptive reason")` when a panic is genuinely unreachable.
- Never use `panic!` in library code. Panics are acceptable only in binary entry points
  for programmer errors that cannot be recovered.
- Error handling: implement `std::error::Error` for domain error types. Use `thiserror`
  for derive-based error types and `anyhow` in binary crates for ergonomic propagation.
- Avoid `unsafe`. If `unsafe` is required, document the invariants that make it sound in
  a `// SAFETY:` comment immediately above the block.
- Async: use `tokio`. Do not mix runtimes. Do not call `std::thread::sleep` in async code —
  use `tokio::time::sleep`.
- Prefer iterator chains over explicit loops. Avoid `collect()` into intermediate `Vec`
  when a single pass suffices.
- Use `Arc<Mutex<T>>` for shared mutable state across threads. Document why sharing is
  necessary — prefer message-passing (channels) first.

## Testing

- Unit tests: `#[cfg(test)] mod tests { ... }` in the same file as the code under test.
- Integration tests: `tests/` directory at the crate root.
- Use `#[should_panic(expected = "...")]` for panic tests. Be specific about the message.
- `cargo tarpaulin` for coverage. Exclude generated code and test modules with
  `#[cfg(not(tarpaulin_include))]` if needed for accuracy.
