# HTML Document Style Guide
> A design system for structured technical/analytical documents. Dense, editorial, corporate-clean. Accenture-purple brand palette with a strict typographic hierarchy.

---

## 1. Design Principles

- **No decorative fluff.** Every visual element carries information (color = status, border = structure, size = hierarchy).
- **Compressed but breathable.** Tight font-size scale (9px labels → 62px hero), generous section padding.
- **Purple is signal, not decoration.** Purple (`--core`, `--dark`, `--dp`) marks things that matter — headings, IDs, active states.
- **All-caps labels + large headlines.** The two-tone pairing of a tiny uppercase eyebrow with a heavy headline is the signature move throughout.
- **Borders as structure.** 1px `--rule` borders define cards, rows, and grids instead of shadows or gradients.

---

## 2. Color Tokens (`--css-variables`)

```css
:root {
  /* Brand purples (light → deep) */
  --dp:   #460073;   /* deep purple — headings, dark bg elements */
  --dark: #7500C0;   /* mid purple — secondary text on light bg */
  --core: #A100FF;   /* core purple — accent, tags, active borders */
  --lp:   #C2A3FF;   /* light purple — text on dark sections */
  --llp:  #E6DCFF;   /* lightest purple — chip/tag backgrounds, code bg */

  /* Neutrals */
  --black: #000;
  --tb:    #333;     /* text body */
  --ts:    #666;     /* text secondary */
  --mg:    #818180;  /* mid grey — muted labels */
  --lg:    #CFCFCF;  /* light grey — inactive borders */
  --ow:    #F1F1EF;  /* off-white — alternate section bg */
  --white: #FFF;
  --rule:  #E5E5E3;  /* divider lines */

  /* Status colors */
  --pink:  #FF50A0;  /* aspirational / pink status */
  --green: #00A86B;  /* real / confirmed / low-risk */
  --amber: #F59E0B;  /* partial / warning */
  --blue:  #224BFF;  /* informational (rarely used) */
}
```

**Status color usage pattern:**
| Color | Meaning |
|-------|---------|
| Green `#00A86B` | Confirmed, real, low risk, reuse |
| Amber `#F59E0B` | Partial, warning, medium risk, needs hardening |
| Pink `#FF50A0` | Aspirational, speculative |
| Core purple `#A100FF` | New, active, primary CTA |
| Deep purple `#460073` | Document identity, dark backgrounds |

---

## 3. Typography

**Font stack:**
```css
--font: 'Graphik', 'Graphik Web', 'Helvetica Neue', Helvetica, Arial, sans-serif;
```
(Graphik is a licensed sans-serif; falls back cleanly to Helvetica Neue.)

**Scale (smallest → largest):**

| Use | Size | Weight | Treatment |
|-----|------|--------|-----------|
| Label / eyebrow | 9–11px | 700 | ALL-CAPS, `letter-spacing: .08–.16em` |
| Caption / hint | 12px | 400 | Italic, `--ts` color |
| Table / chip text | 13px | 400–600 | Normal |
| Body copy | 14–16px | 400 | `line-height: 1.55` |
| Subtitle / lead | 17–18px | 600 | `letter-spacing: -.01em` |
| Section heading | 40px | 700 | `letter-spacing: -.025em` |
| Part title | 34px | 700 | `letter-spacing: -.03em` |
| Hero headline | 62px | 700 | `line-height: .99`, `letter-spacing: -.04em` |

**Key rules:**
- Negative letter-spacing on all large headings (creates editorial compression).
- `line-height: 1.05` or less on H1/H2 — tight, magazine-style.
- Body text: `line-height: 1.55`.
- `-webkit-font-smoothing: antialiased` on body.

---

## 4. Layout System

### Page container
```css
section { max-width: 1480px; margin: 0 auto; padding: 68px 64px; }
```

### Section variants
Three section background modes:
- **Default** (white) — `<section id="...">`
- **Tinted** (off-white) — `<section class="t">` with inner `<div class="i">`
- **Dark** (deep purple) — `<section class="d">` with inner `<div class="i">`

On dark sections: body text shifts to `--llp`, headings to white, eyebrow labels to `--lp`.

