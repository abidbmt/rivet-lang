#!/bin/sh
# Runs research/bench/screens.luau off Roblox, interpreted (-O2) and native (--codegen -O2), every
# library in one file; with ROBLOX=1 also on Roblox, one Luau execution task per library. Roblox
# takes a script of at most 1,048,576 bytes and React alone is more, so each task holds one
# library beside "by hand", with only the modules a run off Roblox saw it load, and no comments.
#   sh research/bench/react-tree.sh                          # once: React's packages, laid out
#   ROBLOX=1 sh research/bench/screens.sh > research/bench/screens.out
#   ROBLOX=1 LIBS="Vide,Seam" sh research/bench/screens.sh   # on Roblox, only these
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/screens
mkdir -p "$T"
specs=$(awk '$1 == "screens" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
# Rivet's own screens: screens.rivet as the compiler writes it at -O1. A Rivet program is a module
# that returns nothing, so its last line is changed to hand the bench its four functions.
(cd "$root/compiler" && cargo run --release -q -- luau "$here/screens.rivet") |
  sed 's/^return nil$/return { shop = shop, coins_label = coins_label, set_coins = set_coins, set_price = set_price }/' > "$T/rivet.luau"
grep -q '^return { shop' "$T/rivet.luau" || { echo "screens.sh: the Rivet module did not end in return nil"; exit 1; }
specs="$specs Rivet=$T/rivet.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/screens.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau"
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per library"
python3 "$here/bundle.py" --record "$T/record.luau" "$here/screens.luau" $specs
{ echo "by hand"; grep -o '^define("[^"]*"' "$here/screens.luau" | sed 's/^define("//; s/"$//'; } | while read -r name; do
  [ -z "$LIBS" ] || echo ",$LIBS," | grep -qF ",$name," || continue
  only="by hand,$name"; [ "$name" = "by hand" ] && only="by hand"
  $L -O2 "$T/record.luau" -a "$only" checks > "$T/loads"
  # A library that reaches past what it loads off Roblox gets its whole mount: ink needs Roblox's
  # Vector3:Lerp to load, which the stand-in's native vectors lack; modded-charm indexes
  # script.modules.Promise without requiring it; Vinum fails to load, and on Roblox should fail the
  # way it would in a game
  case "$name" in
    ink) extra=--keep-mount=ink ;;
    "modded-charm (@rbxts)") extra=--keep-mount=node_modules/@rbxts/modded-charm ;;
    Vinum) extra=--keep-mount=Vinum ;;
    *) extra= ;;
  esac
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" $extra --only="$only" "$T/one.luau" "$here/screens.luau" $specs
  size=$(wc -c < "$T/one.luau")
  if [ "$size" -gt 1048576 ]; then echo "screens | $name | too large for Roblox: $size bytes"; continue; fi
  # Open Cloud answers 429 when tasks come too fast: wait and send again, four times at most
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/one.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "screens | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  # "by hand" runs beside every library; its own task is the one kept
  echo "$out" | grep ' | ' | { [ "$name" = "by hand" ] && cat || grep -v '| by hand |' || true; }
done
