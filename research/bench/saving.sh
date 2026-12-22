#!/bin/sh
# Runs research/bench/saving.luau once per library, each in its own Luau process, so no library's
# background work is counted against another's. Off Roblox only.
#   sh research/bench/saving.sh > research/bench/saving.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${ANVIL_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/anvil-bench
mkdir -p "$T"
specs=$(awk '$1 == "saving" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/saving.luau" "$here/saving.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), off Roblox, the stand-in data store"
grep -o '^drivers\["[^"]*"\]' "$here/saving.luau" | sed 's/^drivers\["//; s/"\]$//' | while read -r name; do
  timeout 120 "$L" "$T/saving.luau" -a "$name" 2>&1 | grep "^saving | " || echo "saving | $name | did not finish"
done
