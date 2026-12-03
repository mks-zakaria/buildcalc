#!/usr/bin/env python3
"""Uploads store/preview-en/*.mp4 (App Store preview videos, 886×1920, 15–30 s) to the 6.9"
preview slot (IPHONE_67) of the en-US listing; other locales fall back to it. The App Store plays
previews before the screenshots. Idempotent: a file whose name is already in the set is skipped.
Poster frame = POSTER (HH:MM:SS:FF), a frame that shows a finished result."""
import glob, hashlib, json, os, sys, time, urllib.request
sys.path.insert(0, os.path.dirname(__file__))
from asc_api import api
POSTER = "00:00:05:00"
LOCALE = sys.argv[1] if len(sys.argv) > 1 else "en-US"
HERE = os.path.dirname(os.path.abspath(__file__))

st, j = api("GET", "/v1/apps?filter[bundleId]=com.zakaria.buildcalc")
APP = j["data"][0]["id"]
st, j = api("GET", f"/v1/apps/{APP}/appStoreVersions")
version = next(d["id"] for d in j["data"] if d["attributes"]["appStoreState"] in ("PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED"))
st, j = api("GET", f"/v1/appStoreVersions/{version}/appStoreVersionLocalizations")
loc = next(d["id"] for d in j["data"] if d["attributes"]["locale"] == LOCALE)
st, j = api("GET", f"/v1/appStoreVersionLocalizations/{loc}/appPreviewSets")
pset = next((d["id"] for d in j["data"] if d["attributes"]["previewType"] == "IPHONE_67"), None)
if not pset:
    st, j = api("POST", "/v1/appPreviewSets", {"data": {"type": "appPreviewSets",
        "attributes": {"previewType": "IPHONE_67"},
        "relationships": {"appStoreVersionLocalization": {"data": {"type": "appStoreVersionLocalizations", "id": loc}}}}})
    if st >= 300: sys.exit("preview set: " + json.dumps(j)[:400])
    pset = j["data"]["id"]
st, j = api("GET", f"/v1/appPreviewSets/{pset}/appPreviews")
have = {d["attributes"]["fileName"]: d["id"] for d in j["data"]}

for path in sorted(glob.glob(os.path.join(HERE, "preview-en", "*.mp4"))):
    name = os.path.basename(path)
    if name in have: print("skip", name); continue
    data = open(path, "rb").read()
    st, j = api("POST", "/v1/appPreviews", {"data": {"type": "appPreviews",
        "attributes": {"fileName": name, "fileSize": len(data), "mimeType": "video/mp4", "previewFrameTimeCode": POSTER},
        "relationships": {"appPreviewSet": {"data": {"type": "appPreviewSets", "id": pset}}}}})
    if st >= 300: sys.exit("reserve failed: " + json.dumps(j)[:500])
    pid = j["data"]["id"]
    for op in j["data"]["attributes"]["uploadOperations"]:
        part = data[op["offset"]:op["offset"] + op["length"]]
        req = urllib.request.Request(op["url"], data=part, method=op["method"],
                                     headers={h["name"]: h["value"] for h in op["requestHeaders"]})
        urllib.request.urlopen(req).read()
    st, j = api("PATCH", f"/v1/appPreviews/{pid}", {"data": {"type": "appPreviews", "id": pid,
        "attributes": {"uploaded": True, "sourceFileChecksum": hashlib.md5(data).hexdigest()}}})
    print("uploaded", name, st, "" if st < 300 else json.dumps(j)[:400])
    # Apple transcodes the video; report its verdict
    for _ in range(40):
        time.sleep(15)
        st, j = api("GET", f"/v1/appPreviews/{pid}")
        ad = j["data"]["attributes"].get("assetDeliveryState") or {}
        if ad.get("state") in ("COMPLETE", "FAILED"):
            print(" ", ad.get("state"), ad.get("errors") or "", ad.get("warnings") or ""); break
    else:
        print("  still processing; check App Store Connect")
