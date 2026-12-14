#!/bin/sh
# Runs research/bench/packing.luau off Roblox, interpreted (-O2) and native (--codegen -O2), every
# library in one file; with ROBLOX=1 also on Roblox, one Luau execution task per library, since the
# libraries together are more than the 1,048,576 bytes Roblox takes in one script. Each task holds
# one library beside the two by hand, with only the modules a run off Roblox saw it load.
#   ROBLOX=1 sh research/bench/packing.sh > research/bench/packing.out
#   ROBLOX=1 LIBS="Sera,Pack" sh research/bench/packing.sh   # on Roblox, only these
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/packing
mkdir -p "$T"
specs=$(awk '$1 == "packing" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/all.luau" "$here/packing.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau"
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per library"
python3 "$here/bundle.py" --record "$T/record.luau" "$here/packing.luau" $specs
{ echo "by hand"; grep -o '^if want("[^"]*")' "$here/packing.luau" | sed 's/^if want("//; s/")$//'; } | while read -r name; do
  [ -z "$LIBS" ] || echo ",$LIBS," | grep -qF ",$name," || continue
  $L -O2 "$T/record.luau" -a "$name" | grep '^bundle-load' > "$T/loads" || true
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" --only="$name" "$T/one.luau" "$here/packing.luau" $specs
  size=$(wc -c < "$T/one.luau")
  if [ "$size" -gt 1048576 ]; then echo "packing | $name | too large for Roblox: $size bytes"; continue; fi
  # Open Cloud answers 429 when tasks come too fast: wait and send again, four times at most
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/one.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "packing | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  # the two by hand run beside every library; their own task is the one kept
  echo "$out" | grep ' | ' | { [ "$name" = "by hand" ] && cat || grep -v '| by hand, ' || true; }
done
