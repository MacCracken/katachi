#!/usr/bin/env bash
# reference.sh — writes docs/reference.md: every call, record and constant of the library, by module, with the comments
# that they have in the code. The gate compares the page with the code (scripts/gates.sh hygiene).
#
#   bash scripts/reference.sh > docs/reference.md
set -euo pipefail
cd "$(dirname "$0")/.."
export LC_ALL=C.UTF-8

# The modules in the order of the largest bundle.
modules=$(sed -n '/^\[lib.steps\]/,/^\]/s/^    "\(.*\)",$/\1/p' cyrius.cyml)

cat <<'TEXT'
# All calls

Every call, record and constant of the library, in the order of its modules. This page is written from the comments in the code by [`scripts/reference.sh`](../scripts/reference.sh). For a beginning, see [writing a
model](guides/writing-a-model.md) and [writing a program around katachi](guides/writing-a-frontend.md).

- **An error code** is `KATACHI_ERR_NONE` (0) or what went wrong. A mesh, a list, an outline and a set of solids each keep their first error, and later calls do nothing then. A call that fails changes nothing.
- **A part** is a number from 1 on, or `KATACHI_ALL` where a comment says so. Faces, corners and vertices are counted from 0.
- **`do = "…"`** is how a list of steps names the call. It takes what the call takes, by the same names ([lists](guides/writing-a-frontend.md#a-model-as-a-list-of-steps)).
- **`KatachiBuf`** is a block of memory that grows: `ptr`, and `len` things in it.

TEXT
for f in $modules; do
    grep -qE '^(fn katachi_|enum Katachi|struct Katachi|const KATACHI_)' "$f" || continue
    name=$(basename "$f" .cyr)
    # The first paragraph of the module's comment, without its name.
    echo "## $name"
    echo
    awk '/^#/ { if (/^#[[:space:]]*$/) exit; sub(/^# ?/, ""); printf "%s%s", sep, $0; sep = " "; next } { exit }' "$f" \
        | sed "s/^$name\.cyr — //; s/^\(.\)/\U\1/"
    echo
    echo
    # Records and constants, each with what is said above it.
    awk '
        /^#/ { note = note $0 "\n"; next }
        /^(enum|struct) Katachi/ {
            block = note $0
            if ($0 !~ /}[[:space:]]*(#.*)?$/) { while ((getline line) > 0) { block = block "\n" line; if (line ~ /^}/) break } }
            print "```cyrius\n" block "\n```\n"; note = ""; next
        }
        /^const KATACHI_/ { print "```cyrius\n" note $0 "\n```\n"; note = ""; next }
        { note = "" }
    ' "$f"
    # The calls. One that a list has gets its name there.
    { cyrius doc "$f" 2> /dev/null || true; } | awk '
        FNR == NR { if (match($0, /_katachi_call\("[a-z0-9_]+"/)) step[substr($0, RSTART + 15, RLENGTH - 16)] = 1; next }
        /^### `fn / {
            shown = /^### `fn katachi_/
            if (!shown) next
            call = $0; sub(/^### `fn katachi_/, "", call); sub(/\(.*/, "", call)
            print
            if (call in step || (call == "path_init" && ("path" in step))) { if (call == "path_init") call = "path"; print "`do = \"" call "\"`\n" }
            next
        }
        /^# API/ { next }
        shown { print }
    ' src/calls.cyr -
done | cat -s
