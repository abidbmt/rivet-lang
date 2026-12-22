#!/bin/sh
# Pain 8, the loggers: runs research/bench/logs.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2), the timing only; with ROBLOX=1 on Roblox too, where what each logger writes is
# printed. Log (rbxts-sleitnick-log) gets the LogConfig its README starts with, `return "Info"`.
# First, what TypeScript says of a function that ends in ez-log's `warn`, typed `never`
# (checks-ts/logs).
#   ROBLOX=1 sh research/bench/logs.sh > research/bench/logs.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${ANVIL_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/anvil-bench/logs
mkdir -p "$T"
specs=$(awk '$1 == "logs" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
echo 'return "Info"' > "$T/LogConfig.luau"
specs="$specs node_modules/LogConfig=$T/LogConfig.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/logs.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== TypeScript, on checks-ts/logs"
sh "$here/checks-ts.sh" logs
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^a debug line,\|^the error line,'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/logs.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
