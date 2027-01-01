#!/usr/bin/env bash
# rename.sh — brings a project that was written for katachi 0.8.0 or before to the names of 0.9.0, which stay.
#
#   bash scripts/rename.sh FOLDER            # says what it would change
#   bash scripts/rename.sh FOLDER --write    # changes it
#
# It takes programs (.cyr, .tcyr, .bcyr, .fcyr), documents (.md, but no CHANGELOG), and those .cyml and .toml that are
# lists of steps. lib/, dist/ and build/ are left alone. docs/guides/moving-to-0.6.md, moving-to-0.7.md and
# moving-to-0.9.md have the same names for people, and tell what no script can do: the places for that are named at the
# end. It can be run again and again.
set -u
if [ $# -lt 1 ] || [ ! -d "$1" ] || { [ $# -gt 1 ] && [ "$2" != --write ]; }; then
    sed -n '4,5s/^# *//p' "$0" >&2
    exit 2
fi
write=${2:-}
# What the messages call this script, wherever it was started from.
here=$(cd "$(dirname "$0")" && pwd)/$(basename "$0")
cd "$1" || exit 2

# Old name, new name. Names of records that only the library uses follow below.
NAMES="
katachi_to                 katachi_path_to
katachi_to3                katachi_path_to3
katachi_curve              katachi_path_curve
katachi_curve3             katachi_path_curve3
katachi_smooth             katachi_path_smooth
katachi_hole               katachi_path_hole
katachi_rectangle          katachi_path_rectangle
katachi_circle             katachi_path_circle
katachi_error_image        katachi_error_about
katachi_worked             katachi_formula
katachi_worked_whole       katachi_formula_whole
KatachiSolid               KatachiSolids
KATACHI_ERR_KNOWN          KATACHI_ERR_UNKNOWN
KATACHI_KEPT               KATACHI_MAX_KEPT
KATACHI_MAX_STEPS          KATACHI_MAX_BEVEL_STEPS
KATACHI_MAX_LISTED         KATACHI_MAX_LIST_STEPS
KATACHI_TABLE_MOST         KATACHI_MAX_TABLE_TRIANGLES
KATACHI_LAID               _KATACHI_LAID
KATACHI_CUT_MORE           _KATACHI_CUT_MORE
katachi_uv_scale           katachi_uv_size
katachi_solid_init         katachi_solids_init
katachi_solid_drop         katachi_solids_drop
katachi_solid_error        katachi_solids_error
katachi_set                katachi_param_set
katachi_slider             katachi_steps_slider
KATACHI_SOLID              KATACHI_OPAQUE
"
# The library's own records: they got the _ that its own functions have.
INNER="Bake Bevel BevelEnd Box Bridge CallWith Cell Corner Crossed Crossings CutLine Cutter Draft Edges Edit Face Glb Index
Level Line Mesher Named Net Node Packing Part Piece Pieces Place Point Pool Probe Reader Reduction Rim RingItem Rings Rows
Run RunEnd Scribe Sheet Space Spot Springs Stage State Swaps Tangle Tree Vertex View Ways
SolidKind Command Laid"
# Steps that draw an outline.
PATHS="to|to3|curve|curve3|smooth|hole|rectangle|circle"
SIDES="FRONT|BACK|LEFT|RIGHT|TOP|BOTTOM"
# One argument, which may have calls in it.
ONE="([^,()]|\\([^()]*\\))+"

rules() {
    echo "$NAMES" | while read -r old new; do [ -z "$old" ] || echo "s/\\b$old\\b/$new/g"; done
    for name in $INNER; do echo "s/\\bKatachi$name\\b/_Katachi$name/g"; done
    # The names of steps, in a program that makes a list or has one as a text.
    echo "s/(katachi_step_init\\([^,]+, *\")($PATHS)\"/\\1path_\\2\"/g"
    echo "s/(do = \\\\?\")($PATHS)(\\\\?\")/\\1path_\\2\\3/g"
    # The number of a face is gone where it meant all of them.
    echo "s/\\b(katachi_uv_(fit|flat)\\([^,()]+, [^,()]+), KATACHI_ALL,/\\1,/g"
    # The other part comes before its side. Where that is done, no side stands in the third place any more.
    echo "s/\\b(katachi_place\\()($ONE), ($ONE), (KATACHI_($SIDES)), ($ONE),/\\1\\2, \\4, \\8, \\6,/g"
}

# A list of steps, entry by entry: what an argument is called depends on the step. Notes stay as they are.
list_of_steps() {
    awk -v paths="^($PATHS)\$" -v gone='\001' '
        function flush(   i, call, slider, what) {
            for (i = 1; i <= n && line[i] != "---"; i++) {
                if (line[i] ~ /^do *= *"/) { call = line[i]; sub(/^do *= *"/, "", call); sub(/".*/, "", call) }
                if (line[i] ~ /^slider *=/ || line[i] ~ /^\[\[sliders\]\]/) { slider = 1 }
                if (line[i] ~ /^(edges|what) *=/) { what = 1 }
            }
            for (i = 1; i <= n && line[i] != "---"; i++) {
                if (call ~ paths && line[i] ~ /^do *=/) { sub(/"/, "\"path_", line[i]) }
                if (slider) { sub(/^least\>/, "low", line[i]); sub(/^most\>/, "high", line[i]) }
                if (call == "cut") { sub(/^far\>/, "distance", line[i]) }
                if (call == "reduce") { sub(/^far\>/, "error", line[i]) }
                if (call == "keep_bent") { sub(/^from\>/, "low", line[i]); sub(/^to\>/, "high", line[i]) }
                if (call == "seen_from") { sub(/^side\>/, "aside", line[i]) }
                if (call == "solid_torus") { sub(/^thick\>/, "tube", line[i]) }
                if (call == "uv_fit" || call == "uv_flat") { if (line[i] ~ /^face *= *-1 *$/) { line[i] = gone } }
                if (call == "choose_these") {
                    sub(/^edges *= *true/, "what = \"edge\"", line[i])
                    sub(/^edges *= *false/, "what = \"face\"", line[i])
                }
            }
            for (i = 1; i <= n; i++) {
                if (line[i] == gone) { continue }
                print line[i]
                # It had to say so only for edges.
                if (call == "choose_these" && !what && line[i] ~ /^do *=/) { print "what = \"face\"" }
            }
            n = 0
        }
        /^\[\[/ { flush() }
        { line[++n] = $0 }
        END { flush() }' "$1"
}

files() {
    { git ls-files 2> /dev/null || true; } | grep . || find . -type f | sed 's#^\./##'
}

rules=$(rules)
changed=0
while read -r file; do
    case "/$file" in */lib/* | */dist/* | */build/* | */CHANGELOG.md) continue ;;
        */moving-to-0.*.md | */before-the-freeze.md | */0032-*.md | */0037-*.md | */0042-*.md) continue ;; # they have the old names on purpose
    esac
    [ -f "$file" ] && [ ! "$file" -ef "$here" ] || continue
    case "$file" in
        *.cyr | *.tcyr | *.bcyr | *.fcyr | *.md) new=$(sed -E "$rules" "$file" && echo .) || exit 1 ;;
        *.cyml | *.toml)
            grep -qE '^\[\[(entries|steps)\]\]' "$file" && grep -qE '^do *= *"' "$file" || continue
            new=$(list_of_steps "$file" && echo .) || exit 1
            ;;
        *) continue ;;
    esac
    lines=$(diff "$file" <(printf '%s' "${new%.}") | grep -c '^>')
    [ "$lines" -gt 0 ] || continue
    echo "$file: $lines lines"
    changed=$((changed + 1))
    [ -z "$write" ] || printf '%s' "${new%.}" > "$file" || exit 1
