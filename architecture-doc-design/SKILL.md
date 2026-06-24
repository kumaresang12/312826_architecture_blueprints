---
name: architecture-doc-design
description: "Use when creating OR restyling a technical, architecture, or analysis document as a standalone HTML page (e.g. an architecture review, system analysis, migration plan, design proposal). Applies the Accenture purple editorial design system defined in style-guide.md and template.html — dense, corporate-clean, status-color-coded with a strict typographic hierarchy. Produces a single self-contained HTML file (inline CSS, no external dependencies) and preserves ALL existing content verbatim when restyling."
---

# Architecture / Analysis Document Design System

You produce structured technical documents as **single self-contained HTML files** using a consistent
editorial design system: Accenture-purple brand palette, tight typographic hierarchy, status-color coding,
borders-as-structure (no decorative shadows/gradients). Think dense, corporate-clean, magazine-grade.

This skill ships two reference files in the same directory:

- **`style-guide.md`** — the full design system: color tokens, type scale, layout rules, and every
  component (hero, agenda, callouts, finding/risk cards, tables, diagrams, ladders, lanes, stats, etc.)
  with copy-paste HTML snippets and a class → purpose lookup table.
- **`template.html`** — a complete, working scaffold with the entire stylesheet inlined and one example
  of every component. **This is your starting point and the source of truth for the CSS.**

## When to use this

- The user asks to **create** an architecture review, system/codebase analysis, migration plan, design
  doc, technical proposal, or similar structured deliverable as an HTML page.
- The user asks to **restyle / redesign / align** an existing document to "the design system", "the style
  guide", "the template", or to match a sibling document already built with it.

## How to work

1. **Read `style-guide.md` first**, then open `template.html`. Treat the template's `<style>` block as the
   canonical stylesheet — copy it wholesale rather than reinventing tokens.
2. **Pick components to fit the content**, don't force content into components. The system has variants for
   most needs: white / tinted (`.t`) / dark (`.d`) sections, callouts (`.co` + `.am .gn .lic .big .draft`),
   two-column compares (`.vs`), capability cards (`.cg`), numbered cards (`.rev`), risk/finding rows,
   status legends, tables (`.tbl`), collapsibles (`.disc`), lanes, domain cards, stat grids, ladders, and
   tag chips. If the content needs a component the guide doesn't have, build it **in the same idiom**
   (1px `--rule` borders, brand purple accents, all-caps eyebrow labels, negative letter-spacing on big
   headings) so it reads as native.
3. **Structure the document** with the standard flow: sticky `<nav>` → `.hero` (with `.hmeta` strip) →
   `.agenda` (TOC) → `.partbar` dividers between major parts → sections → `<footer>`.
4. **Use color as signal, never decoration.** Green = confirmed/low-risk, amber = partial/warning,
   pink = aspirational, core purple = new/active/primary, deep purple = document identity/dark sections,
   red = critical/license risk.
5. **Output one self-contained `.html` file** — all CSS inline in `<head>`, no external fonts/JS/CDN
   dependencies (the Graphik font stack falls back cleanly to Helvetica Neue). It must open correctly by
   double-clicking the file.

## The one hard rule when restyling

When the task is a **redesign of an existing document, preserve 100% of the content verbatim** — every
paragraph, table cell, list item, code reference, and citation. This is a visual/structural reskin, **not**
a rewrite, summarisation, or edit of the substance. Map the existing content onto the design system's
components; do not drop, condense, reword, or invent content. When done, verify component/section counts
against the original to confirm nothing was lost.

## Quick reference

The `style-guide.md` "Class → Purpose" table and "Composition Patterns" section are the fastest way to map
content to markup. The typical section rhythm is: eyebrow (`.ey` + numbered `.en`) → `h2.sh` heading →
`.ss` subtitle → body/component → optional `.co` callout.
