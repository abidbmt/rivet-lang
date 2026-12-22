#!/bin/sh
# Pain 42, the camera: each camera library's version of one job (research/bench/camera/), beside
# Roblox's own camera, run by research/bench/camera.luau on Roblox, one Luau execution task a
# library and run. Roblox's PlayerModule is the one Roblox's client 0.751 ships, from the Roblox
# Client Tracker (TRACKER, MaximumADHD/Roblox-Client-Tracker at its version 0.751.0.7511587), laid
# out the way Rojo reads it. Each library runs RUNS times (10), the libraries in turn; a time is the
# median of its runs on one server speed (input-merge.py). camera-runs.out keeps every run.
#   ROBLOX=1 sh research/bench/camera.sh > research/bench/camera.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
REPOS=${REPOS:-/tmp/rc/repos}
TRACKER=${TRACKER:-/tmp/rc/extra/client-tracker}
T=${TMPDIR:-/tmp}/anvil-bench/camera
RUNS=${RUNS:-10}
mkdir -p "$T"
rm -rf "$T/game" "$T/runs" && mkdir -p "$T/game" "$T/runs"
cp "$here"/camera/*.luau "$T/game/"

# Roblox's PlayerModule: X.lua beside a folder X/ is the folder's init.lua.
pm="$TRACKER/scripts/PlayerScripts/StarterPlayerScripts/PlayerModule"
grep -q '^0\.751\.' "$TRACKER/version.txt" || { echo "camera.sh: the tracker is not at 0.751"; exit 1; }
rm -rf "$T/PlayerModule" && cp -r "$pm.module" "$T/PlayerModule" && cp "$pm.module.lua" "$T/PlayerModule/init.lua"
(cd "$T/PlayerModule" && find . -name '*.lua' | while read -r f; do
  if [ -d "${f%.lua}" ]; then mv "$f" "${f%.lua}/init.lua"; fi
done)

# The roblox-ts versions (camera/ts/), compiled by roblox-ts 3.0.0 and run as it writes them.
rm -rf "$T/ts" && cp -r "$here/camera/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "camera.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done

specs="PlayerModule=$T/PlayerModule Game=$T/game $(awk '$1 == "camera" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")"
# Nevermore's camera stack with what it requires, each package's src as it is, found through the
# loader's stand-in (as in input.sh); player-mock asks for @quentystudios/t. It runs with Roblox's
# PlayerModule alone beside it, since with every library it would pass the 1 MB a task takes.
NEVERMORE="acceltween baseobject basicpane binarysearch bindable-utils blend brio camera cancellabledelay canceltoken cframeutils cubicspline deferred draw ducktype enumutils inputobjectutils instance-path instanceutils linearsystemssolver lrucache maid math player-mock promise promisemaid qframe rx rxsignal servicebag signal spring steputils string symbol table throttle timedtween transitionmodel tuple typeutils uiobjectutils valuebaseutils valueobject vector3utils"
nevermore="PlayerModule=$T/PlayerModule Game=$T/game Nevermore/t=$REPOS/npm/quentystudios-t/package/lib"
for p in $NEVERMORE; do
  nevermore="$nevermore Nevermore/$p=$REPOS/Quenty_NevermoreEngine/src/$p/src"
  for d in $(cd "$REPOS/Quenty_NevermoreEngine/src/$p/src" && find . \( -name '*.lua' -o -name '*.luau' \) ! -name '*.spec.lua' ! -name '*.story.lua' | xargs -n1 dirname | sort -u); do
    nevermore="$nevermore Nevermore/$p/${d#./}/loader=$here/nevermore-loader.luau"
  done
done
nevermore=$(echo "$nevermore" | sed 's|/\./loader=|/loader=|g; s|/\.=|=|g')

printf '%s\n' "nothing" "Roblox's camera" "Roblox's camera, shift lock" "by hand, shift lock on Roblox's camera" \
  "ShiftUnlocked" "cmove" "Roblox's camera, first person" "camera-shaker" "Nevermore camera stack" > "$T/libs"

echo "== on Roblox, a Luau execution task per library and run, the median of its runs on one server speed"
n=0
while read -r name; do
  n=$((n + 1))
  case "$name" in
    "Nevermore camera stack") these=$nevermore ;;
    *) these=$specs ;;
  esac
  python3 "$here/bundle.py" --roblox --instances --small --only="$name" "$T/one-$n.luau" "$here/camera.luau" $these
  size=$(wc -c < "$T/one-$n.luau")
  [ "$size" -le 1048576 ] || echo "camera | $name | too large for Roblox: $size bytes" > "$T/runs/on-$n"
done < "$T/libs"
for run in $(seq "$RUNS"); do
  n=0
  while read -r name; do
    n=$((n + 1))
    for wait in 30 60 120 240 0; do
      out=$(python3 "$root/tools/roblox-run.py" "$T/one-$n.luau" 2>&1) && break
      echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { out="camera | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
      sleep "$wait"
    done
    echo "$out" | { grep ' | ' || true; } >> "$T/runs/on-$n"
  done < "$T/libs"
done
n=0
while read -r name; do
  n=$((n + 1))
  python3 "$here/input-merge.py" on "$T/runs/on-$n" "$T/runs"
done < "$T/libs"
for f in "$T"/runs/on-*; do cat "$f"; done > "$here/camera-runs.out"
