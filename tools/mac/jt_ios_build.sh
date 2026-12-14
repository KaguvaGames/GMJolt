#!/bin/bash
# Builds the GMJolt demo app for the iOS simulator, without signing: proves that Igor, Xcode and the xcframework fit.
#     [AUTOTEST=1] [DEVICE=1] bash tools/mac/jt_ios_build.sh [work folder]
# AUTOTEST=1 makes the app that tests itself; tools/mac/jt_ios_sim.sh runs it.
# DEVICE=1 also links the app for real iPhones (arm64, not signed, so it can't be installed).
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmjolt_ios}"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

perl "$ROOT/tools/mac/patch_ios_min.pl" || exit 1
echo "== xcframework"
EXT="$ROOT/source/GMJolt_gml/extensions/GMJolt/source"
rm -rf "$EXT/out/_xcbuild_ios" "$EXT/out/build/ios-xcframework-native-release"   # stale sub-builds keep old settings
(cd "$EXT" && cmake --preset ios-xcframework-native-release > "$OUT/cmake.log" 2>&1 \
    && cmake --build out/build/ios-xcframework-native-release --config Release --target package_ios_xcframework >> "$OUT/cmake.log" 2>&1) \
    || { echo "XCFRAMEWORK BUILD FAILED"; grep -E "error" "$OUT/cmake.log" | head -20; exit 1; }
grep -E "warning:" "$OUT/cmake.log" | grep -v "has no symbols" | sort -u | head -10

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
cp -R "$ROOT/source/GMJolt_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMJolt/source/out"
[ -n "${AUTOTEST:-}" ] && sed -i '' 's/DEMO_AUTOTEST false/DEMO_AUTOTEST true/' "$WORK/proj/scripts/scr_jt_demo/scr_jt_demo.gml"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMJolt.yyp" --config=Default "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMJolt.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMJolt"
[ -d "$XP/GMJolt.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
unzip -q -o "$WORK/proj/extensions/GMJolt/iOSSourceFromMac/GMJolt.zip" -d "$XP/Fw"

echo "== xcodebuild (simulator, no signing)"
# Xcode 27 builds the simulator from iOS 15; the game's own minimum (options_ios) is 15.0 too
(cd "$XP" && xcodebuild -project GMJolt.xcodeproj -scheme GMJolt -configuration Release -sdk iphonesimulator \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 build > "$OUT/xcodebuild.log" 2>&1)
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMJolt.app"
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1
fi
echo "build ok"

echo "app: $APP"
lipo -info "$APP/GMJolt"
echo "GMJolt functions in the app: $(nm "$APP/GMJolt" 2>/dev/null | grep -c "T ___EXT_NATIVE__jolt")"
echo "output: $OUT"
if [ -n "${DEVICE:-}" ]; then
    echo "== xcodebuild (device, no signing)"
    (cd "$XP" && xcodebuild -project GMJolt.xcodeproj -scheme GMJolt -configuration Release -sdk iphoneos \
        -destination "generic/platform=iOS" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
        IPHONEOS_DEPLOYMENT_TARGET=15.0 build > "$OUT/xcodebuild_device.log" 2>&1)
    grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild_device.log" || { echo "DEVICE BUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild_device.log" | sort -u | head -30; exit 1; }
    BIN="$WORK/dd/Build/Products/Release-iphoneos/GMJolt.app/GMJolt"
    lipo -info "$BIN"; xcrun vtool -show-build "$BIN" | grep -E "platform|minos"
    echo "GMJolt functions in the app: $(nm "$BIN" 2>/dev/null | grep -c "T ___EXT_NATIVE__jolt")"
fi
