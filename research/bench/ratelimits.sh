#!/bin/sh
# Runs research/bench/ratelimits.luau off Roblox, interpreted (-O2) and native (--codegen -O2); with
# ROBLOX=1 also on Roblox, the timing only. Rivet's limiter is the one ratelimits.rivet compiles to
# at -O1, taken out of the program and mounted as RivetLimit.
#   ROBLOX=1 sh research/bench/ratelimits.sh > research/bench/ratelimits.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/ratelimits
mkdir -p "$T"
specs=$(awk '$1 == "ratelimits" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
{
  (cd "$root/compiler" && cargo run --release -q -- luau "$here/ratelimits.rivet") |
    awk '/^local function rivet_limit/ { on = 1 } on { print } on && /^end$/ { exit }'
  echo "return rivet_limit"
} > "$T/rivet-limit.luau"
grep -q '^local function rivet_limit' "$T/rivet-limit.luau" || { echo "ratelimits.sh: no rivet_limit in the compiled program"; exit 1; }
# rbx-net makes a folder beside its own module when it loads, which a bundle's folders cannot hold:
# an empty one is mounted there instead, as Roblox would have it once rbx-net made it.
mkdir -p "$T/empty"
specs="$specs RivetLimit=$T/rivet-limit.luau node_modules/@rbxts/net/out/_NetManaged=$T/empty"
python3 "$here/bundle.py" "$T/all.luau" "$here/ratelimits.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^check'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/ratelimits.luau" $specs
file="$T/roblox.luau"
if [ "$(wc -c < "$file")" -gt 1048576 ]; then
  python3 "$here/bundle.py" --record "$T/record.luau" "$here/ratelimits.luau" $specs
  $L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads"
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" "$T/roblox.luau" "$here/ratelimits.luau" $specs
  file="$T/roblox.luau"
  echo "(only the $(wc -l < "$T/loads") modules it loads, $(wc -c < "$file") bytes)"
fi
python3 "$root/tools/roblox-run.py" "$file" | grep ' | '
