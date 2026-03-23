---
applyTo: '**'
description: 'Naming conventions for AWS resources, Kubernetes manifests, and Terraform. Covers resource naming pattern, mandatory tags, and environment variable standards.'
version: 1.0.0
last_updated: 2026-03-16
---

# Naming Standards

All resource names, tags, and environment variables follow a consistent convention across every environment and AWS account. Copilot must apply these standards when generating infrastructure code, Kubernetes manifests, Terraform, or any resource definition.

## Environment Variables

These are defined in GitHub per environment:

| Variable | Allowed Values | Notes |
|----------|---------------|-------|
| `AWS_ACCOUNT_NAME` | `sandbox`, `engineering`, `production` | Case insensitive |
| `AWS_REGION` | `us-east-1`, `us-west-2` | |
| `ENVIRONMENT_TYPE` | `production`, `test`, `sandbox`, `development` | |
| `CLIENT_ID` | `riai`, `boi` | Max 4 characters, keep short |
| `PRODUCT` | `riai` | |
| `OWNER` | `RI.AI SRE Devops Team` | |
| `MANAGED_BY` | `Engineering Team` | Optional, defaults to `SRE IAC DevOps` |

## Resource Tagging

Apply these tags to every AWS resource without exception:

```
EnvironmentName: <environment>
EnvironmentType: <ENVIRONMENT_TYPE>
ClientId:        <CLIENT_ID>
Project:         <PRODUCT>
Owner:           <OWNER>
ManagedBy:       <MANAGED_BY>
```

- `ManagedBy` defaults to `SRE IAC DevOps` when not explicitly set.
- Tags are mandatory — resources without tags are non-compliant.

## Resource Naming Convention

```
${environment}-${CLIENT_ID}[-${functional_identifier}][-${resource_type}]
```

| Segment | Required | Notes |
|---------|----------|-------|
| `${environment}` | ✅ | e.g. `devops03`, `dev01`, `prod01` |
| `${CLIENT_ID}` | ✅ | Max 4 chars, e.g. `riai` |
| `${functional_identifier}` | Only if >1 resource of same type | Omit for the common/default resource. Keep it short. |
| `${resource_type}` | Recommended | 2–3 chars, follow AWS short codes (e.g. `eks`, `s3`, `tg`, `sg`) |

### Rules

- Omitting `functional_identifier` implies the resource is the common/default one for that type.
- Omitting `resource_type` is only acceptable when the name itself is self-evident or the resource is externally visible and a cleaner name is justified.
- All segments lowercase, hyphen-separated.
- No underscores, no camelCase, no dots in resource names.

## Examples

| Resource | Name | Notes |
|----------|------|-------|
| S3 bucket | `devops03-riai-marketplace-s3` | marketplace-specific bucket |
| S3 bucket (external) | `devops03-riai-canvas` | externally visible, type code omitted intentionally |
| EKS cluster | `devops03-riai-eks` | common/default EKS cluster |
| EKS cluster (future) | `devops03-riai-marketplace-eks` | dedicated cluster for marketplace |
| Target group | `devops03-keycloak-tg` | keycloak target group |
| Target group | `devops03-temporal-tg` | temporal target group |
