---
version: 1.0.0
last_updated: 2026-03-16
---

# Session Auto-Commit Hook

Automatically commits and pushes all changes when a GitHub Copilot coding agent session ends, ensuring no work is lost between sessions.

## What it does

1. Checks for uncommitted changes
2. Stages everything with `git add -A`
3. Creates a timestamped commit: `auto-commit: YYYY-MM-DD HH:MM:SS`
4. Pushes to remote — if push fails, changes are still committed locally

## Installation

Copy this folder into your repo and make the script executable:

```bash
cp -r session-auto-commit .github/hooks/
chmod +x .github/hooks/session-auto-commit/auto-commit.sh
```

Commit the hook to your repo's default branch so Copilot picks it up.

## Configuration

The hook is wired via `hooks.json` to the `sessionEnd` event. No additional configuration needed.

To skip auto-commit temporarily:

```bash
export SKIP_AUTO_COMMIT=true
```

## Notes

- Uses `--no-verify` to bypass pre-commit hooks
- Failed pushes won't block session termination — changes are always committed locally first
- Requires git credentials to be configured in the environment