done < <(files)
if [ "$changed" = 0 ]; then echo "nothing to rename"; fi
if [ "$changed" != 0 ] && [ -d dist ]; then echo "write the bundles in dist/ again afterwards: cyrius distlib"; fi

# What a script can't decide: calls that take or return something else now, and the names of arguments in a program.
{
    files | grep -E '\.(cyr|tcyr|bcyr|fcyr)$' | grep -vE '(^|/)(lib|dist|build)/' | tr '\n' '\0' | xargs -0 -r grep -nHE \
        'katachi_uv_(fit|flat)\((([^,()]|\([^()]*\))+,){6}|katachi_uv_flat\(([^,()]+,){3}|katachi_(pack|edge_sharp|edge_bend|sight|steps_explain)\(|"(far|thick|edges|least|most)"|katachi_(step|change)_set\(.*"(from|to|side)"|"[^"]*\b(far|thick|edges|least|most) = '
    # One in which no side stands in its new place: nobody can tell whether it is turned around already.
    files | grep -E '\.(cyr|tcyr|bcyr|fcyr)$' | grep -vE '(^|/)(lib|dist|build)/' | tr '\n' '\0' \
        | xargs -0 -r grep -nHE '\bkatachi_place\(' | grep -vE "katachi_place\\($ONE, $ONE, $ONE, KATACHI_($SIDES),"
} | sed 's/^/look at this one: /'
exit 0
