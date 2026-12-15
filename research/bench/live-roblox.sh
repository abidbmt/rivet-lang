#!/bin/sh
# Pain 55, what Roblox itself gives a live server: runs research/bench/live-roblox.luau as a Luau
# execution task three times, and prints what it found and its costs each time, without the
# thousands of lines the costs write to the log.
#   sh research/bench/live-roblox.sh > research/bench/live-roblox.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
echo "$(date -u +%F), on Roblox, a Luau execution task, three runs"
for run in 1 2 3; do
  echo "== run $run"
  python3 "$root/tools/roblox-run.py" "$here/live-roblox.luau" | grep ' | ' | grep -v '^\(\[[A-Z]*\] \)\?probe-[tk] '
done
