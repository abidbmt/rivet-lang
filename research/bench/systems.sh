#!/bin/sh
# Pain 36, schedulers and hooks: runs research/bench/systems.luau off Roblox, interpreted (-O2) and
# native (--codegen -O2), the timing only; with ROBLOX=1 on Roblox too, where what the game is told
# of a stop is printed. Rivet's rows are what systems.rivet and systems-stop.rivet compile to at
# -O1, with RunService.Heartbeat the bench's frame event. The Roblox build has no comments or
# indentation (`--small`), to fit under Roblox's limit of 1 MB a script.
#   ROBLOX=1 sh research/bench/systems.sh > research/bench/systems.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/systems
mkdir -p "$T"
specs=$(awk '$1 == "systems" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
for p in systems systems-stop; do
  (cd "$root/compiler" && cargo run --release -q -- luau "$here/$p.rivet") |
    sed 's/^local RunService = game:GetService("RunService")$/local RunService = { Heartbeat = _G.RivetBenchBeat }/' |
    sed 's/^return nil$/return { ran = function() return ran end }/' > "$T/rivet-$p.luau"
  grep -q '^return { ran' "$T/rivet-$p.luau" && grep -q 'RivetBenchBeat' "$T/rivet-$p.luau" || { echo "systems.sh: $p.rivet did not compile as expected"; exit 1; }
done
specs="$specs RivetSystems=$T/rivet-systems.luau RivetStop=$T/rivet-systems-stop.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/systems.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^20 systems'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox --small "$T/roblox.luau" "$here/systems.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
