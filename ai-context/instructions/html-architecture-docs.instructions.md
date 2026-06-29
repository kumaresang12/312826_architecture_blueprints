---
description: 'Apply the Architecture Doc design system when authoring or restyling technical/architecture/analysis documents as standalone HTML pages'
applyTo: '**/*.html'
version: 1.0.0
last_updated: 2026-06-18
---

## Architecture / Analysis Document Design System

When creating **or** restyling a technical, architecture, or analysis document as a standalone HTML page
(architecture review, system/codebase analysis, migration plan, design proposal, and the like), apply the
shared **Architecture Doc design system**: an Accenture purple editorial style — dense, corporate-clean,
status-color-coded, with a strict typographic hierarchy and borders-as-structure (no decorative shadows or
gradients).

The full system and a working scaffold live in this repository at
[`architecture-doc-design/`](../../architecture-doc-design/):

- `architecture-doc-design/style-guide.md` — color tokens, type scale, layout rules, and every component
  with copy-paste HTML snippets and a class → purpose lookup table.
- `architecture-doc-design/template.html` — a complete scaffold with the entire stylesheet inlined and one
  example of every component. Use it as the starting point and the source of truth for the CSS.
- `architecture-doc-design/SKILL.md` — the equivalent skill definition for agents that consume skills.

### Rules

1. **Read `style-guide.md` first, then start from `template.html`.** Copy the template's inlined `<style>`
   block wholesale — do not reinvent tokens or component CSS.
2. **Output a single self-contained `.html` file** — all CSS inline in `<head>`, no external fonts, JS, or
   CDN dependencies. It must render correctly when opened directly in a browser.
3. **Use color as signal, never decoration** — green = confirmed / low risk, amber = partial / warning,
   pink = aspirational, core purple = new / active / primary, deep purple = document identity / dark
   sections, red = critical / license risk.
4. **Follow the standard document flow** — sticky `nav` → `.hero` → `.agenda` → `.partbar` dividers →
   sections (white / tinted `.t` / dark `.d`) → `footer`. Fit components to the content rather than forcing
   content into components; if a needed component is missing, build it in the same idiom.
5. **When restyling an existing document, preserve 100% of the content verbatim.** This is a visual /
   structural reskin, not a rewrite, summary, or edit. Map the existing content onto the design system's
   components, drop nothing, and verify section/component counts against the original when finished.

### Adapting for your repository

`applyTo` is set to `**/*.html` so Copilot offers this guidance broadly. Narrow it (e.g. `docs/**/*.html`)
if your repository contains application HTML that should not follow this documentation style.
