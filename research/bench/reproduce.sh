#!/bin/sh
# Pain 29, playing a multiplayer bug again: runs research/bench/reproduce.luau off Roblox
# (interpreted, -O2), and with ROBLOX=1 on Roblox too, where Roblox's own Random is. The Roblox
# build keeps only the modules a run off Roblox loads (`--small`).
#   ROBLOX=1 sh research/bench/reproduce.sh > research/bench/reproduce.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/reproduce
mkdir -p "$T"
specs=$(awk '$1 == "reproduce" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/all.luau" "$here/reproduce.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --record "$T/record.luau" "$here/reproduce.luau" $specs
$L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads"
python3 "$here/bundle.py" --roblox --small --keep="$T/loads" "$T/roblox.luau" "$here/reproduce.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
