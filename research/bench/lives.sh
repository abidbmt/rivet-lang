#!/bin/sh
# Pain 45, what belongs to one life: runs research/bench/lives.luau with every library in it, off
# Roblox interpreted (-O2) and native (--codegen -O2), where a character can die, and with ROBLOX=1
# on Roblox, a Luau execution task per version, built with --small to fit the 1,048,576 bytes a
# task may be; there a character is a real Model, and no Humanoid dies. Rivet's version is
# lives.rivet, built at -O1 as a game is. Each library's `game:GetService` calls go to the bench's
# Players and RunService (bundle.py --game), and `game` stays Roblox's own.
#   ROBLOX=1 sh research/bench/lives.sh > research/bench/lives.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/lives
mkdir -p "$T"
rm -rf "$T/game" && mkdir -p "$T/game"

# Rivet's program, built as a game is, its function handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/lives.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
awk '/^return nil$/ { print "return { track = track }"; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { track' "$T/game/rivet-program.luau" || { echo "lives.sh: Rivet's program did not end in return nil"; exit 1; }

# The mounts. Nevermore's RxCharacterUtils and HumanoidTracker with what they require, each
# package's src as it is, found through the loader's stand-in (as in camera.sh); player-mock asks
# for @quentystudios/t.
specs="Game=$T/game $(awk '$1 == "lives" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")"
game="Game,Observers,RobloxObservers,Hooks/_Index/robloxiandemo_player/player,node_modules/@rbxts/services"
nevermore="Nevermore/t=$REPOS/npm/quentystudios-t/package/lib"
for p in baseobject bindable-utils brio cancellabledelay canceltoken characterutils ducktype enumutils humanoidtracker instance-path instanceutils maid player-mock promise rx signal symbol table throttle tuple valuebaseutils valueobject; do
  nevermore="$nevermore Nevermore/$p=$REPOS/Quenty_NevermoreEngine/src/$p/src"
  game="$game,Nevermore/$p"
  for d in $(cd "$REPOS/Quenty_NevermoreEngine/src/$p/src" && find . \( -name '*.lua' -o -name '*.luau' \) ! -name '*.spec.lua' ! -name '*.story.lua' | xargs -n1 dirname | sort -u); do
    nevermore="$nevermore Nevermore/$p/${d#./}/loader=$here/nevermore-loader.luau"
  done
done
nevermore=$(echo "$nevermore" | sed 's|/\./loader=|/loader=|g; s|/\.=|=|g')

python3 "$here/bundle.py" --game="$game" "$T/all.luau" "$here/lives.luau" $specs $nevermore
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== interpreted, -O2"
$L -O2 "$T/all.luau"
echo "== native, --codegen -O2"
$L --codegen -O2 "$T/all.luau" | grep ' us$'
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per version, each beside \"nothing\" on the same server"
rm -f "$T/probed"
names=$(grep -o '^add("[^"]*"' "$here/lives.luau" | sed 's/^add("//; s/"$//')
echo "$names" | while IFS= read -r name; do
  [ "$name" = "nothing" ] && continue
  case "$name" in
    Nevermore*) these="$specs $nevermore" ;;
    *) these=$specs ;;
  esac
  python3 "$here/bundle.py" --roblox --instances --small --game="$game" --only="nothing,$name" "$T/roblox.luau" "$here/lives.luau" $these
  size=$(wc -c < "$T/roblox.luau")
  [ "$size" -le 1048576 ] || { echo "lives | $name | $size bytes, past Roblox's 1 MB"; continue; }
  for wait in 30 60 120 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || break
    sleep "$wait"
  done
  [ -f "$T/probed" ] || { echo "$out" | grep '^probe' || true; touch "$T/probed"; }
  echo "$out" | grep ' | ' | grep -v '^[a-z ,]* | nothing |' | grep -v '^probe' || echo "lives | $name | the task stopped: $(echo "$out" | tail -1)"
  echo "$out" | grep '| nothing |' | sed "s/| nothing |/| nothing, beside $name |/"
done
