# Truss: Construction Calculator — submission

Bundle id `com.zakaria.buildcalc` (registered 2026-12-01, id ZQ9SZZA2VL). Version 1.0.0 (2). Universal (iPhone + iPad) since build 2.
Website: https://truss-calc.vercel.app (source: `web/`, built by `app/ios/tools/build_site.py`).

## Status

| Step | Who | State |
|---|---|---|
| Brand, icon, in-app name "Truss" | done | ✅ |
| Listing text, 16 locales (`listing.json`) | done | ✅ written; non-US translations unreviewed |
| Search keywords (US research in `~/projects/apps/buildcalc-aso`) | done | ✅ |
| Privacy manifest declares UserDefaults (CA92.1) | done | ✅ |
| Privacy policy + support links in Settings › Your data | done | ✅ |
| Rating prompt (3 days, 5 saves, once per version) | done | ✅ |
| Bundle id registered | API | ✅ |
| Website deployed to `truss-calc` on Vercel | owner | ✅ 2026-12-01, all pages 200 (redeploy: `cd web && vercel deploy --prod --yes`) |
| AdMob app + banner + interstitial units | owner | ✅ 2026-12-02 app `~8952502064`, banner `/7083605360`, interstitial `/1250106016`; wired into `AdService.Unit` (release only) and `GADApplicationIdentifier` |
| AdMob GDPR + US-states messages, **no IDFA explainer** | owner's Chrome | ✅ 2026-12-03 Truss added to the existing GDPR and US-states messages (shared with Kalimat), both published; no IDFA message |
| Link AdMob app to the App Store listing | **owner** | ⏳ after the app is live (starts AdMob app review) |
| App Privacy questionnaire + **Publish** | owner's Chrome (no API) | ✅ published 2026-12-03, 6 data types as in the table below |
| App record | owner | ✅ 2026-12-02, Apple id 6842179243; version renamed 1.0 → 1.0.0 to match the build |
| Listing (15 locales), categories, copyright | API | ✅ pushed 2026-12-02 |
| Keywords: only words Apple autocomplete suggests per storefront | API | ✅ pushed 2026-12-02; proof per word in `store/keywords_evidenced.json` |
| App preview video 6.9" (plays first) | API | ✅ 22 s, stairs → concrete → cut list → feet-inch, uploaded + processed 2026-12-02 (`tools/record_preview.sh`, `tools/make_preview_assets.swift`, `tools/compose_preview.sh`, `store/push_preview.py`) |
| Screenshots (TikTok-style captions, Dynamic Island drawn on iPhone) | API | ✅ 10 each: iPhone 6.9", iPad 13" (`screenshots-ipad`), iPhone Duo (`screenshots-duo`), all COMPLETE 2026-12-03 |
| Product page header + search results image (iOS 27 creative assets) | API | ✅ all 15 locales ACTIVE 2026-12-02, 9 languages (`tools/make_creative_assets.swift`, `store/push_creative.py`) |
| Price free, 175 territories, content rights, age rating, review contact + notes | API | ✅ `store/push_review.py` 2026-12-02 |
| Build 1.0.0 (2), universal: archive, validate, upload, attach | API | ✅ 2026-12-03, VALID, attached (replaces iPhone-only build 1); 41/41 tests on iPhone 17 Pro Max and iPad Pro 13" |
| Real-device run (iPhone 11) | Claude | ✅ 2026-12-02: 42/43 in the full run, the failing testCutList (Add part below the fold on 6.1") fixed in the test and passing on the phone |
| Submit for review | owner | ✅ 2026-12-03, WAITING_FOR_REVIEW, build 2, releases automatically on approval |

## Checklist pass (APP-STORE-REVIEW.md, 2026-12-01)

- **⛔1 permissions.** Two prompts, both system dialogs with nothing of ours in front:
  App Tracking Transparency, fired by the user's first Save (or "=" on the keypad, which saves to
  history); and "Add to Photos", which iOS shows only when the user picks Save Image in the share
  sheet. Purpose strings say what each is for and do not tell the user how to answer. AdMob must
  publish GDPR + US-states messages only, **no IDFA explainer**.
- **⛔2 dormant features.** grep for flags is empty. `#if DEBUG` covers only the demo ad units and
  test hooks (`-uitest`, `-screen`, `-demo`, `-reset`); they are absent from release builds.
  No purchase code. Review notes below describe every feature including both ad formats.
- **§3 hygiene.** `TARGETED_DEVICE_FAMILY` = "1,2" on the target (universal since build 2, iPad orientations set, two-column iPad layouts); `ITSAppUsesNonExemptEncryption` = NO
  (HTTPS only, through the OS and the ad SDK). Check `UIDeviceFamily` in the built Info.plist
  before upload.
- **⛔4 iPad.** Screen walk run on the iPad Air 11" (M3) simulator in iPhone compatibility mode.
- **§5 reviewer basics.** No login; every screen reachable; privacy policy URL live once deployed;
  App Privacy answers below match the code.
- **§6 launch quality.** Listing for every shipped language (en, fr, de, es, it, pt, nl, pl, ar),
  keywords never repeat a word from the same locale's name or subtitle, counted in NFC code points;
  rating prompt in; App Store link to add to the website once the record exists; contact email
  makhkhas.zakaria@gmail.com on the support page and in App Store Connect.

## App Review notes (paste into "Notes")

> Truss is a construction calculator. There is no account or login, and every calculation runs on
> the device. Calculators: concrete (slabs, footings, columns, steps), gravel/mulch/asphalt, block
> wall, rebar, drywall, roofing, rafters, wall framing, stairs (with stringer layout and a US
> building-code check), board feet, tile and pavers, paint, a unit converter, a cut list optimizer
> for sheets and boards, and a feet-inch-fraction keypad calculator. Each result shows a 3D model
> drawn to scale and can be saved to History or shared as a picture.
>
> Settings (gear icon on the home screen): units (US or metric), currency, fraction precision,
> language, appearance, privacy policy and support links, and Ad privacy choices where required.
>
> Ads (Google AdMob): a banner at the bottom of the screen, and an interstitial when leaving a
> calculator that showed a result, at most every third time and 3 minutes apart, never on the first
> two. In the EEA/UK Google's consent form appears on first launch. The App Tracking Transparency
> prompt appears once, the first time the user saves a calculation; the app works fully whichever
> answer is chosen. There are no in-app purchases.

## App Privacy answers — what Google Mobile Ads collects (our own code collects nothing)

| Data type | Linked to user | Used for tracking | Purposes |
|---|---|---|---|
| Identifiers › Device ID (IDFA, only with ATT permission) | No | **Yes** | Third-party advertising |
| Usage Data › Advertising Data | No | **Yes** | Third-party advertising, Analytics |
| Usage Data › Product Interaction | No | No | Analytics |
| Location › Coarse Location (from IP) | No | No | Third-party advertising |
| Diagnostics › Crash Data, Performance Data | No | No | Analytics |

Then press **Publish** at the top of the App Privacy page (saving only stores a draft).

## Other fields

- Category: Utilities, secondary Productivity (18 of the 20 top competitors are in Utilities).
- Price: free. Availability: all territories.
- Age rating: no objectionable content; contains ads. Expected 4+.
- Copyright: 2026 Zakaria Makhkhas. Content rights: no third-party content.
- Review contact: Zakaria Makhkhas, makhkhas.zakaria@gmail.com (phone as saved for Kalimat).
