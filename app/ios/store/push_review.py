#!/usr/bin/env python3
"""Free price, every territory, content rights, age rating and App Review details for Truss.
Safe to re-run: price/availability report 409 once they exist; the rest are updates.
The review contact is copied from Kalimat's review details (same developer)."""
import json, os, re, sys
sys.path.insert(0, os.path.dirname(__file__))
from asc_api import api

BUNDLE = "com.zakaria.buildcalc"
KALIMAT = "6835100780"

def ok(st, j, what):
    print(("ok  " if st < 300 else f"ERR {st} ") + what, "" if st < 300 else json.dumps(j)[:500])

st, j = api("GET", f"/v1/apps?filter[bundleId]={BUNDLE}")
APP = j["data"][0]["id"]
st, j = api("GET", f"/v1/apps/{APP}/appInfos")
info = j["data"][0]["id"]
st, j = api("GET", f"/v1/apps/{APP}/appStoreVersions?filter[platform]=IOS&limit=1")
version = j["data"][0]["id"]

# ---- price: free
st, j = api("GET", f"/v1/apps/{APP}/appPricePoints?filter[territory]=USA&limit=200")
free = next(p["id"] for p in j["data"] if p["attributes"]["customerPrice"] in ("0.0", "0", "0.00"))
st, j = api("POST", "/v1/appPriceSchedules", {"data": {"type": "appPriceSchedules", "relationships": {
    "app": {"data": {"type": "apps", "id": APP}},
    "baseTerritory": {"data": {"type": "territories", "id": "USA"}},
    "manualPrices": {"data": [{"type": "appPrices", "id": "${price1}"}]}}},
    "included": [{"type": "appPrices", "id": "${price1}", "attributes": {"startDate": None},
                  "relationships": {"appPricePoint": {"data": {"type": "appPricePoints", "id": free}}}}]})
ok(st, j, "price free")

# ---- availability: every territory, and new ones automatically
st, j = api("GET", "/v1/territories?limit=200")
terr = [t["id"] for t in j["data"]]
inc = [{"type": "territoryAvailabilities", "id": "${t-%s}" % t, "attributes": {"available": True},
        "relationships": {"territory": {"data": {"type": "territories", "id": t}}}} for t in terr]
st, j = api("POST", "/v2/appAvailabilities", {"data": {"type": "appAvailabilities",
    "attributes": {"availableInNewTerritories": True},
    "relationships": {"app": {"data": {"type": "apps", "id": APP}},
                      "territoryAvailabilities": {"data": [{"type": "territoryAvailabilities", "id": i["id"]} for i in inc]}}},
    "included": inc})
ok(st, j, f"availability ({len(terr)} territories)")

# ---- content rights: all our own content
ok(*api("PATCH", f"/v1/apps/{APP}", {"data": {"type": "apps", "id": APP,
    "attributes": {"contentRightsDeclaration": "DOES_NOT_USE_THIRD_PARTY_CONTENT"}}}), "content rights")

# ---- age rating: a calculator with ads, nothing else
rating = {k: "NONE" for k in ["alcoholTobaccoOrDrugUseOrReferences", "contests", "gamblingSimulated", "gunsOrOtherWeapons",
    "horrorOrFearThemes", "matureOrSuggestiveThemes", "medicalOrTreatmentInformation", "profanityOrCrudeHumor",
    "sexualContentGraphicAndNudity", "sexualContentOrNudity", "violenceCartoonOrFantasy", "violenceRealistic",
    "violenceRealisticProlongedGraphicOrSadistic"]}
rating.update({"advertising": True, "gambling": False, "lootBox": False, "messagingAndChat": False,
    "parentalControls": False, "ageAssurance": False, "unrestrictedWebAccess": False, "userGeneratedContent": False,
    "healthOrWellnessTopics": False, "socialMedia": False})
ok(*api("PATCH", f"/v1/ageRatingDeclarations/{info}", {"data": {"type": "ageRatingDeclarations", "id": info,
    "attributes": rating}}), "age rating")

# ---- App Review details: contact from Kalimat, notes from SUBMISSION.md
st, j = api("GET", f"/v1/apps/{KALIMAT}/appStoreVersions?filter[platform]=IOS&limit=5")
contact = None
for v in j["data"]:
    s2, r = api("GET", f"/v1/appStoreVersions/{v['id']}/appStoreReviewDetail")
    if s2 < 300 and r.get("data"):
        a = r["data"]["attributes"]
        contact = {k: a.get(k) for k in ("contactFirstName", "contactLastName", "contactPhone", "contactEmail")}
        break
if not contact:
    sys.exit("could not read Kalimat's review contact")

md = open(os.path.join(os.path.dirname(__file__), "SUBMISSION.md"), encoding="utf-8").read()
block = md.split("## App Review notes")[1].split("\n## ")[0]
notes = "\n".join(re.sub(r"^> ?", "", l) for l in block.splitlines() if l.startswith(">")).strip()
attrs = dict(contact, notes=notes, demoAccountRequired=False)

s2, r = api("GET", f"/v1/appStoreVersions/{version}/appStoreReviewDetail")
if s2 < 300 and r.get("data"):
    rid = r["data"]["id"]
    ok(*api("PATCH", f"/v1/appStoreReviewDetails/{rid}", {"data": {"type": "appStoreReviewDetails", "id": rid,
        "attributes": attrs}}), "review details")
else:
    ok(*api("POST", "/v1/appStoreReviewDetails", {"data": {"type": "appStoreReviewDetails", "attributes": attrs,
        "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": version}}}}}), "review details")
print(f"contact {contact['contactFirstName']} {contact['contactLastName']}, notes {len(notes)} chars")