### Part dividers (black bars between major parts)
```html
<div class="partbar">
  <div class="i">
    <div class="pk">Part N</div>
    <div class="pt">Part Title</div>
    <div class="pd">Short description</div>
  </div>
</div>
```

---

## 5. Components

### Eyebrow / Section label
Always precedes an `h2`. Small numbered or icon badge + uppercase label.
```html
<div class="ey">
  <span class="en">1</span>Section label in caps
</div>
<h2 class="sh">The main heading goes here.</h2>
<p class="ss">A subtitle or lead sentence — slightly larger, semi-bold.</p>
```

---

### Hero
Full-width, large headline block at the top of the document.
```html
<div class="hero">
  <div class="hk">Kicker / Eyebrow</div>
  <h1 class="hh">Big Headline with <em>Accented Phrase</em></h1>
  <p class="hd">Lead paragraph. <strong>Highlighted terms</strong> use deep purple.</p>
  <div class="hmeta">
    <div class="hmi">
      <div class="hml">Label</div>
      <div class="hmv">Value</div>
      <div class="hmn">Sub-note</div>
    </div>
    <!-- repeat hmi for each metadata field -->
  </div>
</div>
```
`<em>` inside `.hh` renders in `--dark` (mid-purple), not italic.

---

### Navigation bar
Sticky top bar with logo/title left, metadata center, jump-links right.
```html
<nav class="nav">
  <div class="nb">
    <div class="nm">XX</div> <!-- 2-letter monogram -->
    Brand Name › Section Name
  </div>
  <div class="nmeta">Document subtitle</div>
  <div class="nj">
    <a href="#section1">Section 1</a>
    <div class="nsep"></div>
    <a href="#section2">Section 2</a>
  </div>
</nav>
```

---

### Callout boxes (`.co`)
Left-border accent boxes for inline emphasis.
```html
<!-- Default purple -->
<div class="co"><strong>Bold claim.</strong> Supporting text.</div>

<!-- Amber warning -->
<div class="co am"><strong>Warning heading.</strong> Text.</div>

<!-- Green positive -->
<div class="co gn"><strong>Positive note.</strong> Text.</div>

<!-- Large / hero callout -->
<div class="co big"><strong>Big statement.</strong></div>

<!-- License risk (red) -->
<div class="co lic"><strong>License issue.</strong> Text.</div>

<!-- Draft placeholder (striped) -->
<div class="co draft"><div class="dchip">Draft</div> <strong>Section title.</strong> Description.</div>
```

---

### Two-column compare grid (`.vs`)
Side-by-side "now vs. need" or any binary comparison.
```html
<div class="vs">
  <div class="vsc now">
    <div class="vsk">State A — label</div>
    <div class="vsn">Heading for A</div>
    <div class="vsd">Description of state A.</div>
  </div>
  <div class="vsc need">
    <div class="vsk">State B — label</div>
    <div class="vsn">Heading for B</div>
    <div class="vsd">Description of state B.</div>
  </div>
</div>
```
`.now` = grey/muted (current state). `.need` = purple/active (target state).

---

### Capability cards (`.cg` / `.cc`)
4-column grid of feature/capability tiles. Top border in `--core`.
```html
<div class="cg">
  <div class="cc">
    <div class="ci">🎯</div> <!-- icon in purple square -->
    <div class="ct">Card Title</div>
    <div class="cd">Short description of this capability.</div>
  </div>
  <!-- repeat -->
</div>
```

---

### Progression ladder (`.lad`)
3-step horizontal progression on **dark sections**. Steps connected by arrows.
```html
<div class="lad">
  <div class="lrung r1"> <!-- r1=muted, r2=mid, r3=active/highlight -->
    <div class="lstep">Level 1 — current state</div>
    <div class="lname">Step Name</div>
    <div class="lq">"Guiding question for this level?"</div>
    <div class="lwhat">What this means in practice.</div>
    <div class="lbadge">Status badge</div>
  </div>
  <div class="larr">→</div>
  <div class="lrung r2">...</div>
  <div class="larr">→</div>
  <div class="lrung r3">...</div>
</div>
```

---

