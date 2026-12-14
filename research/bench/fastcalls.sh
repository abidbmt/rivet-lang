#!/bin/sh
# Times research/bench/fastcalls.luau as it is, and with `type` and `typeof` assigned in code that
# never runs, as research/bench/stand-in.luau assigns them; off Roblox (-O2) and, with ROBLOX=1, as
# a Luau execution task.
#   ROBLOX=1 sh research/bench/fastcalls.sh > research/bench/fastcalls.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
T=${TMPDIR:-/tmp}/rivet-bench/fastcalls
mkdir -p "$T"
sed 's/^local label = \.\.\.$/local label = "the file assigns neither"/' "$here/fastcalls.luau" > "$T/plain.luau"
{ echo 'if _G.never then type, typeof = nil, nil end'
  sed 's/^local label = \.\.\.$/local label = "the file assigns both, in code that never runs"/' "$here/fastcalls.luau"; } > "$T/written.luau"
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/plain.luau"
$L -O2 "$T/written.luau"
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$root/tools/roblox-run.py" "$T/plain.luau" | grep ' | '
python3 "$root/tools/roblox-run.py" "$T/written.luau" | grep ' | '
