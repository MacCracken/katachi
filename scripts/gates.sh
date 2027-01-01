#!/usr/bin/env bash
# gates.sh — every check there is. CI runs all of it, each part on a machine of its own.
#
#   bash scripts/gates.sh                  # everything; logs in build/gates/
#   bash scripts/gates.sh models elf       # some parts
#
# The parts run at the same time:
#   hygiene   format, lint, comments, dist/; and before every part lib/ is compared with cyrius.lock
#   elf       the suites on x86_64 Linux
#   models    the sample models there, their commands, Khronos's validator, and the tool with its lists of steps
#   aarch64   suites and sample models on aarch64 Linux: by qemu, or as they are on such a machine
#   pe        the same on Windows, by wine. It is two parts in one: pe-build makes the programs, and pe-run runs them,
#             on Windows itself when Git's bash calls it there with the build/gates/pe of a Linux machine
#   fuzz      the fuzzers, with poisoned memory
#   view      katachi-view, its pictures, and the mistakes that they show
#
# It needs qemu-aarch64 and wine for the other targets, Khronos's gltf_validator, on the PATH or in $GLTF_VALIDATOR, and
# for katachi-view what scripts/build-view.sh names, and a GPU or Mesa's software driver. What is missing is skipped by
# name, and in CI it is a failure: nobody reads the log of a gate that passed.
#
# A change to a model's bytes fails `models`, and one to the looks of a picture fails `view`. When it is meant, say so in
# the CHANGELOG and run
#   bash scripts/gates.sh golden       # the bytes of the sample models
#   bash scripts/gates.sh pictures     # the approved pictures; look at them before you commit them
# After a change in src/ write the bundles in dist/ again with
#   bash scripts/gates.sh bundles
# and for a release, the tool for each platform goes into build/tools with
#   bash scripts/gates.sh tools
set -u
cd "$(dirname "$0")/.." || exit 2
OUT=build/gates
mkdir -p "$OUT"
export WINEDEBUG=-all
CORES=${CORES:-$(nproc)}
# How a program for another machine runs here, and how it is made. On that machine itself it needs nothing.
ARM=qemu-aarch64
ARM_FLAGS=(--aarch64)
if [ "$(uname -m)" = aarch64 ]; then ARM=""; ARM_FLAGS=(); fi
WINE=wine
case "$(uname -s)" in MINGW* | MSYS*) WINE="" ;; esac
# What cyrius.cyml has as optional: for katachi-view, for lists of steps, and for the suite with muharrir's undo.
FEATURES=view,steps,undo
VALIDATOR=${GLTF_VALIDATOR:-$(command -v gltf_validator || true)}
# The models are made in build/gates/<what>/models, so the stool's pictures are four folders up.
MODELS=("stool:build --images ../../../.." "stool:build --images ../../../.. --set legs=5 --set splay=15 --set height=0.8"
    "stool:build --images ../../../.. --set cushion=0"
    "shapes:build" "solids:build" "edits:build" "edits:build --set frame=0.15 --set teeth=24 --set steps=5"
    "radio:build" "radio:build --set width=0.4 --set round=0.014 --set steps=1 --set slats=4"
    "radio:build --set lit=1"
    "nets:build" "nets:build --set stretch=1" "nets:build --set bend=40 --set stretch=1.5"
    "nets:build --set packed=1"
    "urn:build --images ../../../.." "urn:build --images ../../../.. --set detail=1"
    "urn:build --images ../../../.. --set detail=2"
    "bracket:build" "bracket:build --set soft=0 --set bore=0.03 --set cell=0.003 --set triangles=0"
    "cart:build --set pose=1" "cart:table")
