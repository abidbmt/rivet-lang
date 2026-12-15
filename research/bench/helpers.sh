#!/bin/sh
# Pain 58, helpers: runs research/bench/helpers.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2); with ROBLOX=1 on Roblox too. Rivet's rows are what helpers.rivet compiles to at
# -O1. The Roblox build keeps only the modules a run off Roblox loads, with no comments or
# indentation (`--small`), in two tasks of some jobs each (`--only`), to fit under Roblox's
# limit of 1 MB a script.
#   ROBLOX=1 sh research/bench/helpers.sh > research/bench/helpers.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/helpers
mkdir -p "$T"
specs=$(awk '$1 == "helpers" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
names="copy_save same_save lerp round_to split trim starts_with ends_with pad_start sort_scores sort_at_least show shuffle pick"
ret="return { $(for n in $names; do printf '%s = %s, ' "$n" "$n"; done)}"
(cd "$root/compiler" && cargo run --release -q -- luau "$here/helpers.rivet") | sed "s/^return nil\$/$ret/" > "$T/rivet-helpers.luau"
grep -q '^return { copy_save' "$T/rivet-helpers.luau" || { echo "helpers.sh: helpers.rivet did not compile as expected"; exit 1; }
specs="$specs RivetHelpers=$T/rivet-helpers.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/helpers.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep -v '^shown'
echo "== a save that holds itself, shown by each version in a Luau process of its own (1 GB, 60 s), interpreted"
(echo '__cycle = "?"'; cat "$T/all.luau") > "$T/cycle.luau"
$L -O2 "$T/cycle.luau" > "$T/cycle-names"
while IFS= read -r name; do
  quoted=$(printf '%s' "$name" | python3 -c 'import json, sys; print(json.dumps(sys.stdin.read()))')
  (echo "__cycle = $quoted"; cat "$T/all.luau") > "$T/cycle.luau"
  out=$( (ulimit -v 1000000; timeout 60 $L -O2 "$T/cycle.luau" 2>/dev/null) | grep '^show |' || true)
  if [ -n "$out" ]; then echo "$out"; else echo "show | $name | a cycle: the process ends, out of memory or time"; fi
done < "$T/cycle-names"
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
for jobs in copy,compare,lerp,round,strings sort,show,shuffle,pick; do
  python3 "$here/bundle.py" --record --only="$jobs" "$T/record.luau" "$here/helpers.luau" $specs
  $L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads"
  python3 "$here/bundle.py" --roblox --small --only="$jobs" --keep="$T/loads" "$T/roblox.luau" "$here/helpers.luau" $specs
  python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
done