### Revamp / numbered cards (`.rev` / `.rvc`)
Vertical stack of numbered initiative cards. Left panel = big number on dark bg.
```html
<div class="rev">
  <div class="rvc">
    <div class="rvn">1</div>
    <div class="rvb">
      <div class="rvt">Initiative Title</div>
      <div class="rvd">
        Description paragraph.
        <ul>
          <li>Bullet one</li>
          <li>Bullet two</li>
        </ul>
      </div>
    </div>
  </div>
</div>
```
Bullets use a purple square (`::before` pseudo-element), no list-style.

---

### Module grid (`.mods`)
5-column grid. Highlighted/active module uses `.em` modifier.
```html
<div class="mods">
  <div class="mod em"> <!-- .em = highlighted/active -->
    <div class="modn">Module label</div>
    <div class="modt">Module Name</div>
    <div class="modd">Short description.</div>
    <div class="modtag">Active</div>
  </div>
  <div class="mod">...</div>
</div>
```

---

### Status legend (`.legend`)
3-column status cards. Top border color = status.
```html
<div class="legend">
  <div class="lgc real">   <!-- real=green, partial=amber, asp=pink -->
    <div class="lgcnt">12</div>
    <div class="lgname"><span class="lgdot">●</span> Status Name</div>
    <div class="lgdesc">What this status means.</div>
    <div class="lgex"><b>Examples:</b> thing one, thing two.</div>
  </div>
</div>
```

---

### Tables (`.tbl`)
Used inside collapsibles. Deep purple header row.
```html
<table class="tbl">
  <thead>
    <tr><th>ID</th><th>Name</th><th>Status</th></tr>
  </thead>
  <tbody>
    <tr>
      <td class="id">F-01</td>
      <td class="fn">Feature Name</td>
      <td><span class="st real">Real</span></td>
    </tr>
  </tbody>
</table>
```
Status badges: `.st.real` (green), `.st.partial` (amber), `.st.asp` (pink), `.st.ext` (purple).

---

### Collapsible / disclosure (`.disc`)
`<details>` element styled with a rotating `+` toggle.
```html
<details class="disc">
  <summary>
    <span class="tw">+</span>
    Section Title
    <span class="hint">N items</span>
  </summary>
  <div class="dbody">
    <!-- any content, commonly a .tbl -->
  </div>
</details>
```

---

### Lane rows (`.lanes` / `.lane`)
Horizontal rows: left = dark label panel, right = chips/content.
```html
<div class="lanes">
  <div class="lane">
    <div class="lanehd">
      <div class="lanel">Category label</div>
      <div class="lanen">Lane Name</div>
    </div>
    <div class="lanechips">
      <div class="chip"><span class="cid">ID</span> <b>Item name</b></div>
    </div>
  </div>
</div>
```
`.lanehd.cross` uses black background for cross-cutting lanes.

---

### Domain / target cards (`.dom` / `.dc`)
3-column cards with build-type badge. First card gets double-border outline.
```html
<div class="dom">
  <div class="dc first"> <!-- .first = outlined/highlighted -->
    <div class="dnum">01</div>
    <div class="dt">Domain Name <span class="nnew">NEW</span></div>
    <div class="dd">Description. <b>Key terms</b> in deep purple.</div>
    <div class="dreq">
      <span class="rqc">Requirement tag</span>
    </div>
    <span class="btag new">New</span> <!-- new / reuse / harden -->
  </div>
</div>
```

---

### Risk rows (`.risks` / `.risk`)
Left-colored-border rows with severity badge.
```html
<div class="risks">
  <div class="risk med"> <!-- med=amber, low=green -->
    <div>
      <div class="rtt">Risk Title</div>
      <div class="rdd">Risk description text.</div>
    </div>
    <span class="rsev med">Medium</span>
  </div>
</div>
```

---

### Stack / tag chips
Inline tag pills used in `.stackgrid` or anywhere inline.
```html
<div class="stackgrid">
  <div class="stackcol">
    <div class="stacklbl">Category label</div>
    <div class="tagrow">
      <span class="tag">Tag One</span>
      <span class="tag">Tag Two</span>
    </div>
  </div>
</div>
```

---

### Agenda grid (`.agenda`)
3-column clickable nav grid, typically after the hero.
```html
<div class="agenda">
  <a class="ab" href="#section-id">
    <div class="abn">Part 1</div>
    <div class="abt">Section Title</div>
    <div class="abd">Brief description of what this section covers.</div>
  </a>
</div>
```

