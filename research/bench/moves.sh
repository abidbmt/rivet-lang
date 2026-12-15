#!/bin/sh
# Pain 48, animations, sounds and tweens: each library's version of its job (research/bench/moves/),
# beside Roblox's own way by hand and Rivet's asset struct (moves.rivet, as the compiler writes it
# at -O1), run by research/bench/moves.luau on Roblox, one Luau execution task a version and run.
# Each version runs RUNS times (10), the versions in turn; a time is the median of its runs on one
# server speed (input-merge.py). moves-runs.out keeps every run.
#   ROBLOX=1 sh research/bench/moves.sh > research/bench/moves.out
#   ONLY="Echo,reel" RUNS=1 sh research/bench/moves.sh   # those versions alone, once
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/moves
RUNS=${RUNS:-10}
rivet="$root/compiler/target/release/rivet"
mkdir -p "$T"
rm -rf "$T/game" "$T/runs" && mkdir -p "$T/game" "$T/runs"
cp "$here"/moves/*.luau "$T/game/"
sed 1d "$here/moves.luau" > "$T/moves-server.luau"

# Rivet's version: the program's functions, returned where the program returns nil.
"$rivet" luau "$here/moves.rivet" 2> /dev/null > "$T/rivet-whole.luau"
awk '/^return nil$/ { print "return { swing = swing, swish = swish, lift = lift }"; exit } { print }' "$T/rivet-whole.luau" > "$T/game/rivet.luau"
grep -q '^return { swing' "$T/game/rivet.luau" || { echo "moves.sh: Rivet's program did not end in return nil"; exit 1; }

# Nevermore's packages, each package's src as it is, found through the loader's stand-in (as in
# camera.sh): what AnimationUtils, SoundUtils and Spring require, each with what it requires.
nevermore() {
  specs="Game=$T/game"
  for p in "$@"; do
    specs="$specs Nevermore/$p=$REPOS/Quenty_NevermoreEngine/src/$p/src"
    for d in $(cd "$REPOS/Quenty_NevermoreEngine/src/$p/src" && find . \( -name '*.lua' -o -name '*.luau' \) ! -name '*.spec.lua' ! -name '*.story.lua' | xargs -n1 dirname | sort -u); do
      specs="$specs Nevermore/$p/${d#./}/loader=$here/nevermore-loader.luau"
    done
  done
  echo "$specs" | sed 's|/\./loader=|/loader=|g; s|/\.=|=|g'
}
NEVERMORE_ANIMATIONS="animations baseobject brio cancellabledelay canceltoken ducktype enumutils humanoidanimatorutils instanceutils maid math promise promisemaid rbxasset rx rxsignal signal symbol table throttle typeutils valuebaseutils valueobject"
NEVERMORE_SOUNDS="maid math promise promisemaid rbxasset signal sounds"
NEVERMORE_SPRING="ducktype spring"

printf '%s\n' "by hand" "by hand, loaded each swing" "Rivet asset struct" "SimpleAnimate" "Animations" "Nevermore AnimationUtils" \
  "one Sound, by hand" "a copy each swing, by hand" "Rivet asset struct, a sound" "Nevermore SoundUtils" "Echo" \
  "Roblox's Animator" "crunchyroll" "reel" \
  "TweenService" "FunctionTween" "MethodTween" "BoatTween" "spr" "Nevermore Spring" > "$T/libs"
# ONLY="a,b" runs those versions alone, to try them.
if [ -n "$ONLY" ]; then echo "$ONLY" | tr ',' '\n' > "$T/libs"; fi

echo "== on Roblox, a Luau execution task per version and run, the median of its runs on one server speed"
n=0
while read -r name; do
  n=$((n + 1))
  case "$name" in
    "SimpleAnimate") these="Game=$T/game SimpleAnimate=$REPOS/athar-adv_SimpleAnimate/src/SimpleAnimate" ;;
    "Animations") these="Game=$T/game Animations=$REPOS/wrello_Animations/src/ReplicatedStorage/Animations AnimationsDeps=$here/moves/animations-deps" ;;
    "Nevermore AnimationUtils") these=$(nevermore $NEVERMORE_ANIMATIONS) ;;
    "Nevermore SoundUtils") these=$(nevermore $NEVERMORE_SOUNDS) ;;
    "Nevermore Spring") these=$(nevermore $NEVERMORE_SPRING) ;;
    "Echo") these="Game=$T/game Echo=$REPOS/Whiteoak-Studios_Echo/src Cellar=$REPOS/wally/cellar/src Promise=$REPOS/evaera_roblox-lua-promise/lib" ;;
    "crunchyroll") these="Game=$T/game crunchyroll=$REPOS/ffrostfall_crunchyroll/src" ;;
    "reel") these="Game=$T/game reel=$REPOS/unityjaeger_reel/src" ;;
    "FunctionTween") these="Game=$T/game FunctionTween=$REPOS/bdidk235_FunctionTween/src Signal=$REPOS/Sleitnick_RbxUtil/modules/signal" ;;
    "MethodTween") these="Game=$T/game MethodTween=$REPOS/PysephWasntAvailable_MethodTween/src Signal=$REPOS/PysephWasntAvailable_MethodTween/Packages/_Index/stravant_goodsignal@0.2.1/goodsignal/src" ;;
    "BoatTween") these="Game=$T/game BoatTween=$REPOS/ReturnedTrue_BoatTween-ts/src" ;;
    "spr") these="Game=$T/game spr=$REPOS/npm/spr/package/spr.lua" ;;
    *) these="Game=$T/game" ;;
  esac
  # The swing and the walk on Roblox's own game, with no stand-in (moves.luau says why).
  case "$name" in
    "TweenService"|"FunctionTween"|"MethodTween"|"BoatTween"|"spr"|"Nevermore Spring"|"Echo"|*Sound*|"a copy each swing, by hand"|"Rivet asset struct, a sound") bench="$here/moves.luau" ;;
    *) bench="$T/moves-server.luau" ;;
  esac
  python3 "$here/bundle.py" --roblox --instances --small --only="$name" "$T/one-$n.luau" "$bench" $these
  size=$(wc -c < "$T/one-$n.luau")
  [ "$size" -le 1048576 ] || echo "moves | $name | too large for Roblox: $size bytes" > "$T/runs/on-$n"
done < "$T/libs"
for run in $(seq "$RUNS"); do
  n=0
  while read -r name; do
    n=$((n + 1))
    for wait in 30 60 120 240 0; do
      out=$(python3 "$root/tools/roblox-run.py" "$T/one-$n.luau" 2>&1) && break
      echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { out="moves | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
      sleep "$wait"
    done
    echo "$out" | { grep ' | ' || true; } >> "$T/runs/on-$n"
  done < "$T/libs"
done
n=0
while read -r name; do
  n=$((n + 1))
  python3 "$here/input-merge.py" on "$T/runs/on-$n" "$T/runs"
done < "$T/libs"
for f in "$T"/runs/on-*; do cat "$f"; done > "$here/moves-runs.out"