# Models that are lists of steps. Together they have every call of the library.
LISTS=(examples/mug.cyml examples/anvil.cyml examples/handcart.cyml tests/lists/*.cyml tests/lists/*.toml)

have() { command -v "$1" > /dev/null; }
bad() { echo "FAILED: $*"; exit 1; }
skip() { [ -z "${CI:-}" ] || bad "$* is needed here"; echo "SKIPPED: no $*"; }

# each <function> <thing>... : the function for every thing, as many at a time as there are processors. 1 when one failed.
each() (
    what=$1
    n=0
    failed=0
    shift
    for thing in "$@"; do
        if [ "$n" -ge "$CORES" ]; then wait -n || failed=1; n=$((n - 1)); fi
        "$what" "$thing" &
        n=$((n + 1))
    done
    while [ "$n" -gt 0 ]; do wait -n || failed=1; n=$((n - 1)); done
    exit "$failed"
)

# The same as `cyrius audit` asks for: the format is right, no line is too long, and every function has a comment.
tidy() {
    cyrius fmt --check "$1" > /dev/null 2>&1 || bad "format of $1"
    ! cyrius lint "$1" 2>&1 | grep -E 'warn line|NOT run' || bad "lint of $1"
    ! cyrius doc --check "$1" 2>&1 | grep 'undocumented:' || bad "a function without a comment in $1"
}
# A step takes what its function takes, by the same names and in the same order (ADR 0032). Only a record, such as a choice
# or an outline, has a name of its own there, and what a function gives back is named by the step alone.
same_names() {
    tr '\n' ' ' < src/calls.cyr | grep -oE '_katachi_call\("[a-z0-9_]+", +"[^"]*", +&katachi_[a-z0-9_]+\)' > "$OUT/calls.txt"
    [ "$(wc -l < "$OUT/calls.txt")" -eq "$(grep -cE '_katachi_call\("' src/calls.cyr)" ] || { echo "a call that isn't read"; return 1; }
    awk '
        FNR == NR {
            if ($0 !~ /^### `fn katachi_/) next
            name = $0; sub(/^### `fn /, "", name); sub(/\(.*/, "", name)
            args = $0; sub(/^[^(]*\(/, "", args); sub(/\).*/, "", args)
            takes[name] = args; next
        }
        {
            split($0, part, "\""); fn = part[5]; gsub(/[^a-z0-9_]/, "", fn)
            want = split(takes[fn], arg, /, /); n = split(part[4], key, " "); k = 0
            for (i = 1; i <= n; i++) {
                if (key[i] ~ /=/) continue
                k++
                name = key[i]; sub(/:.*/, "", name)
                mine = arg[k]; type = ""
                if (mine ~ /:/) { type = mine; sub(/^[^:]*: /, "", type); sub(/:.*/, "", mine) }
                if (type ~ /^\*Katachi/ || key[i] == "#") continue
                if (mine != name) { print part[2] " has " name ", and " fn " " mine; bad = 1 }
            }
            if (k != want) { print part[2] " takes " k " things, and " fn " " want; bad = 1 }
        }
        END { exit bad }' docs/reference.md "$OUT/calls.txt"
}
# scripts/rename.sh turns calls and steps of before 0.9.0 around, names those that it can't decide, and changes nothing
# when it runs once more.
renames() {
    local d="$OUT/renames" here=$PWD
    rm -rf "$d"
    mkdir -p "$d"
    cat > "$d/old.cyr" << 'OLD'
    katachi_place(m, lamp(1), KATACHI_TOP, find(m, 2), 0.0);
    katachi_place(m, a, KATACHI_LEFT, b, gap(3)); katachi_place(m, a, KATACHI_BACK, t[2], 0.0);
    katachi_place(m, a, side, b, 0.0);
    katachi_solid_init(&s); katachi_set(p, t); katachi_slider(&s, "a", 1.0, 0.0, 2.0, 0, 0);
    if (x.surface == KATACHI_SOLID) { return KATACHI_ARG_SOLID; }
OLD
    cat > "$d/want.txt" << 'WANT'
    katachi_place(m, lamp(1), find(m, 2), KATACHI_TOP, 0.0);
    katachi_place(m, a, b, KATACHI_LEFT, gap(3)); katachi_place(m, a, t[2], KATACHI_BACK, 0.0);
    katachi_place(m, a, side, b, 0.0);
    katachi_solids_init(&s); katachi_param_set(p, t); katachi_steps_slider(&s, "a", 1.0, 0.0, 2.0, 0, 0);
    if (x.surface == KATACHI_OPAQUE) { return KATACHI_ARG_SOLID; }
WANT
    printf '[[entries]]\ndo = "%s"\nfrom = 1\n%s = 2\n---\nfrom side to side\n' keep_bent to seen_from side > "$d/old.cyml"
    printf '[[entries]]\ndo = "keep_bent"\nlow = 1\nhigh = 2\n---\nfrom side to side\n[[entries]]\ndo = "seen_from"\nfrom = 1\naside = 2\n---\nfrom side to side\n' > "$d/want2.txt"
    bash scripts/rename.sh "$d" --write > "$d/told.txt"
    diff "$d/old.cyr" "$d/want.txt" && diff "$d/old.cyml" "$d/want2.txt" || return 1
    [ "$(grep -c '^look at this one: old.cyr:3:' "$d/told.txt")" = 1 ] && [ "$(grep -c '^look at' "$d/told.txt")" = 1 ] \
        || { cat "$d/told.txt"; return 1; }
    bash scripts/rename.sh "$d" --write | grep -q '^nothing to rename$' && [ "$PWD" = "$here" ]
}
# Names each line of what is frozen that the code doesn't have any more, and each that is new.
frozen_holds() {
    bash scripts/frozen.sh > "$OUT/frozen.txt"
    ! diff docs/frozen.txt "$OUT/frozen.txt" > "$OUT/frozen.diff" || return 0
    sed -n 's/^< /gone or changed: /p; s/^> /new: /p' "$OUT/frozen.diff" | head -20
    return 1
}
part_hygiene() {
    each tidy src/*.cyr programs/*.cyr examples/*.cyr view/*.cyr tests/*.*cyr tests/models/*.cyr || exit 1
    # src/lib.cyr and [lib] name the same modules in the same order, and [lib.solid] these and those of src/lib_solid.cyr.
    diff <(sed -n 's/^include "\(.*\)"$/\1/p' src/lib.cyr) <(sed -n '/^\[lib\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml) \
        || bad "src/lib.cyr and [lib] differ"
    diff <(cat src/lib.cyr src/lib_solid.cyr | sed -n 's/^include "\(.*\)"$/\1/p') \
        <(sed -n '/^\[lib.solid\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml) || bad "src/lib_solid.cyr and [lib.solid] differ"
    diff <(cat src/lib.cyr src/lib_solid.cyr src/lib_steps.cyr | sed -n 's/^include "\(.*\)"$/\1/p') \
        <(sed -n '/^\[lib.steps\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml) || bad "src/lib_steps.cyr and [lib.steps] differ"
    bash scripts/reference.sh > "$OUT/reference.md" && diff "$OUT/reference.md" docs/reference.md > "$OUT/reference.diff" \
        || { head -20 "$OUT/reference.diff"; bad "docs/reference.md: bash scripts/reference.sh > docs/reference.md"; }
    same_names || bad "the names of arguments: src/calls.cyr and the functions"
    frozen_holds || bad "docs/frozen.txt and the code differ: what is in it stays until 2.0.0 (docs/adr/0042-what-is-frozen.md)"
    # The lists have every call of the table, so each is made with what a file gives it.
    for name in $(grep -oE '_katachi_call\("[a-z0-9_]+"' src/calls.cyr | cut -d'"' -f2); do
        grep -q "^do = \"$name\"" "${LISTS[@]}" || bad "no list has the step $name"
    done
    # The guide has every name that the script renames, and nothing here has an old one.
    for name in $(sed -n '/^NAMES="/,/^"/p' scripts/rename.sh | grep -oE '^(katachi|KATACHI)[a-zA-Z0-9_]+' | grep -vE 'LAID|CUT_MORE'); do
        grep -q "\`$name[(\`]" docs/guides/moving-to-0.*.md || bad "no guide to a new version has $name"
    done
    renames || bad "scripts/rename.sh"
    ! bash scripts/rename.sh . | grep -E ': [0-9]+ lines$' || bad "old names: bash scripts/rename.sh . --write"
    # The third one stands on abaco, and the list of what a bundle needs of the standard library depends on that. So each
    # is made and compared as a project has it.
    cyrius distlib --check > "$OUT/dist.log" 2>&1
    cyrius distlib --check --features steps > "$OUT/dist-steps.log" 2>&1
    grep -q ' current: dist/katachi.cyr' "$OUT/dist.log" && grep -q ' current: dist/katachi-solid.cyr' "$OUT/dist.log" \
        && grep -q ' current: dist/katachi-steps.cyr' "$OUT/dist-steps.log" \
        || { grep -h 'STALE' "$OUT/dist.log" "$OUT/dist-steps.log"; bad "dist/ is not current: bash scripts/gates.sh bundles"; }
}
bundles() { cyrius distlib && cyrius distlib solid && cyrius distlib steps --features steps; }

# What a program that works out formulas is built with: the dead-code elimination of cyrius 6.7.20 to 6.7.24 refuses to
# write one (cyrius issue 2026-12-23-dce-refuses-a-live-fn-after-a-dead-jump-table). It can go with the next pin.
steps_build() { CYRIUS_DCE=0 cyrius build "$@"; }

# The suites on one target, as programs in <dir>/suites. `cyrius test` runs one after the other, and this as many at a time
# as there are processors. What that adds to a suite is named here: the modules of [test], and the dependency of its scope.
#   suites <dir> <how to run> [flags...]
suites() {
    local dir=$1 how=$2
    shift 2
    build_suites "$dir" "$@" && run_suites "$dir" "$how"
}
build_suites() ( # build_suites <dir> [flags...]
    dir=$1/suites
    shift
    flags=("$@")
    end=""
    [ "${1:-}" != --win ] || end=.exe
    rm -rf "$dir"
    mkdir -p "$dir"
    for m in $(sed -n '/^\[test\]/,/^$/s/^stdlib = \[\(.*\)\]/\1/p' cyrius.cyml | tr -d '",') soorat-gltf; do
        echo "include \"lib/$m.cyr\""
    done > "$dir/head"
    one_suite() {
        local at
        at="$dir/$(basename "$1" .tcyr)"
        cat "$dir/head" "$1" > "$at.cyr"
        local how=(cyrius build)
        ! grep -q 'include "lib/abaco.cyr"' "$1" || how=(steps_build)
        "${how[@]}" "${flags[@]}" "$at.cyr" "$at$end" > "$at.build" 2>&1 && ! grep -q 'warning:' "$at.build" \
            || { grep -E 'warning:|error' "$at.build" | head -5; bad "building $1"; }
    }
    each one_suite tests/*.tcyr
)
run_suites() ( # run_suites <dir> <how to run> : each has to exit with 0 and to say at last that none of its checks failed
    dir=$1/suites
    how=$2
    one_suite() {
        local at exe
        at="$dir/$(basename "$1" .tcyr)"
        exe="$at"
        [ ! -f "$at.exe" ] || exe="$at.exe"
        # shellcheck disable=SC2086 # no word where it runs by itself
        timeout 300 $how "$exe" > "$at.log" 2>&1 \
            && tr -d '\r' < "$at.log" | grep -aE '^[0-9]+ passed, ' | tail -n 1 | grep -qE '^[1-9][0-9]* passed, 0 failed ' \
            || { grep -a 'FAIL' "$at.log" | head -5; bad "the suite $1"; }
    }
    each one_suite tests/*.tcyr || exit 1
    cat "$dir"/*.log | tr -d '\r' \
        | awk '/^[0-9]+ passed, [0-9]+ failed \([0-9]+ total\)/ { s += $1; n++ } END { print s " checks in " n " suites" }'
)

# With checked bounds of arrays. The other two targets run the same suites without.
part_elf() { suites "$OUT/elf" "" --bounds || exit 1; }
part_aarch64() {
    if [ -n "$ARM" ] && ! have "$ARM"; then skip "$ARM"; return; fi
    suites "$OUT/aarch64" "$ARM" "${ARM_FLAGS[@]}" || exit 1
    models "$OUT/aarch64" "$ARM" "${ARM_FLAGS[@]}" && same_bytes "$OUT/aarch64" || bad "the sample models on aarch64"
}
part_pe-build() {
    build_suites "$OUT/pe" --win || exit 1
    build_models "$OUT/pe" --win || bad "building the sample models for Windows"
}
part_pe-run() {
    [ -z "$WINE" ] || wine_ready pe
    run_suites "$OUT/pe" "$WINE" || exit 1
    run_models "$OUT/pe" "$WINE" && same_bytes "$OUT/pe" || bad "the sample models on Windows"
}
part_pe() { if have "$WINE"; then part_pe-build; part_pe-run; else skip wine; fi; }

# A Wine for one part, made once, with a server that stays until the part ends. When two parts share a server, or it
# leaves between two programs, a program can meet it on its way out: "wine client error: Connection reset by peer".
wine_ready() { # wine_ready <part>
    export WINEPREFIX="$PWD/$OUT/wine-$1"
    [ -f "$WINEPREFIX/system.reg" ] || { mkdir -p "$WINEPREFIX" && wineboot -i > /dev/null 2>&1; }
    wineserver -w
    wineserver -p
    trap 'wineserver -k' EXIT
}

# The sample models on one target, in <dir>/models: one file for each entry of MODELS, a glTF file or a table.
#   models <dir> <how to run> [flags...]
kind() { case "$1" in *:table*) echo cyr ;; *) echo glb ;; esac; }
models() {
    local dir=$1 how=$2
    shift 2
    build_models "$dir" "$@" && run_models "$dir" "$how"
}
build_models() { # build_models <dir> [flags...]
    local dir=$1/models i name end="" jobs=()
    shift
    [ "${1:-}" != --win ] || end=.exe
    rm -rf "$dir"
    mkdir -p "$dir"
    for name in stool shapes solids edits radio nets urn bracket cart; do
        cyrius build "$@" "examples/$name.cyr" "$dir/$name$end" > "$dir/$name.log" 2>&1 & jobs+=($!)
    done
    steps_build "$@" programs/katachi.cyr "$dir/katachi$end" > "$dir/katachi.log" 2>&1 & jobs+=($!)
    for i in "${jobs[@]}"; do wait "$i" || { tail -n 5 "$dir"/*.log; return 1; }; done
    ! grep -q 'warning:' "$dir"/*.log || { grep 'warning:' "$dir"/*.log | head -5; return 1; }
}
run_models() ( # run_models <dir> <how to run>
    how=$2
    cd "$1/models" || exit 1
    one_model() {
        local entry=${MODELS[$1]} exe command rest
        exe=${entry%%:*}
        [ ! -f "$exe.exe" ] || exe="$exe.exe"
        read -r command rest <<< "${entry#*:}"
        # shellcheck disable=SC2086 # the parameters are words
        $how ./"$exe" "$command" "$1.$(kind "$entry")" $rest > "$1.told" && $how ./"$exe" check $rest > "$1.check" \
            || { cat "$1.told" "$1.check"; echo "$entry"; return 1; }
        # The tool finds nothing in the file either.
        [ "$(kind "$entry")" = cyr ] || $how ./"$tool" check "$1.glb" > "$1.check" || { cat "$1.check"; echo "$entry"; return 1; }
    }
    one_list_here() {
        # shellcheck disable=SC2086 # no word where it runs by itself
        $how ./"$tool" build "../../../../$1" "$(basename "$1").glb" --images ../../../.. > "$(basename "$1").told" \
            || { echo "the list $1"; return 1; }
    }
    tool=katachi
    [ ! -f katachi.exe ] || tool=katachi.exe
    each one_model "${!MODELS[@]}" && each one_list_here "${LISTS[@]}"
)
sums() { # sums <dir> : a line for each of MODELS and of LISTS
    local i sum
    for i in "${!MODELS[@]}"; do
        sum=$(sha256sum "$1/models/$i.$(kind "${MODELS[$i]}")") || return 1
        echo "${sum%% *}  ${MODELS[$i]}"
    done
    for i in "${LISTS[@]}"; do
        sum=$(sha256sum "$1/models/$(basename "$i").glb") || return 1
        echo "${sum%% *}  $i"
    done
}
same_bytes() { # same_bytes <dir> : they are what tests/golden/models.sha256 says, on every target
    sums "$1" > "$1/models.sums" || { echo "a sample model is missing"; return 1; }
    diff "$1/models.sums" tests/golden/models.sha256 || { echo "the bytes of the sample models"; return 1; }
    echo "${#MODELS[@]} models and ${#LISTS[@]} lists of steps, and their files have the same bytes as everywhere"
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

# Each list of steps, the same in the other format, and the program that is written from it make the same bytes. The lists
# have every call of the library's table, so its functions get what the compiler gives them.
lists() {
    mkdir -p "$OUT/order/lists"
    diff <(sed -n 's/^do = "\(.*\)"$/\1/p' "${LISTS[@]}" | sort -u) \
        <(sed -n 's/^    \(return \)\?_katachi_call("\([a-z_0-9]*\)".*/\2/p' src/calls.cyr | sort -u) \
        || { echo "a call that is in no list"; return 1; }
    each one_list "${LISTS[@]}"
}
one_list() {
    local at i tool=$OUT/order/katachi
    at=$OUT/order/lists/$(basename "${1%.*}")
    "$tool" build "$1" "$at.glb" && "$tool" convert "$1" "$at.toml" && "$tool" build "$at.toml" "$at.2.glb" \
        && "$tool" convert "$at.toml" "$at.cyml" && "$tool" convert "$at.cyml" "$at.2.toml" && "$tool" program "$1" "$at.cyr" \
        && cmp "$at.glb" "$at.2.glb" && cmp "$at.toml" "$at.2.toml" || { echo "the list $1 in both formats"; return 1; }
    for i in src/lib.cyr src/lib_solid.cyr lib/bayan.cyr lib/hashmap.cyr lib/abaco.cyr src/lib_steps.cyr; do
        echo "include \"$i\""
    done | cat - "$at.cyr" > "$at.whole.cyr"
    steps_build "$at.whole.cyr" "$at" > "$at.log" 2>&1 && ! grep 'warning:' "$at.log" && "$at" build "$at.3.glb" \
        && cmp "$at.glb" "$at.3.glb" || { tail -3 "$at.log"; echo "the program from the list $1"; return 1; }
}

