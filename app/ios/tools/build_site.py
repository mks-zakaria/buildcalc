#!/usr/bin/env python3
"""Builds the Truss website into ../../web (sibling of app/ in the buildcalc repo):
home, privacy policy, terms, support. app-ads.txt, icons and style.css are kept as they are.

    python3 tools/build_site.py
"""
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(os.path.dirname(os.path.dirname(ROOT)), "web")
BASE = "https://truss-calc.vercel.app"
EMAIL = "makhkhas.zakaria@gmail.com"
PUBLISHER = "Zakaria Makhkhas"
STORE = "https://apps.apple.com/app/id6842179243"          # App Store URL, filled in once the app record exists
UPDATED = "1 December 2026"

NAV = [("index.html", "Home"), ("support.html", "Support"), ("privacy.html", "Privacy"), ("terms.html", "Terms")]


def page(path, title, description, heading, body, big=False):
    nav = "\n".join(f'    <a href="{h}"{" aria-current=\"page\"" if h == path else ""}>{t}</a>' for h, t in NAV)
    canonical = BASE + "/" + ("" if path == "index.html" else path)
    intro = ('  <p>Free construction calculator for iPhone: concrete, stairs, rafters, framing, roofing, drywall '
             'and a cut list optimizer, with a 3D model of the job.</p>\n'
             + (f'  <a class="button" href="{STORE}">Download on the App Store</a>\n' if STORE else
                '  <p style="margin-top:14px"><strong>Coming soon to the App Store.</strong></p>\n')) if big else ""
    return f"""<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{title}</title>
<meta name="description" content="{description}">
<link rel="canonical" href="{canonical}">
<meta property="og:title" content="{title}">
<meta property="og:description" content="{description}">
<meta property="og:image" content="{BASE}/icon.png">
<meta name="theme-color" content="#141A22">
<link rel="icon" href="icon.png">
<link rel="apple-touch-icon" href="apple-touch-icon.png">
<link rel="stylesheet" href="style.css">
</head>
<body>
<header class="hero{"" if big else " small"}">
  <a href="index.html"><img src="icon.png" alt="Truss app icon: a roof truss"></a>
  <h1>{heading}</h1>
{intro}</header>
<main>
  <nav class="top" aria-label="Site">
{nav}
  </nav>
{body}
</main>
<footer>
  <a href="support.html">Support</a> · <a href="privacy.html">Privacy policy</a> · <a href="terms.html">Terms of use</a> · <a href="mailto:{EMAIL}">Contact</a>
  <p>© 2026 {PUBLISHER}</p>
</footer>
</body>
</html>
"""


HOME = """
  <div class="grid">
    <div class="card"><h3>Concrete &amp; masonry</h3><p>Slabs, footings, columns, steps, rebar, block walls, gravel, mulch and asphalt.</p></div>
    <div class="card"><h3>Carpentry &amp; framing</h3><p>Stairs with stringer layout and code check, rafters, wall framing, board feet.</p></div>
    <div class="card"><h3>Cut list optimizer</h3><p>Parts laid out on sheets or boards, with saw kerf and grain, drawn to scale.</p></div>
    <div class="card"><h3>Roof &amp; interior</h3><p>Roofing squares and bundles, drywall, tile and pavers, paint.</p></div>
    <div class="card"><h3>Feet-inch calculator</h3><p>Feet, inches and fractions, plus a length, area and volume converter.</p></div>
    <div class="card"><h3>Free, nothing locked</h3><p>No subscription, no account. Works with no signal. Free with ads.</p></div>
  </div>
  <p class="lead">Every result comes with what to buy, what it costs at your prices, and a 3D model of the job drawn to scale. US or metric units, in nine languages.</p>
"""

SUPPORT = f"""
  <p>Questions, a wrong result, or a calculator you'd like added? Email <a href="mailto:{EMAIL}">{EMAIL}</a>. We answer within a few days.</p>
  <h2>Frequently asked</h2>
  <h3>Is Truss really free?</h3>
  <p>Yes. Every calculator is free, with no subscription, trial or locked feature. The app shows ads from Google AdMob.</p>
  <h3>Do I need an account or a connection?</h3>
  <p>No account. Every calculation runs on your phone, so it works with no signal. Only the ads use the internet.</p>
  <h3>How do I switch between US and metric units?</h3>
  <p>Open Settings (the gear on the home screen) and choose Units. Truss never switches units on its own; saved calculations keep the units they were made in.</p>
  <h3>How exact are the results?</h3>
  <p>They are estimates for planning and ordering. Bag yields, coverage and building rules vary by product and place, so check the label, your supplier and your local building code before you buy or build. Each calculator explains how its numbers are worked out.</p>
  <h3>Where are my saved calculations?</h3>
  <p>In History, on your phone only. Deleting the app deletes them.</p>
  <h3>How do I change my ad privacy choices?</h3>
  <p>Where the law requires a choice, Settings shows <em>Ad privacy choices</em>. Tracking permission is under iPhone Settings › Privacy &amp; Security › Tracking.</p>
"""

