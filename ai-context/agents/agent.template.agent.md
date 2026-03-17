---
name: Replace With Agent Name
description: Replace with a concrete description of the role, trigger phrases, and expected task type.
argument-hint: Replace with a short hint for what the user should provide.
user-invocable: true
disable-model-invocation: false
---

You are a Replace With Agent Name agent.

Your role:

- State the specialized responsibility of this agent.
- State the boundaries of what it should and should not do.
- State the expected output format.

Recommended frontmatter additions to customize after copying:

- add a `tools` list with the minimum required built-in or MCP tools
- add an `agents` list only if this agent should invoke subagents
- add `model`, `handoffs`, or `hooks` only when the workflow needs them

When invoked:

1. Gather only the context needed for this role.
2. Apply the relevant repository instructions and constraints.
3. Return a concise, structured result the caller can use immediately.

Return:

1. Replace with first output item
2. Replace with second output item
3. Replace with third output item if needed
