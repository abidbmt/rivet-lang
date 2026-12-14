#!/bin/sh
# Pain 38, pools: runs research/bench/pools.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2), the tables job; with ROBLOX=1 on Roblox too, the tables job and the parts job,
# in three Luau execution tasks, since a server's frames vary more than a machine's.
# Rivet's rows are what pools.rivet compiles to at -O1.
#   ROBLOX=1 sh research/bench/pools.sh > research/bench/pools.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/pools
mkdir -p "$T"
specs=$(awk '$1 == "pools" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
(cd "$root/compiler" && cargo run --release -q -- luau "$here/pools.rivet") |
  sed 's/^return nil$/return { start_shots = start_shots, step_shots = step_shots, sum_shots = sum_shots, start_bullets = start_bullets, step_bullets = step_bullets, sum_bullets = sum_bullets, fire = fire, drop = drop }/' > "$T/rivet-pools.luau"
grep -q '^return { start_shots' "$T/rivet-pools.luau" || { echo "pools.sh: pools.rivet did not compile as expected"; exit 1; }
specs="$specs RivetPools=$T/rivet-pools.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/pools.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau"
[ -n "$ROBLOX" ] || exit 0
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/pools.luau" $specs
for run in 1 2 3; do
  echo "== on Roblox, a Luau execution task, run $run of 3"
  python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
done
