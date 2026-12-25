#!/bin/sh
# The built compiler, kept from one run of GitHub's checks to the next, so that a run builds only what changed.
#
#     sh tools/kept.sh note                     # before it is saved: the files it was built from
#     sh tools/kept.sh take >> "$GITHUB_ENV"    # once it is back
#
# Cargo builds again what is newer than its last build, and in a fresh checkout every file is. So a file that is still
# the same gets an old date. Prints KEPT=same when the build needn't be saved again.
set -eu

cd "$(dirname "$0")/.."
noted=compiler/target/built-from
builds="compiler framework docs language.md site/playground"

case "$1" in
    note)
        mkdir -p compiler/target
        git ls-files -s -z >"$noted"
        ;;
    take)
        if [ ! -f "$noted" ]; then
            echo "Nothing is kept: the whole compiler is built." >&2
            exit 0
        fi
        dir=$(mktemp -d)
        git ls-files -s -z | sort -z >"$dir/now"
        sort -z "$noted" >"$dir/then"
        comm -z -12 "$dir/now" "$dir/then" | cut -z -f 2 | xargs -0 -r touch -h -d 2020-01-01
        # build.rs watches framework/ as a folder, which is new until none of its files went.
        cut -z -f 2 "$dir/now" | sort -z >"$dir/names"
        gone=$(cut -z -f 2 "$dir/then" | sort -z | comm -z -13 "$dir/names" - | tr '\0' '\n')
        printf '%s\n' "$gone" | grep -q '^framework/' || find framework -type d -exec touch -d 2020-01-01 {} +
        changed=$(comm -z -3 "$dir/now" "$dir/then" | cut -z -f 2- | tr '\0' '\n' | sed 's/.*\t//' | sort -u)
        rm -r "$dir"
        echo "Changed since the kept build: $(printf '%s\n' "$changed" | grep -c .) files" >&2
        # shellcheck disable=SC2086 # Each is a path of its own.
        if ! printf '%s\n' "$changed" | grep -q -E "^($(printf '%s|' $builds | sed 's/|$//; s/\./\\./g'))(/|$)"; then
            echo "KEPT=same"
        fi
        ;;
    *)
        echo "kept.sh: note or take, not $1" >&2
        exit 2
        ;;
esac
