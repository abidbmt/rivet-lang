#!/bin/sh
# Runs research/bench/synced.luau off Roblox, one library a run, interpreted (-O2); with ROBLOX=1
# also on Roblox, one Luau execution task a library, with only the modules a run off Roblox saw it
# load, then synced-holes.luau, a table with holes as Roblox copies it. Rivet is synced.rivet as
# the compiler writes it at -O1, its server part only, its last line changed to hand the bench its
# functions.
#   sh research/bench/fetch-npm.sh                    # once: the npm and Forest packages it mounts
#   ROBLOX=1 sh research/bench/synced.sh > research/bench/synced.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/synced
mkdir -p "$T"
specs=$(awk '$1 == "synced" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
(cd "$root/compiler" && cargo run --release -q -- luau "$here/synced.rivet") |
  awk '/^return nil$/ { print "return { seat = seat, open = open, tick = tick, bid = bid, hammer = hammer }"; exit } { print }' > "$T/rivet.luau"
grep -q '^return { seat' "$T/rivet.luau" || { echo "synced.sh: the Rivet module did not end in return nil"; exit 1; }
specs="$specs Rivet=$T/rivet.luau"
LIBS="nothing,Replica,Replion,DataStream,charm-sync,Reflex,Mirror,Rivet synced var"
python3 "$here/bundle.py" "$T/all.luau" "$here/synced.luau" $specs
python3 "$here/bundle.py" --record "$T/record.luau" "$here/synced.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== off Roblox, interpreted, -O2"
echo "$LIBS" | tr ',' '\n' | while read -r name; do
  $L -O2 "$T/all.luau" -a "$name"
done
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per library"
echo "$LIBS" | tr ',' '\n' | while read -r name; do
  $L -O2 "$T/record.luau" -a "$name" | { grep '^bundle-load' || true; } > "$T/loads"
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" --only="$name" "$T/one.luau" "$here/synced.luau" $specs
  size=$(wc -c < "$T/one.luau")
  if [ "$size" -gt 1048576 ]; then echo "synced | $name | too large for Roblox: $size bytes"; continue; fi
  # Open Cloud answers 429 when tasks come too fast: wait and send again, four times at most
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/one.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "synced | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  echo "$out" | grep ' | '
done
for wait in 30 60 120 240 0; do
  out=$(python3 "$root/tools/roblox-run.py" "$here/synced-holes.luau" 2>&1) && break
  echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "synced | holes | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
  sleep "$wait"
done
echo "$out" | grep ' | '
