#!/usr/bin/env python3
"""Checks one translation against the English source.
   python3 tools/check_strings.py fr
Fails if a key is missing or extra, a value is empty, a format placeholder (%@, %ld) is lost
or added, or InfoPlist.strings lacks a permission text."""
import json, re, subprocess, sys
from collections import Counter

def load(path):
    out = subprocess.run(["plutil", "-convert", "json", "-o", "-", path], capture_output=True, text=True)
    if out.returncode:
        sys.exit(f"{path}: not a valid .strings file\n{out.stderr}")
    return json.loads(out.stdout)

def specs(s):
    # %@, %ld, %d and their positional forms %1$@, %2$ld
    return Counter(re.sub(r"\d+\$", "", m) for m in re.findall(r"%(?:\d+\$)?(?:@|ld|d)", s))

lang = sys.argv[1]
base = "Resources/Localization"
en, xx = load(f"{base}/en.lproj/Localizable.strings"), load(f"{base}/{lang}.lproj/Localizable.strings")
problems = []
problems += [f"missing: {k!r}" for k in en if k not in xx]
problems += [f"extra: {k!r}" for k in xx if k not in en]
for k, v in xx.items():
    if k in en and not v.strip():
        problems.append(f"empty: {k!r}")
    elif k in en and "%" in k and specs(k) != specs(v):
        problems.append(f"placeholders differ: {k!r} -> {v!r}")
info = load(f"{base}/{lang}.lproj/InfoPlist.strings")
for key in ["NSUserTrackingUsageDescription", "NSPhotoLibraryAddUsageDescription"]:
    if not info.get(key, "").strip():
        problems.append(f"InfoPlist.strings lacks {key}")
print("\n".join(problems) if problems else f"{lang}: OK, {len(xx)} strings")
sys.exit(1 if problems else 0)
