#!/bin/sh
# Pain 20, a stop in a thread: runs research/bench/threads.luau off Roblox, interpreted (-O2) and
# native (--codegen -O2), the timing only; with ROBLOX=1 on Roblox too, where what the game is told
# of each stop is printed. Rivet's spawn is what threads.rivet compiles to at -O1.
#   ROBLOX=1 sh research/bench/threads.sh > research/bench/threads.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/threads
mkdir -p "$T"
specs=$(awk '$1 == "threads" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
(cd "$root/compiler" && cargo run --release -q -- luau "$here/threads.rivet") |
  grep -v '^start_many(3)$\|^print(done)$' |
  sed 's/^return nil$/return { start_failing = start_failing, start_many = start_many }/' > "$T/rivet-threads.luau"
grep -q '^return { start_failing' "$T/rivet-threads.luau" || { echo "threads.sh: no start_failing in the compiled program"; exit 1; }
specs="$specs RivetThreads=$T/rivet-threads.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/threads.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau" | grep -v '^stand-in: a thread errored'
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^start a thread'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/threads.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
