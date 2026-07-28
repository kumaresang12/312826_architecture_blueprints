# Kubernetes Manifests for Golden FastAPI Template
#
# This directory contains Kubernetes manifests for deploying the application.
# Manifests are organized as follows:
#
# - namespace.yaml    - Namespace definition
# - configmap.yaml    - Non-sensitive configuration
# - secret.yaml       - Sensitive configuration (template only)
# - deployment.yaml   - Application deployment
# - service.yaml      - Service definition
# - ingress.yaml      - Ingress configuration
# - hpa.yaml          - Horizontal Pod Autoscaler
# - pdb.yaml          - Pod Disruption Budget
# - networkpolicy.yaml - Network policies
# - servicemonitor.yaml - Prometheus ServiceMonitor
#
# ## Deployment Options
#
# ### Option 1: ArgoCD (Recommended for Production)
#
# ArgoCD provides GitOps-based deployment with automatic sync, drift detection,
# and rollback capabilities. See [argocd/README.md](../argocd/README.md) for full setup.
#
# Quick start:
# ```bash
# # Install prerequisites (External Secrets Operator)
# kubectl apply -f ../argocd/prerequisites/cluster-secret-store.yaml
#
# # Deploy all environments via ApplicationSet
# kubectl apply -f ../argocd/applicationset.yaml
#
# # Or deploy a single environment
# kubectl apply -f ../argocd/applications/single-env-app.yaml
# ```
#
# ### Option 2: Kustomize (Direct Apply)
#
# Apply manifests directly using Kustomize overlays:
# ```bash
# # Apply development overlay
# kubectl apply -k overlays/development
#
# # Apply production overlay
# kubectl apply -k overlays/production
# ```
#
# ### Option 3: CI/CD Pipeline
#
# The existing CI/CD pipeline substitutes placeholders in manifests using
# deploy/values.yaml. See that file for placeholder definitions.
#
# ## Quick Start (Local Development)
#
# ```bash
# # Apply base manifests (requires placeholder substitution first)
# kubectl apply -k .
# ```
#
# Or apply individually:
# ```bash
# kubectl apply -f namespace.yaml
# kubectl apply -f configmap.yaml
# kubectl apply -f deployment.yaml
# kubectl apply -f service.yaml
# ```
#
# ## Directory Structure
#
# ```
# k8s/
# ├── base/                    # Base manifests
# │   ├── kustomization.yaml
# │   ├── deployment.yaml
# │   ├── configmap.yaml
# │   └── ...
# └── overlays/                # Environment-specific patches
#     ├── sandbox/
#     ├── development/
#     ├── test/
#     ├── performance/
#     └── production/
# ```
#
# ## Configuration Sources
#
# | Source | Description | Example |
# |--------|-------------|---------|
# | env-config.yaml | Static env vars | ENVIRONMENT, LOG_LEVEL |
# | external-secret.yaml | Values from AWS SSM | KEYCLOAK_URL, REDIS_URL |
# | deployment-patch.yaml | Resource limits | CPU, memory |
#
# ## Customization
#
# For environment-specific customization:
# 1. Edit `overlays/{env}/env-config.yaml` for static configuration
# 2. Edit `overlays/{env}/external-secret.yaml` for SSM parameter paths
# 3. Edit `overlays/{env}/deployment-patch.yaml` for resource limits
