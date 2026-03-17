# Context-Driven Development Guide for GitHub Copilot

## Overview

Context-Driven Development, or CDD, is the practice of treating AI context as a
first-class engineering asset.

Instead of relying on every developer to prompt GitHub Copilot differently,
CDD gives Copilot structured, versioned, reviewable context that reflects how
the team actually builds software. That context lives in source control,
evolves through pull requests, and can be reused across repositories.

In this repository, CDD is implemented through the shared assets under
`ai-context/`. This repository acts as the central hub and source of truth for
the team's reusable GitHub Copilot context.

## What CDD Means in Practice

Without CDD, GitHub Copilot depends heavily on the local prompt, partial code
visible in the editor, and whatever assumptions the model makes from nearby
files. That often leads to inconsistent output across developers and across
repositories.

With CDD, teams move the important guidance out of ad hoc prompts and into
maintained artifacts such as:

- Instructions that define standards and constraints
- Agents that provide specialized behavior for common workflows
- Hooks that automate session-level actions and guardrails

The result is not perfect automation and it is not a guarantee that Copilot
will always be correct. It is a way to make Copilot more consistent, more
aligned to team standards, and easier to govern.

## Why CDD Is Valuable

CDD is useful because it improves both engineering consistency and operational
clarity.

### Better consistency

When standards live in reusable instruction files, Copilot is more likely to
produce output that matches the team's naming, architecture, CI/CD, security,
and platform conventions.

### Faster onboarding

New repositories and new engineers do not need to rediscover the same
standards through tribal knowledge. They can start from shared context that has
already been reviewed and refined.

### Lower prompt drift

If every developer writes their own prompts to describe the same rules, the
rules will drift. CDD reduces that drift by encoding the baseline once and
reusing it.

### Reviewable AI behavior

Shared AI context is visible in version control. Teams can review what
Copilot is being told, improve it over time, and understand why suggestions are
being steered in a particular direction.

### Easier reuse across repositories

A team can define a naming standard, a CI/CD standard, or a specialized agent
once and then adapt it across multiple consumer repositories rather than
starting from scratch every time.

## This Repository's Role

This repository is the team's central hub for reusable AI context.

The assets under `ai-context/` are source material for GitHub Copilot
customization. They are maintained here so they can be reviewed, versioned,
improved, and shared across projects.

That distinction matters:

- Files under `ai-context/` are not automatically active Copilot
  configuration for this repository
- Consumer repositories adopt them by copying and adapting them into their own
  GitHub customization folders under `.github/`
- This repository provides the baseline and the governance model, not a global
  runtime configuration

In other words, this repo is the upstream source of truth. Consumer repos are
responsible for choosing which assets to adopt and how to tailor them to their
own language, platform, and delivery model.

## The Shared AI Context Model

The current shared context model in this repository is built around three asset
types:

1. Instructions
2. Agents
3. Hooks

Each one solves a different problem.

### Instructions

Instructions define how Copilot should behave when working in a repository or
on a matching set of files.

Use instructions when you want to encode standards, constraints, architecture
rules, naming conventions, or platform expectations.

Current examples in this repository include:

- `ai-context/instructions/naming-standards.instructions.md`
- `ai-context/instructions/cicd-standards.instructions.md`
- `ai-context/instructions/devops-core-principles.instructions.md`
- `ai-context/instructions/kubernetes-deployment-best-practices.instructions.md`
- `ai-context/instructions/markdown.instructions.md`

The templates and authoring guidance for this asset type live in
`ai-context/instructions/INSTRUCTIONS-TEMPLATE-GUIDE.md`.

### Agents

Agents define specialized Copilot personas for specific tasks.

Use agents when the team has recurring workflows that benefit from a dedicated
role, explicit boundaries, and a constrained toolset. Agents are especially
useful when a task needs repeatable behavior beyond generic chat assistance.

Current examples in this repository include:

- `ai-context/agents/devops-expert.agent.md`
- `ai-context/agents/terraform.agent.md`

The templates and authoring guidance for this asset type live in
`ai-context/agents/AGENTS-TEMPLATE-GUIDE.md`.

### Hooks

Hooks allow Copilot-driven workflows to trigger automation at defined points in
an agent session.

Use hooks when you want to automate an action or enforce a guardrail around
session events. Hooks are more operationally sensitive than instructions or
agents because they can make changes or trigger commands automatically.

Current examples in this repository include:

- `ai-context/hooks/generate-docs/README.md`
- `ai-context/hooks/session-auto-commit/README.md`

The templates and authoring guidance for this asset type live in
`ai-context/hooks/HOOKS-TEMPLATE-GUIDE.md`.

## How Consumer Repositories Implement CDD

Consumer repositories implement CDD by copying and adapting assets from
`ai-context/` into the appropriate GitHub Copilot customization locations under
`.github/`.

The target structure is:

```text
.github/
├── copilot-instructions.md
├── instructions/
├── agents/
└── hooks/
```

The mapping is straightforward:

| Source in this repo | Consumer repo destination | Purpose |
| --- | --- | --- |
| `ai-context/instructions/*.instructions.md` | `.github/instructions/` | File-scoped or domain-scoped rules |
| `ai-context/instructions/copilot-instructions.template.md` | `.github/copilot-instructions.md` | Repo-level global guidance |
| `ai-context/agents/*.agent.md` | `.github/agents/` | Specialized Copilot agents |
| `ai-context/hooks/<hook-name>/` | `.github/hooks/<hook-name>/` | Session automation and controls |

