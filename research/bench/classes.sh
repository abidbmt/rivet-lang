#!/bin/sh
# Pain 5, classes: runs research/bench/classes.luau off Roblox, interpreted (-O2) and native
# (--codegen -O2), and with ROBLOX=1 on Roblox too. Before it, what each checker says of the two
# mistakes: Rivet's compiler on classes.rivet with them made; luau-analyze, both solvers, on the
# files in checks-luau/classes/, each library copied beside them.
#   ROBLOX=1 sh research/bench/classes.sh > research/bench/classes.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
A=${RIVET_LUAU_ANALYZE:-$(dirname "$L")/luau-analyze}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/classes
mkdir -p "$T"
specs=$(awk '$1 == "classes" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"

echo "== Rivet's compiler, on classes.rivet with each mistake made"
for m in dot typo; do
  case $m in
    dot) line="    Gun.fire()" ;;
    typo) line="    g.ammmo = 5" ;;
  esac
  { cat "$here/classes.rivet"; printf '\nfn mistake() {\n    let g = Gun(ammo: 10)\n%s\n}\n' "$line"; } > "$T/$m.rivet"
  echo "rivet | $m |"
  (cd "$T" && "$rivet" luau "$m.rivet" 2>&1 >/dev/null) | sed 's/^/  /' || true
done

echo "== luau-analyze, on checks-luau/classes/"
for f in "$here"/checks-luau/classes/*.luau; do
  rm -rf "$T/la" && mkdir -p "$T/la"
  cp "$f" "$T/la/"
  cp -r "$REPOS/TenebrisNoctua_ClassPP/src" "$T/la/ClassPP"
  sed 's/require(script\.Types)/require(".\/Types")/' "$REPOS/Podushka-Hrenov_ClasseV2/src/Classe.luau" > "$T/la/Classe.luau"
  cp "$REPOS/Podushka-Hrenov_ClasseV2/src/Types.luau" "$T/la/Types.luau"
  cp "$REPOS/luau-ecs_petra/src/init.luau" "$T/la/petra.luau"
  b=$(basename "$f")
  for s in new old; do
    said=$(cd "$T/la" && "$A" --solver=$s "$b" 2>&1 | sed "s|^\./||" | awk -v b="$b(" 'index($0, b) == 1 { on = 1; print; next } on && /^\t/ { print; next } { on = 0 }') || true
    echo "luau-analyze | $b | $s solver | ${said:-says nothing}"
  done
done

echo "== interpreted, -O2"
(cd "$root/compiler" && cargo run --release -q -- luau "$here/classes.rivet") |
  grep -v '^print(job' | sed 's/^return nil$/return { job = job }/' > "$T/rivet-classes.luau"
grep -q '^return { job' "$T/rivet-classes.luau" || { echo "classes.sh: no job in the compiled program"; exit 1; }
specs="$specs RivetClasses=$T/rivet-classes.luau"
python3 "$here/bundle.py" "$T/all.luau" "$here/classes.luau" $specs
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep '^a gun'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task"
python3 "$here/bundle.py" --roblox "$T/roblox.luau" "$here/classes.luau" $specs
python3 "$root/tools/roblox-run.py" "$T/roblox.luau" | grep ' | '
