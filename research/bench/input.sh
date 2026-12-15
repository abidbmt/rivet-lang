#!/bin/sh
# Pain 41, input on every device: each input library's version of game 19's controls
# (research/bench/input/), and Rivet's (input.rivet), run by research/bench/input.luau off Roblox,
# interpreted (-O2), one library a run, beside "nothing", the bench's floor. Then what each checker
# says of two mistakes in each version (input-checks.py): a misspelt action where its handler is
# connected, and an action left without its gamepad key. With ROBLOX=1 also: input-enums.luau on
# Roblox against the stand-in's copy of Roblox's enums and new input actions, each library on
# Roblox, one Luau execution task a library, and input-ias.luau, what Roblox's own input actions do
# and cost there. The roblox-ts versions (input/ts/) are compiled by roblox-ts 3.0.0 and run as it
# writes them; Rivet's is input.rivet as the compiler writes it at -O1, its server part and its
# client part each handing the bench what it reads. Each library runs RUNS times off Roblox (5),
# and ROBLOX_RUNS times on it (10), the libraries in turn; a time is the median of its runs, and a probe that differs
# between runs prints each answer (input-merge.py). Roblox's servers come in two speeds, about two
# times apart, judged by a fixed loop each run times first: on Roblox the medians are taken on one
# speed for every library, the faster when every library has 3 runs there, or else the slower.
# input-runs.out keeps every run on Roblox as it printed.
#   sh research/bench/fetch-npm.sh                    # once: the npm packages it mounts
#   sh research/bench/fetch-tools.sh                  # once: luau-lsp, its Roblox types, and Rojo
#   ROBLOX=1 sh research/bench/input.sh > research/bench/input.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/input
mkdir -p "$T"
rm -rf "$T/game" && mkdir -p "$T/game"
specs=$(awk '$1 == "input" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
NEVERMORE="baseobject brio cancellabledelay canceltoken ducktype enumutils inputkeymaputils inputmode instanceutils maid observablecollection promise rx servicebag signal statestack string symbol table throttle valuebaseutils valueobject"
RUNS=${RUNS:-5}
ROBLOX_RUNS=${ROBLOX_RUNS:-10}
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)

# Rivet's version: the server part, then the client part, each ending in what the bench reads.
"$rivet" luau "$here/input.rivet" > "$T/rivet.luau"
awk '/^return nil$/ { print "return { swung = swung, jarred = jarred }"; exit } { print }' "$T/rivet.luau" > "$T/game/rivet-server.luau"
awk '/^-- ---- each player.s client ----$/ { on = 1; next } on && /^return nil$/ { print "return { shown = shown }"; exit } on { print }' "$T/rivet.luau" > "$T/game/rivet-client.luau"
grep -q '^return { swung' "$T/game/rivet-server.luau" && grep -q '^return { shown' "$T/game/rivet-client.luau" ||
  { echo "input.sh: Rivet's parts did not end in return nil"; exit 1; }
