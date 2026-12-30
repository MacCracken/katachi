#!/usr/bin/env bash
# gates.sh — every check there is. CI runs this script whole.
#
#   bash scripts/gates.sh                  # everything; logs in build/gates/
#   bash scripts/gates.sh models elf       # some parts
#
# The parts run at the same time: hygiene, elf, aarch64, pe, models, fuzz and view. It needs qemu-aarch64 and wine for
# the other targets, Khronos's gltf_validator, on the PATH or in $GLTF_VALIDATOR, and for katachi-view what
# scripts/build-view.sh names, and a GPU or Mesa's software driver. What is missing is skipped by name, and in CI it is a
# failure: nobody reads the log of a gate that passed.
#
# A change to a model's bytes fails `models`, and one to the looks of a picture fails `view`. When it is meant, say so in
# the CHANGELOG and run
#   bash scripts/gates.sh golden       # the bytes of the sample models
#   bash scripts/gates.sh pictures     # the approved pictures; look at them before you commit them
set -u
cd "$(dirname "$0")/.." || exit 2
OUT=build/gates
mkdir -p "$OUT"
export WINEDEBUG=-all
VALIDATOR=${GLTF_VALIDATOR:-$(command -v gltf_validator || true)}
# The models are made in build/gates/<what>/<target>, so the stool's pictures are four folders up.
MODELS=("stool:build --images ../../../.." "stool:build --images ../../../.. --set legs=5 --set splay=15 --set height=0.8"
    "stool:build --images ../../../.. --set cushion=0"
    "shapes:build" "solids:build" "edits:build" "edits:build --set frame=0.15 --set teeth=24 --set steps=5"
    "radio:build" "radio:build --set width=0.4 --set round=0.014 --set steps=1 --set slats=4"
    "radio:build --set lit=1"
    "nets:build" "nets:build --set stretch=1" "nets:build --set bend=40 --set stretch=1.5"
    "nets:build --set packed=1"
    "urn:build --images ../../../.." "urn:build --images ../../../.. --set detail=1"
    "urn:build --images ../../../.. --set detail=2"
    "cart:build --set pose=1" "cart:table")

have() { command -v "$1" > /dev/null; }
bad() { echo "FAILED: $*"; exit 1; }
skip() { [ -z "${CI:-}" ] || bad "$* is needed here"; echo "SKIPPED: no $*"; }

