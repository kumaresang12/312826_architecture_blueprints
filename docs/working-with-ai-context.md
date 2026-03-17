# Working with AI Context

Operational guide for consuming, contributing to, and maintaining the shared
`ai-context/` hub.

Use `docs/context-driven-development-guide.md` for the full explanation of
Context-Driven Development, why it matters, and how this repository uses it as
the team's source of truth for GitHub Copilot context.

## Consuming shared context in a repo

Copy only the assets you need from `ai-context/` into the correct destination
under `.github/` in your repository. GitHub Copilot picks them up based on
their location and file type.

| Asset type | Destination in a consumer repo | What it does |
| --- | --- | --- |
| Repo-level instruction template | `.github/copilot-instructions.md` | Global repository guidance |
| `.instructions.md` files | `.github/instructions/` | Scoped instructions Copilot applies automatically |
| `.agent.md` files | `.github/agents/` | Custom agents available in Copilot Chat |
| Hook folders | `.github/hooks/<hook-name>/` | Automated actions triggered during agent sessions |

Start with the smallest useful set, then adapt it for the target repository.

## Recommended consumption flow

1. Identify the problem you want shared context to solve.
2. Select the relevant instruction, agent, or hook from `ai-context/`.
3. Copy it into the matching `.github/` destination.
4. Tailor paths, wording, and scope for the consumer repository.
5. Commit it to the default branch.
6. Validate that Copilot behaves as expected.

## Checking your version

Many shared assets include `version` and `last_updated` fields in frontmatter.
Compare your local copy against the source file in this repository before
refreshing an asset.

Use semantic versioning as a simple guide:

- Patch release for fixes and clarifications
- Minor release for additive guidance
- Major release for breaking changes in structure or intent

## Contributing to the hub

When adding or updating shared context:

1. Make the change under `ai-context/` in this repository.
2. Keep the asset focused on a reusable concern.
3. Follow the existing conventions for the asset type.
4. Add or update `version` and `last_updated` when appropriate.
5. Open a pull request and describe the intent of the change.

Use the template guides for detailed authoring help:

- `ai-context/instructions/INSTRUCTIONS-TEMPLATE-GUIDE.md`
- `ai-context/agents/AGENTS-TEMPLATE-GUIDE.md`
- `ai-context/hooks/HOOKS-TEMPLATE-GUIDE.md`

## Naming conventions

| Type | Convention | Example |
| --- | --- | --- |
| Instructions | `kebab-case.instructions.md` | `cicd-standards.instructions.md` |
| Agents | `kebab-case.agent.md` | `devops-expert.agent.md` |
| Hook folders | `kebab-case/` | `session-auto-commit/` |
| Hook config | `hooks.json` | `hooks.json` |

## What to avoid

- Secrets, credentials, or environment-specific values
- Repo-specific logic that does not generalize across teams
- Temporary experiments that have not been validated
- Blindly copying every available asset into every repository