# What `katachi new` writes can be built and has no mistakes, wherever its parameters stand, and names what this
# repository is built with.
new_model() {
    local tool dir="$OUT/order/new" i w
    tool="$PWD/$OUT/order/katachi"
    [ "$("$tool" version)" = "katachi $(cat VERSION)" ] || { echo "the version of the tool"; return 1; }
    diff <(sed -n '/^\[deps.hisab\]/,/^$/p; /^cyrius = /p' cyrius.cyml) \
        <(sed -n '/^\[deps.hisab\]/,/^$/p; /^cyrius = /p' programs/starter/cyrius.cyml) || { echo "the versions in a new project"; return 1; }
    rm -rf "$dir"
    mkdir -p "$dir"
    (
        cd "$dir" || exit 1
        "$tool" new a-bowl && "$tool" new bowl.cyml && "$tool" new bowl2.toml || exit 1
        grep -q "^tag = \"$(cat ../../../../VERSION)\"\$" a-bowl/cyrius.cyml || { echo "its version of katachi"; exit 1; }
        # The tag of a version that isn't out yet isn't there, so this one is taken.
        sed -i '/^\[deps.katachi\]/,$ { s|^git = .*|path = "../../../../.."|; /^tag = /d; }' a-bowl/cyrius.cyml
        (cd a-bowl && cyrius build > build.log 2>&1 && ! grep 'warning:' build.log && cyrius fmt --check src/main.cyr > /dev/null) \
            || { tail -5 a-bowl/build.log; exit 1; }
        for w in "" "--set width=0.16 --set wall=0.015" "--set width=0.5 --set height=0.06 --set wall=0.015" "--set height=0.3 --set wall=0.004" \
            "--set width=0.16 --set height=0.06 --set wall=0.015 --set sides=6" "--set width=0.5 --set height=0.3 --set sides=128"; do
            # shellcheck disable=SC2086 # the parameters are words
            a-bowl/build/a-bowl check $w && "$tool" check bowl.cyml $w && "$tool" check bowl2.toml $w || { echo "the new model with $w"; exit 1; }
        done
        # What is there already stays.
        for i in a-bowl bowl.cyml bowl2.toml ../x x/y -x "" .cyml; do
            ! "$tool" new "$i" > /dev/null 2>&1 || { echo "katachi new $i"; exit 1; }
        done
        [ "$(ls | wc -l)" -eq 3 ] || { ls; exit 1; }
    )
}