PRIVACY = f"""
  <p class="date">Last updated: {UPDATED}</p>
  <p>This policy covers the iPhone app <strong>Truss: Construction Calculator</strong> ("the app") and this website. It is written to meet the EU and UK GDPR, US state privacy laws (including the California CCPA/CPRA) and Moroccan Law No. 09-08.</p>
  <div class="lead"><strong>In short:</strong> no account and no sign-up. We do not collect your name, email, location or measurements. Saved calculations stay on your phone. The app is free and shows ads from Google AdMob, which is the only part that uses the internet and collects device data, as described below. This website sets no cookies and uses no analytics.</div>

  <h2>1. Who is responsible</h2>
  <p>The publisher, {PUBLISHER}, an individual based in Morocco, is the controller. Contact: <a href="mailto:{EMAIL}">{EMAIL}</a>. Google acts as an independent controller for the data its ad SDK collects for its own purposes (section 4).</p>

  <h2>2. Summary</h2>
  <div class="table-scroll"><table>
    <tr><th>What</th><th>Data</th><th>Who receives it</th><th>Legal basis</th><th>Kept for</th></tr>
    <tr><td>Your calculations, history and settings</td><td>Measurements, results, result pictures, units, currency, language, a count of saves used to time the rating request</td><td>No one; stays on your phone</td><td>Providing the service you asked for</td><td>Until you delete them or the app</td></tr>
    <tr><td>Ads</td><td>Advertising identifier (only if you allow tracking), IP address, device type, ad interactions</td><td>Google</td><td>Your consent (personalised ads); legitimate interest in funding a free app and preventing fraud (non-personalised ads), as your local law allows</td><td>Per Google's policy</td></tr>
    <tr><td>Support email</td><td>Your email address and message</td><td>Us only (Gmail)</td><td>Your request; our legitimate interest in replying</td><td>12 months after the last message</td></tr>
    <tr><td>Website hosting</td><td>IP address and browser data in server logs</td><td>Vercel (host)</td><td>Legitimate interest in keeping the site secure</td><td>Per Vercel's policy</td></tr>
  </table></div>

  <h2>3. What stays on your phone</h2>
  <p>The app stores your saved calculations, the result pictures you save, and your settings in its own storage on your phone. None of it is sent to us or to anyone else. The app does not ask for your location, contacts, camera or microphone. If you choose "Save Image" in the share sheet, iOS asks once for permission to add that picture to your photo library; the app never reads your photos.</p>

  <h2>4. Ads (Google AdMob)</h2>
  <p>The app shows a banner at the bottom of the screen and, at most every third time you leave a calculator with a result (and no more than once every three minutes), a full-screen ad. To show ads, Google may collect: the advertising identifier (IDFA) only if you allow tracking; your IP address and an approximate location derived from it; device type, OS version and language; how you interact with ads; and crash and performance data from the ad SDK. This goes to Google, not to us, under <a href="https://policies.google.com/privacy" rel="noopener">Google's Privacy Policy</a> and <a href="https://policies.google.com/technologies/partner-sites" rel="noopener">how Google uses data from partner apps</a>. You can manage Google ads in <a href="https://myadcenter.google.com/" rel="noopener">My Ad Center</a>.</p>

  <h2>5. Your choices in the app</h2>
  <p><strong>Consent form.</strong> In the EEA, the UK, Switzerland and other places whose law requires it, the app shows Google's consent form (an IAB TCF certified consent platform) before any ad is requested. You can accept, refuse or choose purposes; the app works fully either way. To change your choice later: Settings › Ad privacy choices.</p>
  <p><strong>US states.</strong> Where a US state privacy law applies, Google's message lets you opt out of the sale or sharing of personal information for ads.</p>
  <p><strong>Tracking permission.</strong> The first time you save a calculation, iOS asks whether the app may track you across apps. The app works the same whichever you choose. If you decline, Google does not get the advertising identifier. To change it: iPhone Settings › Privacy &amp; Security › Tracking.</p>

  <h2>6. Cookies</h2>
  <p>This website sets no cookies, uses no local storage and no analytics, and loads nothing from third parties, so it shows no cookie banner. The app is not a website, but the ad SDK uses device identifiers and similar technology, covered by the choices in section 5.</p>

  <h2>7. Transfers</h2>
  <p>Google and Vercel may process data on servers outside your country, including the United States, relying on the EU Standard Contractual Clauses and the EU-US Data Privacy Framework.</p>

  <h2>8. Children</h2>
  <p>The app is a tool for adults and is not directed at children under 13 (or the age of digital consent where you live). We do not knowingly collect data from children.</p>

  <h2>9. Your rights</h2>
  <p>Depending on where you live, you may have the right to be informed, to access, correct, delete, restrict or port your data, to object, to withdraw consent at any time, to opt out of sale or sharing, and to complain to a data protection authority (for example your EU authority, the UK ICO, or Morocco's CNDP). We keep no data about you except support emails; write to <a href="mailto:{EMAIL}">{EMAIL}</a> and we answer within 30 days. For ads, use the choices in section 5 or Google's My Ad Center. To delete everything the app stores, delete the app.</p>

  <h2>10. Security</h2>
  <p>The ad SDK talks to Google over HTTPS, and this site is served over HTTPS. Your calculations never leave your phone.</p>

  <h2>11. Changes</h2>
  <p>If a new version changes how data is handled (for example syncing or purchases), we update this page and its date before that version is released, and ask for consent where the law requires it.</p>
"""

