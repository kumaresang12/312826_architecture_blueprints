---
applyTo: '**'
description: 'CI/CD pipeline standards covering GitHub Actions structure, OIDC authentication, branching strategy, environment mapping, image tagging, and deployment practices.'
version: 1.0.0
last_updated: 2026-03-16
---

# CI/CD Standards

This repo uses GitHub Actions with reusable actions and workflows centralised in `312826_Infrastructure`. Application repos consume them via checkout and reference — never duplicate pipeline logic locally.

## Pipeline Structure

- All CI/CD workflows live in `.github/workflows/` of the application repo.
- Reusable actions are sourced from `312826_Infrastructure/.github/actions/`.
- Environment variables are defined per environment in `.github/variables/<env>.yml` inside `312826_Infrastructure`.

## Authentication

- Always use OIDC for AWS authentication. Never use long-lived IAM credentials or store AWS keys as secrets.
- IAM roles are provisioned via the `aws/iam-bootstrap` Terraform module in `312826_Infrastructure`.
- Each application repo must be listed in `additional_repos` in `terraform.tfvars` with the allowed environments explicitly declared.

## Environments

- Standard environments are: `devops03`, `devops11`, `dev01`, `prod01`.
- Environment names are case-sensitive and must match exactly across GitHub settings, workflow references, and IAM trust policies.
- Production environments must have required reviewers configured as protection rules.
- Each environment requires these variables: `AWS_ACCOUNT_ID`, `AWS_REGION`, `AWS_ACCOUNT_NAME`.

## Workflow Triggers

- `main` branch push: build + deploy to `devops03`.
- `develop` branch push: build only, no deploy.
- Pull requests: test + build, no image push.
- Manual dispatch: build + optional deploy with environment selection.

## Build & Deploy Stages

1. Test & Lint — ruff, mypy, pytest with 80% coverage gate. Pipeline must not proceed if this fails.
2. Build & Push — multi-stage Dockerfile, push to ECR with `sha-<hash>`, branch name, and `latest` (main only) tags.
3. Deploy — apply Kubernetes manifests via kustomize, wait for rollout, clean up runner IP whitelist.

## Docker & ECR

- Use multi-stage Dockerfiles. Final image must be minimal (no build tools in runtime layer).
- ECR repository name must match the application name in K8s manifests.
- Enable `create-repository: true` in the ECR action for new applications.
- ECR image scanning on push is required.

## Kubernetes Deployment

- Apply manifests using kustomize via the `k8s-deploy` reusable action.
- Runner IP is temporarily whitelisted for EKS access and must be removed after deployment.
- EKS cluster name is resolved from SSM: `/<environment>/riai/eks/cluster_name`.

## Security

- No long-lived credentials anywhere in the pipeline.
- Each environment only trusts explicitly listed repositories and environments via OIDC.
- IP whitelisting is temporary — always cleaned up post-deploy.
- 80% test coverage is a hard gate, not a suggestion.

## Adding a New Application

1. Add the repo to `additional_repos` in `aws/iam-bootstrap/terraform.tfvars` and re-apply.
2. Create GitHub environments with required variables in both the app repo and `312826_Infrastructure`.
3. Copy `.github/workflows/build-deploy.yml` from an existing app as a starting point.
4. Set the correct `ecr-repository` name and `k8s-namespace` values.
5. Verify OIDC trust includes the new repo before running the pipeline.

## Branching Strategy

Follow a modified GitFlow model optimised for continuous delivery:

| Branch | Pattern | Purpose | Lifetime | Deploys To |
|--------|---------|---------|----------|------------|
| `main` | `main` | Production-ready code | Permanent | `prod01` |
| `dev` | `dev` | Integration branch | Permanent | `dev01`, `demo` |
| `feat/*` | `feat/<ticket>-<description>` | New functionality | Temporary | `sandbox` |
| `bugfix/*` | `bugfix/<ticket>-<description>` | Bug fixes for dev | Temporary | `sandbox` |
| `hotfix/*` | `hotfix/<ticket>-<description>` | Production emergency fixes | Temporary | `test` → `prod01` |
| `release/*` | `release/v<version>` | Release preparation | Temporary | `test`, `demo` → `prod01` |

Branch naming convention: `<type>/<ticket-id>-<short-description>`
Examples: `feat/PROJ-123-user-authentication`, `hotfix/PROJ-789-critical-security-patch`

## Environment Mapping

| Environment | Purpose | Branch Source | Auto Deploy | Approval Required |
|-------------|---------|---------------|-------------|-------------------|
| `prod01` | Production | `main` | ❌ | ✅ 2 reviewers |
| `demo` | Demo/UAT | `dev`, `release/*` | ❌ | ✅ 1 reviewer |
| `dev01` | Development | `dev` | ✅ | ❌ |
| `test` | Integration Testing | `feat/*`, `bugfix/*` | ✅ on PR | ❌ |
| `devops*` | Sandbox | Any | ❌ | ❌ |

