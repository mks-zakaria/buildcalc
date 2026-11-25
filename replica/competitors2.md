# Competitors, round 2: what users of every construction calculator hate and ask for (2026-11-25)

Scope: US App Store only. Round 1 (`reviews.csv`, `feedback.md`, `fixes.md`) covered Concrete
Calculator Plus, Construction Master Pro, Landscaping Calculator Plus and Material Estimator, so they
are not repeated here. This round: 18 iTunes Search API queries (one every 2.5 s), then 1,290 reviews
of 14 new apps from Apple's official customer-reviews RSS feed only (pages 1–4, most recent first,
2.5 s apart), saved verbatim in `reviews2.csv`. No other site was read.

How counted: all 437 reviews rated 1–3★ were read by hand. 4–5★ reviews were read where they mention
a request or a design word. Each theme is a hand-assigned list of reviews, except the two biggest
pricing themes, which are keyword-tagged (marked). One review can count in several themes. "Thin" means
fewer than 3 reviews. One review text appears twice, under Construction Master 5 and under Concrete
Calc Pro (both Calculated Industries). It is counted once for each app.

Source failures and limits: the RSS feed returned 0 reviews for RedX Roof (id1519896740). The feed
gives at most about 500 recent reviews per app, so for small apps it reaches back to 2010 and old
complaints mix with new ones. Search API listings do not say whether an app has IAP or a subscription.
The pricing column comes from the listing description or, where marked, from what reviewers report.

## Competitor table

### Reviewed this round (14 apps, 1,290 reviews)
| trackId | app | seller | price | ratings | avg | last update | pricing model | reviews pulled (avg ★, date span) |
|---|---|---|---|---|---|---|---|---|
| 370412148 | Construction Master 5 Calc | Calculated Industries | Free | 13,491 | 4.84 | 2026-01-31 | 7-day trial, then subscription (listing); reviewers quote $3.99/mo or $34.99/yr | 157 (4.03, 2010–2026) |
| 1434258634 | Feet & Inches Tape Calculator | Tue Nguyen Minh | Free | 9,262 | 4.37 | 2026-11-23 | Free trial and subscription (listing); "+" key locked until Pro (reviews) | 200 (1.88, 2019–2026) |
| 390273304 | Measure Master Pro Calculator | Calculated Industries | Free | 4,408 | 4.85 | 2026-01-31 | Trial, then subscription (listing); reviews say it used to be one-time | 68 (4.31, 2010–2026) |
| 482504435 | Tape Measure Calculator Pro | Bugfoot Studios | $4.99 | 2,229 | 4.85 | 2026-09-29 | Paid up front | 200 (4.47, 2019–2026) |
| 835030206 | Builder's Helper MAX | My Pie Interactive | Free | 1,754 | 4.71 | 2022-07-07 | 7-day trial or $12.99 one-time (reviews) | 32 (4.31, 2020–2026) |
| 437282128 | Home Builder Pro Calcs | Calculated Industries | $9.99 | 1,079 | 4.68 | 2022-02-04 | Paid up front | 158 (4.34, 2011–2025) |
| 1494396680 | Block Calculator Plus | Calc Hub | Free | 971 | 4.83 | 2024-03-15 | Free (listing: "9 Free Calculators") | 7 (4.86, 2020–2023) |
| 1579138717 | Chippy Tools: Construction | Peth Pty Ltd | Free | 909 | 4.53 | 2026-05-28 | Premium subscription or lifetime (listing and reviews) | 18 (2.78, 2022–2026) |
| 1092417398 | Construction Calculator | Sarah Ragab | Free | 693 | 4.66 | 2026-10-30 | Was a $14.99 unlock; now $5/mo or $40/yr (reviews) | 200 (3.08, 2017–2026) |
| 1493037366 | Stair Calculator: Construction | Phan Nhat Đang | Free | 741 | 4.12 | 2026-08-18 | Free trial and subscription (listing) | 26 (2.08, 2020–2026) |
| 377280662 | Concrete Calc Pro Calculator | Calculated Industries | Free | 693 | 4.87 | 2026-01-31 | Free trial (listing) | 11 (4.27, 2010–2025) |
| 1623283646 | Construction Calculator Master | Uncaught Exception | Free | 436 | 4.26 | 2023-10-28 | not stated | 10 (3.8, 2022–2024) |
| 1072241945 | Feet and Inches Calculator | Evan Winograd | Free | 426 | 4.60 | 2026-10-20 | Free with ads; paid ad removal or lifetime (reviews) | 187 (4.65, 2016–2026) |
| 1589688170 | RedX Stairs - 3D Calculator | RedX Technology | Free | 427 | 4.48 | 2026-08-01 | Subscription after a 7-day trial (reviewers quote $25–$59/yr) | 16 (2.12, 2021–2026) |

