#!/bin/sh
# view.sh — builds scripts/probes/view.cyr into build/probes/view, the way soorat's scripts/gpu_test.sh builds its GPU
# programs: an object from cycc, linked with mabda's launcher and its static wgpu-native.
#
# It reads the checkouts beside this one ($SOORAT, $MABDA) and writes only to build/probes.
# Needs: cycc, gcc, objcopy, git and mabda's deps/wgpu-native (mabda's deps/fetch-wgpu.sh).
set -eu
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
SOORAT=${SOORAT:-$ROOT/../soorat}
MABDA=${MABDA:-$ROOT/../mabda}
OUT=$ROOT/build/probes
WGPU=$MABDA/deps/wgpu-native
TAG=$(sed -n '/^\[deps.mabda\]/,/^$/s/^tag = "\(.*\)"/\1/p' "$SOORAT/cyrius.cyml")
mkdir -p "$OUT"
if [ ! -f "$OUT/wgpu_main.o" ]; then
    git -C "$MABDA" show "$TAG:deps/wgpu_main.c" > "$OUT/wgpu_main.c"
    gcc -c "$OUT/wgpu_main.c" -I"$MABDA/deps" -I"$WGPU/include" -o "$OUT/wgpu_main.o"
fi
{
    echo "object;"
    for l in string fmt alloc vec str syscalls io args math ganita tagged result freelist sakshi fnptr overflow bayan \
        dynlib chrono thread_local; do echo "include \"lib/$l.cyr\""; done
    cat "$ROOT/scripts/probes/view.cyr"
} > "$OUT/view.unit.cyr"
(cd "$SOORAT" && cycc < "$OUT/view.unit.cyr" > "$OUT/view.o" 2> "$OUT/view.log") || { cat "$OUT/view.log"; exit 1; }
objcopy -L memcpy -L memset -L memchr -L strlen -L strchr -L strstr -L memeq -L atoi -L print_num -L println "$OUT/view.o"
gcc "$OUT/wgpu_main.o" "$OUT/view.o" "$WGPU/lib/libwgpu_native.a" -lpthread -ldl -lm -o "$OUT/view"