## Branch Protection Rules

Configure in GitHub repository settings:

| Branch | Required Reviews | Status Checks | Linear History | Force Push |
|--------|------------------|---------------|----------------|------------|
| `main` | 2 | ✅ All CI | ✅ | ❌ |
| `dev` | 1 | ✅ All CI | ❌ | ❌ |
| `release/*` | 1 | ✅ All CI | ✅ | ❌ |

## Environment Protection Rules

Configure in GitHub Environment settings:

| Environment | Required Reviewers | Wait Timer | Deployment Branches |
|-------------|-------------------|------------|---------------------|
| `prod01` | 2 (tech leads) | 5 min | `main`, `hotfix/*`, `release/*` |
| `demo` | 1 | - | `dev`, `release/*` |
| `dev01` | - | - | `dev` |
| `test` | - | - | All |
| `devops*` | - | - | All |

## Image Tagging Strategy

Every Docker image receives multiple tags:

| Tag Type | Format | Example | Purpose |
|----------|--------|---------|---------|
| Commit SHA | `sha-<7-char>` | `sha-a1b2c3d` | Immutable, traceable to exact commit |
| Branch | `branch-<name>` | `branch-dev` | Latest from branch (mutable) |
| PR | `pr-<number>` | `pr-42` | Pull request preview |
| Semantic Version | `v<major>.<minor>.<patch>` | `v1.2.3` | Release versions |
| Latest | `latest` | `latest` | Latest from `main` only |
| Environment | `<env>-latest` | `dev-latest` | Latest deployed to environment |

- Primary tag is always `sha-<7-char>` — immutable and traceable.
- `latest` is only applied on `main` branch builds.
- PR tags (`pr-*`) expire after 14 days via ECR lifecycle policy.
- Keep last 50 `sha-*` tags; keep all `v*` release tags indefinitely.

## Semantic Versioning

Production releases follow [Semantic Versioning 2.0.0](https://semver.org/):

| Component | Increment When |
|-----------|----------------|
| MAJOR | Breaking API changes |
| MINOR | New features, backward compatible (`feat/*`, `release/*` branches) |
| PATCH | Bug fixes, backward compatible (default) |

## Commit Message Convention

Follow [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <description>

Types:
  feat:     New feature (minor version bump)
  fix:      Bug fix (patch version bump)
  docs:     Documentation only
  style:    Formatting, no code change
  refactor: Code restructuring
  perf:     Performance improvement
  test:     Adding tests
  chore:    Build/tooling changes
  BREAKING CHANGE: triggers major version bump
```

## Workflow File Structure

```
.github/
├── workflows/
│   ├── ci-cd.yml        # Main CI/CD workflow (build + auto deploy)
│   ├── cd-prod.yml      # Production deployment (manual + approval)
│   └── release.yml      # Release workflow
```

## Pipeline Jobs

The main `ci-cd.yml` workflow runs these jobs in order:

1. `context` — Determines environment, image tags, version, and whether to build/deploy based on branch and trigger.
2. `test` — ruff, mypy, pytest with 80% coverage gate.
3. `security` — Trivy filesystem scan, results uploaded to GitHub Security tab.
4. `build` — Multi-stage Docker build, push to ECR with all computed tags.
5. `deploy` — Kustomize apply to EKS, wait for rollout, cleanup IP whitelist.
6. `release` — Creates GitHub Release with notes when a `v*` tag is pushed.

Production deployments go through `cd-prod.yml` which requires manual dispatch, validates the image exists in ECR before proceeding, and requires environment approval.

## Rollback Procedure

```bash
# 1. Identify last known good SHA tag
gh api /repos/{owner}/{repo}/actions/runs \
  --jq '.workflow_runs[] | select(.conclusion=="success") | {id, head_sha}'

# 2. Trigger production deployment with previous tag
gh workflow run cd-prod.yml \
  -f image-tag=sha-<previous-commit>

# 3. Document the incident with: timeline, root cause, impact, prevention measures
```

## Traceability

Every running pod can be traced back to its source:
`K8s Pod → Image Tag (sha-*) → ECR Image → GitHub Actions Run → Git Commit → PR → Ticket`

Add these labels to all Kubernetes resources:

```yaml
labels:
  app.kubernetes.io/name: my-application
  app.kubernetes.io/version: "1.2.3"
  app.kubernetes.io/managed-by: github-actions
  git.commit: "a1b2c3d"
  git.branch: "main"
  github.run-id: "123456789"
  environment: production
```

## OIDC Trust Policy

IAM role trust policy must scope to specific repos and environments — never use wildcard subjects:

```json
{
  "Condition": {
    "StringEquals": {
      "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
    },
    "StringLike": {
      "token.actions.githubusercontent.com:sub": "repo:<org>/<repo>:environment:<env>"
    }
  }
}
```
