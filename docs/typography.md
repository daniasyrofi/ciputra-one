# Typography Reference — Ciputra One (and future mobile work)

The single source of truth for how type is chosen, sized, and combined in this
app. **Read this before generating any screen from a layout image or building
new UI.** Every text on screen must map to a token in `lib/theme.dart`
(`AppText`); raw `TextStyle(fontSize: ...)` in widget code is a bug.

---

## 1. The system we use

iOS type ramp per Apple HIG, rendered in SF Pro (bundled, subset). Two optical
families, switched automatically by `AppText._style()`:

- **SF Pro Text** — below 20pt (UI and reading sizes)
- **SF Pro Display** — 20pt and up (titles, heroes)

This matches Apple's own optical-size rule. Never override `fontFamily` in a
widget. For non-Apple production work, swap the two family constants in
`theme.dart` to Inter — sizes/leading/tracking stay valid.

### Token table (from `lib/theme.dart`)

| Token | Size/Leading | Weight | Use for |
|---|---|---|---|
| `display` | 32/38 | 700 | One hero number/word per screen, max |
| `largeTitle` | 28/34 | 700 | Screen-level hero title |
| `title1` | 26/32 | 700 | Unit names, headline numbers |
| `title2` / `title2Em` | 22/28 | 400/600 | Detail-screen titles ("Eco Club Swimming Pool") |
| `title3` / `title3Em` | 20/25 | 400/600 | Card titles, step headers |
| `headline` | 17/22 | 600 | **Section headers** ("About", "House rules"), button labels |
| `body` | 17/22 | 400 | Long-form reading text |
| `subhead` / `subheadEm` | 15/20 | 400/600 | **Default for content users actually read**: descriptions, list items, review comments, rules |
| `footnote` / `footnoteEm` | 13/18 | 400/600 | Secondary metadata: timestamps, units, "7 min away", counts |
| `caption1` / `caption1Em` | 12/16 | 400/600 | Tertiary: chart axis labels, badge text, fine print |
| `caption2` / `caption2Em` | 11/13 | 400/600 | Absolute floor. Date-chip weekday, dot-indicator level info only |
| `label` | 11/13 +0.66 | 600 | ALL-CAPS eyebrows/badges only ("CURRENT LOCATION") |
| `amount` | 24/30 tnum | 700 | Money/figures that update in place (tabular numerals) |

## 2. Readability floors (hard rules)

Learned the hard way — a first pass of the facility detail screen used
`footnote` (13pt) for rules and review comments and it read as cramped.

1. **Anything the user is meant to *read* (not scan): 15pt minimum**
   (`subhead`). 13pt `footnote` is for glanceable metadata only. 17pt `body`
   for paragraphs longer than ~3 lines.
2. **11pt (`caption2`/`label`) is the absolute floor.** Nothing smaller, ever
   (HIG floor; WCAG-informed).
3. **Line height ~1.3–1.5×** at reading sizes — already encoded in the ramp,
   don't override `height` casually.
4. **All-caps always takes positive tracking** — use the `label` token, never
   hand-rolled `.toUpperCase()` with default tracking.
5. **Contrast**: body-size text in `AppColors.gray` on white is the minimum
   acceptable de-emphasis. Never lighten below `gray` for text that carries
   meaning; `AppColors.line` is for struck-through/disabled only.
6. **Don't fight text scaling.** Layouts must survive user font scaling
   ~1.0–1.5×: wrap row text in `Expanded`/`Flexible`, never fixed-height text
   containers.

## 3. Hierarchy — how to make it look designed, not just sized

Size alone is a blunt instrument. Hierarchy on a premium screen comes from
**pairing four levers**, usually two at a time:

- **Size** (the ramp above)
- **Weight** (400 vs 600/700 — the `Em` variants)
- **Color** (ink → `gray` for secondary; teal only for interactive/brand)
- **Space** (a section earns its header by the whitespace above it, not a bigger font)

Proven pairings in this app:

- Screen title: `title2Em` + generous top padding — not `largeTitle`
  everywhere; save the big guns.
- Section header: `headline` (17/600) + 16–20px space above, 6–10px below.
  Never bold + bigger + colored at once.
- Row pattern: primary `subheadEm` ink / secondary `footnote` gray — one size
  step AND one weight step AND one color step between them. This triple-step
  is what makes rows scannable.
- Numbers that matter (`amount`): bold + tabular figures so digits align and
  don't jiggle when values change.
- Eyebrow above a title (`label` caps-gray over `title2Em` ink) reads more
  crafted than a subtitle below it.

**Ratio guide:** adjacent hierarchy levels should differ by ≥2pt + a weight or
color change. If two texts differ by only 1pt, make them the same token.

## 4. Making it interesting (without breaking the system)

Expressiveness comes from *where* you allow drama, not from adding fonts:

- **One display moment per screen.** A unit name, a price, a countdown — set
  it in `title1`/`display` and let everything else stay quiet. Screens where
  everything is loud read as cheap.
- **Tight tracking at large sizes** is already in the ramp (display tier
  −0.4…−0.5). This is what makes big type look intentional vs. just enlarged.
- **Optical pairing**: Display family above 20pt has subtly different letterforms —
  the switch is automatic; don't defeat it by cloning styles manually.
- **Tabular figures for anything numeric that updates** (`amount`) — perceived
  quality is in the details that don't wiggle.
- **Leading distribution even** (already set) centers text in pills/buttons.
- **Never introduce a second typeface** for flair. Contrast within one family
  (size × weight × color) always outperforms a font mix on mobile.
- Motion belongs to containers, not glyphs — reveal text with the existing
  `StaggeredReveal`, don't animate letter-spacing/size.

## 5. Generating UI from a layout image — checklist

When given a mockup/screenshot to implement:

1. **Map every text to a token first** (make a list) before writing widgets.
   If a text in the mock doesn't fit a token, pick the nearest token — do NOT
   invent an in-between size. If the mock really demands a new role, add a
   token to `theme.dart` with full size/leading/tracking reasoning, once.
2. Identify the **one** display moment. Everything else steps down from it.
3. Apply the row pattern (§3) to any list-like content.
4. Reading text → `subhead`+; metadata → `footnote`; never ship a screen whose
   main content is below 15pt (§2 rule 1).
5. Headers via `headline` + spacing, not size inflation.
6. All-caps text in mock → `label` token.
7. Money/quantities → `amount` or a tnum variant.
8. Sanity pass at the end: screenshot at phone width and squint — you should
   see 3 clear levels max per view; if you see 5+, collapse the middle ones.

## 6. Quick reference — external scales (for context, not for mixing)

- **Apple HIG (default Large)**: LargeTitle 34, Title1 28, Title2 22, Title3 20,
  Headline/Body 17, Callout 16, Subhead 15, Footnote 13, Caption1 12, Caption2 11.
  Our ramp is this, tuned (title1 26, largeTitle 28, display 32 for hero use).
- **Material 3**: Display 57/45/36, Headline 32/28/24, Title 22/16/14,
  Body 16/14/12, Label 14/12/11. Useful when translating an Android-flavored
  mock: M3 "bodyLarge 16" ≈ our `body`/`subhead` boundary; M3 "labelSmall 11" ≈
  our `caption2`/`label`.

Sources: Apple HIG Typography, Material 3 type-scale tokens, Learn UI Design
iOS font-size guidelines, WCAG-informed mobile readability guides (min body
sizes, 1.4–1.6 line-height, caps tracking), Toptal/Tubik mobile typography
practice notes.
