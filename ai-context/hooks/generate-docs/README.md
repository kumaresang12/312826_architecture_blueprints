---
version: 1.0.0
last_updated: 2026-03-16
---

# Generate Docs Hook

Automatically generates or updates markdown documentation under `docs/` whenever a source file is edited during a Copilot agent session.

## What it does

When a source file changes, Copilot:

1. Reviews the edited file
2. Checks if a corresponding doc exists under `docs/`
3. Creates or updates the doc following the project's markdown standards
4. Does nothing if the documentation is already up to date

The doc path mirrors the source path — `src/app/auth.py` → `docs/src/app/auth.md`.

## Installation

```bash
cp -r generate-docs .github/hooks/
```

Commit to your repo's default branch.

## Trigger scope

By default the hook watches:

```
src/**/*
app/**/*
lib/**/*
**/*.py  **/*.ts  **/*.js  **/*.go  **/*.java
```

Edit `hooks.json` to adjust the `files` glob to match your repo structure.

## Documentation format

Each generated doc includes:

- YAML frontmatter with `description`, `last_updated`, `source_file`
- `## Overview` — what the module does and why
- `## Usage` — code example
- `## API / Interface` — public functions/classes in a table
- `## Configuration` — env vars and config keys
- `## Dependencies` — external services or notable imports
- `## Notes` — edge cases and caveats

## Customisation

Edit `prompt.md` to adjust the documentation structure, add repo-specific sections, or change the output path convention.
