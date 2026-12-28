#!/usr/bin/env bash
# gates.sh — every check there is. CI runs this script whole.
#
#   bash scripts/gates.sh                  # everything; logs in build/gates/
#   bash scripts/gates.sh models elf       # some parts
#
# The parts run at the same time: hygiene, elf, aarch64, pe, models and fuzz. It needs qemu-aarch64 and wine for the
# other targets, and Khronos's gltf_validator, on the PATH or in $GLTF_VALIDATOR. What is missing is skipped by name.
#
# A change to a model's bytes fails `models`. When it is meant, say so in the CHANGELOG and run
#   bash scripts/gates.sh golden
set -u
cd "$(dirname "$0")/.." || exit 2
OUT=build/gates
mkdir -p "$OUT"
export WINEDEBUG=-all
VALIDATOR=${GLTF_VALIDATOR:-$(command -v gltf_validator || true)}
MODELS=("stool:" "stool:--set legs=5 --set splay=15 --set height=0.8" "shapes:")

have() { command -v "$1" > /dev/null; }
bad() { echo "FAILED: $*"; exit 1; }

part_hygiene() {
    local f
    cyrius deps --verify > "$OUT/deps.log" 2>&1 || { tail -5 "$OUT/deps.log"; bad "cyrius.lock"; }
    for f in src/*.cyr programs/*.cyr examples/*.cyr tests/*.*cyr; do
        cyrius fmt --check "$f" > /dev/null 2>&1 || bad "format of $f"
    done
    cyrius lint src/*.cyr programs/*.cyr examples/*.cyr > "$OUT/lint.log" 2>&1 || bad "lint"
    grep -q '^0 warnings total' "$OUT/lint.log" || { grep warn "$OUT/lint.log"; bad "lint"; }
    # src/lib.cyr and [lib] name the same modules in the same order.
    diff <(sed -n 's/^include "\(.*\)"$/\1/p' src/lib.cyr) <(sed -n '/^\[lib\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml) \
        || bad "src/lib.cyr and [lib] differ"
    cyrius distlib --check > "$OUT/dist.log" 2>&1 || { tail -5 "$OUT/dist.log"; bad "dist/katachi.cyr is not current"; }
}

suites() { # suites <name> [flags...]
    local name=$1 log="$OUT/$1.log" n
    shift
    n=$(find tests -name '*.tcyr' | wc -l)
    cyrius test "$@" tests > "$log" 2>&1 || { grep -E 'FAIL|error' "$log" | head -10; bad "the suites on $name"; }
    grep -q "^$n passed, 0 failed" "$log" || bad "not all $n suites ran on $name"
    ! grep -q 'warning:' "$log" || { grep 'warning:' "$log" | head -5; bad "warnings on $name"; }
    tr -d '\r' < "$log" | awk '/^[0-9]+ passed, [0-9]+ failed \([0-9]+ total\)/ { s += $1 } END { print s " checks" }'
}
part_elf() { suites elf; }
part_aarch64() { if have qemu-aarch64; then suites aarch64 --aarch64; else echo "SKIPPED: no qemu-aarch64"; fi; }
# A Wine for one part, made once, with a server that stays until the part ends. When two parts share a server, or it
# leaves between two programs, a program can meet it on its way out: "wine client error: Connection reset by peer".
wine_ready() { # wine_ready <part>
    export WINEPREFIX="$PWD/$OUT/wine-$1"
    [ -f "$WINEPREFIX/system.reg" ] || { mkdir -p "$WINEPREFIX" && wineboot -i > /dev/null 2>&1; }
    wineserver -w
    wineserver -p
    trap 'wineserver -k' EXIT
}
part_pe() { if have wine; then wine_ready pe; suites pe --win; else echo "SKIPPED: no wine"; fi; }

# Builds the sample models on one target: models <dir> <how to run> [flags...]. One file for each line of MODELS.
models() {
    local dir=$1 how=$2 i entry name exe
    shift 2
    mkdir -p "$dir"
    for name in stool shapes; do
        exe="$dir/$name"
        [ "$how" != wine ] || exe="$exe.exe"
        cyrius build "$@" "examples/$name.cyr" "$exe" > "$dir/$name.log" 2>&1 || { tail -5 "$dir/$name.log"; return 1; }
        ! grep -q 'warning:' "$dir/$name.log" || { grep 'warning:' "$dir/$name.log" | head -5; return 1; }
    done
    for i in "${!MODELS[@]}"; do
        entry=${MODELS[$i]}
        exe=${entry%%:*}
        [ "$how" != wine ] || exe="$exe.exe"
        # shellcheck disable=SC2086 # the parameters are words
        (cd "$dir" && $how ./"$exe" build "$i.glb" ${entry#*:} > "$i.told") || return 1
    done
}
sums() { (cd "$1" && for i in "${!MODELS[@]}"; do sha256sum "$i.glb" | sed "s/ .*/  ${MODELS[$i]}/"; done); }

part_models() {
    local jobs=() t
    rm -rf "$OUT/models"
    models "$OUT/models/elf" "" & jobs+=($!)
    ! have qemu-aarch64 || { models "$OUT/models/aarch64" qemu-aarch64 --aarch64 & jobs+=($!); }
    ! have wine || { wine_ready models; models "$OUT/models/pe" wine --win & jobs+=($!); }
    for t in "${jobs[@]}"; do wait "$t" || bad "building the sample models"; done
    for t in "$OUT"/models/*; do
        diff <(sums "$t") tests/golden/models.sha256 || bad "the bytes of the sample models on $(basename "$t")"
    done
    echo "${#MODELS[@]} models, the same bytes on: $(ls "$OUT/models" | tr '\n' ' ')"
    if [ -z "$VALIDATOR" ]; then echo "SKIPPED: no gltf_validator"; return; fi
    for t in "$OUT"/models/elf/*.glb; do
        "$VALIDATOR" -o "$t" > "$t.json" 2> /dev/null || bad "Khronos's validator on $t"
        grep -q '"numErrors": 0' "$t.json" && grep -q '"numWarnings": 0' "$t.json" || bad "Khronos's validator on $t"
    done
    echo "Khronos's validator: no errors, no warnings"
}

part_fuzz() {
    cyrius fuzz --poison tests > "$OUT/fuzz.log" 2>&1 || { tail -5 "$OUT/fuzz.log"; bad "fuzzing"; }
    grep 'files written' "$OUT/fuzz.log" | sed 's/.*fuzz: //'
}

if [ "${1:-}" = golden ]; then
    rm -rf "$OUT/golden"
    models "$OUT/golden" "" || exit 1
    sums "$OUT/golden" > tests/golden/models.sha256
    cat tests/golden/models.sha256
    exit 0
fi

PARTS=("$@")
[ $# -gt 0 ] || PARTS=(hygiene elf aarch64 pe models fuzz)
cyrius deps > "$OUT/resolve.log" 2>&1 || { tail -5 "$OUT/resolve.log"; exit 1; }
PIDS=()
for p in "${PARTS[@]}"; do
    declare -F "part_$p" > /dev/null || { echo "gates.sh: there is no part '$p'" >&2; exit 2; }
    ("part_$p") > "$OUT/$p.out" 2>&1 &
    PIDS+=($!)
done
FAILED=0
for i in "${!PARTS[@]}"; do
    if wait "${PIDS[$i]}"; then echo "=== ${PARTS[$i]}: ok"; else echo "=== ${PARTS[$i]}: FAILED"; FAILED=1; fi
    sed 's/^/    /' "$OUT/${PARTS[$i]}.out"
done
exit $FAILED
