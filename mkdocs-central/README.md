# RIAI Docs Site

Keycloak-protected internal documentation site for the RIAI platform. Built with MkDocs Material, served by nginx, authenticated via oauth2-proxy + Keycloak OIDC.

## Architecture

```
Route 53 → ALB → nginx-ingress controller → docs Pod
                                              ├── oauth2-proxy (port 4180, entry point + OIDC auth)
                                              └── nginx (port 80, static site, localhost only)
```

- The K8s Service routes traffic to oauth2-proxy, not nginx directly
- oauth2-proxy checks for a valid session before proxying to nginx
- nginx is a pure static file server with no auth logic
- oauth2-proxy handles the full OIDC Authorization Code + PKCE flow against Keycloak
- Users without a valid session are redirected to Keycloak login
- Auth is server-side — disabling JavaScript does not bypass it

See [AUTH-FLOW.md](AUTH-FLOW.md) for the detailed authentication flow and sequence diagrams.

## Directory structure

```
mkdocs-central/
├── docs/                    # MkDocs source content
│   ├── index.md             # Homepage
│   └── assets/              # Logo, favicon, CSS
├── k8s-manifests/           # Kubernetes manifests
│   ├── namespace.yaml       # riai-docs namespace
│   ├── serviceaccount.yaml  # docs ServiceAccount
│   ├── configmap.yaml       # oauth2-proxy config (SSM placeholders)
│   ├── deployment.yaml      # nginx + oauth2-proxy sidecar
│   ├── service.yaml         # ClusterIP service
│   └── ingress.yaml         # nginx-ingress with path rewrite
├── Dockerfile               # Multi-stage: python (mkdocs build) → nginx
├── nginx.conf               # nginx config with auth_request
├── mkdocs.yml               # MkDocs Material configuration
├── requirements.txt         # MkDocs Python dependencies
├── AUTH-FLOW.md             # Authentication flow documentation
└── README.md                # This file
```

## How it works

### Build pipeline

1. GitHub Actions pulls markdown from S3 (`docs-md/`)
2. Copies local assets (logo, CSS) and `index.md` into a staging directory
3. Dockerfile runs `mkdocs build` in a Python stage, copies output into `nginx:1.27-alpine`
4. Image is pushed to ECR as `reinvention-ai/docs:<sha>`

### Deploy pipeline

1. SSM parameters are read and substituted into K8s manifests (Keycloak config for oauth2-proxy)
2. A cookie secret is generated for oauth2-proxy session encryption
3. Manifests are applied to the `riai-docs` namespace
4. The deployment image is updated to the newly built image

### Authentication

- oauth2-proxy runs as a sidecar and is the entry point for all traffic
- The K8s Service targets oauth2-proxy (port 4180), not nginx
- oauth2-proxy only proxies to nginx (localhost:80) after validating the session
- nginx has no auth logic — it just serves static files
- Keycloak client: `docs-web-core` (public, PKCE S256)
- Keycloak realm: `riai-sec`

## Workflows

| Workflow | Purpose |
|----------|---------|
| `deploy-docs.yml` | Build Docker image, push to ECR, optionally deploy to EKS |
| `sync-docs.yml` | Sync markdown from repos to S3 (`docs-md/`) |

### Running the deploy workflow

1. Go to Actions → Docs Build and Deploy → Run workflow
2. Select the target environment (dev01, devops17)
3. Set the S3 bucket name
4. Check "Deploy to Kubernetes" to deploy after build
5. Optionally check "Dry-run" to preview without applying

### Scaling down

Set `replicas: 0` in `deployment.yaml` and re-run the deploy workflow with deploy enabled.

## Prerequisites

### SSM parameters (per environment)

| Parameter | Example value |
|-----------|---------------|
| `/${env}/riai/docs/keycloak/client_id` | `docs-web-core` |
| `/${env}/riai/docs/keycloak/realm` | `riai-sec` |
| `/${env}/riai/docs/keycloak/url` | `https://devops17.riai.example.com/keycloak` |
| `/${env}/riai/environment/base_url` | `https://devops17.riai.example.com` |

### GitHub Environment variables

| Variable | Description |
|----------|-------------|
| `AWS_ACCOUNT_ID` | AWS account ID |
| `AWS_REGION` | AWS region (e.g., `us-east-1`) |

### ECR repository

`reinvention-ai/docs` must exist in the target AWS account.

### Keycloak client

`docs-web-core` in realm `riai-sec` with:
- Public client (no client secret)
- PKCE S256 enforced
- Standard flow enabled
- Valid redirect URI: `https://<env>.riai.example.com/riai/docs/oauth2/callback`

## Local development

```bash
# Install MkDocs dependencies
pip install -r requirements.txt

# Create a staging directory with your content
mkdir -p docs-staging
cp -r docs/assets docs-staging/
cp docs/index.md docs-staging/

# Build the site
mkdocs build --config-file mkdocs.yml

# Serve locally (no auth)
cd site && python -m http.server 8080
```

Note: oauth2-proxy auth only runs in the K8s deployment. Local builds serve without authentication.
