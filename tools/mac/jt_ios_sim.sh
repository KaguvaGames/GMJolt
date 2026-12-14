#!/bin/bash
# Runs the autotest of the app that `AUTOTEST=1 tools/mac/jt_ios_build.sh` made, in the iOS SIMULATOR.
#     bash tools/mac/jt_ios_sim.sh [the same work folder]
# Never touches a real device: it creates (or reuses) its own simulator "gmjolt_autotest_sim", and switches it off again.
set -u
WORK="${1:-/tmp/gmjolt_ios}"
SIM_NAME="gmjolt_autotest_sim"
BUNDLE="com.kaguva.gmjolt"
OUT="$WORK/out"
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMJolt.app"
[ -d "$APP" ] || { echo "NO APP: $APP"; exit 1; }

# An app linked with the iOS 27 SDK must use UIKit scenes, and GameMaker 2024.14's does not: iOS 27 stops it at start.
# For this simulator test only, mark the program as linked with the iOS 18 SDK and sign it again (ad hoc).
lipo -info "$APP/GMJolt" | grep -q x86_64 && lipo -thin arm64 "$APP/GMJolt" -output "$APP/GMJolt.thin" && mv "$APP/GMJolt.thin" "$APP/GMJolt"
vtool -set-build-version 7 15.0 18.0 -replace -output "$APP/GMJolt.tmp" "$APP/GMJolt" 2>> "$OUT/xcodebuild.log" && mv "$APP/GMJolt.tmp" "$APP/GMJolt"
codesign -f -s - --deep "$APP" 2>> "$OUT/xcodebuild.log"

echo "== simulator"
UDID=$(xcrun simctl list devices | grep " $SIM_NAME (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
if [ -z "$UDID" ]; then
    RUNTIME=$(xcrun simctl list runtimes | grep -E "^iOS " | grep -v unavailable | tail -1 | sed -E 's/.* - (com\.apple\.[^ ]+).*/\1/')
    # a current model: the list is sorted by name, so "iPhone 7" would come last and the newest runtime refuses it
    TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 17 \(" | head -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    [ -n "$TYPE" ] || TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 1[5-9] \(" | tail -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    UDID=$(xcrun simctl create "$SIM_NAME" "$TYPE" "$RUNTIME")
    echo "created $SIM_NAME $UDID ($TYPE, $RUNTIME)"
fi
xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1
xcrun simctl uninstall "$UDID" "$BUNDLE" 2>/dev/null
xcrun simctl install "$UDID" "$APP" || { echo "INSTALL FAILED"; exit 1; }
xcrun simctl launch --console-pty "$UDID" "$BUNDLE" > "$OUT/console.log" 2>&1 &
LPID=$!

echo "== waiting for the autotest"
DATA=""
SECS=0
while [ $SECS -lt 600 ]; do
    sleep 2; SECS=$((SECS + 2))
    [ -z "$DATA" ] && DATA=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data 2>/dev/null)
    LOG=$( [ -n "$DATA" ] && find "$DATA" -name "gmjolt_autotest_log.txt" 2>/dev/null | head -1)
    if [ -n "$LOG" ] && grep -q "RESULT=" "$LOG"; then break; fi
done
xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null
kill $LPID 2>/dev/null
if [ -n "${LOG:-}" ]; then cp "$(dirname "$LOG")"/gmjolt_autotest_*.png "$LOG" "$OUT/" 2>/dev/null; cat "$LOG"; else echo "NO gmjolt_autotest_log.txt after ${SECS}s"; grep -iE "error|exception|crash" "$OUT/console.log" | head -20; fi
xcrun simctl shutdown "$UDID" 2>/dev/null
echo "output: $OUT"
