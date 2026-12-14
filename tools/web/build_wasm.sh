#!/bin/bash
# Compiles the extension to WebAssembly on the Mac (emsdk 4.0.15) and makes GMJolt.js here. From the laptop, Git Bash.
set -e
cd "$(dirname "$0")/../.."
bash tools/mac/sync_to_mac.sh
ssh macmini "~/tools/heavy.sh bash -s" <<'R'
set -e -o pipefail
source ~/tools/emsdk/emsdk_env.sh >/dev/null 2>&1
S=~/Github/GMJolt/source/GMJolt_gml/extensions/GMJolt/source; O=/tmp/gmjolt_wasm; rm -rf $O; mkdir -p $O; cd $O
INC="-isystem $S/third_party/jolt -I$S/third_party -I$S -I$S/src -I$S/src/native -I$S/src/core -I$S/src/include -I$S/code_gen"
# the same defines as third_party/CMakeLists.txt. -msse4.2: Emscripten turns Jolt's SSE code into WebAssembly SIMD
F="-O2 -DNDEBUG -msimd128 -msse4.2 -ffp-contract=off -fno-exceptions -fvisibility=hidden -ffunction-sections -fdata-sections -DJPH_CROSS_PLATFORM_DETERMINISTIC -DJPH_OBJECT_LAYER_BITS=64 -DJPH=JPH_gmjolt"
export INC F
find $S/third_party/jolt/Jolt -name '*.cpp' | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -w $INC -c $1 -o j_$(basename $1).o' _ {}
printf '%s\n' $S/src/core/*.cpp $S/src/native/*.cpp $S/code_gen/native/*.cpp $S/code_gen/core/*.cpp \
  | xargs -P 4 -I{} sh -c 'em++ -std=c++17 $F -Wall -Wextra -Wno-missing-field-initializers -Wno-unused-parameter $INC -c $1 -o $(basename $1).o' _ {}
EXPORTS=$(grep -o '__EXT_NATIVE__[A-Za-z0-9_]*' $S/code_gen/native/GMJoltInternal_exports.h | sort -u | sed 's/^/,_/' | tr -d '\n')
em++ $F *.o -o GMJolt.wasm -sSTANDALONE_WASM --no-entry -sALLOW_MEMORY_GROWTH=1 -sINITIAL_MEMORY=16MB -sSTACK_SIZE=1MB \
  -sEXPORTED_FUNCTIONS=_malloc,_free$EXPORTS -sERROR_ON_UNDEFINED_SYMBOLS=0 -sFILESYSTEM=0 -Wl,--gc-sections
ls -la GMJolt.wasm
R
mkdir -p _work/web
scp -q macmini:/tmp/gmjolt_wasm/GMJolt.wasm _work/web/
python tools/web/make_web.py _work/web/GMJolt.wasm
python tools/web/make_web.py --yy
