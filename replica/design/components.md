# Build Calc design system: "Jobsite Blueprint" (2026-11-25)

Tokens: `tokens.json` (light) and `tokens-dark.json` (dark), the same role names. Both pass the
contrast gate: `python3 ~/.claude/skills/replica-design/contrast.py tokens.json`, 17 pairs,
0 AA failures each. Code: `app/ios/Sources/Design/Theme.swift` (`Theme.*` colours, `Theme.F`
type, `Theme.S` spacing, `Theme.R` radius). Screens use roles, never raw colours (the one
exception is the chip fill on the slab, `#1F2731`).

Measured problem it fixes: the old accent `#D9540A` was ~3.9:1 on white, which fails AA for
the orange text used on "Clear", pickers and labels. The new accent `#C2410C` is 5.18:1.

## Answer panel
- Slab panel (`slabPanel()`), with a faint 20 pt blueprint grid at 45 % opacity, 0.5 pt lines.
- The label is `F.label` in on-slab-muted. The main result is `F.display` (52, rounded, tabular),
  with a numeric content transition when the value changes.
- Key figures: up to 2 chips, preferring the buy quantity (`ResultRow.isBuy`: bags, sheets,
  bundles, studs, boxes, gallons…), then the cost (`isCost`, in slab-accent orange), then the
  next rows. The chips have a solid fill, so grid lines never run behind a number.
- States: empty ("Enter dimensions", headline size, muted); filled; **compact while typing**
  (34 pt, chips hidden, smaller padding), so the pinned panel never covers the focused field.
- a11y: the main figure has id `calc.primary`; each chip combines its label and value (`calc.key`).

## 3D stage
- The RealityKit view on the slab colour, with a blueprint grid floor: 12 cells, the edge lines
  brighter, unlit. The same floor appears in the shared result card.
- A dimension strip is laid over the bottom-left corner: up to 3 length inputs, `24' 0" × 12' 0" × 4"`
  (`calc.dims`).

## Field row
- Minimum height 60. The label is `F.body` in text colour. The box is 44 high, `F.number(19)`,
  field fill, radius sm.
- The focused box gets a 2 pt accent ring, so the box being typed in is unmistakable, even in sunlight.
- The unit is `F.label` in text-muted. The fraction bar on the keyboard is unchanged.

## Breakdown and method
- The "BREAKDOWN" section header is caption, uppercase, in text-muted.
- Rows show the label in body text-muted and the value in `F.number(18)`; the cost row is in accent.
- The "How it's worked out" card (function icon) is always open: the method note for the calculator.

## Home
- The sections run in trade order: Recent (the last 3 saved, reopening with their inputs),
  then the Feet & Inches banner (a slab with the orange key), Concrete & Site, Framing,
  Roof & Interior, and Tools.
- Tool card: a 40 pt tinted icon tile, the title in 17 bold, the subtitle in 14 text-muted on
  2 lines, radius md with a hairline border. It is a plain `Grid`, not a lazy one, so the cards
  stay put when you come back.

## Not done in this iteration
- iPad layout. Build Calc is still iPhone-only; the competitor reviews ask for it (7+7).
- Dimension labels attached to the model's edges in 3D (the strip is the cheap version).
- The keypad screen: the dead space between the display and the keys is unchanged.
