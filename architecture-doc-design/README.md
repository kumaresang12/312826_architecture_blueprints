# Architecture Doc Design System

A reusable design system — and an AI **skill** — for producing structured technical documents as
**single self-contained HTML files**: architecture reviews, system/codebase analyses, migration plans,
design proposals, and similar deliverables.

The look is dense, editorial, and corporate-clean: an Accenture purple brand palette, a strict typographic
hierarchy, status-color coding, and borders-as-structure (no decorative shadows or gradients). It is
**product-agnostic** — there is no business logic or product-specific content here, only the design system
and guidance for applying it.

## What's in here

| File | Purpose |
| --- | --- |
| `SKILL.md` | The skill definition. Tells an AI agent when and how to apply the design system. |
| `style-guide.md` | The full design system: color tokens, type scale, layout rules, and every component with copy-paste HTML snippets + a class → purpose lookup table. |
| `template.html` | A complete, working scaffold with the entire stylesheet inlined and one example of every component. The starting point and the source of truth for the CSS. |

## How to use it

### As a human

1. Open `template.html` in a browser to see the system.
2. Copy it as your starting point; read `style-guide.md` for the component catalogue.
3. Replace the example content with yours, keeping all CSS inline so the file stays self-contained
   (it must open by double-clicking — no external fonts, JS, or CDN dependencies).

### As an AI skill (Claude Code / Copilot)

Drop the folder where your agent discovers skills (e.g. `~/.claude/skills/architecture-doc-design/`), or
point your assistant at `SKILL.md`. The skill activates when you ask to **create** a technical/architecture
document, or to **restyle / align** an existing one to this design system.

A companion GitHub Copilot instruction pointer lives at
[`../ai-context/instructions/html-architecture-docs.instructions.md`](../ai-context/instructions/html-architecture-docs.instructions.md) —
copy it into a consumer repo's `.github/instructions/` to have Copilot apply the system automatically.

## The one hard rule when restyling

When redesigning an **existing** document, **all content is preserved verbatim** — this is a visual reskin,
never a rewrite. The agent maps existing content onto the design system's components and verifies nothing
was dropped.

## Design principles (summary)

- **No decorative fluff** — every visual element carries information (color = status, border = structure,
  size = hierarchy).
- **Purple is signal, not decoration** — it marks things that matter (headings, IDs, active states).
- **All-caps eyebrow labels + large headlines** — the signature pairing throughout.
- **Borders as structure** — 1px rule borders define cards, rows, and grids instead of shadows/gradients.

See `style-guide.md` for the complete specification.
