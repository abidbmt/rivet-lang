#!/bin/sh
# Pain 66, ids, units and amounts: every library in the collection that keeps a duration, a length,
# an angle or an id apart from a bare number, by hand and Rivet (ids.rivet, at -O1), each a file in
# ids/ (ids/ts/src/ for the roblox-ts ones, compiled by roblox-ts 3.0.0), run by ids.luau off
# Roblox, interpreted (-O2) and native (--codegen -O2), and with ROBLOX=1 on Roblox, one Luau
# execution task for all. First, what each checker says of the same slips before they run: Rivet's
# compiler, TypeScript on ids/ts/wrong/, luau-analyze, both solvers, on ids/wrong/, and Alloy
# (alloy flux, which hands its Luau to luau-lsp) on ids/alloy/, when fetch-tools.sh built them.
#   ROBLOX=1 sh research/bench/ids.sh > research/bench/ids.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
A=${RIVET_LUAU_ANALYZE:-$(dirname "$(command -v "$L")")/luau-analyze}
REPOS=${REPOS:-/tmp/rc/repos}
TOOLS=${TOOLS:-/tmp/rc/tools}
BUILD=${BUILD:-/tmp/rc/build}
T=${TMPDIR:-/tmp}/rivet-bench/ids
mkdir -p "$T"
rm -rf "$T/game" && mkdir -p "$T/game"
cp "$here"/ids/*.luau "$T/game/"

# Rivet's program, built as a game is, its functions handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/ids.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
fns=$(grep -o '^pub fn [a-z_]*' "$here/ids.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return nil$/ { print r; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { make_time' "$T/game/rivet-program.luau" || { echo "ids.sh: Rivet's program did not end in return nil"; exit 1; }

# The roblox-ts versions, and TypeScript on the slips.
rm -rf "$T/ts" && cp -r "$here/ids/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "ids.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done

echo "Luau $(head -1 "$root/tools/luau-version"), TypeScript $("$T/ts/node_modules/.bin/tsc" --version | cut -d' ' -f2), $(date -u +%F)"
echo "== before it runs: what each checker says of the slips"
# Rivet: the program with each slip added, as a copy compiled.
for m in ms-for-seconds place-for-user place-for-roblox-user coins-and-gems coins-and-coins degrees-for-radians ms-kind-to-wait place-for-badge; do
  case "$m" in
    ms-for-seconds) slip='pub fn late(start: Seconds) -> Seconds {
    let delay_ms = 250
    start + delay_ms
}' ;;
    place-for-user) slip='fn ban(id: UserId) -> UserId {
    id
}

pub fn slip() -> UserId {
    ban(game.PlaceId)
}' ;;
    place-for-roblox-user) slip='pub fn owner() -> Player? {
    Players.GetPlayerByUserId(game.PlaceId)
}' ;;
    coins-and-gems) slip='type Coins: int
type Gems: int

pub fn spend(coins: Coins, gems: Gems) -> Coins {
    coins + gems
}' ;;
    coins-and-coins) slip='type Coins: int

pub fn earn(coins: Coins, more: Coins) -> Coins {
    coins + more
}' ;;
    degrees-for-radians) slip='pub fn spin(part: Part, turn: Degrees) {
    part.CFrame *= CFrame.Angles(0, turn, 0)
    part.CFrame *= CFrame.Angles(0, 90, 0)
}' ;;
    ms-kind-to-wait) slip='type Ms: number

pub fn pause(delay: Ms) {
    await task.wait(delay)
}' ;;
    place-for-badge) slip='pub fn has_badge(player: Player) -> bool {
    await BadgeService.UserHasBadgeAsync(player.User, game.PlaceId)
}' ;;
  esac
  rm -rf "$T/m" && mkdir -p "$T/m"
  { cat "$here/ids.rivet"; echo; printf '%s\n' "$slip"; } > "$T/m/main.rivet"
  said=$( (cd "$T/m" && "$rivet" check . 2>&1) | grep -v 'is never called\|^ *help: remove it\|^ *[0-9]* | pub fn\|^ *| *\^*$\|warnings\?$' | grep -v '^ *$' || true)
  echo "rivet | $m | ${said:-says nothing}" | head -1
  printf '%s\n' "$said" | sed -n '2,$p' | grep -v '^ *[0-9]* |' | sed 's/^/  /' || true
done
# TypeScript: each file in ids/ts/wrong/ beside the versions, with the same settings.
for f in "$here"/ids/ts/wrong/*.ts; do
  b=$(basename "$f")
  cp "$f" "$T/ts/src/w-$b"
  printf '{ "extends": "./tsconfig.json", "compilerOptions": { "noEmit": true, "skipLibCheck": true }, "files": ["src/w-%s"] }\n' "$b" > "$T/ts/one.json"
  out=$(cd "$T/ts" && ./node_modules/.bin/tsc -p one.json 2>&1 | sed "s|^src/w-$b||") || true
  rm "$T/ts/src/w-$b"
  echo "typescript | $b | $(printf '%s' "$out" | grep -c 'error TS' || true) errors"
  if [ -n "$out" ]; then printf "%s\n" "$out" | grep 'error TS' | cut -c1-240 | sed 's/^/  /'; fi
done
# luau-analyze: each file in ids/wrong/, beside Lute's definitions of its time library.
rm -rf "$T/la" && mkdir -p "$T/la"
cp "$REPOS/luau-lang_lute/definitions/time.luau" "$T/la/lute-time.luau"
for f in "$here"/ids/wrong/*.luau; do
  b=$(basename "$f")
  cp "$f" "$T/la/$b"
  for s in new old; do
    said=$(cd "$T/la" && "$A" --solver=$s "$b" 2>&1 | sed "s|^\./||" | awk -v b="$b(" 'index($0, b) == 1 { if (line != "") print line; line = $0; next } line != "" && /^[\t ]/ { sub(/^[\t ]+/, " "); line = line $0; next } { if (line != "") print line; line = "" } END { if (line != "") print line }' | cut -c1-240) || true
    echo "luau-analyze | $b | $s solver | $(printf '%s' "$said" | grep -c . || true) errors"
    if [ -n "$said" ]; then printf "%s\n" "$said" | sed "s|^$b||; s/^/  /"; fi
  done
done
# Alloy: its newtypes, `struct UserId(number)`, on the same slips, checked by luau-lsp.
alloy="$BUILD/alloy/release/alloy"
if [ -x "$alloy" ] && [ -x "$TOOLS/luau-lsp/luau-lsp" ]; then
  rm -rf "$T/alloy" && cp -r "$here/ids/alloy" "$T/alloy"
  said=$(cd "$T/alloy" && PATH="$TOOLS/luau-lsp:$PATH" unshare -n "$alloy" flux src/slips.aly 2>&1 | grep 'error' | sed "s|^$T/alloy/||" | cut -c1-240) || true
  echo "alloy | slips.aly | $(printf '%s\n' "$said" | grep -c 'error(' || true) errors"
  printf "%s\n" "$said" | grep 'error(' | sed 's/^src\/slips.aly/  /' || true
else
  echo "alloy | slips.aly | not built: sh research/bench/fetch-tools.sh"
fi

# rodeo's Lute time module, laid out as rodeo lays out an adapter for a run: beside the bridge
# it requires as `@rodeo-bridge`, named by a .luaurc (rodeo-cli's process_source/adapters.rs).
rm -rf "$T/rodeo" && mkdir -p "$T/rodeo/lute" "$T/rodeo/rodeo-bridge"
cp "$REPOS/revvy02_rodeo/rodeo-adapters/lute/lute/time.luau" "$T/rodeo/lute/"
for f in init connection codec; do cp "$REPOS/revvy02_rodeo/rodeo-adapters/_bridge/$f.luau" "$T/rodeo/rodeo-bridge/"; done
printf '{ "aliases": { "rodeo-bridge": "./rodeo-bridge" } }\n' > "$T/rodeo/.luaurc"

# The mounts.
specs="Game=$T/game $(awk '$1 == "ids" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|") Nevermore/loader=$here/nevermore-loader.luau RodeoTime=$T/rodeo/lute/time.luau RodeoBridge=$T/rodeo/rodeo-bridge"

python3 "$here/bundle.py" --game=Game "$T/all.luau" "$here/ids.luau" $specs
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep ' us$'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, one Luau execution task"
python3 "$here/bundle.py" --roblox --instances --small --game=Game "$T/roblox.luau" "$here/ids.luau" $specs
size=$(wc -c < "$T/roblox.luau")
[ "$size" -le 1048576 ] || { echo "ids | all | $size bytes, past Roblox's 1 MB"; exit 1; }
for wait in 30 60 120 0; do
  out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
  printf "%s\n" "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || break
  sleep "$wait"
done
printf "%s\n" "$out" | grep ' | ' || echo "ids | all | the task stopped: $(printf "%s\n" "$out" | tail -1)"
