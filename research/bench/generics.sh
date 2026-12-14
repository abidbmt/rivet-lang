#!/bin/sh
# Pain 10: generic code with the two type-level libraries in the collection that run as Luau
# (ClassNameTypePairs, typeforge) and Luau's own `f<<T>>()`. Each file in generics/ marks its
# planted mistakes with `-- wrong`. Every checker meets every file with the old solver and the new
# one: an error on a `-- wrong` line is a mistake caught, an error on any other line a false alarm.
#   eval "$(sh tools/build-luau.sh)"; sh research/bench/fetch-tools.sh
#   sh research/bench/generics.sh > research/bench/generics.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
TOOLS=${TOOLS:-/tmp/rc/tools}
REPOS=${REPOS:-/tmp/rc/repos}
WORK=${WORK:-/tmp/rivet-bench/generics}
ANALYZE="$(dirname "$RIVET_LUAU")/luau-analyze"
rm -rf "$WORK" && mkdir -p "$WORK"
cp "$here"/generics/*.luau "$WORK/"
cp "$REPOS/typeforge-luau_typeforge/src/init.luau" "$WORK/typeforge.luau"
cp "$REPOS/Coffilhg_ClassNameTypePairs/src/init.luau" "$WORK/ClassNameTypePairs.luau"
echo "$(date -u +%F); typeforge at $(git -C "$REPOS/typeforge-luau_typeforge" rev-parse --short HEAD)," \
  "ClassNameTypePairs at $(git -C "$REPOS/Coffilhg_ClassNameTypePairs" rev-parse --short HEAD)"
cd "$WORK"
check() { # name, command...
  name=$1; shift
  for f in instances shapes calls; do
    "$@" "$f.luau" > "$f.$$.out" 2>&1 || true
    wrong=$(grep -n -- '-- wrong' "$f.luau" | cut -d: -f1 | tr '\n' ' ')
    caught=0; missed=0; alarms=0
    for l in $wrong; do
      if grep "^[^(]*$f.luau($l," "$f.$$.out" | grep -qE 'TypeError|SyntaxError'; then caught=$((caught + 1)); else missed=$((missed + 1)); fi
    done
    alarms=$(grep "^[^(]*$f.luau(" "$f.$$.out" | grep -E 'TypeError|SyntaxError' | sed 's/^[^(]*(\([0-9]*\),.*/\1/' | sort -u |
      while read -r l; do echo " $wrong " | grep -q " $l " || echo "$l"; done | wc -l)
    echo "generics | $name | $f.luau | caught $caught of $((caught + missed)) | false alarms on $alarms lines"
    grep "^[^(]*$f.luau(" "$f.$$.out" | grep -E 'TypeError|SyntaxError' | sed "s/^[^(]*$f.luau/  $f.luau/" | cut -c1-200
    rm -f "$f.$$.out"
  done
}
LSP="unshare -n $TOOLS/luau-lsp/luau-lsp analyze --platform roblox --definitions=@roblox=$TOOLS/defs/globalTypes.d.luau"
check "luau-lsp 1.71.0, old solver" $LSP --flag:LuauSolverV2=false
check "luau-lsp 1.71.0, new solver" $LSP --flag:LuauSolverV2=true
check "luau-analyze 0.750, old solver" "$ANALYZE" --solver=old
check "luau-analyze 0.750, new solver" "$ANALYZE" --solver=new
