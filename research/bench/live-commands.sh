#!/bin/sh
# Pain 55, the command consoles: runs research/bench/live-commands.luau off Roblox, interpreted
# (-O2) and native (--codegen -O2), and with ROBLOX=1 on Roblox, a Luau execution task per
# library, each built with --small to fit the 1,048,576 bytes a task may be.
#   ROBLOX=1 sh research/bench/live-commands.sh > research/bench/live-commands.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${ANVIL_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/anvil-bench/live-commands
mkdir -p "$T"
specs=$(awk '$1 == "live-commands" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/all.luau" "$here/live-commands.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep ', us |'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per library"
names=$(grep -o '^add("[^"]*"' "$here/live-commands.luau" | sed 's/^add("//; s/"$//')
echo "$names" | while IFS= read -r name; do
  python3 "$here/bundle.py" --roblox --instances --small --only="$name" "$T/roblox.luau" "$here/live-commands.luau" $specs
  python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | ' || echo "loads | $name | the task stopped: $(tail -1 "$T/roblox.roblox.out")"
done
