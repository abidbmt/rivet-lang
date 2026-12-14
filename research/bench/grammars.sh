#!/bin/sh
# The tree-sitter grammars for Luau (pain 32: what colours code in Zed, Neovim and Helix) on every
# file of corpus F (tools-corpus.py) that Luau 0.750 compiles: how many each misreads, and how fast.
# 0hirume/tree-sitter-luau is in the collection; 4teapo/tree-sitter-luau is the one zed-luau pins.
#   eval "$(sh tools/build-luau.sh)"; sh research/bench/fetch-tools.sh
#   sh research/bench/grammars.sh > research/bench/grammars.out
set -e
TOOLS=${TOOLS:-/tmp/rc/tools}
REPOS=${REPOS:-/tmp/rc/repos}
WORK=${WORK:-/tmp/rivet-bench/grammars}
CORPUS=${CORPUS:-/tmp/rivet-bench/tools/f}
LC="$(dirname "$RIVET_LUAU")/luau-compile"
[ -x "$LC" ] || { echo 'run eval "$(sh tools/build-luau.sh)" first' >&2; exit 1; }
[ -d "$CORPUS" ] || python3 "$(dirname "$0")/tools.py" format > /dev/null
rm -rf "$WORK" && mkdir -p "$WORK"
find "$CORPUS" -type f \( -name '*.lua' -o -name '*.luau' \) | sort | while read -r f; do
  "$LC" --text -g0 "$f" > /dev/null 2>&1 && echo "$f"
done > "$WORK/valid.txt"
echo "$(date -u +%F), $(nproc) cores; $(wc -l < "$WORK/valid.txt") files of corpus F that Luau 0.750 compiles"
for g in "$REPOS/0hirume_tree-sitter-luau" "$REPOS/4teapo_tree-sitter-luau"; do
  n=$(basename "$g")
  cc -O2 -shared -fPIC -I"$g/src" "$g/src/parser.c" "$g/src/scanner.c" -o "$WORK/$n.so"
  unshare -n "$TOOLS/tree-sitter/tree-sitter" parse -l "$WORK/$n.so" --lang-name luau --paths "$WORK/valid.txt" \
    --quiet --stat > "$WORK/$n.out" 2>&1 || true
  echo "grammar | $n at $(git -C "$g" rev-parse --short HEAD) | $(grep 'Total parses' "$WORK/$n.out")"
  grep 'ERROR\|MISSING' "$WORK/$n.out" | sed "s|$CORPUS/||; s/[[:space:]]*Parse:.*(/ (/" | sed "s/^/grammar | $n | misread: /"
done
