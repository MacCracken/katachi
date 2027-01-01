#!/usr/bin/env bash
# reference.sh — writes docs/reference.md: every call, record and constant of the library, by module, with the comments
# that they have in the code. The gate compares the page with the code (scripts/gates.sh hygiene).
#
#   bash scripts/reference.sh > docs/reference.md
#
# It is Bash alone. The page has to be the same on every machine, and awk, sed and cat are other programs on some.
set -euo pipefail
here=${BASH_SOURCE[0]%/*}
[[ $here != "${BASH_SOURCE[0]}" ]] || here=.
cd "$here/.."
export LC_ALL=C

cat_text() { while IFS= read -r line; do printf '%s\n' "$line"; done; }
cat_text <<'TEXT'
# All calls

Every call, record and constant of the library, in the order of its modules. This page is written from the comments in the code by [`scripts/reference.sh`](../scripts/reference.sh). For a beginning, see [writing a
model](guides/writing-a-model.md) and [writing a program around katachi](guides/writing-a-frontend.md).

- **An error code** is `KATACHI_ERR_NONE` (0) or what went wrong. A mesh, a list, an outline and a set of solids each keep their first error, and later calls do nothing then. A call that fails changes nothing.
- **A part** is a number from 1 on, or `KATACHI_ALL` where a comment says so. Faces, corners and vertices are counted from 0.
- **`do = "…"`** is how a list of steps names the call. It takes what the call takes, by the same names ([lists](guides/writing-a-frontend.md#a-model-as-a-list-of-steps)). What is a record here, such as an outline or a choice, has a
  name there: `path`, `choice`, or `name` for a new one.
- **`KatachiBuf`** is a block of memory that grows: `ptr`, and `len` things in it.
TEXT

# The modules in the order of the largest bundle, and the calls that a list has.
modules=()
inside=0
while IFS= read -r line; do
    if [[ $line == '[lib.steps]' ]]; then inside=1; continue; fi
    if [[ $line == ']'* ]]; then inside=0; fi
    if [[ $inside == 1 && $line =~ ^\ +\"(src/[a-z_]+\.cyr)\" ]]; then modules+=("${BASH_REMATCH[1]}"); fi
done < cyrius.cyml
steps=" "
while IFS= read -r line; do
    if [[ $line =~ _katachi_call\(\"([a-z0-9_]+)\" ]]; then steps+="${BASH_REMATCH[1]} "; fi
done < src/calls.cyr

# What a module is about: the first paragraph of its comment, without its name. Puts it into `about`.
about_module() { # about_module <file> <name>
    about=""
    while IFS= read -r line; do
        [[ $line == '#'* && $line != '#' ]] || break
        about+="${about:+ }${line#\# }"
    done < "$1"
    about=${about#"$2.cyr — "}
    about=${about^}
}

# Records and constants, each with what is said above it.
records() { # records <file>
    local note="" block
    while IFS= read -r line; do
        case $line in
            '#'*) note+="$line"$'\n' ;;
            'enum Katachi'* | 'struct Katachi'*)
                block=$note$line
                if [[ ! $line =~ \}\ *(#.*)?$ ]]; then
                    while IFS= read -r line; do
                        block+=$'\n'$line
                        [[ $line != '}'* ]] || break
                    done
                fi
                printf '\n```cyrius\n%s\n```\n' "$block"
                note="" ;;
            'const KATACHI_'*)
                printf '\n```cyrius\n%s%s\n```\n' "$note" "$line"
                note="" ;;
            *) note="" ;;
        esac
    done < "$1"
}

# The calls, each with its comment, and with its name in a list when it has one there.
calls() { # calls <file>
    local note="" call name
    while IFS= read -r line; do
        case $line in
            '#must_use'* | '#inline'*) ;;
            '#'*)
                line=${line#\#}
                note+="${line# }"$'\n' ;;
            'fn katachi_'*)
                call=$line
                while [[ $call != *'{'* ]]; do
                    IFS= read -r line
                    while [[ $line == ' '* ]]; do line=${line# }; done
                    call+=" $line"
                done
                call=${call%% \{*}
                name=${call#fn katachi_}
                name=${name%%(*}
                [[ $name != path_init ]] || name=path
                printf '\n### `%s`\n' "$call"
                [[ $steps != *" $name "* ]] || printf '`do = "%s"`\n\n' "$name"
                printf '%s' "$note"
                note="" ;;
            *) note="" ;;
        esac
    done < "$1"
}

for file in "${modules[@]}"; do
    found=$(records "$file"; calls "$file")
    [[ -n $found ]] || continue
    name=${file#src/}
    name=${name%.cyr}
    about_module "$file" "$name"
    printf '\n## %s\n\n%s\n%s\n' "$name" "$about" "$found"
done
