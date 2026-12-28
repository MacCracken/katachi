#!/bin/sh
# bytes.sh — probe P1: builds the sample cup for x86_64, aarch64 and Windows, runs each and compares the files they
# write. Exits 1 when one differs, or when a target can't run. Needs qemu-aarch64 and wine.
set -eu
cd "$(dirname "$0")/../.."
OUT=build/probes
mkdir -p "$OUT"
export WINEPREFIX="$PWD/build/wine" WINEDEBUG=-all
[ -f "$WINEPREFIX/system.reg" ] || { mkdir -p "$WINEPREFIX" && wineboot -i > /dev/null 2>&1; }
cyrius build scripts/probes/cup.cyr "$OUT/cup" > "$OUT/x86.log" 2>&1 || { cat "$OUT/x86.log"; exit 1; }
cyrius build --aarch64 scripts/probes/cup.cyr "$OUT/cup-arm" > "$OUT/arm.log" 2>&1 || { cat "$OUT/arm.log"; exit 1; }
cyrius build --win scripts/probes/cup.cyr "$OUT/cup.exe" > "$OUT/win.log" 2>&1 || { cat "$OUT/win.log"; exit 1; }
rm -f "$OUT/cup-x86.glb" "$OUT/cup-arm.glb" "$OUT/cup-win.glb"
"$OUT/cup" "$OUT/cup-x86.glb"
qemu-aarch64 "$OUT/cup-arm" "$OUT/cup-arm.glb"
(cd "$OUT" && timeout 60 wine cup.exe cup-win.glb)
sha256sum "$OUT/cup-x86.glb" "$OUT/cup-arm.glb" "$OUT/cup-win.glb"
cmp "$OUT/cup-x86.glb" "$OUT/cup-arm.glb"
cmp "$OUT/cup-x86.glb" "$OUT/cup-win.glb"
echo "the same bytes on three targets"
