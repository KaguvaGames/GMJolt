#!/bin/bash
# Builds tests/core_test.cpp with the engine and Jolt, and runs it: without threads, then with GMJobs' threads when its sources
# lie beside this repo; then the same with Jolt's own checks (asserts) and the sanitizers. Linux or macOS.
# Usage: tests/run.sh | tests/run.sh fast | tests/run.sh bench | tests/run.sh trace (do two very different builds agree to the last bit?)
cd "$(dirname "$0")/.." || exit 1
SRC=source/GMJolt_gml/extensions/GMJolt/source
JOBS=../GMJobs/source/GMJobs_gml/extensions/GMJobs/source
OUT=${GMJOLT_TEST_OUT:-/tmp/gmjolt_test}
CXX=${CXX:-clang++}; CC=${CC:-clang}
mkdir -p "$OUT"
# To measure what they cost: JT_SIMD="" (SSE2), JT_SIMD="-mavx2 -mbmi -mpopcnt -mlzcnt -mf16c", JT_SAME="" (not the same on every platform)
SIMD="${JT_SIMD--msse4.2 -mpopcnt}"; [ "$(uname -m)" = x86_64 ] || SIMD=""
SAME="${JT_SAME--DJPH_CROSS_PLATFORM_DETERMINISTIC -ffp-contract=off}"
FLAGS="-std=c++17 -pthread $SIMD $SAME -DJPH_OBJECT_LAYER_BITS=64 -DJPH=JPH_gmjolt"
OWN="-Wall -Wextra -Wno-missing-field-initializers -Wno-unused-parameter -g1"
INC="-I$SRC/src -I$SRC/src/core -I$SRC/src/include -I$SRC/code_gen -isystem $SRC/third_party/jolt"

CHECKED="-O1 -DJPH_ENABLE_ASSERTS -fsanitize=address,undefined -fno-sanitize-recover=undefined -fno-sanitize=alignment,function"

build() { # name, flags
    local o="$OUT/$1"
    mkdir -p "$o/jolt" "$o/lib"
    for f in $(find $SRC/third_party/jolt/Jolt -name '*.cpp'); do
        t="$o/jolt/$(basename "$f" .cpp).o"
        [ -e "$t" ] || echo "$CXX $FLAGS -w $2 $INC -c $f -o $t"
    done | tr '\n' '\0' | xargs -0 -r -n 1 -P 4 sh -c || exit 1
    # What is already built counts only while the sources are the same (by contents: copied files can have any date)
    local heads; heads=$(cat $SRC/src/core/*.h $SRC/src/include/*.h $SRC/code_gen/*/*.h tests/run.sh 2>/dev/null | cksum)
    for f in $SRC/src/core/*.cpp $SRC/code_gen/core/*.cpp $SRC/code_gen/native/*.cpp tests/core_test.cpp; do
        t="$o/$(basename "$f" .cpp).o"
        w=$OWN; case $f in *code_gen*) w=-w;; esac
        now="$heads $(cksum < "$f")"
        [ -e "$t" ] && [ "$(cat "$t.sum" 2>/dev/null)" = "$now" ] || echo "$CXX $FLAGS $w $2 $INC -c $f -o $t && echo '$now' > $t.sum"
    done | tr '\n' '\0' | xargs -0 -r -n 1 -P 4 sh -c || exit 1
    $CXX $2 -pthread "$o"/*.o "$o"/jolt/*.o -ldl -o "$o/test" || exit 1
    if [ -d "$JOBS/src" ] && [ ! -e "$o/lib/libGMJobs.so" ]; then
        $CC -w -O2 $2 -fPIC -fvisibility=hidden -I$JOBS/third_party/miniz -c $JOBS/third_party/gmjobs_miniz.c -o "$o/lib/miniz.o" &&
            $CXX -std=c++17 -w $2 -fPIC -fvisibility=hidden -shared -pthread -I$JOBS/src/include -I$JOBS/src/core -I$JOBS/third_party \
                -I$JOBS/third_party/miniz $JOBS/src/core/*.cpp "$o/lib/miniz.o" -Wl,-soname,libGMJobs.so -o "$o/lib/libGMJobs.so"
    fi
}
run() { LD_LIBRARY_PATH="$OUT/$1/lib" "$OUT/$1/test" $2 $3; }

if [ "$1" = bench ]; then
    build fast "-O2 -DNDEBUG"
    run fast bench
    exit
fi
if [ "$1" = trace ]; then
    build fast "-O2 -DNDEBUG"
    build safe "$CHECKED"
    run fast trace 400 > "$OUT/fast.txt"; run safe trace 400 > "$OUT/safe.txt"
    cmp "$OUT/fast.txt" "$OUT/safe.txt" && { echo "the same in all $(wc -l < "$OUT/fast.txt") lines"; exit; }
    diff "$OUT/fast.txt" "$OUT/safe.txt" | head -20
    exit 1
fi
build fast "-O2 -DNDEBUG"
run fast alone || exit 1
[ -e "$OUT/fast/lib/libGMJobs.so" ] && { run fast threads || exit 1; }
[ "$1" = fast ] && exit
build safe "$CHECKED"
run safe alone || exit 1
if [ -e "$OUT/safe/lib/libGMJobs.so" ]; then
    run safe threads || exit 1
    build race "-O1 -DNDEBUG -fsanitize=thread"
    # Data races only. It also warns about two read locks of Jolt that characters take in another order than the step does: they
    # run one after the other, in the same thread, and never at the same time
    TSAN_OPTIONS="detect_deadlocks=0 $TSAN_OPTIONS" run race threads || exit 1
fi
echo "all good"
