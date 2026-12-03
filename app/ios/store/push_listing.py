#!/usr/bin/env python3
"""Pushes the Truss listing from listing.json to App Store Connect: name, subtitle and privacy URL
per locale (app info), description, keywords, promotional text and URLs per locale (version),
categories (Utilities + Productivity) and copyright. Dry run unless --apply. Idempotent.
Needs the app record (created by hand in App Store Connect, primary language English (U.S.)).

    python3 store/push_listing.py            # show what would change
    python3 store/push_listing.py --apply
"""
import json, os, sys, unicodedata as u
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from asc_api import api

BUNDLE = "com.zakaria.buildcalc"
APPLY = "--apply" in sys.argv
L = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "listing.json"), encoding="utf-8"))
SITE = "https://truss-calc.vercel.app"
URLS = {"supportUrl": SITE + "/support.html", "marketingUrl": SITE + "/"}
PRIVACY = SITE + "/privacy.html"
COPYRIGHT = "2026 Zakaria Makhkhas"
LOCALES = [k for k in L if not k.startswith("_")]
DRAFT = ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED")

def call(method, path, body=None):
    if method != "GET" and not APPLY:
        print("  would", method, path.split("?")[0], json.dumps(body["data"].get("attributes", {}), ensure_ascii=False)[:120]); return {}
    st, j = api(method, path, body)
    if st >= 300: sys.exit(f"FAIL {method} {path} {st} {json.dumps(j, ensure_ascii=False)[:700]}")
    return j or {}

n = lambda s: len(u.normalize("NFC", s or ""))
for loc in LOCALES:                        # Apple's limits, counted as Apple counts them
    d = L[loc]
    for k, lim in (("name", 30), ("subtitle", 30), ("keywords", 100), ("promotionalText", 170), ("description", 4000)):
        if n(d.get(k)) > lim: sys.exit(f"{loc} {k} is {n(d.get(k))} > {lim}")

apps = call("GET", f"/v1/apps?filter[bundleId]={BUNDLE}")["data"]
if not apps: sys.exit("No app record for com.zakaria.buildcalc yet: create it in App Store Connect first.")
app = apps[0]["id"]
info = next(d["id"] for d in call("GET", f"/v1/apps/{app}/appInfos")["data"] if d["attributes"].get("state") in DRAFT + (None,))
version = next(d["id"] for d in call("GET", f"/v1/apps/{app}/appStoreVersions")["data"] if d["attributes"]["appStoreState"] in DRAFT)
print("app", app, "appInfo", info, "version", version, "(dry run)" if not APPLY else "")

have = {d["attributes"]["locale"]: d["id"] for d in call("GET", f"/v1/appInfos/{info}/appInfoLocalizations?limit=50")["data"]}
for loc in LOCALES:
    attrs = {"name": L[loc]["name"], "subtitle": L[loc]["subtitle"], "privacyPolicyUrl": PRIVACY}
    if loc in have:
        call("PATCH", f"/v1/appInfoLocalizations/{have[loc]}", {"data": {"type": "appInfoLocalizations", "id": have[loc], "attributes": attrs}})
    else:
        call("POST", "/v1/appInfoLocalizations", {"data": {"type": "appInfoLocalizations", "attributes": {"locale": loc, **attrs},
             "relationships": {"appInfo": {"data": {"type": "appInfos", "id": info}}}}})
    print("ok  app info", loc)

# re-fetch: creating an app-info localization auto-creates the version localization
have = {d["attributes"]["locale"]: d["id"] for d in call("GET", f"/v1/appStoreVersions/{version}/appStoreVersionLocalizations?limit=50")["data"]}
for loc in LOCALES:
    d = L[loc]
    attrs = {"description": d["description"], "keywords": d["keywords"], "promotionalText": d["promotionalText"], **URLS}
    if loc in have:
        call("PATCH", f"/v1/appStoreVersionLocalizations/{have[loc]}", {"data": {"type": "appStoreVersionLocalizations", "id": have[loc], "attributes": attrs}})
    else:
        call("POST", "/v1/appStoreVersionLocalizations", {"data": {"type": "appStoreVersionLocalizations", "attributes": {"locale": loc, **attrs},
             "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": version}}}}})
    print("ok  version text", loc)

call("PATCH", f"/v1/appStoreVersions/{version}", {"data": {"type": "appStoreVersions", "id": version, "attributes": {"copyright": COPYRIGHT}}})
call("PATCH", f"/v1/appInfos/{info}", {"data": {"type": "appInfos", "id": info, "relationships": {
    "primaryCategory": {"data": {"type": "appCategories", "id": "UTILITIES"}},
    "secondaryCategory": {"data": {"type": "appCategories", "id": "PRODUCTIVITY"}}}}})
print("ok  copyright, categories Utilities + Productivity")
print("done" if APPLY else "dry run only: re-run with --apply")
