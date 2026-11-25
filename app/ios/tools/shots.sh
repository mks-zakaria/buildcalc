#!/bin/zsh
# Runs UITests/ScreenWalk.swift on one device or simulator and exports a PNG of every screen.
#   ./tools/shots.sh <device or simulator id> <output folder>
cd "$(dirname "$0")/.."
rm -rf build-device/Shots.xcresult "$2"
xcodebuild test -project BuildCalc.xcodeproj -scheme BuildCalc -destination "id=$1" -allowProvisioningUpdates \
  -derivedDataPath build-device -resultBundlePath build-device/Shots.xcresult \
  -only-testing:BuildCalcUITests/ScreenWalk > build-device/shots.log 2>&1
grep -E "Test Case .* (passed|failed)|error: " build-device/shots.log | tail -12
xcrun xcresulttool export attachments --path build-device/Shots.xcresult --output-path "$2" > /dev/null
