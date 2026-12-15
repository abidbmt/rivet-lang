#!/bin/sh
# Pain 55, the debug-draw libraries: runs research/bench/live-draw.luau on Roblox, a Luau
# execution task per library. The job is Instances, adornments and their properties, which the
# stand-in off Roblox does not have, so it runs on Roblox only.
# gizmo (christopher-buss) steps from its own Heartbeat connection, a local function that shows
# the frame's adornments, waits a frame and hides them; the bench uses a copy of gizmo.luau with
# that `task.wait()` taken out and three functions added to what it returns: bench_on and
# bench_off set its `active`, which its `draw` checks, and bench_step runs that step. Nothing else
# in it changes.
#   sh research/bench/live-draw.sh > research/bench/live-draw.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/live-draw
mkdir -p "$T"
python3 -I - "$REPOS/christopher-buss_gizmo/src/gizmo.luau" "$T/gizmo.luau" <<'PY'
import sys
s = open(sys.argv[1], encoding="utf-8").read()
wait = "\ttable.clear(renderQueue)\n\ttask.wait()\n"
assert s.count(wait) == 1
s = s.replace(wait, "\ttable.clear(renderQueue)\n")
ret = "return table.freeze({\n"
assert s.count(ret) == 1
s = s.replace(ret, "local function bench_on()\n\tactive = true\nend\n\nlocal function bench_off()\n\tactive = false\nend\n\n" + ret + "\tbench_on = bench_on,\n\tbench_off = bench_off,\n\tbench_step = update,\n")
open(sys.argv[2], "w", encoding="utf-8").write(s)
PY
specs=$(awk '$1 == "live-draw" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
specs="$specs Gizmo=$T/gizmo.luau"
echo "$(date -u +%F), on Roblox, a Luau execution task per library"
names=$(grep -o '^add("[^"]*"' "$here/live-draw.luau" | sed 's/^add("//; s/"$//')
echo "$names" | while IFS= read -r name; do
  python3 "$here/bundle.py" --roblox --only="$name" "$T/roblox.luau" "$here/live-draw.luau" $specs
  python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | ' || echo "loads | $name | the task stopped: $(tail -1 "$T/roblox.roblox.out")"
done
