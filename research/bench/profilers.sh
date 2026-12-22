#!/bin/sh
# Pain 39, profilers: runs research/bench/profilers.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2), where the stand-in plays a Studio playtest; with ROBLOX=1 on Roblox too, a live
# server. Tracy's requests go nowhere: off Roblox the stand-in answers them, and on Roblox Tracy
# sends nothing outside Studio. The Roblox build keeps only the modules a run off Roblox loads, with
# no comments or indentation (`--small`), to fit under Roblox's limit of 1 MB a script; its modules
# are real Instances (`--instances`), since jabby, ebba and gorp make remotes under their own.
#   ROBLOX=1 sh research/bench/profilers.sh > research/bench/profilers.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${ANVIL_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/anvil-bench/profilers
mkdir -p "$T"
specs=$(awk '$1 == "profilers" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/all.luau" "$here/profilers.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2, a Studio playtest"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2, a Studio playtest"
$L --codegen -O2 "$T/all.luau" | grep ' | '
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task, a live server"
python3 "$here/bundle.py" --record "$T/record.luau" "$here/profilers.luau" $specs
$L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads"
python3 "$here/bundle.py" --roblox --instances --small --keep="$T/loads" "$T/roblox.luau" "$here/profilers.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
