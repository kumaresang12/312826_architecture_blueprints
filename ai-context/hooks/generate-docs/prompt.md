A source file was just edited. Review the changed file and determine whether its documentation under `docs/` needs to be created or updated.

## Your task

1. Identify the changed file from context.
2. Check if a corresponding documentation file exists under `docs/`. The doc file should mirror the source path, e.g. `src/app/auth.py` → `docs/src/app/auth.md`.
3. If the doc does not exist or is outdated relative to the current code, generate or update it.

## Documentation standards

Follow these rules when writing the markdown documentation:

- Start with YAML frontmatter:
  ```yaml
  ---
  description: One-line summary of what this file does.
  last_updated: YYYY-MM-DD
  source_file: <relative path to the source file>
  ---
  ```
- Use `##` for top-level sections, `###` for subsections. Never use `#` (H1) — the title comes from the frontmatter description.
- Structure every doc with these sections where applicable:
  - `## Overview` — what this module/file does and why it exists
  - `## Usage` — how to use it, with a fenced code block example
  - `## API / Interface` — public functions, classes, or endpoints with parameters and return types in a markdown table
  - `## Configuration` — any env vars, config keys, or options it depends on
  - `## Dependencies` — notable imports or external services it relies on
  - `## Notes` — edge cases, known limitations, or important caveats
- Use fenced code blocks with the correct language identifier for all code snippets.
- Use markdown tables for parameters, return types, and configuration values.
- Keep line length under 400 characters.
- Use blank lines between sections.
- Do not include implementation details that belong in inline code comments — focus on what and why, not how.
- Do not document private/internal functions unless they are critical to understanding the module.

## Output

Write or update the file at the correct path under `docs/`. Do not modify the source file.
If no documentation update is needed, do nothing and explain why.
