#!/bin/sh
# Pain 4, cases with data: runs research/bench/cases.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2), and with ROBLOX=1 on Roblox too. Before it, what each checker says of the two
# mistakes: Rivet's compiler on cases.rivet with them made; luau-analyze, both solvers, on the
# files in checks-luau/cases/; TypeScript on checks-ts/shapes (checks-ts.sh).
#   ROBLOX=1 sh research/bench/cases.sh > research/bench/cases.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
A=${RIVET_LUAU_ANALYZE:-$(dirname "$L")/luau-analyze}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/cases
mkdir -p "$T"
specs=$(awk '$1 == "cases" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"

echo "== Rivet's compiler, on cases.rivet with each mistake made"
sed 's/^    Empty$/    Empty\n    Tri(b: number, h: number)/' "$here/cases.rivet" > "$T/missing.rivet"
sed 's/^        Circle(r) =>/        Circel(r) =>/' "$here/cases.rivet" > "$T/typo.rivet"
for m in missing typo; do
  echo "rivet | $m |"
  (cd "$T" && "$rivet" luau "$m.rivet" 2>&1 >/dev/null) | sed 's/^/  /' || true
done

echo "== luau-analyze, on checks-luau/cases/"
for f in "$here"/checks-luau/cases/*.luau; do
  rm -rf "$T/la" && mkdir -p "$T/la"
  cp "$f" "$T/la/"
  cp "$REPOS/howmanysmall_enumerator/src/init.lua" "$T/la/enumerator.luau"
  cp "$REPOS/Sleitnick_RbxUtil/modules/enum-list/init.luau" "$T/la/enumlist.luau"
  b=$(basename "$f")
  for s in new old; do
    said=$(cd "$T/la" && "$A" --solver=$s "$b" 2>&1 | sed "s|^\./||" | awk -v b="$b(" 'index($0, b) == 1 { on = 1; print; next } on && /^\t/ { print; next } { on = 0 }') || true
    echo "luau-analyze | $b | $s solver | ${said:-says nothing}"
  done
done

echo "== TypeScript, on checks-ts/shapes"
sh "$here/checks-ts.sh" shapes

echo "== interpreted, -O2"
(cd "$root/compiler" && cargo run --release -q -- luau "$here/cases.rivet") |
  grep -v '^print(shapes' | sed 's/^return nil$/return shapes/' > "$T/rivet-shapes.luau"
grep -q '^return shapes$' "$T/rivet-shapes.luau" || { echo "cases.sh: no shapes in the compiled program"; exit 1; }
specs="$specs RivetShapes=$T/rivet-shapes.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/cases.luau" $specs
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^make and match'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/cases.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
