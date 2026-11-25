# Recon — construction calculators (2026-11-23)

Scope: the two US iOS leaders our app (app/ios) competes with, read from their public App
Store listings and store screenshots only (`screens/`, reference, never shipped). No account,
no binary, no network capture. Purpose: find what our app lacks, not rebuild either app.

## Sources
| source | url | what it gave |
|---|---|---|
| Concrete Calculator Plus listing | https://apps.apple.com/us/app/id1494386815 | 15 calculators, units, 8 screenshots |
| Construction Master Pro listing | https://apps.apple.com/us/app/id370406446 | function list, 10 screenshots, trial + subscription |
| Landscaping Calculator Plus listing | https://apps.apple.com/us/app/id1505786365 | 10 landscaping calculators (same maker as CCP) |
| Material Estimator listing | https://apps.apple.com/us/app/id376071081 | estimator functions, subscription |
| Inch Calculator site (CCP's maker) | https://www.inchcalculator.com/concrete-calculator/ | web versions of the same calculators |

Not read: help centres, videos, the apps themselves (not installed).

## The two shapes of product
- **Concrete Calculator Plus (CCP)** — Calc Hub, 26.6k ratings, 4.83★, last updated 2024-03-15, free.
  A list of single-purpose forms. Core loop: pick calculator → fill fields (each with its own
  unit picker) → tap Calculate → read results → optional price.
- **Construction Master Pro (CMP)** — Calculated Industries, 40.8k ratings, 4.84★, updated
  2026-09-02, 14-day trial then subscription. A skeuomorphic keypad calculator with dedicated
  construction keys. Core loop: type a dimension → press a function key (Pitch, Rise, Stair…) → read.

## Screens
| ID | app | screen | how you get there | key components | states seen |
|---|---|---|---|---|---|
| S01 | CCP | Slab | calculators tab → Slab | type picker (Rectangular/Circular), 3 dimension fields each with unit picker, price, Calculate, Results | empty |
| S02 | CCP | Footing | list | length/width/depth + units, price, Calculate, results (cubic yards, cost) | empty |
| S03 | CCP | Circular column | list | diameter, depth, number of columns, price | empty |
| S04 | CCP | Steps | list | width, rise, run, step count, platform depth, price | empty |
| S05 | CCP | Rebar reinforcement | list | length, width, grid spacing (18 in), edge clearance (3 in) → bars for rows / columns | empty |
| S06 | CCP | Mesh reinforcement | list | type, length, width, sheet/roll size, lapping, price | empty |
| S07 | CCP | Calculator list | bottom tab "calculators" | list of 15 | not in screenshots (inferred from tab) |
| S08 | CCP | Settings | bottom tab "settings" | unknown | not seen |
| S09 | CMP | Keypad | launch | LCD with feet-inch-fraction, ~45 keys with second functions, bottom tabs Home / Notes / EZ Calcs / Saved Tapes / Help | filled (Diagonal, Stairwell Opening, Footing Volume, 4x8 Sheets) |
| S10 | CMP | Notes, EZ Calcs, Saved Tapes, Help | bottom tabs | unknown | not seen |

## Flows
- F01 CCP estimate a slab: S07 → S01 → 4 fields → Calculate → results. About 7 taps plus typing; results need a scroll.
- F02 CMP rafter: type run → Run, type pitch → Pitch → Diag. Fast for a trained user, opaque for a new one.
- Ours for F01: home → Concrete → type length and width → answer already on screen. No Calculate tap, no scroll.

## What they have that we lack (detail in features.csv)
Circular slab, concrete steps, rebar, mesh, block wall / fill / mortar, asphalt, pavers, retaining
wall, sod/seed, rafter (right-angle) solver, hip/valley rafters, unit converter, metric, circle/arc,
trig, memory keys, preferences, help.

## What cannot or should not be copied
CMP's keypad layout, key legends, "Construction Master" name and its licensed engine; CCP's
Inch Calculator wording. We keep our own form-based layout and wording.

## Size
One more round of M: the gaps are mostly new entries in `Calculators.swift` (data-driven), plus a
converter and a settings choice for metric.
