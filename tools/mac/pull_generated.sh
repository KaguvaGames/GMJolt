#!/bin/bash
# Copies what extgen generated on the Mac (and the Mac/iOS binaries) back into this repo.
# Run it after every extgen run, before the next sync_to_mac.sh / sync_to_windowspc.sh: those send this repo's
# GMJolt.yy, which must be the one extgen patched.
set -e
cd "$(dirname "$0")/../../.."
E=GMJolt/source/GMJolt_gml/extensions/GMJolt
ssh macmini "cd ~/Github && tar cf - GMJolt/docs GMJolt/source/GMJolt_gml/scripts/GMJolt_API GMJolt/source/GMJolt_gml/scripts/ExtensionCore_api \
  $E/GMJolt.yy $E/injections $E/AndroidSource/Java $E/source/code_gen $E/source/cmake $E/source/CMakeLists.txt \
  $E/source/CMakePresets.json $E/source/extgen.schema.json $E/source/src/native/GMJolt_native.h \
  \$(ls -d $E/libGMJolt.dylib $E/iOSSourceFromMac 2>/dev/null)" | tar xf -
