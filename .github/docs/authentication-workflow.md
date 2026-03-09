# Authentication and Secrets Management in Bootstrap and Ongoing Workflows

## Overview
This document explains the authentication mechanisms used in our infrastructure workflows, focusing on the transition from initial key/secret-based authentication during bootstrap to OIDC-based authentication with least privilege for all subsequent operations. This approach ensures both secure bootstrapping and robust, scalable, and auditable access control for ongoing workflows.

---

## 1. Background

### 1.1. Bootstrap Workflow
- **Workflow Name:** `OT IAM Bootstrap` (`ot_iam_bootstrap.yml`)
- **Purpose:** The bootstrap workflow is responsible for the initial provisioning of cloud resources, such as setting up foundational IAM roles, policies, and service accounts.
- **Authentication:** During this phase, we use static AWS access keys and secrets. These credentials are typically generated for a tightly controlled, short-lived admin user or automation principal.
- **Used Secrets:**
  - `AWS_<ACCOUNT_NAME>_ACCESS_KEY_ID`
  - `AWS_<ACCOUNT_NAME>_SECRET_ACCESS_KEY`
  - Example values: `AWS_SANDBOX_ACCESS_KEY_ID`, `AWS_SANDBOX_SECRET_ACCESS_KEY`, `AWS_ENGINEERING_ACCESS_KEY_ID`, etc.
- **Reason:** At this stage, no federated identity or OIDC trust relationships exist yet, so static credentials are required to create the initial resources.

### 1.2. Ongoing Workflows
- **Purpose:** After bootstrap, all further workflows (e.g., CI/CD, application deployments, infrastructure updates) operate in an environment where OIDC trust and roles are established.
- **Authentication:** These workflows use OIDC (OpenID Connect) to assume roles with the minimum set of permissions required for their tasks (least privilege principle).
- **OIDC Role Name:** `github-actions-deploy`
- **Role Definition:** The role is created and managed in the AWS account and is assumed by GitHub Actions via OIDC federation. See `aws/iam-bootstrap/main.tf` and `aws/iam-bootstrap/variables.tf` for details.
- **Policies Used:**
  - Managed policies and custom inline policies can be attached to the role. The specific policies are defined in the `managed_policy_arns` and `inline_policies` variables in `aws/iam-bootstrap/main.tf`.
  - For EKS clusters, the role is associated with `AmazonEKSAdminPolicy` and `AmazonEKSClusterAdminPolicy` (see `aws/foundation/modules/eks/riai_specific.tf`).
  - Additional policies can be found in `aws/iam-policies/`.
- **Reason:** OIDC enables short-lived, auditable, and scoped credentials, reducing the risk of credential leakage and privilege escalation.

---

## 2. Key/Secret Usage in Bootstrap
- **How:**
  - Credentials are injected into the bootstrap workflow via secure means (e.g., CI/CD secrets, environment variables).
  - Used only for the duration of the bootstrap process.
  - Access is tightly restricted and monitored.
- **Security Considerations:**
  - Keys are rotated or deleted immediately after bootstrap.
  - Access is logged and reviewed.
  - No static credentials are stored in code or long-lived environments.

---

## 3. OIDC and Least Privilege in Ongoing Workflows
- **How:**
  - Workflows authenticate using OIDC tokens issued by a trusted identity provider (e.g., GitHub Actions, Azure AD, etc.).
  - OIDC tokens are exchanged for temporary AWS credentials via IAM roles with trust policies.
  - Each workflow assumes only the role(s) necessary for its specific tasks.
- **Benefits:**
  - No long-lived secrets or keys are required.
  - Credentials are short-lived and automatically expire.
  - Fine-grained access control and auditability.
  - Supports the principle of least privilege.

---

## 4. Best Practices
- **Bootstrap:**
  - Use dedicated, short-lived credentials.
  - Rotate or revoke credentials after use.
  - Limit permissions to only what is required for initial setup.
- **Ongoing Workflows:**
  - Use OIDC for all automation and CI/CD.
  - Define granular IAM roles for each workflow.
  - Regularly review and update permissions.
  - Monitor and audit all role assumptions and actions.

---

## 5. Summary
- **Bootstrap:** Static key/secret required for initial setup only.
- **Ongoing:** OIDC-based, least-privilege, short-lived credentials for all further operations.
- **Goal:** Secure, auditable, and maintainable authentication and authorization across all workflows.

---

For implementation details, see the relevant Terraform modules and CI/CD pipeline configurations in this repository.