# Files that are none, lists that fail, and wrong command lines.
tool_mistakes() {
    local tool="$OUT/order/katachi" none="$OUT/order/none" i
    head -c 500 "$OUT/order/lists/mug.glb" > "$OUT/order/cut.glb"
    for i in "$OUT/order/cut.glb" "$none.glb" scripts/gates.sh; do
        "$tool" check "$i" > /dev/null 2>&1
        [ $? -eq 1 ] || { echo "a file that is none: $i"; return 1; }
    done
    "$tool" check "$OUT/order/lists/hand.glb" --json | grep -q '{"name":"open_edge","part":"2nd ground"' || { echo "an open edge"; return 1; }
    "$tool" check "$OUT/order/lists/mug.glb" --triangles 100 | grep -q '^too_many_triangles: ' || { echo "too many triangles"; return 1; }
    "$tool" check "$OUT/order/lists/mug.glb" --for kiran > /dev/null || { echo "a mug that kiran takes"; return 1; }
    { cat tests/models/panes.gltf; head -c 33554432 /dev/zero | tr '\0' ' '; } > "$OUT/order/long.gltf"
    "$tool" check "$OUT/order/long.gltf" | grep -q too_large && { echo "nobody has asked for kiran"; return 1; }
    "$tool" check "$OUT/order/long.gltf" --for kiran \
        | grep -q '^too_large: .*: kiran 2.0.0 takes 32 MB of JSON, and this has 32.1$' || { echo "more JSON than kiran takes"; return 1; }
    sed 's/width \/ 2/widht \/ 2/' examples/mug.cyml > "$OUT/order/wrong.cyml"
    "$tool" build "$OUT/order/wrong.cyml" "$none" 2> "$OUT/order/wrong.told"
    [ $? -eq 1 ] && [ ! -e "$none" ] && grep -q '^mug: .*: step 2, cylinder, radius: widht (there is no slider with this name)$' "$OUT/order/wrong.told" \
        || { cat "$OUT/order/wrong.told"; echo "a list that fails"; return 1; }
    for i in "" "check" "build examples/mug.cyml" "build $none" "params" "convert examples/mug.cyml $none" "program examples/mug.cyml" \
        "params examples/mug.cyml --set width=9" "check examples/mug.cyml more" "new" "version now" "check a.glb --triangles few" "check a.glb --for" "check a.glb --for blender" "check examples/mug.cyml --for kiran"; do
        # shellcheck disable=SC2086 # the options are words
        "$tool" $i > /dev/null 2>&1
        [ $? -eq 2 ] && [ ! -e "$none" ] || { echo "a wrong command line: $i"; return 1; }
    done
}
part_tool() {
    mkdir -p "$OUT/order"
    steps_build programs/katachi.cyr "$OUT/order/katachi" > "$OUT/order/katachi.log" 2>&1 && ! grep 'warning:' "$OUT/order/katachi.log" \
        || { tail -5 "$OUT/order/katachi.log"; return 1; }
    new_model > "$OUT/order/new.log" 2>&1 & local new=$!
    lists > "$OUT/order/lists.log" 2>&1 || { tail -5 "$OUT/order/lists.log"; return 1; }
    tool_mistakes || return 1
    wait "$new" || { tail -5 "$OUT/order/new.log"; return 1; }
}