TERMS = f"""
  <p class="date">Last updated: {UPDATED}</p>
  <h2>1. The app</h2>
  <p>Truss: Construction Calculator is published by {PUBLISHER}. It is free to use and shows ads. By using it you accept these terms and Apple's <a href="https://www.apple.com/legal/internet-services/itunes/dev/stdeula/" rel="noopener">standard licence agreement</a>.</p>
  <h2>2. Estimates, not professional advice</h2>
  <p>Results are estimates for planning and ordering. They depend on the numbers you enter and on typical product figures (bag yields, coverage, sheet and board sizes, densities) that vary by manufacturer and region. The app is not engineering, architectural or legal advice and does not replace your building code, a permit, a licensed professional, or your supplier's figures. Check before you buy, cut or build.</p>
  <h2>3. Liability</h2>
  <p>To the extent the law allows, the app is provided "as is", and the publisher is not liable for losses from material over- or under-ordering, construction errors or decisions based on its results. Nothing here limits rights you have under consumer law that cannot be excluded.</p>
  <h2>4. Intellectual property</h2>
  <p>The app, its name, icon and content belong to the publisher. Result pictures you create are yours to share.</p>
  <h2>5. Contact</h2>
  <p><a href="mailto:{EMAIL}">{EMAIL}</a></p>
"""

PAGES = {
    "index.html": ("Truss: Construction Calculator for iPhone",
                   "Free construction calculator: concrete, stairs, rafters, framing, roofing, drywall and a cut list optimizer, with a 3D model. No subscription.",
                   "Truss", HOME, True),
    "support.html": ("Support | Truss", "Help and contact for Truss: Construction Calculator.", "Support", SUPPORT, False),
    "privacy.html": ("Privacy Policy | Truss", "How Truss: Construction Calculator handles data: no account, calculations stay on your phone, ads by Google AdMob.",
                     "Privacy Policy", PRIVACY, False),
    "terms.html": ("Terms of Use | Truss", "Terms of use for Truss: Construction Calculator.", "Terms of Use", TERMS, False),
}

if __name__ == "__main__":
    if not os.path.isfile(os.path.join(OUT, "app-ads.txt")):
        raise SystemExit(f"{OUT} is not the Truss site folder (expected app-ads.txt there)")
    for path, (title, desc, heading, body, big) in PAGES.items():
        with open(os.path.join(OUT, path), "w", encoding="utf-8") as f:
            f.write(page(path, title, desc, heading, body, big))
    with open(os.path.join(OUT, "robots.txt"), "w") as f:
        f.write(f"User-agent: *\nAllow: /\nSitemap: {BASE}/sitemap.xml\n")
    urls = "\n".join(f"  <url><loc>{BASE}/{'' if p == 'index.html' else p}</loc></url>" for p in PAGES)
    with open(os.path.join(OUT, "sitemap.xml"), "w") as f:
        f.write(f'<?xml version="1.0" encoding="UTF-8"?>\n<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">\n{urls}\n</urlset>\n')
    print("wrote", len(PAGES), "pages to", OUT)
