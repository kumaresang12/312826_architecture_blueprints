# ArgoCD Deployment Configuration

This directory contains ArgoCD manifests for GitOps-based deployment of the Golden FastAPI Template.

## Architecture

**One ArgoCD per environment** - Each environment (sandbox, dev, test, perf, prod) has its own ArgoCD instance managing its own cluster. This simplifies the setup:

- No namespace suffixes needed (just `golden-fastapi`)
- Single Application per ArgoCD instance
- Environment values defined inline in the Application manifest

```
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│  Sandbox Cluster │  │   Dev Cluster   │  │  Prod Cluster   │
│  ┌───────────┐  │  │  ┌───────────┐  │  │  ┌───────────┐  │
│  │  ArgoCD   │  │  │  │  ArgoCD   │  │  │  │  ArgoCD   │  │
│  └─────┬─────┘  │  │  └─────┬─────┘  │  │  └─────┬─────┘  │
│        │        │  │        │        │  │        │        │
│        ▼        │  │        ▼        │  │        ▼        │
│  ┌───────────┐  │  │  ┌───────────┐  │  │  ┌───────────┐  │
│  │golden-    │  │  │  │golden-    │  │  │  │golden-    │  │
│  │fastapi    │  │  │  │fastapi    │  │  │  │fastapi    │  │
│  └───────────┘  │  │  └───────────┘  │  │  └───────────┘  │
└─────────────────┘  └─────────────────┘  └─────────────────┘
```

## Quick Start

Deploy to the current environment's ArgoCD:

```bash
# For development
kubectl apply -f argocd/environments/development.yaml

# For production
kubectl apply -f argocd/environments/production.yaml
```

## Directory Structure

```
argocd/
├── README.md                    # This file
├── application.yaml             # Base template (for reference)
└── environments/                # Environment-specific Applications
    ├── sandbox.yaml
    ├── development.yaml
    ├── test.yaml
    ├── performance.yaml
    └── production.yaml
```

## Environment Files

Each environment file is a complete ArgoCD Application with:
- Correct Git branch (`dev` or `main`)
- Correct Kustomize overlay path
- Environment-specific values (LOG_LEVEL, KEYCLOAK_URL, etc.)
- Appropriate sync policy (auto for dev, manual for prod)

| Environment | Branch | Auto-Sync | Self-Heal |
|-------------|--------|-----------|-----------|
| sandbox     | dev    | ✓         | ✓         |
| development | dev    | ✓         | ✓         |
| test        | dev    | ✓         | ✗         |
| performance | dev    | ✗         | ✗         |
| production  | main   | ✗         | ✗         |

## Customizing Values

Edit the `patches` section in each environment file:

```yaml
patches:
  - target:
      kind: ConfigMap
      name: golden-fastapi-config
    patch: |-
      - op: replace
        path: /data/APP_ENVIRONMENT
        value: "dev"                    # Change this
      - op: add
        path: /data/KEYCLOAK_URL
        value: "https://your-keycloak"  # Change this
```

## Updating Image Tag

Option 1: Edit the file directly:
```yaml
images:
  - "golden-fastapi-template=your-registry/golden-fastapi:v1.2.3"
```

Option 2: Patch via kubectl:
```bash
kubectl patch application golden-fastapi -n argocd --type merge -p '
spec:
  source:
    kustomize:
      images:
        - golden-fastapi-template=your-registry/golden-fastapi:v1.2.3
'
```

## Monitoring

```bash
# Check application status
kubectl get application golden-fastapi -n argocd

# Describe for details
kubectl describe application golden-fastapi -n argocd

# Force sync
kubectl patch application golden-fastapi -n argocd \
  -p '{"operation": {"sync": {}}}' --type merge
```

## Handling Secrets

Since each environment has its own ArgoCD, secrets can be managed per-cluster:

```bash
# Create secrets directly in the namespace
kubectl create secret generic golden-fastapi-secrets \
  -n golden-fastapi \
  --from-literal=API_SECRET_KEY="your-secret"
```

Or use SealedSecrets/Vault per environment.

