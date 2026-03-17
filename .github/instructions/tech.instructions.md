---
applyTo: '**'
description: 'Tech stack, build system, and common commands for the Golden FastAPI Template.'
version: 1.0.0
last_updated: 2026-03-17
---

# Tech Stack & Build

- Python 3.11+ with async-first design (`async`/`await` throughout).
- FastAPI (>=0.109, <1.0) as the web framework; Uvicorn as the ASGI server.
- Pydantic v2 and pydantic-settings for data validation and configuration management.
- Use structlog for structured JSON logging — never use stdlib `logging` for application logs.
- Use httpx for all HTTP calls — never use `requests`.
- Use tenacity for retry with exponential backoff; use circuitbreaker for circuit breaker pattern.
- OpenTelemetry SDK for tracing (OTLP export) and metrics; prometheus-client for the `/metrics` endpoint.
- OPA (Open Policy Agent) for policy-based authorization; Rego policies live in `python-fastapi/policies/`.
- pytest + pytest-asyncio + pytest-cov for testing; 80% coverage gate is enforced — do not lower it.
- ruff for linting and formatting (line length 100, target py311) — do not use black, flake8, or isort.
- mypy with strict mode for type checking — all new code must pass strict mypy.
- pre-commit hooks enforce ruff, mypy, and general checks on every commit.
- setuptools via `pyproject.toml` (PEP 621) with `src/` source layout.
- Multi-stage Dockerfile: builder → production → development. Runtime image uses non-root user (`appuser`, UID 1000).
- Docker Compose with optional profiles: `with-opa`, `with-otel`.
- Kustomize-based Kubernetes manifests in `python-fastapi/k8s/`.

## Common Commands

All commands run from `python-fastapi/` unless noted otherwise.

- Install: `pip install -e ".[dev]"`
- Run app: `uvicorn app.main:app --reload`
- Test: `pytest`
- Lint: `ruff check src tests`
- Format: `ruff format src tests`
- Type check: `mypy src`
- Pre-commit: `pre-commit install` then `pre-commit run --all-files`
- Docker: `docker compose up --build`
- Docker with OPA: `docker compose --profile with-opa up --build`
- Docker with OTEL: `docker compose --profile with-otel up --build`
- Kubernetes: `kubectl apply -k k8s/`
