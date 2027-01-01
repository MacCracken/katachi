#!/usr/bin/env bash
# frozen.sh — writes docs/frozen.txt: a line for everything that stays as it is until 2.0.0 (ADR 0042). The gate compares
# the file with the code (scripts/gates.sh hygiene) and names each line that is gone, has changed or is new.
#
#   bash scripts/frozen.sh > docs/frozen.txt      # only for what is new: see the ADR
#
# It reads docs/reference.md, which has every call, record and constant as the code has them; src/calls.cyr for the
# steps of lists; and what the commands say about their use. It is Bash alone, as scripts/reference.sh is.
set -euo pipefail
here=${BASH_SOURCE[0]%/*}
[[ $here != "${BASH_SOURCE[0]}" ]] || here=.
cd "$here/.."
export LC_ALL=C

# A line without its comment, without blanks at both ends, and with single ones in it.
bare() { # bare <text> : into `line`
    line=${1%%#*}
    while [[ $line == *'  '* ]]; do line=${line//  / }; done
    line=${line# }
    line=${line% }
}

calls=()
values=()
records=()
inside=0
block=""
while IFS= read -r text; do
    if [[ $text == '### `fn '* ]]; then
        text=${text#'### `'}
        calls+=("${text%'`'}")
        continue
    fi
    if [[ $text == '```cyrius' ]]; then inside=1; block=""; continue; fi
    if [[ $text == '```'* ]]; then
        inside=0
        [[ $block != struct* ]] || records+=("$block")
        continue
    fi
    [[ $inside == 1 ]] || continue
    bare "$text"
    case $line in
        '' | 'enum '* | '}' ) [[ $block != struct* || $line != '}' ]] || block+=" }" ;;
        'struct '* ) block=$line ;;
        'const '* ) line=${line#const }; values+=("${line%;}") ;;
        'KATACHI_'* ) values+=("${line%;}") ;;
        '_KATACHI_'* ) ;;
        * ) [[ $block != struct* ]] || block+=" $line" ;;
    esac
done < docs/reference.md

echo "# What stays as it is until 2.0.0 (docs/adr/0042-what-is-frozen.md). Written by scripts/frozen.sh, compared by the gate."
printf '\n# Calls: names, arguments and their order, and what comes back\n'
printf '%s\n' "${calls[@]}"
printf '\n# Constants\n'
printf '%s\n' "${values[@]}"
printf '\n# Records\n'
printf '%s\n' "${records[@]}"

# A step takes these, by these names; n0 is a number that is 0 when nobody says it (src/calls.cyr has the rest).
printf '\n# Steps of a list, and what each takes\n'
whole=""
while IFS= read -r text; do
    if [[ -z $whole && $text =~ ^\ +(return\ )?(_katachi_call\(\".*)$ ]]; then whole=${BASH_REMATCH[2]}
    elif [[ -n $whole ]]; then bare "$text"; whole+=" $line"
    else continue; fi
    [[ $whole == *');' ]] || continue
    [[ $whole =~ ^_katachi_call\(\"([a-z0-9_]+)\",\ \"([^\"]*)\" ]]
    printf 'do = %s: %s\n' "${BASH_REMATCH[1]}" "${BASH_REMATCH[2]}"
    whole=""
done < src/calls.cyr

printf '\n# Names of problems\n'
inside=0
while IFS= read -r text; do
    [[ $text != 'fn katachi_problem_name('* ]] || inside=1
    [[ $text != '}' ]] || inside=0
    [[ $inside == 1 && $text =~ return\ \"([a-z_]+)\" ]] || continue
    printf '%s\n' "${BASH_REMATCH[1]}"
done < src/check.cyr

# The words that the commands know, as they tell them.
told() { # told <file> <function>
    local inside=0 text
    while IFS= read -r text; do
        [[ $text != "fn $2("* ]] || inside=1
        [[ $text != '}' ]] || inside=0
        [[ $inside == 1 ]] || continue
        while [[ $text =~ \"([^\"]*)\"(.*)$ ]]; do
            text=${BASH_REMATCH[2]}
            line=${BASH_REMATCH[1]}
            line=${line//\\n/}
            line=${line#"${line%%[! ]*}"}
            line=${line%"${line##*[! ]}"}
            [[ -z $line || $line == usage: ]] || printf '%s\n' "$line"
        done
    done < "$1"
}
printf '\n# The commands of a model\n'
told src/run.cyr _katachi_usage
printf '\n# The tool\n'
told programs/katachi.cyr kt_usage