cp "$here"/input/*.luau "$T/game/"

# The roblox-ts versions, compiled.
rm -rf "$T/ts" && cp -r "$here/input/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "input.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done

printf '%s\n' nothing "by hand, UserInputService" "by hand, ContextActionService" "by hand, input actions" Inputter spark \
  OmrezKeyBind axis "RbxUtil Input" "Praxis Input" InputContextHandler combo "Nevermore input key maps" mechanism GameJoy clack input-actions \
  "Rivet input struct" > "$T/libs"
# combo's actions are its own file, which a game edits: the game's copy is mounted over it.
specs="$specs Game=$T/game Combo/Actions=$T/game/combo-actions.luau"
# Nevermore's input key maps with what they require, each package's src as it is; its packages
# find each other through a loader beside every folder of modules: a stand-in for it.
for p in $NEVERMORE; do
  specs="$specs Nevermore/$p=$REPOS/Quenty_NevermoreEngine/src/$p/src"
  for d in $(cd "$REPOS/Quenty_NevermoreEngine/src/$p/src" && find . -name '*.lua' -o -name '*.luau' | xargs -n1 dirname | sort -u); do
    specs="$specs Nevermore/$p/${d#./}/loader=$here/nevermore-loader.luau"
  done
done
specs=$(echo "$specs" | sed 's|/\./loader=|/loader=|g; s|/\.=|=|g')
python3 "$here/bundle.py" "$T/all.luau" "$here/input.luau" $specs
python3 "$here/bundle.py" --record "$T/record.luau" "$here/input.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== off Roblox, interpreted, -O2, the median of $RUNS runs"
rm -rf "$T/runs" && mkdir -p "$T/runs"
for run in $(seq "$RUNS"); do
  n=0
  while read -r name; do
    n=$((n + 1))
    $L -O2 "$T/all.luau" -a "$name" >> "$T/runs/off-$n"
  done < "$T/libs"
done
n=0
while read -r name; do
  n=$((n + 1))
  python3 "$here/input-merge.py" off "$T/runs/off-$n"
done < "$T/libs"
# mechanism 1.1.2 asks for @rbxts/destroyable ^1.0.2; the bench mounts 1.0.9, the last before
# 1.0.10 (2026-05-23) changed how it exports its class. As npm installs it today:
python3 "$here/bundle.py" "$T/today.luau" "$here/input.luau" $(echo "$specs" | sed 's|destroyable@1.0.9|destroyable|')
out=$($L -O2 "$T/today.luau" -a mechanism 2>&1 | grep -m1 -E 'error|attempt' | sed 's|^.*all\.luau:[0-9]*: ||; s|^.*today\.luau:[0-9]*: ||') || true
echo "probe | mechanism | with @rbxts/destroyable $(awk '$1 == "@rbxts/destroyable" { print $2 }' "$here/npm.lock"), as npm installs it today | ${out:-runs}"
echo "== the checkers, on two mistakes in each version"
NEVERMORE="$NEVERMORE" python3 "$here/input-checks.py" "$T" "$rivet"
echo "== the stand-in's enums and new input actions, off Roblox"
python3 "$here/bundle.py" "$T/enums.luau" "$here/input-enums.luau"
$L -O2 "$T/enums.luau" > "$T/enums.off"
[ -n "$ROBLOX" ] || exit 0
echo "== the stand-in's enums and new input actions, against Roblox's"
out=$(python3 "$root/tools/roblox-run.py" "$here/input-enums.luau" 2>&1) || { echo "input | enums | failed on Roblox"; exit 1; }
echo "$out" | grep ' | ' > "$T/enums.roblox"
if diff "$T/enums.off" "$T/enums.roblox" > "$T/enums.diff"; then
  echo "input | the stand-in's enums and new input actions | the same as Roblox's, $(wc -l < "$T/enums.roblox") lines"
else
  echo "input | the stand-in's enums and new input actions | differ from Roblox's:"; cat "$T/enums.diff"
fi
echo "== on Roblox, a Luau execution task per library and run, the median of its runs on one server speed"
n=0
while read -r name; do
  n=$((n + 1))
  $L -O2 "$T/record.luau" -a "$name" | { grep '^bundle-load' || true; } > "$T/loads"
  # Nevermore's loader finds its modules by name as it runs: they are kept whole.
  keep=""
  [ "$name" = "Nevermore input key maps" ] && keep=$(for s in $specs; do case "$s" in Nevermore/*) echo "--keep-mount=${s%%=*}" ;; esac; done)
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" --only="$name" $keep "$T/one-$n.luau" "$here/input.luau" $specs
  size=$(wc -c < "$T/one-$n.luau")
  [ "$size" -le 1048576 ] || echo "input | $name | too large for Roblox: $size bytes" > "$T/runs/on-$n"
done < "$T/libs"
for run in $(seq "$ROBLOX_RUNS"); do
  n=0
  while read -r name; do
    n=$((n + 1))
    [ -e "$T/runs/on-$n" ] && grep -q 'too large' "$T/runs/on-$n" && continue
    # Open Cloud answers 429 when tasks come too fast: wait and send again, four times at most
    for wait in 30 60 120 240 0; do
      out=$(python3 "$root/tools/roblox-run.py" "$T/one-$n.luau" 2>&1) && break
      echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { out="input | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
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
# Each run as it printed, for the record.
for f in "$T"/runs/on-*; do cat "$f"; done > "$here/input-runs.out"
for wait in 30 60 120 240 0; do
  out=$(python3 "$root/tools/roblox-run.py" "$here/input-ias.luau" 2>&1) && break
  echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "input | Roblox's input actions | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
  sleep "$wait"
done
echo "$out" | grep ' | ' || true
