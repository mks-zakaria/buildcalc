#!/usr/bin/env python3
"""Uploads store/screenshots-en/*.png to the 6.9" slot (APP_IPHONE_67) of the en-US listing of
Truss; every other locale falls back to it. Other sets: push_screenshots.py <SLOT> <folder> [locale].
Idempotent: a file whose name is already in the set is skipped; --replace deletes the set first. Order = the leading number of each file name."""
import glob, hashlib, json, os, sys, urllib.request
sys.path.insert(0, os.path.dirname(__file__))
from asc_api import api
st, j = api("GET", "/v1/apps?filter[bundleId]=com.zakaria.buildcalc")
if not j.get("data"): sys.exit("No app record for com.zakaria.buildcalc yet: create it in App Store Connect first.")
APP = j["data"][0]["id"]
ARGS = [a for a in sys.argv[1:] if not a.startswith("--")]
LOCALE = ARGS[2] if len(ARGS) > 2 else "en-US"
SLOT = ARGS[0] if len(ARGS) > 0 else "APP_IPHONE_67"
FOLDER = ARGS[1] if len(ARGS) > 1 else "screenshots-en"
HERE = os.path.dirname(os.path.abspath(__file__))

st, j = api("GET", f"/v1/apps/{APP}/appStoreVersions")
version = next(d["id"] for d in j["data"] if d["attributes"]["appStoreState"] in ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED"))
st, j = api("GET", f"/v1/appStoreVersions/{version}/appStoreVersionLocalizations")
loc = next(d["id"] for d in j["data"] if d["attributes"]["locale"] == LOCALE)
st, j = api("GET", f"/v1/appStoreVersionLocalizations/{loc}/appScreenshotSets")
sset = next((d["id"] for d in j["data"] if d["attributes"]["screenshotDisplayType"] == SLOT), None)
if not sset:
    st, j = api("POST", "/v1/appScreenshotSets", {"data": {"type": "appScreenshotSets",
        "attributes": {"screenshotDisplayType": SLOT},
        "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": loc}}}}})
    sset = j["data"]["id"]
st, j = api("GET", f"/v1/appScreenshotSets/{sset}/appScreenshots")
if "--replace" in sys.argv:          # re-rendered images: drop the set's current screenshots first
    for d in j["data"]:
        print("delete", d["attributes"]["fileName"], api("DELETE", f"/v1/appScreenshots/{d['id']}")[0])
    j = {"data": []}
have = {d["attributes"]["fileName"]: d["id"] for d in j["data"]}

ids = []
for path in sorted(glob.glob(os.path.join(HERE, FOLDER, "*.png")), key=lambda p: int(os.path.basename(p).split("-")[0])):
    name = os.path.basename(path)
    if name in have:
        print("skip", name); ids.append(have[name]); continue
    data = open(path, "rb").read()
    st, j = api("POST", "/v1/appScreenshots", {"data": {"type": "appScreenshots",
        "attributes": {"fileName": name, "fileSize": len(data)},
        "relationships": {"appScreenshotSet": {"data": {"type": "appScreenshotSets", "id": sset}}}}})
    if st >= 300: print("reserve failed", name, json.dumps(j)[:400]); sys.exit(1)
    sid = j["data"]["id"]
    for op in j["data"]["attributes"]["uploadOperations"]:
        part = data[op["offset"]:op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], data=part, method=op["method"],
                                     headers={h["name"]: h["value"] for h in op["requestHeaders"]})
        urllib.request.urlopen(req).read()
    st, j = api("PATCH", f"/v1/appScreenshots/{sid}", {"data": {"type": "appScreenshots", "id": sid,
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    print("uploaded", name, st)
    ids.append(sid)

st, j = api("PATCH", f"/v1/appScreenshotSets/{sset}/relationships/appScreenshots",
            {"data": [{"type": "appScreenshots", "id": i} for i in ids]})
print("order pinned:", st)
