---
applyTo: '**'
description: 'Product overview and domain context for the Architecture Blueprints repository.'
version: 1.0.0
last_updated: 2026-03-17
---

# Product Context

- This repository contains production-ready application templates with enterprise best practices. The primary template is a Python FastAPI application ("Golden FastAPI Template").
- The FastAPI template targets multi-tenant, observable, and resilient microservices.
- Propagate tenant context (tenant_id, region, trace_id) through every request via headers and `RequestContext`.
- Use OpenTelemetry for distributed tracing and metrics — never add custom tracing that bypasses the OTel SDK.
- Use OPA middleware for authorization decisions — do not embed authorization logic in route handlers.
- Apply resilience patterns (retry with exponential backoff, circuit breaker) to all external service calls.
- Kubernetes manifests must include HPA, PDB, NetworkPolicy, and ServiceMonitor.
- Use structlog for all application logging with automatic context enrichment — never use stdlib `logging` directly.
- The `ai-context/` folder contains reusable AI assistant templates (agents, hooks, instructions) intended as source material for consuming repos, not as active configuration in this repo.
