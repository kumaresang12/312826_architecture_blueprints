---
version: 1.0.0
last_updated: 2026-03-16
---

# Hooks Template Guide

This folder contains reusable GitHub Copilot hook templates. Copy and adapt them into your repo under `.github/hooks/`.

## What are Copilot Hooks?

Hooks are scripts that GitHub Copilot triggers automatically on specific events during a coding agent session. They allow you to enforce standards, automate tasks, and integrate with your toolchain without manual intervention.

## Available Templates

| File | Purpose |
|------|---------|
| `hook.template.json` | Base `hooks.json` config wiring an event to a script |
| `hook-script.template.ps1` | PowerShell script template for hook logic |
| `session-auto-commit/` | Ready-to-use hook that auto-commits at session end |

## Hook Events

| Event | Triggers When |
|-------|--------------|
| `sessionStart` | A Copilot agent session begins |
| `sessionEnd` | A Copilot agent session ends |
| `PreToolUse` | Before Copilot executes a tool |
| `PostToolUse` | After Copilot executes a tool |

## Creating a New Hook

1. Create a folder under `.github/hooks/<your-hook-name>/`
2. Copy `hook.template.json` → rename to `hooks.json`, update the event and script path
3. Copy `hook-script.template.ps1` (or write a `.sh` equivalent), implement your logic
4. Make the script executable: `chmod +x your-script.sh`
5. Commit to your repo's default branch

## hooks.json Structure

```json
{
  "version": 1,
  "hooks": {
    "<EventName>": [
      {
        "type": "command",
        "windows": "powershell -File .github/hooks/<name>/script.ps1",
        "linux": ".github/hooks/<name>/script.sh",
        "osx": ".github/hooks/<name>/script.sh",
        "timeoutSec": 30
      }
    ]
  }
}
```

## Hook Script Contract

For `PreToolUse` hooks, the script receives a JSON payload via stdin and must return a JSON response:

```json
{ "continue": true }
```

To block the tool execution:

```json
{ "continue": false, "systemMessage": "Reason for blocking" }
```

For `PostToolUse`, `sessionStart`, and `sessionEnd` hooks, no response is required.

## Tips

- Keep hook scripts fast — they run inline with the agent session
- Use `timeoutSec` to prevent hanging sessions
- Test scripts locally before committing
- Set `SKIP_<HOOK_NAME>=true` as an escape hatch for bypassing hooks when needed