### Found but not reviewed (≥300 ratings)
| trackId | app | seller | price | ratings | avg | last update | why not reviewed |
|---|---|---|---|---|---|---|---|
| 1519896740 | RedX Roof - Rafter Calculator | RedX Technology | Free | 871 | 4.66 | 2026-08-06 | RSS returned 0 reviews |
| 6474487367 | RedX Decks - 3D Deck Builder | RedX Technology | Free | 545 | 4.30 | 2026-11-18 | deck design tool more than a calculator |
| 1554953550 | RedX Walls - Design & Build | RedX Technology | Free | 385 | 4.55 | 2026-10-24 | same |
| 1633273084 | Construction Master 5 Español | Calculated Industries | Free | 627 | 4.73 | 2026-07-14 | Spanish twin of CM5 |
| 777976077 | Roof Pitch Factor | BeOriginal | Free | 494 | 3.79 | 2015-07-10 | single-purpose, not updated since 2015 |
| 1504997190 / 1505408033 / 6478167114 | Gravel / Soil / Asphalt Calculator Plus | Calc Hub | Free | 2,086 / 869 / 853 | 4.81–4.86 | 2023–2024 | same maker as Concrete Calculator Plus (round 1) |
| 580778301 | Fraction Calculator Plus #1 | DigitAlchemy | Free | 22,553 | 4.86 | 2026-10-09 | general fractions, not construction |
| 6670619664 | SimplyWise: Cost Estimator | SimplyWise | Free | 43,318 | 4.80 | 2026-11-11 | adjacent: AI job estimates and bids |
| 6470666320 | Handoff Construction Estimator | 1Build | Free | 1,950 | 4.80 | 2026-11-25 | adjacent: AI estimates |
| 707055968 / 480486428 | ContractorTools / Construction Cost Estimator | Contractor Tools LLC | Free / $19.99 | 1,767 / 521 | 4.75 / 4.79 | 2026 | adjacent: estimates and invoices |
| 1271546805 | Tape Measure™ | Level Labs | Free | 90,026 | 4.43 | 2026-10-31 | adjacent: AR measuring |

What the table shows: SimplyWise, the adjacent app with the most ratings (43k), is not a calculator.
It turns a job into a quote for the client. People want that step, but no calculator in this list
offers it.

## What they hate (ranked by reviews)

The pricing themes overlap. Taken together, 242 of the 437 low-star reviews (55%), in 12 of the 14
apps, are about price, locked features, trials or ads.

