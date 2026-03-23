---
version: 1.0.0
last_updated: 2026-03-16
---

# Instructions Template Guide

This folder contains reusable GitHub Copilot instruction files. Copy and adapt them into your repo under `.github/instructions/`.

## What are Copilot Instructions?

Instruction files tell GitHub Copilot how to behave when working in your repo. They encode your team's standards, conventions, and constraints so Copilot applies them consistently without needing to be prompted each time.

## Available Templates

| File | Purpose |
|------|---------|
| `copilot-instructions.template.md` | Repo-level global instructions (no frontmatter scope) |
| `file-instructions.template.instructions.md` | File-scoped instructions applied to matching paths |

## Two Types of Instruction Files

### 1. Repo-level instructions (`copilot-instructions.md`)

A single file placed at `.github/copilot-instructions.md`. Copilot applies it globally across the entire repo. Use it for high-level context: what the repo does, primary languages, global conventions.

```markdown
# Repository Instructions

- Describe the repo purpose in one or two lines.
- List primary languages and frameworks.
- State conventions that apply everywhere.
- Call out forbidden patterns or architectural constraints.
```

### 2. File-scoped instructions (`.instructions.md`)

Files placed in `.github/instructions/` with an `applyTo` glob in frontmatter. Copilot applies them only when working on matching files. Use for domain-specific rules.

```markdown
---
applyTo: "**/*.py"
description: "Python-specific coding standards"
---

- Use structlog for all logging.
- Prefer httpx over requests for HTTP calls.
```

## Creating a New Instruction File

1. Copy the appropriate template from this folder
2. Place it in `.github/instructions/` in your repo
3. Set `applyTo` to the file glob you want to target
4. Write clear, directive rules — one rule per bullet, no ambiguity
5. Add frontmatter `version` and `last_updated`
6. Commit to your repo's default branch

## Frontmatter Fields

| Field | Required | Description |
|-------|----------|-------------|
| `applyTo` | ✅ | Glob pattern for files these instructions apply to. Use `'**'` for all files |
| `description` | ✅ | What these instructions cover — shown in Copilot UI |
| `version` | Recommended | Semver for tracking updates across repos |
| `last_updated` | Recommended | Date of last change |

## applyTo Patterns

| Pattern | Applies To |
|---------|-----------|
| `'**'` | All files in the repo |
| `'**/*.py'` | All Python files |
| `'**/k8s/**'` | All files under any k8s folder |
| `'.github/workflows/**'` | All GitHub Actions workflows |
| `'**/*.tf'` | All Terraform files |

## Writing Good Instructions

- Be directive, not descriptive — tell Copilot what to do, not what things are
- One rule per bullet point
- Include the "why" only when it helps Copilot make better tradeoffs
- Pair a preferred pattern with an avoided pattern when useful
- Keep files focused on a single domain — split rather than grow

## Current Instructions in this Repo

| File | Scope | Covers |
|------|-------|--------|
| `naming-standards.instructions.md` | `'**'` | Resource naming, tagging, env variables |
| `cicd-standards.instructions.md` | `'**'` | Pipeline structure, branching, environments, image tagging |
| `devops-core-principles.instructions.md` | `'**'` | CALMS framework, DORA metrics |
| `kubernetes-deployment-best-practices.instructions.md` | `'**'` | K8s manifests, security, observability |
