#!/bin/sh
# Pain 8, errors as values: runs research/bench/results.luau off Roblox, interpreted (-O2) and
# native (--codegen -O2), and with ROBLOX=1 on Roblox too. Before it, what each checker says of a
# failure nobody looks at: Rivet's compiler on results.rivet with a bare `buy(5, 9)` added;
# luau-analyze, both solvers, on checks-luau/results/; TypeScript on checks-ts/results.
#   ROBLOX=1 sh research/bench/results.sh > research/bench/results.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
A=${RIVET_LUAU_ANALYZE:-$(dirname "$L")/luau-analyze}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/results
mkdir -p "$T"
specs=$(awk '$1 == "results" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"

echo "== Rivet's compiler, on results.rivet with a failure nobody looks at"
{ cat "$here/results.rivet"; echo; echo "buy(5, 9)"; } > "$T/dropped.rivet"
echo "rivet | dropped |"
(cd "$T" && "$rivet" luau dropped.rivet 2>&1 >/dev/null) | sed 's/^/  /' || true

echo "== luau-analyze, on checks-luau/results/"
for f in "$here"/checks-luau/results/*.luau; do
  b=$(basename "$f")
  for s in new old; do
    said=$(cd "$(dirname "$f")" && "$A" --solver=$s "$b" 2>&1 | sed "s|^\./||") || true
    echo "luau-analyze | $b | $s solver | ${said:-says nothing}"
  done
done

echo "== TypeScript, on checks-ts/results"
sh "$here/checks-ts.sh" results

echo "== interpreted, -O2"
(cd "$root/compiler" && cargo run --release -q -- luau "$here/results.rivet") |
  grep -v '^print(' | sed 's/^return nil$/return { spend = spend, why = why }/' > "$T/rivet-results.luau"
grep -q '^return { spend' "$T/rivet-results.luau" || { echo "results.sh: no spend in the compiled program"; exit 1; }
specs="$specs RivetResults=$T/rivet-results.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/results.luau" $specs
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^buy two'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/results.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