part_hygiene() {
    local f
    cyrius deps --verify > "$OUT/deps.log" 2>&1 || { tail -5 "$OUT/deps.log"; bad "cyrius.lock"; }
    for f in src/*.cyr programs/*.cyr examples/*.cyr view/*.cyr tests/*.*cyr tests/models/*.cyr; do
        cyrius fmt --check "$f" > /dev/null 2>&1 || bad "format of $f"
    done
    # The same as `cyrius audit` asks for: no line is too long, and every function has a comment.
    for f in src/*.cyr programs/*.cyr examples/*.cyr view/*.cyr tests/*.*cyr tests/models/*.cyr; do
        ! cyrius lint "$f" 2>&1 | grep -E 'warn line|NOT run' || bad "lint of $f"
        ! cyrius doc --check "$f" 2>&1 | grep 'undocumented:' || bad "a function without a comment in $f"
    done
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
part_aarch64() { if have qemu-aarch64; then suites aarch64 --aarch64; else skip qemu-aarch64; fi; }
# A Wine for one part, made once, with a server that stays until the part ends. When two parts share a server, or it
# leaves between two programs, a program can meet it on its way out: "wine client error: Connection reset by peer".
wine_ready() { # wine_ready <part>
    export WINEPREFIX="$PWD/$OUT/wine-$1"
    [ -f "$WINEPREFIX/system.reg" ] || { mkdir -p "$WINEPREFIX" && wineboot -i > /dev/null 2>&1; }
    wineserver -w
    wineserver -p
    trap 'wineserver -k' EXIT
}
part_pe() { if have wine; then wine_ready pe; suites pe --win; else skip wine; fi; }

# Builds the sample models on one target: models <dir> <how to run> [flags...]. One file for each entry of MODELS, a glTF
# file or a table.
kind() { case "$1" in *:table*) echo cyr ;; *) echo glb ;; esac; }
models() {
    local dir=$1 how=$2 i entry name exe command rest jobs=()
    shift 2
    mkdir -p "$dir"
    for name in stool shapes solids edits radio nets urn cart; do
        exe="$dir/$name"
        [ "$how" != wine ] || exe="$exe.exe"
        cyrius build "$@" "examples/$name.cyr" "$exe" > "$dir/$name.log" 2>&1 & jobs+=($!)
    done
    for i in "${jobs[@]}"; do wait "$i" || { tail -5 "$dir"/*.log; return 1; }; done
    ! grep -q 'warning:' "$dir"/*.log || { grep 'warning:' "$dir"/*.log | head -5; return 1; }
    for i in "${!MODELS[@]}"; do
        entry=${MODELS[$i]}
        exe=${entry%%:*}
        [ "$how" != wine ] || exe="$exe.exe"
        read -r command rest <<< "${entry#*:}"
        # shellcheck disable=SC2086 # the parameters are words
        (cd "$dir" && $how ./"$exe" "$command" "$i.$(kind "$entry")" $rest > "$i.told" \
            && $how ./"$exe" check $rest > "$i.check") || { cat "$dir/$i.check"; return 1; }
    done
}
sums() { # sums <dir> : a line for each of MODELS
    local i sum
    for i in "${!MODELS[@]}"; do
        sum=$(sha256sum "$1/$i.$(kind "${MODELS[$i]}")") || return 1
        echo "${sum%% *}  ${MODELS[$i]}"
    done
}

# `check` names each mistake of the broken models and exits with 1, and a command that can't be done leaves no file.
mistakes() {
    local exe="$OUT/order/broken" i name none="$OUT/order/none"
    cyrius build tests/models/broken.cyr "$exe" > "$exe.log" 2>&1 || { tail -5 "$exe.log"; return 1; }
    "$exe" check > /dev/null || { echo "a whole box has a problem"; return 1; }
    for i in 1:open_edge 2:flipped_face 3:open_edge; do
        name=${i#*:}
        "$exe" check --json --set mistake="${i%%:*}" > "$exe.json"
        [ $? -eq 1 ] && grep -q "{\"name\":\"$name\",\"part\"" "$exe.json" || { echo "mistake $i is not named"; return 1; }
    done
    "$exe" table "$none" 2> /dev/null
    [ $? -eq 1 ] && [ ! -e "$none" ] || { echo "a table without a viewer"; return 1; }
    for i in "" "table" "check $none" "table $none $none" "build $none --json"; do
        # shellcheck disable=SC2086 # the options are words
        "$exe" $i > /dev/null 2>&1
        [ $? -eq 2 ] && [ ! -e "$none" ] || { echo "a wrong command line: $i"; return 1; }
    done
}

# A model whose picture isn't there says which one, and where to look; and it leaves no file.
pictures_missing() {
    local exe="$OUT/order/stool" none="$OUT/order/none.glb" i
    cyrius build examples/stool.cyr "$exe" > "$exe.log" 2>&1 || { tail -5 "$exe.log"; return 1; }
    "$exe" build "$none" --images "$OUT" 2> "$exe.told"
    [ $? -eq 1 ] && [ ! -e "$none" ] && grep -q ': examples/textures/oak-color.png$' "$exe.told" \
        && grep -q '^--images FOLDER' "$exe.told" || { cat "$exe.told"; echo "a picture that isn't there"; return 1; }
    "$exe" check --images "$OUT" > "$exe.told"
    [ $? -eq 1 ] && grep -q '^refused: .*: examples/textures/oak-color.png$' "$exe.told" || { cat "$exe.told"; return 1; }
    "$exe" check --json --images "$OUT" | grep -q '"picture":"examples/textures/oak-color.png"' || { echo "as JSON"; return 1; }
    for i in "params --images $OUT" "check --images"; do
        # shellcheck disable=SC2086 # the options are words
        "$exe" $i > /dev/null 2>&1
        [ $? -eq 2 ] || { echo "a wrong command line: $i"; return 1; }
    done
}

# The urn's picture is what its painter makes today. Its places in the texture have changed when it isn't:
# build examples/urn_paint.cyr, paint it anew, and look at it.
picture_current() {
    local exe="$OUT/order/urn_paint"
    cyrius build examples/urn_paint.cyr "$exe" > "$exe.log" 2>&1 || { tail -5 "$exe.log"; return 1; }
    "$exe" "$exe.png" && cmp "$exe.png" examples/textures/urn-color.png || { echo "the urn's picture is not current"; return 1; }
}

part_models() {
    local jobs=() t
    rm -rf "$OUT/models"
    models "$OUT/models/elf" "" & jobs+=($!)
    ! have qemu-aarch64 || { models "$OUT/models/aarch64" qemu-aarch64 --aarch64 & jobs+=($!); }
    ! have wine || { wine_ready models; models "$OUT/models/pe" wine --win & jobs+=($!); }
    # The order of the cart's rows, judged by drawing them. The example ends in its commands, so those are cut off.
    mkdir -p "$OUT/order"
    head -n -2 examples/cart.cyr | cat - tests/models/order.cyr > "$OUT/order/cart.cyr"
    { cyrius build "$OUT/order/cart.cyr" "$OUT/order/cart" > "$OUT/order/cart.log" 2>&1 && "$OUT/order/cart"; } & jobs+=($!)
    mistakes & jobs+=($!)
    pictures_missing & jobs+=($!)
    picture_current & jobs+=($!)
    for t in "${jobs[@]}"; do wait "$t" || bad "the sample models: building, checking, or the order of the cart's table"; done
    for t in "$OUT"/models/*/; do
        t=${t%/}
        sums "$t" > "$t.sums" || bad "a sample model is missing on $(basename "$t")"
        [ "$(wc -l < "$t.sums")" -eq "${#MODELS[@]}" ] || bad "not all sample models have a digest on $(basename "$t")"
        diff "$t.sums" tests/golden/models.sha256 || bad "the bytes of the sample models on $(basename "$t")"
    done
    echo "3 mistakes named, and the cart's table drawn in the right order"
    echo "${#MODELS[@]} files, nothing wrong with their models, the same bytes on: $(cd "$OUT/models" && echo */ | tr -d /)"
    if [ -z "$VALIDATOR" ]; then skip gltf_validator; return; fi
    for t in "$OUT"/models/elf/*.glb; do
        "$VALIDATOR" -o "$t" > "$t.json" 2> /dev/null || bad "Khronos's validator on $t"
        grep -q '"numErrors": 0' "$t.json" && grep -q '"numWarnings": 0' "$t.json" || bad "Khronos's validator on $t"
    done
    echo "Khronos's validator: no errors, no warnings"
}

part_fuzz() {
    cyrius fuzz --poison tests > "$OUT/fuzz.log" 2>&1 || { tail -5 "$OUT/fuzz.log"; bad "fuzzing"; }
    grep -oE 'fuzz: [0-9].*' "$OUT/fuzz.log" | sed 's/fuzz: //'
}

# The approved pictures: a name, a model of build_view_models and how to look at it.
PICTURES=("stool:stool:--view corner" "stool-normals:stool:--view 200,30 --normals" "tubes:b3:--view above"
    "box-wire:b2:--view corner --wire" "shapes-plain:shapes:--view front --plain"
    "solids:solids:--view corner" "edits:edits:--view corner" "radio:radio:--view corner"
    "nets:nets:--view 0,50" "urn:urn:--view 20,12" "urn-far:urn-far:--view 20,12" "panes:panes:--view front --plain" "tiles:tiles:--view corner")
view() { "$OUT/katachi-view" "$@" 2>> "$OUT/view.err"; }
view_models() { # the sample models, and those with a mistake
    local i t jobs=()
    for t in examples/stool examples/shapes examples/solids examples/edits examples/radio examples/nets examples/urn \
        tests/models/tiles tests/models/broken tests/models/look; do
        cyrius build "$t.cyr" "$OUT/view/$(basename "$t")" > "$OUT/view/$(basename "$t").log" 2>&1 & jobs+=($!)
    done
    for t in "${jobs[@]}"; do wait "$t" || return 1; done
    for t in stool shapes solids edits radio nets urn tiles; do "$OUT/view/$t" build "$OUT/view/$t.glb" > /dev/null || return 1; done
    "$OUT/view/urn" build "$OUT/view/urn-far.glb" --set detail=2 > /dev/null || return 1
    for i in 0 1 2 3; do "$OUT/view/broken" build "$OUT/view/b$i.glb" --set mistake=$i > /dev/null || return 1; done
}
view_ready() { # 0 when katachi-view is built and can draw; else says why not
    mkdir -p "$OUT/view"
    rm -f "$OUT/view.err"
    if [ ! -f "${MABDA:-../mabda}/deps/wgpu-native/lib/libwgpu_native.a" ]; then skip mabda with wgpu-native; return 1; fi
    view_models & local models=$!
    sh scripts/build-view.sh > "$OUT/build-view.log" 2>&1 || { tail -5 "$OUT/build-view.log"; bad "building katachi-view"; }
    cp build/katachi-view "$OUT/katachi-view"
    wait "$models" || { tail -3 "$OUT"/view/*.log; bad "building the models for katachi-view"; }
    if ! view "$OUT/view/b0.glb" "$OUT/view/b0.png" > "$OUT/view/b0.told"; then
        if grep -q 'there is no GPU' "$OUT/view.err"; then skip GPU or software driver; return 1; fi
        tail -5 "$OUT/view.err"
        bad "drawing a box"
    fi
}
draw_pictures() { # draw_pictures <dir> : the PICTURES, at the same time
    local entry name rest jobs=() t
    mkdir -p "$1"
    for entry in "${PICTURES[@]}"; do
        name=${entry%%:*}
        rest=${entry#*:}
        # shellcheck disable=SC2086 # the options are words
        [ "${rest%%:*}" != panes ] || cp tests/models/panes.gltf "$OUT/view/panes.glb"      # a .gltf goes in as well
        view "$OUT/view/${rest%%:*}.glb" "$1/$name.png" --size 320x240 ${rest#*:} > /dev/null & jobs+=($!)
    done
    for t in "${jobs[@]}"; do wait "$t" || return 1; done
}
part_view() {
    local i w h magenta red entry name far
    view_ready || return 0
    # A mistake is seen at once, and a model without one shows nothing.
    for i in 1 2 3; do view "$OUT/view/b$i.glb" "$OUT/view/b$i.png" > "$OUT/view/b$i.told" & done
    wait
    for i in 0 1 2 3; do
        read -r w h magenta red < <("$OUT/view/look" count "$OUT/view/b$i.png") || bad "no picture of model $i"
        [ "$w $h" = "1536 1152" ] || bad "the sheet of model $i is $w by $h"
        if [ "$i" -eq 0 ]; then
            [ "$magenta $red" = "0 0" ] || bad "a whole box shows $magenta magenta and $red red pixels"
            grep -q 'no open edges' "$OUT/view/b0.told" || bad "a whole box has open edges"
        else
            [ "$magenta" -gt 10000 ] && [ "$red" -gt 1000 ] || bad "mistake $i shows only $magenta magenta and $red red pixels"
            grep -qE '(4|24) open edges' "$OUT/view/b$i.told" || bad "mistake $i isn't counted: $(cat "$OUT/view/b$i.told")"
        fi
    done
    draw_pictures "$OUT/pictures" || bad "drawing the approved pictures again"
    for entry in "${PICTURES[@]}"; do
        name=${entry%%:*}
        far=$("$OUT/view/look" compare "tests/golden/$name.png" "$OUT/pictures/$name.png") || bad "no approved picture $name"
        [ "$far" -le 25 ] || bad "$name looks different: $far in 10,000 pixels, see $OUT/pictures/$name.png"
    done
    # What can't be drawn: exit 1, a reason and no picture. A wrong command line: exit 2.
    head -c 500 "$OUT/view/stool.glb" > "$OUT/view/cut.glb"
    rm -f "$OUT/view/none.png"
    for name in "$OUT/view/cut.glb" "$OUT/view/nothing.glb" scripts/gates.sh; do
        view "$name" "$OUT/view/none.png" > /dev/null
        [ $? -eq 1 ] && [ ! -e "$OUT/view/none.png" ] || bad "a file that can't be drawn: $name"
    done
    for name in "" "one.glb" "a.glb b.png --view sideways" "a.glb b.png --view 10,95" "a.glb b.png --size 9x9 --view front" \
        "a.glb b.png --size 800x600" "a.glb b.png --wire --normals" "a.glb b.png c.png"; do
        # shellcheck disable=SC2086 # the options are words
        view $name > /dev/null
        [ $? -eq 2 ] || bad "a wrong command line: $name"
    done
    echo "3 mistakes seen, ${#PICTURES[@]} pictures as approved"
}

if [ "${1:-}" = golden ]; then
    rm -rf "$OUT/golden"
    models "$OUT/golden/elf" "" || exit 1
    sums "$OUT/golden/elf" > tests/golden/models.sha256
    cat tests/golden/models.sha256
    exit 0
fi

if [ "${1:-}" = pictures ]; then
    view_ready || exit 1
    draw_pictures tests/golden || exit 1
    ls -l tests/golden/*.png
    exit 0
fi

PARTS=("$@")
[ $# -gt 0 ] || PARTS=(hygiene elf aarch64 pe models fuzz view)
cyrius deps --features view > "$OUT/resolve.log" 2>&1 || { tail -5 "$OUT/resolve.log"; exit 1; }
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
