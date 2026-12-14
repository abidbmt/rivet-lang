#!/bin/sh
# Builds one benchmark into a single Luau file with its libraries, and runs it off Roblox,
# interpreted (-O2) and native (--codegen -O2), with Luau from tools/build-luau.sh.
#   sh research/bench/run.sh cleanup            # prints the timings
#   ROBLOX=1 sh research/bench/run.sh cleanup   # and once on Roblox, through tools/roblox-run.py
# The libraries are read from the clones of research/pains/clone.sh, at the commit
# research/pains/out/code.json names (REPOS, default /tmp/rc/repos). Each benchmark's mounts are
# in mounts.txt: a line `cleanup Maid=Quenty_NevermoreEngine/src/maid/src/Shared/Maid.lua` mounts
# that file as Packages.Maid.
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench
mkdir -p "$T"
name=$1
specs=$(awk -v n="$name" '$1 == n { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/$name.luau" "$here/$name.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/$name.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/$name.luau"
if [ -n "$ROBLOX" ]; then
  echo "== on Roblox, a Luau execution task"
  python3 "$root/tools/roblox-run.py" "$T/$name.luau" | grep ' | '
fi
