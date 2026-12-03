#!/bin/zsh
# Records the App Store preview footage: the 6.9" simulator while UITests/PreviewWalk runs.
#   tools/record_preview.sh <out dir>
# Writes <out dir>/raw.mov and <out dir>/marks.txt ("name seconds-from-start" per line).
set -e
OUT=${1:?out dir}; mkdir -p "$OUT"
SIM=$(xcrun simctl list devices | grep -m1 "Truss-17ProMax" | grep -oE "[0-9A-F-]{36}")
xcrun simctl bootstatus "$SIM" -b >/dev/null
xcrun simctl status_bar "$SIM" override --time "9:41" --batteryState charged --batteryLevel 100 \
  --cellularMode active --cellularBars 4 --wifiBars 3 --dataNetwork wifi
DD=${DD:-/tmp/truss-preview-dd}
# build first so the recording does not include the compile
xcodebuild -project BuildCalc.xcodeproj -scheme BuildCalc -destination "id=$SIM" -derivedDataPath "$DD" \
  build-for-testing -quiet
rm -f "$OUT/raw.mov"
xcrun simctl io "$SIM" recordVideo --codec h264 --force "$OUT/raw.mov" 2>/dev/null &
REC=$!
sleep 2
START=$(python3 -c 'import time; print(time.time())')
xcodebuild -project BuildCalc.xcodeproj -scheme BuildCalc -destination "id=$SIM" -derivedDataPath "$DD" \
  -only-testing:BuildCalcUITests/PreviewWalk/testPreview test-without-building 2>&1 \
  | grep -E "PREVIEW-MARK|TEST (SUCCEEDED|FAILED)" | tee "$OUT/test.log"
sleep 1
kill -INT $REC; wait $REC 2>/dev/null || true
xcrun simctl status_bar "$SIM" clear
python3 - "$OUT" "$START" <<'EOF'
import sys, re
out, start = sys.argv[1], float(sys.argv[2])
marks = [(m.group(1), float(m.group(2)) - start) for m in re.finditer(r"PREVIEW-MARK (\S+) ([\d.]+)", open(out + "/test.log").read())]
open(out + "/marks.txt", "w").write("".join(f"{n} {t:.2f}\n" for n, t in marks))
print(marks)
EOF
