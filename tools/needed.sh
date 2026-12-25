#!/bin/sh
# Whether a pull request can change what one part of the checks looks at, so that a game or a page waits only for what
# reads it. Prints SKIP=1 when it can't, and RIVET_GAMES with the games it changes when no other game can break. Main and
# the daily run check everything.
#
#     sh tools/needed.sh lint >> "$GITHUB_ENV"
#
# The checkout is the pull request merged with main, whose first parent is main.
set -eu

[ -n "${PR:-}" ] || exit 0

changed=$(git diff --name-only HEAD^1 HEAD)

# Whether a changed file lies anywhere else than here.
beyond() { printf '%s\n' "$changed" | grep -v -q -E "$1"; }

# Messages are compiled in from docs/errors.md.
pages='^(decisions/|platform/|docs/([^e]|e[^r])|[^/]+\.md$|examples/.*\.md$)'
games="$pages|^examples/|^kits/|^tests/(cases|cheat)/"

case "$1" in
    # Of the many small tests, only those that read a game or a page.
    others) beyond "$games" || echo "ONLY_READERS=1" ;;
    cases | cheats | games)
        if ! beyond "$pages"; then
            echo "SKIP=1"
        elif ! beyond "$games"; then
            games=$(printf '%s\n' "$changed" | sed -n -E 's#^(examples|tests/cheat)/([^/.]+).*#\2#p' | sort -u)

            # A game can wear another's files, by links to them.
            for game in $games; do
                games="$games
$(find examples -type l -lname "*../$game/*" | cut -d/ -f2)"
            done

            # And several can wear one kit, by their rivet.toml.
            for kit in $(printf '%s\n' "$changed" | sed -n -E 's#^kits/([^/]+)/.*#\1#p' | sort -u); do
                games="$games
$(grep -l "kits/$kit\"" examples/*/rivet.toml | cut -d/ -f2)"
            done

            echo "RIVET_GAMES=$(printf '%s\n' "$games" | sed '/^$/d' | sort -u | paste -sd, -)"
        fi
        ;;
    framework | lint | editor | neovim) beyond "$games" || echo "SKIP=1" ;;
    *) echo "needed.sh: no part is called $1" >&2; exit 2 ;;
esac
