#!/bin/sh
# Pain 6, tables: runs research/bench/tables.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2); with ROBLOX=1 on Roblox too. Rivet's rows are what tables.rivet compiles to at
# -O1. The Roblox build keeps only the modules a run off Roblox loads, with no comments or
# indentation (`--small`), to fit under Roblox's limit of 1 MB a script.
#   ROBLOX=1 sh research/bench/tables.sh > research/bench/tables.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/tables
mkdir -p "$T"
specs=$(awk '$1 == "tables" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
(cd "$root/compiler" && cargo run --release -q -- luau "$here/tables.rivet") |
  sed 's/^return nil$/return { top_sum = top_sum, first_over = first_over, reversed = reversed, queue_run = queue_run, heap_run = heap_run, set_run = set_run, state_run = state_run }/' > "$T/rivet-tables.luau"
grep -q '^return { top_sum' "$T/rivet-tables.luau" || { echo "tables.sh: tables.rivet did not compile as expected"; exit 1; }
specs="$specs RivetTables=$T/rivet-tables.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/tables.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep -v '^holes'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --record "$T/record.luau" "$here/tables.luau" $specs
$L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads"
python3 "$here/bundle.py" --roblox --small --keep="$T/loads" "$T/roblox.luau" "$here/tables.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