The important rule is copy and adapt, not copy blindly.

A shared asset should provide a strong baseline, but a consumer repository may
need to adjust naming, paths, environments, or scope so the asset matches the
repo it is being installed into.

## Recommended Adoption Approach

Teams should adopt CDD incrementally.

### Start small

A good starting point for most repositories is:

- One repo-level instruction file for high-level repository context
- One to three scoped instruction files that reflect the most important shared
  standards
- No hooks initially unless there is a clear operational need

This gives the team immediate value without introducing unnecessary complexity.

### Add specialized agents when there is a repeated workflow

Agents should be added when a team repeatedly performs a domain-specific task
that benefits from a dedicated Copilot persona.

Examples:

- A platform-heavy repository may benefit from a DevOps-focused agent
- A Terraform-heavy repository may benefit from a Terraform-specific agent

Do not add agents just because they exist. Add them when they solve a real and
recurring problem.

### Treat hooks as opt-in automation

Hooks should be adopted only after the team has reviewed the operational and
trust implications.

For example:

- The generate-docs hook is useful when the team wants documentation to stay
  close to code changes
- The session auto-commit hook has side effects and should only be enabled when
  the team explicitly accepts that behavior

Hooks are powerful, but they are not the default first step.

## Example Adoption Workflow

A consumer repository that wants to start using CDD with GitHub Copilot can
follow this sequence:

1. Define the repository-level baseline
2. Select the most relevant shared instruction files
3. Copy those assets into the correct `.github/` destination for their type
4. Adjust scope, wording, and paths for the target repository
5. Commit the configuration to the default branch
6. Validate how Copilot behaves in common engineering tasks
7. Add agents or hooks only if the team has a clear use case
8. Periodically compare local copies against the source versions in this repo

A practical example might look like this:

- A service repository adopts the naming standards instruction and the CI/CD
  standards instruction
- It creates a repo-level instruction file describing the service domain,
  languages, and architectural constraints
- It skips hooks at first
- Later, it adds a DevOps-focused agent when release engineering tasks become
  frequent
- It reviews upstream changes in the shared source files every quarter and
  selectively updates local copies

## Governance and Versioning

Shared AI context should be managed like any other engineering standard.

That means:

- Changes should be reviewed through pull requests
- Shared files should remain focused and reusable
- Version information should be maintained in frontmatter where applicable
- Consumer repositories should track which version of an asset they are using

This repository already uses version metadata in many shared assets. That
versioning helps teams understand whether a local copy is behind the current
source.

The operating model is:

1. Improve the shared source in this repository
2. Review and merge the change
3. Update version metadata when appropriate
4. Let consumer repositories selectively adopt the new version

This avoids hidden changes and makes the rollout of AI context explicit.

## What Belongs in Shared Context

Shared context should contain guidance that is reusable across multiple
repositories or teams.

Good candidates include:

- Naming conventions
- CI/CD standards
- Architecture principles
- Kubernetes delivery expectations
- Documentation standards
- Specialized agent behaviors for common delivery domains
- Reusable hook patterns that teams can intentionally opt into

## What Does Not Belong in Shared Context

Shared context should not contain material that is too specific, too sensitive,
or too temporary.

Avoid putting these things into shared assets:

- Secrets or credentials
- Environment-specific values that only apply to one repository
- Repo-specific logic that does not generalize
- Temporary experiments that have not been validated
- Overly broad instructions that try to govern everything in one file
- Automation with side effects that has not been reviewed by the team

The central hub should stay clean, reusable, and governed.

## Common Mistakes to Avoid

### Treating the central hub as active configuration

The assets under `ai-context/` are source templates and examples. They only
become active in a consumer repository after they are copied and installed into
the appropriate `.github/` locations.

### Copying everything by default

A repository does not need every instruction, every agent, and every hook.
Adopt only what is relevant.

### Skipping local adaptation

Shared context is a baseline, not a substitute for repository-specific
thinking. Consumer repositories should tailor wording, scope, and file patterns
as needed.

### Letting copied assets go stale

If a team copies shared assets once and never reviews updates, the local
context will drift away from the maintained baseline.

### Using hooks too casually

Hooks can automate valuable behavior, but they can also introduce risk. Teams
should understand exactly what a hook does before enabling it.

## Relationship to the Other Documentation

This guide explains the CDD concept and the implementation model used by this
repository.

Use `docs/working-with-ai-context.md` as the more operational companion for
consuming, contributing to, and maintaining assets in the shared hub.

Use `README.md` for the high-level repository overview.

Use the template guides under `ai-context/` when creating or customizing a
specific instruction, agent, or hook.

## Summary

Context-Driven Development gives teams a practical way to make GitHub Copilot
more aligned, more consistent, and more reusable across repositories.

In this repository, that model is implemented through the shared assets under
`ai-context/`. The hub provides reusable instructions, agents, and hooks that
can be copied and adapted into consumer repositories.

The goal is not to replace engineering judgment. The goal is to encode what the
team already knows into maintainable context so Copilot can work with that
context consistently.

That is the purpose of this repository as a central hub for shared AI context.
