# Architecture

## Layering — always enforce
- **HTTP / handler layer**: validate inputs, delegate to service, return typed response. No business logic.
- **Service layer**: all domain logic. Calls repositories. Raises typed domain errors.
- **Repository / data-access layer**: all DB or store access. No business logic.
- Never import from a higher layer into a lower layer. No circular dependencies.

## Dependency injection
- Inject all external dependencies (DB, HTTP clients, config, loggers) via constructor or function parameters.
- Never instantiate clients, connections, or external services inside a function body.
- Only dedicated factory/provider modules may create dependencies.

## Configuration
- All configuration from environment variables or a config file validated at startup.
- Use a typed config struct/class. Fail fast on missing required values.
- Never read `os.environ` / `process.env` inside business logic.

## Error handling
- Define typed error types per domain. Propagate errors to the boundary. Do not swallow silently.
- Log at the boundary with context (request ID, user ID, operation). Do not re-log at multiple layers.
- Never expose stack traces, internal paths, schema details, or dependency versions in API responses.
- Return structured error responses with a correlation ID.

## Async and concurrency
- Python: never call blocking I/O inside `async def` without `await`. Use `asyncio.to_thread` for CPU work.
- Node.js: never block the event loop. Use `worker_threads` for CPU-bound work.
- Rust: use `tokio`. Never call `std::thread::sleep` in async context.
- Go: do not share mutable state across goroutines without a mutex or channel. Prefer channels.
- Java: prefer `CompletableFuture` / Reactor. Never call `.get()` inside a reactive chain.
