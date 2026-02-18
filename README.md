## Quality Gates and Best Practices

The provided workflow templates enforce several important quality gates to ensure code quality and reliability:

- **Automated Unit/Integration Tests (AUT):**
   - The workflow runs all tests using `pytest`.
   - Test failures will block the build and deployment process.

- **Code Coverage Threshold:**
   - The workflow enforces a minimum code coverage of **80%** (see `--cov-fail-under=80` in the workflow).
   - Builds will fail if coverage drops below this threshold, ensuring sufficient test coverage.

- **Linting:**
   - Code is checked with `ruff` for style and lint errors.
   - Linting issues must be resolved for the workflow to succeed.

- **Type Checking:**
   - The workflow runs `mypy` for static type checking.
   - Type errors are reported and should be addressed, though warnings do not block the build by default.

- **Security Scanning:**
   - The workflow includes a security scan using `trivy` to detect vulnerabilities in dependencies and Docker images.
   - Results are uploaded for review and should be monitored regularly.

These gates help maintain high code quality, security, and reliability in your deployments. Adjust thresholds and tools as needed for your project, but do not remove these checks without a strong justification.
# Workflow Template Usage Guide

This repository provides reusable GitHub Actions workflow templates for Python FastAPI projects. Follow these instructions to copy and use the workflow in your own repository.

## How to Use This Workflow Template

1. **Copy Workflow Files**
   - Copy the desired workflow YAML files from `.github/workflows/` (e.g., `py_build-deploy.yml`, `py_build-deploy-reusable.yml`) into the `.github/workflows/` directory of your target repository.
   - If your project structure differs (e.g., not using `python-fastapi` or `src/`), update any paths in the workflow files accordingly.

2. **Project Structure**
   - Ensure your repository contains the expected directories and files (e.g., `src/`, `tests/`, `Dockerfile`, `k8s/` manifests) as referenced in the workflow.

3. **Required GitHub Repository Settings**
   - **GitHub Environments:**
     - Define environments in your repository settings (e.g., `devops11`, `devops15`, `dev01`).
     - Add required environment variables (such as `AWS_ACCOUNT_ID`, `AWS_REGION`) to each environment.
   - **Secrets and Variables:**
     - Store any additional secrets or variables needed by the workflow in the repository or environment settings.
   - **OIDC Permissions:**
     - Ensure your repository is allowed to assume the required AWS IAM role via GitHub OIDC (OpenID Connect) for deployments.
     - The IAM role trust policy must include your repository and environment.

4. **Required Repository Integrations**
   - The workflow depends on reusable actions and workflows from the `312826_ci-cd` repository. No additional setup is needed if you use the provided `uses:` references.
   - If you fork or rename the `312826_ci-cd` repository, update the `uses:` lines in your workflow files accordingly.

5. **Customizing the Workflow**
   - Adjust workflow inputs, environment names, and build/deploy parameters as needed for your project.
   - Review and update Docker image names, Kubernetes namespaces, and manifest paths if your project uses different values.

6. **Testing the Workflow**
   - Trigger the workflow using `workflow_dispatch` or by pushing changes to the repository.
   - Monitor workflow runs in the GitHub Actions tab and review logs for any errors or required adjustments.

## Troubleshooting
- If the workflow fails due to missing permissions or environment variables, double-check your repository and environment settings.
- Ensure all referenced files and directories exist in your project.
- For AWS deployment, verify that OIDC integration and IAM role trust relationships are correctly configured.

## Support
For questions or issues, contact the template maintainer or refer to the documentation in the `312826_ci-cd` repository.
