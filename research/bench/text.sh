#!/bin/sh
# Pain 62, text for players: every library in the collection that writes rich text, numbers,
# plurals or a game's lines in each language, by hand two ways and Rivet (text.rivet, at -O1), each
# a file in text/ (text/ts/src/ for the roblox-ts ones, compiled by roblox-ts 3.0.0), run by
# text.luau off Roblox, interpreted (-O2) and native (--codegen -O2), and with ROBLOX=1 on Roblox, a
# Luau execution task per version beside "by hand" on the same server. First, what each checker
# says of a line's slips before it runs: Rivet's compiler, TypeScript on text/ts/wrong/, and
# luau-analyze, both solvers, on text/wrong/, each library copied beside the file with its
# requires written as strings.
#   ROBLOX=1 sh research/bench/text.sh > research/bench/text.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
A=${RIVET_LUAU_ANALYZE:-$(dirname "$(command -v "$L")")/luau-analyze}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/text
mkdir -p "$T"
rm -rf "$T/game" && mkdir -p "$T/game"
cp "$here"/text/*.luau "$T/game/"

# CLDR's data for English, Spanish and Polish, the languages cldr is asked for, and what they
# inherit: the rest of its 8.9 MB is past what Roblox runs.
rm -rf "$T/cldr-data" && mkdir -p "$T/cldr-data"
for f in root en en_US es es_419 es_MX pl pl_PL; do cp "$REPOS/wo-der_cldr/src/Data/$f.lua" "$T/cldr-data/"; done

# Rivet's program, built as a game is, its functions handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/text.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
fns=$(grep -o '^pub fn [a-z_]*' "$here/text.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return nil$/ { print r; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { rich' "$T/game/rivet-program.luau" || { echo "text.sh: Rivet's program did not end in return nil"; exit 1; }

# The roblox-ts versions, and TypeScript on the slips.
rm -rf "$T/ts" && cp -r "$here/text/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "text.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done

echo "Luau $(head -1 "$root/tools/luau-version"), TypeScript $("$T/ts/node_modules/.bin/tsc" --version | cut -d' ' -f2), $(date -u +%F)"
echo "== before it runs: what each checker says of a line's slips"
# Rivet: the program with each slip made, as a copy compiled.
for m in misspelt-line missing-line left-out-value tag-left-open misspelt-tag missing-form; do
  case "$m" in
    misspelt-line) from='    Line.RareHatch(who: who, odds: odds).text(.English)' to='    Line.RareHach(who: who, odds: odds).text(.English)' ;;
    missing-line) from='    Ready(eggs) => "{count(eggs, "huevo listo", "huevos listos")}"' to='' ;;
    left-out-value) from='    Ready(eggs) => "{count(eggs, "huevo listo", "huevos listos")}"' to='    Ready(eggs) => "huevos listos"' ;;
    tag-left-open) from='    RareHatch(who: string, odds: int) => "<b>{who}</b> hatched <font color={GOLD}>a Phoenix</font>, 1 in {grouped(odds)}"' to='    RareHatch(who: string, odds: int) => "<b>{who} hatched <font color={GOLD}>a Phoenix</font>, 1 in {grouped(odds)}"' ;;
    misspelt-tag) from='    RareHatch(who: string, odds: int) => "<b>{who}</b> hatched <font color={GOLD}>a Phoenix</font>, 1 in {grouped(odds)}"' to='    RareHatch(who: string, odds: int) => "<b>{who}</b> hatched <fnt color={GOLD}>a Phoenix</fnt>, 1 in {grouped(odds)}"' ;;
    missing-form) from='        Few => "{eggs} jajka"' to='' ;;
  esac
  rm -rf "$T/m" && mkdir -p "$T/m"
  awk -v from="$from" -v to="$to" 'BEGIN { done = 0 } $0 == from && !done { if (to != "") print to; done = 1; next } { print }' "$here/text.rivet" > "$T/m/main.rivet"
  cmp -s "$here/text.rivet" "$T/m/main.rivet" && { echo "text.sh: the slip $m was not made"; exit 1; }
  echo "rivet | $m |"
  (cd "$T/m" && "$rivet" check . 2>&1) | grep -v 'is never called\|^ *help: remove it\|^ *[0-9]* | pub fn\|^ *| *\^*$\|warnings\?$' | sed 's/^/  /' || true
done
# TypeScript: each file in text/ts/wrong/ beside the versions, with the same settings.
for f in "$here"/text/ts/wrong/*.ts; do
  b=$(basename "$f")
  cp "$f" "$T/ts/src/$b"
  printf '{ "extends": "./tsconfig.json", "compilerOptions": { "noEmit": true, "skipLibCheck": true }, "files": ["src/%s"] }\n' "$b" > "$T/ts/one.json"
  out=$(cd "$T/ts" && ./node_modules/.bin/tsc -p one.json 2>&1 | sed "s|^src/$b||") || true
  rm "$T/ts/src/$b"
  echo "typescript | $b | $(printf '%s' "$out" | grep -c 'error TS' || true) errors"
  if [ -n "$out" ]; then printf "%s\n" "$out" | grep 'error TS' | cut -c1-240 | sed 's/^/  /'; fi
done
# luau-analyze: each file in text/wrong/ beside the libraries it requires. lexi's Vide is left
# out (`any`): lexi's lines get their types from its own type functions.
rm -rf "$T/la" && mkdir -p "$T/la"
cp -r "$REPOS/DiscontentDino_localize/src" "$T/la/localize"
mkdir -p "$T/la/formati"
sed 's/require(script\.types)/require("@self\/types")/' "$REPOS/raineyraine_formati/src/init.luau" > "$T/la/formati/init.luau"
cp "$REPOS/raineyraine_formati/src/types.luau" "$T/la/formati/"
sed 's/^local vide = require(script\.Parent\.roblox_packages\.vide)$/local vide = nil :: any/' "$REPOS/daimond113_lexi/pkgs/lib/src/init.luau" > "$T/la/lexi.luau"
grep -q '^local vide = nil :: any$' "$T/la/lexi.luau" || { echo "text.sh: lexi's require of Vide was not found"; exit 1; }
for f in "$here"/text/wrong/*.luau; do
  b=$(basename "$f")
  cp "$f" "$T/la/w-$b"
  for s in new old; do
    said=$(cd "$T/la" && "$A" --solver=$s "w-$b" 2>&1 | sed "s|^\./||; s|^w-||" | awk -v b="$b(" 'index($0, b) == 1 { if (line != "") print line; line = $0; next } line != "" && /^[\t ]/ { sub(/^[\t ]+/, " "); line = line $0; next } { if (line != "") print line; line = "" } END { if (line != "") print line }' | cut -c1-300) || true
    echo "luau-analyze | $b | $s solver | ${said:-says nothing}"
  done
done

# The mounts.
specs="Game=$T/game $(awk '$1 == "text" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|") cldr/Data=$T/cldr-data Nevermore/loader=$here/nevermore-loader.luau"

python3 "$here/bundle.py" --game=Game "$T/all.luau" "$here/text.luau" $specs
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep ' us$'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per version, each beside \"by hand\" on the same server"
rm -f "$T/probed"
names=$(awk '/^local names = \{/ { on = 1; next } on && /^\}/ { exit } on { gsub(/^\t"|",$/, ""); print }' "$here/text.luau")
echo "$names" | while IFS= read -r name; do
  [ "$name" = "by hand" ] && continue
  python3 "$here/bundle.py" --roblox --instances --small --game=Game --only="by hand,$name" "$T/roblox.luau" "$here/text.luau" $specs
  size=$(wc -c < "$T/roblox.luau")
  [ "$size" -le 1048576 ] || { echo "text | $name | $size bytes, past Roblox's 1 MB"; continue; }
  for wait in 30 60 120 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
    printf "%s\n" "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || break
    sleep "$wait"
  done
  [ -f "$T/probed" ] || { printf "%s\n" "$out" | grep '^probe | by hand |' || true; touch "$T/probed"; }
  printf "%s\n" "$out" | grep ' | ' | grep -v '^[a-z ,]* | by hand |' || echo "text | $name | the task stopped: $(printf "%s\n" "$out" | tail -1)"
  printf "%s\n" "$out" | grep '^time | by hand |' | sed "s/| by hand |/| by hand, beside $name |/"
done