---

### Scope list (`.scope`)
Styled bullet list for in/out-of-scope items.
```html
<div class="scope-lbl">In scope</div>
<ul class="scope">
  <li><b>Item name:</b> supporting detail.</li>
</ul>
```
Bullets are purple squares via `::before`.

---

### Figure / diagram block
```html
<div class="diagram">
  <svg>...</svg>
  <div class="diagcap">Figure caption in italic.</div>
</div>
```
Or for images:
```html
<div class="fig">
  <img src="..." alt="...">
  <div class="figcap">Caption text.</div>
</div>
```

---

### Summary box (dark section only)
```html
<div class="smb">
  <strong>Key conclusion.</strong> Supporting narrative in light purple text.
</div>
```

---

### Inline elements
```html
<code>inline code</code>          <!-- purple bg, monospace -->
<hr class="rl">                   <!-- section divider line -->
<div class="mt24"></div>          <!-- spacers: mt12 mt16 mt24 mt32 mt40 -->
<div class="mb24"></div>          <!-- mb16 mb24 mb32 -->
```

---

### Footer
```html
<footer>
  <div><span class="fm">XX</span> Brand Name — Document Title</div>
  <div>Additional metadata or date</div>
</footer>
```

---

## 6. Responsive Breakpoints

| Breakpoint | Changes |
|-----------|---------|
| ≤ 1100px | 4-col grids → 2-col; ladder stacks vertically |
| ≤ 760px | Section padding → 24px; hero headline → 42px; most grids → 1-col; nav links hidden |
| Print | Nav unsticks; sections/collapsibles avoid page breaks |

---

## 7. Composition Patterns

### Typical section structure
```
eyebrow (.ey + .en)
h2.sh  — main heading
p.ss   — subtitle
[optional body-copy block]
[component: .cg / .vs / .rev / .risks / etc.]
[optional callout .co]
```

### Dark section structure
```
<section class="d">
  <div class="i">
    eyebrow, heading, content...
  </div>
</section>
```

### Part structure (top-level document flow)
```
<nav>                    ← sticky nav
<div class="hero">       ← hero block
<section.t #agenda>      ← agenda/TOC
<div class="partbar">    ← Part 1 divider
<section>                ← section(s) for Part 1
<div class="partbar">    ← Part 2 divider
<section.t>              ← tinted section
<section.d>              ← dark section
...
<footer>
```

---

## 8. Quick Reference: Class → Purpose

| Class | Purpose |
|-------|---------|
| `.ey` / `.en` | Eyebrow label / numbered badge |
| `.sh` | Section H2 heading |
| `.ss` | Section subtitle/lead |
| `.hh` / `.hd` / `.hk` | Hero headline / hero desc / hero kicker |
| `.co` | Callout box (+ `.am` `.gn` `.lic` `.big` `.draft`) |
| `.vs` | Two-column compare |
| `.cg` / `.cc` | Capability card grid / card |
| `.lad` / `.lrung` | Progression ladder / rung (`.r1` `.r2` `.r3`) |
| `.rev` / `.rvc` | Numbered revamp stack / card |
| `.mods` / `.mod` | Module grid / tile (`.em` = active) |
| `.legend` / `.lgc` | Status legend grid / card (`.real` `.partial` `.asp`) |
| `.tbl` | Styled table |
| `.st` | Status inline badge (`.real` `.partial` `.asp` `.ext`) |
| `.disc` | Collapsible `<details>` block |
| `.lanes` / `.lane` | Horizontal lane rows |
| `.dom` / `.dc` | Domain card grid / card |
| `.risks` / `.risk` | Risk row stack (`.med` `.low`) |
| `.stackgrid` / `.tag` | Tag chip grid / pill |
| `.agenda` / `.ab` | Navigation agenda grid / item |
| `.partbar` | Black part-divider bar |
| `.diagram` / `.fig` | SVG diagram / image figure |
| `.smb` | Summary box (dark sections only) |
| `.scope` | Styled in/out-of-scope list |
| `.btag` | Build-type badge (`.new` `.reuse` `.harden`) |
