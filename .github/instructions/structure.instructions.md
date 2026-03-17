---
applyTo: '**'
description: 'Project structure and coding conventions for the Golden FastAPI Template.'
version: 1.0.0
last_updated: 2026-03-17
---

# Project Structure & Conventions

## Layout

- `python-fastapi/src/app/` — application source code.
- `python-fastapi/src/app/main.py` — app factory (`create_app()`) and lifespan manager.
- `python-fastapi/src/app/config.py` — single `Settings` class with `APP_` env prefix, cached via `@lru_cache`.
- `python-fastapi/src/app/context.py` — `RequestContext` dataclass in a `ContextVar` for request-scoped state.
- `python-fastapi/src/app/middleware/` — Starlette `BaseHTTPMiddleware` implementations (context, logging, OPA).
- `python-fastapi/src/app/routers/` — one `APIRouter` per file, registered in `main.py`.
- `python-fastapi/src/app/utils/` — resilience decorators and resilient HTTP client.
- `python-fastapi/tests/` — pytest suite; fixtures in `conftest.py`.
- `python-fastapi/k8s/` — Kubernetes manifests (Kustomize).
- `python-fastapi/policies/` — OPA Rego policies.
- `ai-context/` — reusable AI assistant templates (agents, hooks, instructions).

## Conventions

- Use the app factory pattern: `create_app()` in `main.py` builds the FastAPI instance with all middleware and routers.
- Middleware order matters and must be preserved: CORS (outermost) → OPA → Logging → Context (innermost).
- Place each router in its own file under `routers/`, register it in `main.py` via `app.include_router()`.
- Re-export public symbols in `routers/__init__.py` and `middleware/__init__.py` via `__all__`.
- Use a single `Settings` class with `APP_` env prefix; access it via `get_settings()` (cached with `@lru_cache`).
- Store request-scoped state in `RequestContext` via `ContextVar`; set it in middleware, read it anywhere.
- Prefix business endpoints with `/api/v1/`. Health endpoints (`/healthz`, `/readyz`, `/metrics`) have no prefix.
- Use Pydantic models for all request/response schemas with `Field` descriptions and examples.
- Write Google-style docstrings with Args/Returns sections on all public functions and classes.
- Name Python files `snake_case.py`; name K8s and config files `kebab-case.yaml`.
- Override settings in tests by monkey-patching `get_settings` in `conftest.py`; use both sync `TestClient` and async `AsyncClient` fixtures.
- Do not add new dependencies without updating `pyproject.toml`.