part_models() {
    local jobs=() t
    models "$OUT/elf" "" & jobs+=($!)
    # The order of the cart's rows, judged by drawing them. The example ends in its commands, so those are cut off.
    mkdir -p "$OUT/order"
    head -n -2 examples/cart.cyr | cat - tests/models/order.cyr > "$OUT/order/cart.cyr"
    { cyrius build "$OUT/order/cart.cyr" "$OUT/order/cart" > "$OUT/order/cart.log" 2>&1 && "$OUT/order/cart"; } & jobs+=($!)
    mistakes & jobs+=($!)
    pictures_missing & jobs+=($!)
    picture_current & jobs+=($!)
    part_tool & jobs+=($!)
    for t in "${jobs[@]}"; do wait "$t" || bad "the sample models: building, checking, or the order of the cart's table"; done
    same_bytes "$OUT/elf" || bad "the sample models on elf"
    echo "3 mistakes named, and the cart's table drawn in the right order"
    echo "the programs written from ${#LISTS[@]} lists make the same bytes, and a new model has no mistakes"
    if [ -z "$VALIDATOR" ]; then skip gltf_validator; return; fi
    each validated "$OUT"/elf/models/*.glb || exit 1
    echo "Khronos's validator: no errors, no warnings"
}
validated() { # validated <file.glb>
    "$VALIDATOR" -o "$1" > "$1.json" 2> /dev/null && grep -q '"numErrors": 0' "$1.json" \
        && grep -q '"numWarnings": 0' "$1.json" || bad "Khronos's validator on $1"
}

part_fuzz() {
    cyrius fuzz --poison --bounds tests > "$OUT/fuzz.log" 2>&1 || { tail -5 "$OUT/fuzz.log"; bad "fuzzing"; }
    grep -oE 'fuzz: [0-9].*' "$OUT/fuzz.log" | sed 's/fuzz: //'
}

# The approved pictures: a name, a model of build_view_models or a list of steps, and how to look at it.
PICTURES=("stool:stool:--view corner" "stool-normals:stool:--view 200,30 --normals" "tubes:b3:--view above"
    "box-wire:b2:--view corner --wire" "shapes-plain:shapes:--view front --plain"
    "solids:solids:--view corner" "edits:edits:--view corner" "radio:radio:--view corner"
    "nets:nets:--view 0,50" "urn:urn:--view 20,12" "urn-far:urn-far:--view 20,12" "bracket:bracket:--view 30,28"
    "panes:panes:--view front --plain" "tiles:tiles:--view corner"
    "mug:examples/mug.cyml:--view 60,35 --set width=0.12 --mark 150,125"
    "anvil:examples/anvil.cyml:--view 35,25" "looks:tests/lists/looks.cyml:--view 160,20"
    "hang:tests/lists/hang.cyml:--view 30,25" "rings:tests/lists/rings.cyml:--view 25,25"
    "handcart:examples/handcart.cyml:--view 30,18")
view() { "$OUT/katachi-view" "$@" 2>> "$OUT/view.err"; }
view_models() { # the sample models, and those with a mistake
    local i t jobs=()
    for t in examples/stool examples/shapes examples/solids examples/edits examples/radio examples/nets examples/urn examples/bracket \
        tests/models/tiles tests/models/broken tests/models/look; do
        cyrius build "$t.cyr" "$OUT/view/$(basename "$t")" > "$OUT/view/$(basename "$t").log" 2>&1 & jobs+=($!)
    done
    steps_build programs/katachi.cyr "$OUT/view/katachi" > "$OUT/view/katachi.log" 2>&1 & jobs+=($!)
    for t in "${jobs[@]}"; do wait "$t" || return 1; done
    for t in stool shapes solids edits radio nets urn bracket tiles; do "$OUT/view/$t" build "$OUT/view/$t.glb" > /dev/null || return 1; done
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
    wait "$models" || { tail -n 3 "$OUT"/view/*.log; bad "building the models for katachi-view"; }
    if ! view "$OUT/view/b0.glb" "$OUT/view/b0.png" > "$OUT/view/b0.told"; then
        if grep -q 'there is no GPU' "$OUT/view.err"; then skip GPU or software driver; return 1; fi
        tail -5 "$OUT/view.err"
        bad "drawing a box"
    fi
}
draw_pictures() { # draw_pictures <dir> : the PICTURES, at the same time
    local entry name rest from jobs=() t
    mkdir -p "$1"
    for entry in "${PICTURES[@]}"; do
        name=${entry%%:*}
        rest=${entry#*:}
        # shellcheck disable=SC2086 # the options are words
        [ "${rest%%:*}" != panes ] || cp tests/models/panes.gltf "$OUT/view/panes.glb"      # a .gltf goes in as well
        from=${rest%%:*}
        [ -f "$from" ] || from="$OUT/view/$from.glb"
        # shellcheck disable=SC2086 # the options are words
        view "$from" "$1/$name.png" --size 320x240 ${rest#*:} > /dev/null & jobs+=($!)
    done
    for t in "${jobs[@]}"; do wait "$t" || return 1; done
}
# What a window has to do, in pictures without one: a list of steps is drawn from what katachi_show gives, turned, its
# slider moved, and the face under a pixel is marked.
like_a_window() {
    local at="$OUT/view/mug" i
    cp examples/mug.cyml "$at.cyml"
    "$OUT/view/katachi" build "$at.cyml" "$at.glb" --set width=0.1 > /dev/null || return 1
    for i in "a:$at.glb:--view 30,20 --plain" "b:$at.cyml:--view 30,20 --plain --set width=0.1" "c:$at.cyml:--view 60,35 --set width=0.12" \
        "d:$at.cyml:--view 60,35 --set width=0.12 --mark 300,250" "e:$at.cyml:--view 60,35 --mark 5,300"; do
        # shellcheck disable=SC2086 # the options are words
        view "$(echo "$i" | cut -d: -f2)" "$at-${i%%:*}.png" --size 640x480 ${i##*:} > "$at-${i%%:*}.told" || return 1
    done
    [ "$("$OUT/view/look" compare "$at-a.png" "$at-b.png")" -le 25 ] || { echo "the list isn't drawn like its file"; return 1; }
    [ "$("$OUT/view/look" compare "$at-b.png" "$at-c.png")" -gt 500 ] || { echo "it doesn't turn"; return 1; }
    grep -q ', 0.160 x 0.0950 x 0.120 m' "$at-c.told" || { cat "$at-c.told"; echo "the slider"; return 1; }
    # The marked face has the pixel, and is a small part of the picture; without the mark nothing has its color.
    [ "$("$OUT/view/look" at "$at-d.png" 300 250)" = "1 " ] && [ "$("$OUT/view/look" at "$at-c.png" 300 250)" = "0 " ] \
        && [ "$("$OUT/view/look" at "$at-d.png" 340 250)" = "0 " ] || { echo "the marked face"; return 1; }
    far=$("$OUT/view/look" compare "$at-c.png" "$at-d.png")
    [ "$far" -gt 50 ] && [ "$far" -lt 500 ] || { echo "the marked face covers $far in 10,000 pixels"; return 1; }
    grep -q "^marked: face [0-9]* of part 'cup'" "$at-d.told" && grep -q '^nothing is there' "$at-e.told" || { cat "$at-d.told" "$at-e.told"; return 1; }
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
    like_a_window || bad "a list, turned, changed and marked"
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
        "a.glb b.png --size 800x600" "a.glb b.png --wire --normals" "a.glb b.png c.png" "a.glb b.png --set width=1" \
        "examples/mug.cyml b.png --mark 5,5" "examples/mug.cyml b.png --view front --mark 9999,5" "examples/mug.cyml b.png --set width=9"; do
        # shellcheck disable=SC2086 # the options are words
        view $name > /dev/null
        [ $? -eq 2 ] || bad "a wrong command line: $name"
    done
    echo "3 mistakes seen, ${#PICTURES[@]} pictures as approved, and a list turned, changed and marked like in a window"
}

if [ "${1:-}" = bundles ]; then
    bundles
    exit $?
fi

# The tool for a release, for each platform, in build/tools.
if [ "${1:-}" = tools ]; then
    at="build/tools/katachi-$(cat VERSION)"
    rm -rf build/tools
    mkdir -p build/tools
    steps_build programs/katachi.cyr "$at-x86_64-linux" && steps_build --aarch64 programs/katachi.cyr "$at-aarch64-linux" \
        && steps_build --win programs/katachi.cyr "$at-x86_64-windows.exe" || exit 1
    chmod +x build/tools/*
    [ "$("$at-x86_64-linux" version)" = "katachi $(cat VERSION)" ] || exit 1
    ls -l build/tools
    exit 0
fi

if [ "${1:-}" = golden ]; then
    rm -rf "$OUT/golden"
    models "$OUT/golden" "" || exit 1
    sums "$OUT/golden" > tests/golden/models.sha256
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
# lib/ is compared before anything could fill it again, or an edited file in it would never be seen. Windows only runs
# what was built elsewhere.
if [ "${PARTS[*]}" != pe-run ]; then
    { cyrius deps --verify && cyrius deps --locked --features "$FEATURES"; } > "$OUT/deps.log" 2>&1 \
        || { tail -5 "$OUT/deps.log"; echo "FAILED: lib/ is not what cyrius.lock and the tags in cyrius.cyml say"; exit 1; }
fi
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
