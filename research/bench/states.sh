#!/bin/sh
# Pain 60, state machines: every state machine and behaviour tree library in the collection, by
# hand two ways and Rivet (states.rivet, at -O1), each a file in states/ (states/ts/src/ for the
# roblox-ts ones, compiled by roblox-ts 3.0.0), run by states.luau off Roblox, interpreted (-O2)
# and native (--codegen -O2), and with ROBLOX=1 on Roblox, a Luau execution task per version beside
# "by hand" on the same server. First, what each checker says of the guard's mistakes before it
# runs: Rivet's compiler, TypeScript on states/ts/wrong/, and luau-analyze, both solvers, on
# states/wrong/, each library copied beside the file with its requires written as strings.
#   ROBLOX=1 sh research/bench/states.sh > research/bench/states.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
A=${RIVET_LUAU_ANALYZE:-$(dirname "$(command -v "$L")")/luau-analyze}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/states
mkdir -p "$T"
rm -rf "$T/game" && mkdir -p "$T/game"
cp "$here"/states/*.luau "$T/game/"

# Rivet's program, built as a game is, its functions handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/states.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
fns=$(grep -o '^pub fn [a-z_]*' "$here/states.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return nil$/ { print r; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { make' "$T/game/rivet-program.luau" || { echo "states.sh: Rivet's program did not end in return nil"; exit 1; }

# The roblox-ts versions, and TypeScript on the mistakes.
rm -rf "$T/ts" && cp -r "$here/states/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "states.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done

echo "Luau $(head -1 "$root/tools/luau-version"), TypeScript $("$T/ts/node_modules/.bin/tsc" --version | cut -d' ' -f2), $(date -u +%F)"
echo "== before it runs: what each checker says of the guard's mistakes"
# Rivet: the guard with each mistake made, as a copy compiled.
for m in wrong-move misspelt-case misspelt-move; do
  case "$m" in
    wrong-move) from='        Chase => {}' to='        Chase => guard.watch = .Listen' ;;
    misspelt-case) from='        Patrol => guard.watch = .Listen' to='        Patrol => guard.watch = .Lisen' ;;
    misspelt-move) from='    Patrol -> Listen | Chase' to='    Patrol -> Lisen | Chase' ;;
  esac
  rm -rf "$T/m" && mkdir -p "$T/m"
  awk -v from="$from" -v to="$to" 'BEGIN { done = 0 } $0 == from && !done { print to; done = 1; next } { print }' "$here/states.rivet" > "$T/m/main.rivet"
  cmp -s "$here/states.rivet" "$T/m/main.rivet" && { echo "states.sh: the mistake $m was not made"; exit 1; }
  echo "rivet | $m |"
  (cd "$T/m" && "$rivet" check . 2>&1) | grep -v 'is never called\|^ *help: remove it\|^ *[0-9]* | pub fn\|^ *| *\^*$\|warnings\?$' | sed 's/^/  /' || true
done
# TypeScript: each file in states/ts/wrong/ beside the versions, with the same settings.
for f in "$here"/states/ts/wrong/*.ts; do
  b=$(basename "$f")
  cp "$f" "$T/ts/src/$b"
  printf '{ "extends": "./tsconfig.json", "compilerOptions": { "noEmit": true, "skipLibCheck": true }, "files": ["src/%s"] }\n' "$b" > "$T/ts/one.json"
  out=$(cd "$T/ts" && ./node_modules/.bin/tsc -p one.json 2>&1 | sed "s|^src/$b||") || true
  rm "$T/ts/src/$b"
  echo "typescript | $b | $(printf '%s' "$out" | grep -c 'error TS' || true) errors"
  if [ -n "$out" ]; then printf "%s\n" "$out" | grep 'error TS' | cut -c1-240 | sed 's/^/  /'; fi
done
# luau-analyze: each file in states/wrong/ beside the libraries it requires.
rm -rf "$T/la" && mkdir -p "$T/la"
cp -r "$REPOS/iDemandSky_Canopy/src" "$T/la/Canopy"
mkdir -p "$T/la/zarch"
sed 's/require(script\.\([a-z]*\))/require("@self\/\1")/' "$REPOS/zarchify_zarch/src/init.luau" > "$T/la/zarch/init.luau"
for f in machine types; do
  sed 's/require(script\.Parent\.\([a-z]*\))/require(".\/\1")/' "$REPOS/zarchify_zarch/src/$f.luau" > "$T/la/zarch/$f.luau"
done
for f in "$here"/states/wrong/*.luau; do
  b=$(basename "$f")
  cp "$f" "$T/la/$b"
  for s in new old; do
    said=$(cd "$T/la" && "$A" --solver=$s "$b" 2>&1 | sed "s|^\./||" | awk -v b="$b(" 'index($0, b) == 1 { if (line != "") print line; line = $0; next } line != "" && /^[\t ]/ { sub(/^[\t ]+/, " "); line = line $0; next } { if (line != "") print line; line = "" } END { if (line != "") print line }' | cut -c1-300) || true
    echo "luau-analyze | $b | $s solver | ${said:-says nothing}"
  done
done

# The mounts.
specs="Game=$T/game $(awk '$1 == "states" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")"

python3 "$here/bundle.py" --game=Game "$T/all.luau" "$here/states.luau" $specs
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep ' us$'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per version, each beside \"by hand\" on the same server"
rm -f "$T/probed"
names=$(awk '/^local names = \{/ { on = 1; next } on && /^\}/ { exit } on { gsub(/^\t"|",$/, ""); print }' "$here/states.luau")
echo "$names" | while IFS= read -r name; do
  [ "$name" = "by hand" ] && continue
  python3 "$here/bundle.py" --roblox --instances --small --game=Game --only="by hand,$name" "$T/roblox.luau" "$here/states.luau" $specs
  size=$(wc -c < "$T/roblox.luau")
  [ "$size" -le 1048576 ] || { echo "states | $name | $size bytes, past Roblox's 1 MB"; continue; }
  for wait in 30 60 120 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
    printf "%s\n" "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || break
    sleep "$wait"
  done
  [ -f "$T/probed" ] || { printf "%s\n" "$out" | grep '^probe | all' || true; touch "$T/probed"; }
  printf "%s\n" "$out" | grep ' | ' | grep -v '^[a-z ,]* | by hand |' | grep -v '^probe | all' || echo "states | $name | the task stopped: $(printf "%s\n" "$out" | tail -1)"
  printf "%s\n" "$out" | grep '^time | by hand |' | sed "s/| by hand |/| by hand, beside $name |/"
done
