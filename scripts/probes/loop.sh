#!/bin/sh
# loop.sh — probe P2: the time from a saved change to a new picture. Each round changes the cup's height, compiles the
# model, runs it and draws it. `loop.sh hisab` compiles hisab's whole bundle ($HISAB) into the model too, as a real
# model will. Prints the milliseconds of each step. Build the viewer first: scripts/build-view.sh.
set -eu
cd "$(dirname "$0")/../.."
OUT=build/probes
HISAB=${HISAB:-../hisab/dist/hisab.cyr}
now() { date +%s%N; }
: > "$OUT/loop.cyr"
for h in 0.091 0.092 0.093 0.094 0.095; do
    if [ "${1:-}" = hisab ]; then cp "$HISAB" "$OUT/hisab.cyr"; echo 'include "build/probes/hisab.cyr"' > "$OUT/loop.cyr"; else : > "$OUT/loop.cyr"; fi
    sed "s/0\.090/$h/g" scripts/probes/cup.cyr >> "$OUT/loop.cyr"
    a=$(now)
    cyrius build "$OUT/loop.cyr" "$OUT/loop" > "$OUT/loop.log" 2>&1 || { cat "$OUT/loop.log"; exit 1; }
    b=$(now)
    "$OUT/loop" "$OUT/loop.glb"
    c=$(now)
    build/katachi-view "$OUT/loop.glb" "$OUT/loop.png" > "$OUT/loop.view" 2>&1 || { cat "$OUT/loop.view"; exit 1; }
    d=$(now)
    echo "compile $(((b - a) / 1000000))  model $(((c - b) / 1000000))  picture $(((d - c) / 1000000))  total $(((d - a) / 1000000)) ms"
done