| theme | reviews | apps | verbatim quotes |
|---|---|---|---|
| Basic functions locked in a 'free' app / bait-and-switch (keyword-tagged) | 175 | 9 | "The put the addition button behind a paywall. The only way to add is to pay $3 to upgrade to pro." — Feet & Inches Tape Calculator, 1★ ([link](https://apps.apple.com/us/app/id1434258634?see-all=reviews#review-8136886770))<br>"Ridiculous to call it a “construction calculator” but not offer feet/inches without upgrading makes this absolutely worthless" — Construction Calculator, 1★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-7352264101)) |
| Subscription for a calculator; want a one-time price (keyword-tagged) | 44 | 6 | "I never thought people would get this low to where they’re charging rent for a calculator." — Construction Master 5 Calc, 1★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-11618014828))<br>"I’d much rather pay $50 for the app upfront than have to pay $35 annually." — Construction Master 5 Calc, 1★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-13916261742)) |
| Paid once, now asked to pay again / purchase or ad removal not honoured | 27 | 9 | "I bought this app years ago for $19.99." — Construction Master 5 Calc, 1★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-10103029144))<br>"I paid the $5.99 to permanently remove the ads. After going through the process, I got the usual success notice. Well, the ads are still there" — Feet and Inches Calculator, 1★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-7222671833)) |
| Crashes / freezes | 24 | 7 | "Every time I try to enter a fraction the app closes." — Tape Measure Calculator Pro, 1★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-6685996491))<br>"Works on my i phone but crashes on my ipad" — Construction Calculator, 1★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-3134169139)) |
| Confusing / hard to learn (1–3★) | 21 | 10 | "There’s no reason for a calculator to be as confusing to use as this one." — Feet and Inches Calculator, 1★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-3686503936))<br>"Dimension should show up in a diagram." — Home Builder Pro Calcs, 3★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-679745416)) |
| Trial needs a card / charged at once / can't cancel | 20 | 7 | "let us try it without giving you our credit card info." — Construction Master 5 Calc, 1★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-12956203416))<br>"There’s no way to cancel your subscription within the app." — Stair Calculator: Construction, 1★ ([link](https://apps.apple.com/us/app/id1493037366?see-all=reviews#review-12640117648)) |
| Rating prompt too early or nagging | 16 | 3 | "Asked me to rate it immediately after loading it - hadn’t even typed a dimension yet." — Feet & Inches Tape Calculator, 1★ ([link](https://apps.apple.com/us/app/id1434258634?see-all=reviews#review-6637720748))<br>"Please stop asking me to leave a review.. That’ll cost ya a star..." — Construction Calculator, 3★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-2130282361)) |
| Ads that interrupt (pop-up on launch, ad per calculation) | 14 | 6 | "I don't want an app where I have to listen to an ad every stinking time I calculate a run!!!!" — Stair Calculator: Construction, 1★ ([link](https://apps.apple.com/us/app/id1493037366?see-all=reviews#review-7357171965))<br>"I downloaded the app and when I first opened it an ad popped up!" — Feet & Inches Tape Calculator, 2★ ([link](https://apps.apple.com/us/app/id1434258634?see-all=reviews#review-6752939632)) |
| Results in decimals / unreduced or odd fractions / no rounding choice | 14 | 4 | "it no longer displays answers in fractions, only in decimal. What good is that for a construction calculator?" — Construction Calculator, 1★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-10466330301))<br>"Also fractions such as 5/11 are returned. In construction only 16ths 32nds etc are used" — Construction Calculator, 4★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-2327640860)) |
| Visual result (tape graphic) disagrees with the number | 13 | 1 | "Do not trust the tape on this app. It’s an 1” short on every measurement." — Tape Measure Calculator Pro, 1★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-6641863446))<br>"the tape measure visual that makes this app most helpful is completely inaccurate." — Tape Measure Calculator Pro, 2★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-10450747341)) |
| Wrong calculation results | 10 | 6 | "I am calculating a 16x8 foot wall framing 2x4 and 16 inch center and it says I need 150 studs." — Home Builder Pro Calcs, 1★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-10752729601))<br>"one of the stair calculations was just wrong so it makes me wonder how many other results are wrong." — Home Builder Pro Calcs, 3★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-701930343)) |
| Entering fractions / mixed units is awkward | 10 | 4 | "it is too time consuming to use the fraction spin things in the shop. If you could directly enter fractions, this would rock!" — Tape Measure Calculator Pro, 3★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-4262352527))<br>"Some of the buttons are too small, especially those needed to enter fractions." — Construction Calculator, 3★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-2306059537)) |
| Abandoned / broken on new iOS | 9 | 3 | "It’s ridiculous I had to buy this app and then you stop updating it ." — Tape Measure Calculator Pro, 1★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-10604230161)) |
| Support doesn't answer | 9 | 4 | "I emailed 5 days ago asking how to enter 10’ 3.5”, and no response." — Feet & Inches Tape Calculator, 1★ ([link](https://apps.apple.com/us/app/id1434258634?see-all=reviews#review-13323624633)) |
| iPad: no landscape / split view / layout issues | 7 | 5 | "it needs rotate in Landscape view because not everybody uses their iPad in Portrait" — Construction Master 5 Calc, 5★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-396477563))<br>"using this app in split view over my blueprints but after update it doesn’t work anymore?" — Feet and Inches Calculator, 2★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-10430745385)) |
| Can't multiply ft-in × ft-in for area or volume | 5 | 3 | "A building calculator that won’t multiply feet and inches by feet and inches?" — Home Builder Pro Calcs, 1★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-3850315799)) |
| No backspace; Clear wipes everything | 5 | 4 | "if you make a mistake you have to start completely over." — Construction Master 5 Calc, 3★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-1108090447))<br>"when you hit the wrong number you want to back up not clear all the numbers" — Construction Master 5 Calc, 4★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-6514815870)) |
| Can't find the calculator in a long list | 4 | 1 | "by the time I find the calculator I want, i could've calculated it with paper and pencil." — Home Builder Pro Calcs, 3★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-597076771)) |
| Stair tool needs run as input instead of solving it from rise | 3 | 1 | "Why is the app requiring a run input in order to provide specs? The whole purpose of app is to determine run" — Stair Calculator: Construction, 1★ ([link](https://apps.apple.com/us/app/id1493037366?see-all=reviews#review-8763137983)) |
| Only rectangles; need irregular areas or roll goods (thin) | 2 | 1 | "all the area calculations in the app are based on rectangles/squares." — Home Builder Pro Calcs, 2★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-733737739)) |
| Projects locked or lost when the subscription ends (thin) | 2 | 1 | "I can’t view, edit, make a pdf, print, or share my projects" — RedX Stairs - 3D Calculator, 1★ ([link](https://apps.apple.com/us/app/id1589688170?see-all=reviews#review-12579094693)) |
| Needs internet (thin; round 1 had 4 more) | 1 | 1 | "Why the hell is an Internet connection required for a calculator?" — Feet and Inches Calculator, 2★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-6496546293)) |
| 3D view slow, too much detail on site (thin) | 1 | 1 | "It’s slower to load in the field and confusing for most users." — RedX Stairs - 3D Calculator, 1★ ([link](https://apps.apple.com/us/app/id1589688170?see-all=reviews#review-14185772504)) |

Notes: two apps account for most of the "locked" count: Feet & Inches Tape Calculator (111, the "+"
key is behind Pro) and Construction Calculator (42, the feet-inch keys are behind an upgrade). Most of
the "subscription" count is Construction Master 5 (25). I also searched for dark mode, gloves,
sunlight or glare, widgets and big buttons, and **no review** mentions any of them.

## What they ask for (requests, and features praised where they exist)

| theme | reviews | apps | verbatim quotes |
|---|---|---|---|
| Missing calculators asked for by name | 19 | 7 | "A construction calculator that has no diagonal and stair function is a waste of money" — Measure Master Pro Calculator, 1★ ([link](https://apps.apple.com/us/app/id390273304?see-all=reviews#review-3335423179))<br>"No calculator for wooden fences?" — Home Builder Pro Calcs, 1★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-7784737713)) |
| PDF / print / note export, one job for several trades (asked for or praised) | 10 | 5 | "Love that you can send stair stringers to PDF." — Feet and Inches Calculator, 5★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-13337603204))<br>"I would like to ask if there is a way to print out some of the info" — Feet and Inches Calculator, 5★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-12265917366)) |
| Help, tutorial videos (asked for or praised) | 9 | 5 | "Maybe a getting starting / help would help a lot!" — Builder's Helper MAX, 3★ ([link](https://apps.apple.com/us/app/id835030206?see-all=reviews#review-9097832558)) |
| Themes, colours, layout choices (praised or asked for) | 8 | 3 | "At first I thought I would have to learn to live with the wood looking theme, but it’s changeable to 8 or so other colors" — Feet and Inches Calculator, 5★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-3769256274))<br>"make the fraction scroll buttons, all in different colors so they can be easily identified." — Feet and Inches Calculator, 5★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-12192731227)) |
| Quotes, invoices, labour hours, material prices | 4 | 2 | "I would suggest adding some proposal and invoicing templates with pictures attachment capability." — Home Builder Pro Calcs, 5★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-482443251)) |
| Apple Watch | 3 | 2 | "Only thing that would make this app better would be an option for use with an Apple Watch." — Construction Master 5 Calc, 5★ ([link](https://apps.apple.com/us/app/id370412148?see-all=reviews#review-12164471564)) |
| Memory key / history tape (asked for) | 3 | 3 | "Would be a "5" if there was a scrolling tape feature." — Construction Calculator, 4★ ([link](https://apps.apple.com/us/app/id1092417398?see-all=reviews#review-1589890603)) |
| Paste into the calculator (thin) | 2 | 2 | "Doesn’t help if you can’t paste into the app" — Feet and Inches Calculator, 1★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-1917352043)) |
| Haptics / key clicks (thin) | 1 | 1 | "The vibration is a nice add but it needs to be about 1/2 as long." — Feet and Inches Calculator, 4★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-3257261714)) |
| Default unit so you don't tap the unit every time (thin) | 1 | 1 | "there is a preset so the user doesn’t  have to hit the unit after every number." — Tape Measure Calculator Pro, 5★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-8304853219)) |

