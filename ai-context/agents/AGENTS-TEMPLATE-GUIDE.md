---
version: 1.0.0
last_updated: 2026-03-16
---

# Agents Template Guide

This folder contains reusable GitHub Copilot agent definitions. Copy and adapt them into your repo under `.github/agents/`.

## What are Copilot Agents?

Agents are custom personas you define for GitHub Copilot Chat. Each agent has a specific role, a set of tools it can use, and instructions that shape its behaviour. Users invoke them by name in Copilot Chat to get specialised assistance for a task.

## Available Templates

| File | Purpose |
|------|---------|
| `agent.template.agent.md` | Base agent definition to copy and customise |
| `devops-expert.agent.md` | Ready-to-use DevOps infinity loop specialist |

## Creating a New Agent

1. Copy `agent.template.agent.md` to a new file: `<your-agent-name>.agent.md`
2. Place it in `.github/agents/` in your repo
3. Fill in the frontmatter fields (see below)
4. Write the agent's role, boundaries, and expected output
5. Commit to your repo's default branch

## Agent File Structure

```markdown
---
name: Agent Display Name
description: What this agent does and when to use it.
argument-hint: Short hint shown to the user when invoking.
user-invocable: true
tools: ['codebase', 'edit/editFiles', 'terminalCommand']
---

You are a [role] agent.

Your role:
- Specialised responsibility
- What it should NOT do
- Expected output format

When invoked:
1. Gather only the context needed
2. Apply relevant constraints
3. Return a concise, structured result

Return:
1. First output item
2. Second output item
```

## Frontmatter Fields

| Field | Required | Description |
|-------|----------|-------------|
| `name` | ✅ | Display name shown in Copilot Chat |
| `description` | ✅ | What the agent does — used for discovery |
| `argument-hint` | ✅ | Short prompt hint shown to the user |
| `user-invocable` | ✅ | Set `true` so users can invoke it directly |
| `tools` | Recommended | List of tools the agent is allowed to use |
| `model` | Optional | Override the default model if needed |
| `disable-model-invocation` | Optional | Set `true` for pure tool-execution agents |

## Available Tools

| Tool | Purpose |
|------|---------|
| `codebase` | Read and search the codebase |
| `edit/editFiles` | Create and modify files |
| `terminalCommand` | Run shell commands |
| `search` | Web and documentation search |
| `githubRepo` | Query GitHub repository data |
| `runCommands` | Execute commands in the workspace |
| `runTasks` | Run defined workspace tasks |

## Tips

- Keep agents focused on a single domain — avoid general-purpose agents
- Define clear boundaries (what the agent should NOT do) to prevent scope creep
- List only the tools the agent actually needs — least privilege applies here too
- The `description` field is what helps users discover the right agent, make it specific
- Test your agent by invoking it in Copilot Chat before committing
