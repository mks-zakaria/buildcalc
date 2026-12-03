# Truss — project knowledge

Everything learned while building and shipping **Truss: Construction Calculator**
(bundle `com.zakaria.buildcalc`, App Store id 6842179243). Code lives in `app/ios/`, the
website in `web/`, competitor research in `replica/`, App Store search research in
`knowledge/aso-research/`.

## Status (2026-12-03)

- **1.0.0 (2) submitted** — Waiting for Review, releases automatically on approval.
- Universal (iPhone + iPad). 41/41 tests on iPhone 17 Pro Max and iPad Pro 13" simulators;
  real-device run on iPhone 11.
- Listing in 15 locales, 22 s App Preview, 10 screenshots each for iPhone 6.9", iPad 13" and
  iPhone Duo, product page header + search results images (iOS 27) in 15 locales.
- App Privacy published. AdMob GDPR + US-states consent messages cover Truss (shared with
  Kalimat). No IDFA explainer message.
- Website https://truss-calc.vercel.app (Vercel project `truss-calc`, folder `web/`).

**After approval:** redeploy the website (it carries the App Store link), link the AdMob app
to the store listing, consider Apple Search Ads from day one.

## Why this app

- Picked 2026-11-23 from a niche scout: construction calculators get installs from App Store
  search, the leader (Construction Master) moved to a subscription, and its 1–2★ reviews are
  about that. The leading free app (Concrete Calculator Plus) gets ~16k installs/month on ads.
- Angle: **every calculator free, no subscription, nothing locked, works with no signal.**
  242 of 437 low competitor reviews complain about locks and subscriptions (`replica/`).
- Single-trade apps (drywall only, roofing only) get almost no installs: compete on the broad
  terms and cover every trade in one app.
- Carpentry demand is mostly on Android: an Android port is the next big lever.

## Product

- 13 material calculators (concrete, gravel/mulch/asphalt, block wall, rebar, drywall,
  roofing, rafters, wall framing, stairs, board feet, tile, paint, unit converter), a cut list
  optimizer (sheets: guillotine packing; boards: best fit; kerf, grain lock) and a
  feet-inch-fraction keypad.
- Each result shows a live to-scale 3D model (RealityKit, `ARView` in non-AR mode so it can be
  snapshotted), cost from the user's prices, saved history, and a shareable 1080 px card.
- Units US/Metric are **never picked automatically** (owner's rule); US is the default.
  Languages: en, fr, de, es, it, pt, nl, pl, ar (Gulf, RTL). No Russian (owner's rule).
- Ads only (AdMob banner + capped interstitial: every third exit after a result, 3 min apart,
  never on the first two). No in-app purchase. Rating prompt after a saved result / finished
  cut list, gated on real use.

### Numbers still to verify with a tradesperson

- Mortar 13 standard blocks per 80 lb bag; asphalt 1.96 t/yd³; drywall 9.4 gal compound and
  370 ft tape per 1,000 sq ft; metric bag and cement assumptions (25 kg ≈ 12 L, 350 kg/m³);
  stringer spacing 16 in max (gives 4 stringers for 36 in; common practice is often 3).
- Translations of trade terms were machine-drafted and need a native tradesperson's check.

## iPad (universal since build 2)

- Regular size class: home 4 columns, calculators and cut list in two columns, keypad beside
  the answer, History/Settings kept to a readable width (`.readableWidth()`).
- The iPad share sheet needs a popover anchor or it never opens (`CardSharing.present`).
- On iPad the floating keyboard bar swallows the first tap, so the fraction chips sit under the
  form on iPad instead of in the keyboard toolbar.

## App Store search (ASO)

- Keywords must be **words people actually search**: every keyword has one live App Store
  autocomplete suggestion as proof in `app/ios/store/keywords_evidenced.json`;
  `store/build_listing.py` applies it to all locales.
- US search reads two keyword fields: en-US and es-MX (Spanish (Mexico) is indexed in the US).
  ASO tools report Korean and Russian are also indexed in the US — not used.
- Name "Truss: Construction Calculator" (pattern `<brand>: Construction Calculator`, because
  "BuildCalc" and several "… Construction Calculator" names were taken).
- Winnable US searches (top 3 held by apps with < 40 ratings): plywood cut, cut list optimizer,
  handyman calculator, pea gravel calculator, drywall estimator, rafter calculator, stair
  calculator. The big ones (construction / concrete / feet inch calculator) need a few hundred
  ratings to reach the top 3.
- Research scripts and data: `knowledge/aso-research/` (`score.py <cc> <storefront>`
  re-scores the terms in `terms.py`; `verify_kw.py` + `judge_kw.py` build the evidence).

## Store media pipeline (`app/ios/tools/`, `app/ios/store/`)

- Screenshots: `UITests/ScreenWalk` → `tools/shots.sh` → `tools/make_store_shots.swift
  <raw> <out> iphone|ipad|duo` (draws the Dynamic Island on iPhone; Duo has none) →
  `store/push_screenshots.py SLOT FOLDER [--replace]`.
- App Preview: `UITests/PreviewWalk.swift` → `tools/record_preview.sh` →
  `tools/make_preview_assets.swift` → `tools/compose_preview.sh` (cuts in
  `store/preview-en/cuts.txt`) → `store/push_preview.py`. 886×1920, 30 fps, 15–30 s, needs an
  audio track (silent AAC).
- Creative assets (iOS 27 header 3840×1646, search 3840×2560): `tools/make_creative_assets.swift`
  → `store/push_creative.py` (resumes uploads stuck in AWAITING_UPLOAD). The PNGs are not in git
  (≈100 MB); regenerate them with the script.
- Listing, review details, price: `store/push_listing.py`, `store/push_review.py` (dry run
  unless `--apply`). Status table and App Privacy answers: `store/SUBMISSION.md`.

### Gotchas

- `simctl recordVideo` files are variable frame rate: `ffmpeg -ss` seeks seconds off, trim
  inside the filter. Pick cuts from a 2 fps contact sheet, not from test timestamps.
- zsh reads `$a:end` as a modifier — write `${a}`. ffmpeg inside `while read` needs `-nostdin`.
- The iPhone Duo simulator needs its own runtime (`iOS-27-2-iPhone19-4`, 8.3 GB); it was
  deleted after the screenshots to free disk space.
- In the owner's Chrome, the AdMob account is the 4th signed-in Google account (`authuser=3`);
  the others land on an AdMob sign-up page — never accept those terms.
- App Store Connect shows screenshots, video and creative assets on the **version** page, not
  on App Information.

## Owner's rules

- The owner presses Submit; commits carry no AI attribution.
- Read `APP-STORE-REVIEW.md` (apps folder) and check the code against it before any
  submission build.
- Code is public but **all rights reserved** (see `LICENSE`).