The 19 "missing calculator" reviews name these. Each one alone is thin:
- diagonal, rise-run and squaring (3, Measure Master Pro)
- stairs (2, same app)
- arc and circle (2, CM5)
- fence (1)
- spiral stairs (1)
- hip rafter sizes (1)
- rafter seat cut and baluster stair angle (1)
- HVAC and electrical job items (2)
- concrete in a feet-inch app (1)
- area measured from a map (2)
- negative offsets in a spacing series (1)
- automatic halving (1)
- pitch from an angle (1)

## What is praised (what wins 5 stars)

| theme | reviews | apps | verbatim quotes |
|---|---|---|---|
| Result shown visually (tape, diagram, 3D views) | 21 | 6 | "presenting the answer on a simulated tape measure is brilliant!" — Tape Measure Calculator Pro, 5★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-4431227069))<br>"Love the views, and the ability to do “what if” scenarios." — RedX Stairs - 3D Calculator, 5★ ([link](https://apps.apple.com/us/app/id1589688170?see-all=reviews#review-11648713061)) |
| Developer answers fast, adds requested calculators | 8 | 2 | "I'm a roofer and their wasn't anything for tile and I emailed and next update there you have it." — Home Builder Pro Calcs, 5★ ([link](https://apps.apple.com/us/app/id437282128?see-all=reviews#review-757682764)) |
| Fewer taps to enter feet-inch-fractions | 5 | 4 | "Having separate sections for entering feet, inches, and fractions saves so many button clicks." — Feet and Inches Calculator, 5★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-9195483394)) |
| Flat price, light ads | 5 | 3 | "The developer asks a flat fee instead of milking the user with a whole plethora of in-app purchase options." — Tape Measure Calculator Pro, 5★ ([link](https://apps.apple.com/us/app/id482504435?see-all=reviews#review-6513443167)) |
| Try "what if" scenarios quickly | 3 | 2 | "quickly run various scenarios" — Stair Calculator: Construction, 5★ ([link](https://apps.apple.com/us/app/id1493037366?see-all=reviews#review-5897369329)) |
| History to check your inputs (thin) | 2 | 1 | "The history function allows me to go back and verify that all of my inputs were correct" — Feet and Inches Calculator, 5★ ([link](https://apps.apple.com/us/app/id1072241945?see-all=reviews#review-2208509347)) |

Keyword counts, not checked by hand, for scale only: "easy / simple / intuitive / user-friendly"
appears in 179 reviews (161 of them 4–5★) across all 14 apps. "fast / quick / time saver" appears in
74 (70 of them 4–5★).

## What no competitor solves
1. **A calculator that is fully usable for free, with no trial and no locked keys.** 242 low reviews
   in 12 apps are about price, locked features, trials or ads. The two free apps that lock "+" or the
   feet-inch keys average 1.88★ and 3.08★ in their recent reviews.
2. **Visuals you can trust.** Showing the result visually gets the most praise of anything (21
   reviews, 6 apps). A visual that disagrees with the number is the biggest accuracy complaint (13
   reviews).
3. **Turning the numbers into a job sheet.** Across 6 apps, 14 reviews (requests plus praise) export
   stair stringers to PDF, print designs, save notes, ask to put several trades in one job, or ask for
   proposal and invoice templates. Two more reviews say all that work was lost when a subscription
   ended.

## Gaps vs Build Calc

What Build Calc has today, checked in `app/ios/Sources`:
- 13+ calculators
- feet-inch-fraction keypad **with backspace**, and a session tape
- unit converter, US and metric units, 9 languages
- live 3D preview, results that update while typing
- history with reopen; share as text or as an image card
- cost from a unit price, waste %
- works offline
- fraction precision 1/8, 1/16 or 1/32, remembered
- light and dark colours
- stairs solved from total rise
- no rating prompt in the code

What it lacks: it is **iPhone only, portrait only** (`TARGETED_DEVICE_FAMILY: "1"` and portrait-only
orientation in `project.yml`). Ads: one banner, plus an interstitial when leaving a calculator, at most
every 3rd time.

Where Build Calc is already ahead (no work needed):
- free, with no locked keys, no trial and no subscription (vs 242 reviews)
- works offline (1 review here, 4 in round 1)
- backspace (5)
- stairs solved from total rise (3)
- multiplies feet-inch values for area (5)
- fraction rounding setting (14 reviews about fraction output)
- history to check your inputs (praised by 2)

| # | gap (what Build Calc lacks) | evidence | size | priority |
|---|---|---|---|---|
| 1 | **Job sheet**: put several calculations (concrete + rebar + block…) in one named job, with totals and a materials list, and export it as a **PDF** or print it. Never locked | 10 export/print reviews (5 apps) + 4 quote/estimate (2 apps) + 2 lost projects; round 1: 7 about saving | M | High |
| 2 | **Dimension labels on the 3D preview** (each input named where it sits on the shape), plus one line per result on how it is worked out | 21 praise visual results (6 apps); 21 "confusing" low reviews (10 apps); complaints that labels are far from the drawing (752, 814); 9 about help (5 apps) | S–M | High |
| 3 | **Test that the 3D/visual matches the number**: snapshot tests that the drawn shape is to scale. Keep the 3D light and let people skip it | 13 "the visual is wrong" (1 app, 1–4★); 1 "3D slower to load in the field" (thin) | S | High |
| 4 | **iPad version** with landscape and Split View (calculator next to the plans) | 7 about iPad layout, rotation or Split View (5 apps) + 7 iPad-only crashes; 4 praise iPad use | M | Medium |
| 5 | **Right-triangle solver** (any two of rise, run, diagonal, angle, for squaring a layout) and **arc / circle** | 3 diagonal/rise-run + 2 arc/circle + 1 pitch from angle; squaring with Pythagoras praised (637) | S | Medium |
| 6 | **Spacing tool**: equal spacing, on-center series with positive and negative offsets, baluster spacing | 1153, 828, 472 (thin); Chippy's only free tool is baluster spacing | S | Medium-low |
| 7 | **Fence and deck** calculators (posts, rails, pickets, boards, joists) | 1 fence (thin) + a round 1 "could" in parity.md (Material Estimator) | S each | Medium-low |
| 8 | **1/64 precision** and common odd sizes (19/32, 23/32, 15/32 plywood) | 4, thin (470, 486, 514, 1241) | S | Low |
| 9 | **Keypad colour themes**, colour-coded fraction keys, choice of numpad order | 8 (3 apps) | S–M | Low |
| 10 | **Paste into the keypad; memory keys (M+, MR)** | paste 2, memory/tape 3 (thin) | S | Low |
| 11 | **Short haptic tap on keys** | 1 (thin) | S | Low |
| 12 | **Irregular areas** (add or subtract rectangles, L-shapes) and **roll goods** (12' carpet or vinyl width) | 2 (thin) | M | Low |
| 13 | **Apple Watch** feet-inch calculator | 3 (2 apps) | L | Low |
| 14 | Client quote from a job (labour, markup, tax, logo) | 4 (2 apps), thin; the adjacent SimplyWise has 43k ratings | M | Later, after #1 |

No review asks for dark mode, glove-size keys, sunlight contrast or widgets (0 mentions each).
Build Calc already handles dark mode.

### Do-not-do list (from the hate list)
- Never lock a basic key or the feet-inch mode, and never ask for a card. (242 low reviews)
- Don't ask for a rating before the user has seen a result. Ask once, and never block the screen.
  (16 reviews, 3 apps)
- No ad on launch and no ad after every calculation. Keep the interstitial rare, and never show it
  between typing the numbers and reading the answer. (14 reviews, 6 apps, e.g. "an ad every stinking
  time I calculate a run")
- If an ad-removal purchase is added later, Restore Purchases must work across devices and cope with a
  weak connection. A paid user who still sees ads leaves a 1★. (27 reviews in 9 apps about paying once
  and being asked again, or paying and not getting it)
- Never change the result format (fractions to decimals) in an update. (5 one-star reviews after a
  single update of Construction Calculator)

## Design signals
- **Show the answer, don't just print it.** Visual results get the warmest praise: "presenting the answer
  on a simulated tape measure is brilliant!" (21 reviews, 6 apps). Build Calc's 3D preview fits this.
  But a visual that is off by 1/16" turns a 5★ into a 1★ (13 reviews).
- **Speed means fewer taps.** Separate feet, inches and fraction entry "saves so many button clicks"
  (5 praise). Spinner-style fraction pickers are "too time consuming … in the shop" (609), and 10
  reviews complain about entering fractions. Build Calc's results-while-typing and feet-inch keypad
  match what people praise.
- **Simple beats feature-rich.** "easy/simple" appears in 179 reviews (161 of them 4–5★). 21 low
  reviews across 10 apps say "confusing", and Home Builder Pro's huge list is hard to search (4). Keep
  the home grid short, and add search only if the list grows past one screen.
- **Small readability problems people notice:**
  - a red marker line that hides the fraction (512)
  - an unreadable imperial scale (489)
  - UI clipped at the edges (404)
  - a Solve button under the status bar (928)
  - fraction keys "too small" (972)
  - Clear placed next to the fraction key (622)
  - a request for 7-8-9 on the top row of the numpad (1248)
  - ugly app icons (413, 1247)
  - "new graphics look worse" (60)
- **Personalisation is a plus.** Colour themes and layouts are praised 8 times, mostly in Feet and
  Inches Calculator, whose recent reviews average 4.65★, the best of the 14.
- **Heavy 3D can hurt on site** (1 review, thin): "It’s slower to load in the field and confusing".
- **A developer who answers counts as a feature.** 8 reviews praise fast replies and calculators added
  on request (Home Builder Pro, Feet and Inches Calculator). 9 complain that nobody replied.

## Files
- `reviews2.csv`: 1,290 rows, columns source,url,date,rating,text,app (Apple RSS only).
- The lists of reviews for each theme were built with scripts outside the repo
  (`/tmp/bc_research/`). Every quote above was checked as an exact substring of its review text.
