#!/bin/bash
# Copies the repo's sources (no build outputs) from this laptop to the Ubuntu VM (~/Github/GMJolt).
# sync.sh core copies only the C++ sources and the tests.
set -e
cd "$(dirname "$0")/../../.."
FROM=GMJolt
[ "$1" = core ] && FROM="GMJolt/tests GMJolt/source/GMJolt_gml/extensions/GMJolt/source/src GMJolt/source/GMJolt_gml/extensions/GMJolt/source/code_gen"
tar cf - --exclude=out --exclude='_work*' --exclude='*.dll' --exclude='*.dylib' --exclude='*.so' --exclude='*.zip' \
  --exclude='*.xcframework' --exclude='*.wasm' --exclude=.git $FROM | ssh ubuntuvm 'mkdir -p ~/Github && cd ~/Github && tar xf -' 2>/dev/null
