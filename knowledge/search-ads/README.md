# Apple Search Ads — launch plan for Truss (US)

Goal: get to ~100 installs/day in the first weeks while ratings build up, and push Truss up the
organic rankings (install volume on a search term helps organic rank for that term).

Start **the day Truss goes live** (ads can't run before the app is on the store).
Account: https://searchads.apple.com → **Advanced** (keyword control). Not Basic.

## Economics — read first

- Truss earns only from AdMob, a few cents per user. A paid install will almost certainly
  **cost more than it earns back in ads**. The spend buys ranking and early ratings, not profit.
- So the plan is a **capped test**: 14 days, then keep only what drives organic growth.
- I do not have real cost-per-tap numbers for these terms. Apple shows a **suggested bid range
  per keyword** when you add it — use that, not a guess.

## Structure (4 campaigns, US only, iPhone + iPad)

| Campaign | Daily budget (test) | What it does |
|---|---|---|
| Truss - Category | $6 | Exact match on the 68 generic searches in `keywords.csv` (6 ad groups) |
| Truss - Discovery | $2 | Broad match on 6 head terms + **Search Match on**; finds new terms. Add `negatives-discovery.txt` as exact negatives |
| Truss - Competitor | $1.50 | Exact match on competitor app names |
| Truss - Brand | $0.50 | "truss…" searches, protects the name |

**Total: $10/day → $140 for the 14-day test.** Search Match **off** in every campaign except
Discovery. Age/gender: all. Ad: default product page (opens on the video).

## Bids

- Start every keyword at the **low end of Apple's suggested range**.
- Day 3 and day 7: raise by 20 % on keywords with impressions but no taps-through-to-install
  only if their conversion rate (installs / taps) is above 40 %; pause keywords with > 30 taps
  and 0 installs.
- Priority keywords (weak top 3 — Truss can also rank organically, so paid installs compound):
  plywood cut, cut list optimizer, cutlist optimizer, handyman calculator, pea gravel calculator,
  drywall estimator, rafter calculator, stair calculator, sq ft calculator, roof calculator.
  Bid these up to the middle of the suggested range from day 1.
- Head terms (construction / concrete / feet inch calculator) are expensive and held by apps with
  10k–40k ratings: keep them on low bids; they matter later.

## Every Monday

1. Discovery → **Search Terms** report: move any term with ≥ 2 installs into the right Category
   ad group as Exact, and add it to Discovery's negatives.
2. Add irrelevant search terms (e.g. roof *truss design*, other trades) as negatives.
3. Check organic rank of the priority keywords (App Store search on a phone, or
   `knowledge/aso-research/score.py us 143441`). When Truss is top 3 organically for a term,
   lower its bid.

## After 14 days — decide

- **Keep** keywords with cost per install under your limit (set it after seeing week 1) or whose
  organic rank moved up.
- **Stop** the rest. If organic installs are ≥ 50/day, cut the budget to $3–5/day on the best
  keywords only.

## Files

- `keywords.csv` — campaign, ad group, keyword, match type, autocomplete depth (lower = more
  searched) and the ratings of today's top 3 apps.
- `negatives-discovery.txt` — every exact keyword, to add as negatives in Discovery so the
  campaigns don't bid against each other.
