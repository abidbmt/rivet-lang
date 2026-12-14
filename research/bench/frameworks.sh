#!/bin/sh
# Runs research/bench/frameworks.luau off Roblox; with ROBLOX=1 also on Roblox, one Luau execution
# task per framework. The modules every framework starts are written here: one file per module,
# holding `return __module(script)`, in a folder per trace. Rivet's own runs are the same traces as
# Rivet programs, compiled and run, beside them.
#   ROBLOX=1 sh research/bench/frameworks.sh > research/bench/frameworks.out
#   ONLY="Knit,Leaf" sh research/bench/frameworks.sh        # only these, beside by hand and Rivet
# Roblox runs a script of at most 1,048,576 bytes, so each task there holds one framework, with only
# the modules a run off Roblox saw it load, and no comments.
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/frameworks
rm -rf "$T" && mkdir -p "$T/traces"
for name in AlphaService BravoService CharlieService; do
  for trace in order fail; do mkdir -p "$T/traces/$trace"; echo 'return __module(script)' > "$T/traces/$trace/$name.luau"; done
done
for name in AlphaService BravoService; do
  for trace in wait cycle; do mkdir -p "$T/traces/$trace"; echo 'return __module(script)' > "$T/traces/$trace/$name.luau"; done
done
mkdir -p "$T/traces/many"
i=1; while [ $i -le 200 ]; do echo 'return __module(script)' > "$T/traces/many/$(printf 'S%03dService' $i).luau"; i=$((i + 1)); done
# Rivet's runs: the same traces as Rivet programs, built by `rivet build`; many is 200 files, each
# using the one before.
RIVET=${RIVET:-$root/compiler/target/release/rivet}
mkdir -p "$T/rivet/many"
for trace in order fail wait cycle; do cp -r "$here/frameworks-rivet/$trace" "$T/rivet/$trace"; done
i=1; while [ $i -le 200 ]; do
  n=$(printf '%03d' $i); p=$(printf '%03d' $((i - 1)))
  if [ $i -eq 1 ]; then
    printf 'pub fn ready_%s() -> bool {\n    true\n}\n\nprint("init s%s")\n' $n $n
  else
    printf 'use s%s.{ready_%s}\n\npub fn ready_%s() -> bool {\n    true\n}\n\nif ready_%s() {\n    print("init s%s")\n}\n' $p $p $n $p $n
  fi > "$T/rivet/many/s$n.rivet"
  i=$((i + 1))
done
echo 'print("main")' > "$T/rivet/many/main.rivet"
rivet_specs=""
for trace in order fail wait many; do
  "$RIVET" build "$T/rivet/$trace" > /dev/null
  rivet_specs="$rivet_specs Rivet/$trace=$T/rivet/$trace/build/luau/main.luau"
done
cycle=$("$RIVET" build "$T/rivet/cycle" 2>&1 || true)
specs=$(awk '$1 == "frameworks" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
specs="$specs Traces=$T/traces$rivet_specs"
# Nevermore's packages find each other through a loader beside each one: a stand-in for it.
for p in ServiceBag BaseObject Maid Signal; do specs="$specs Nevermore/$p/loader=$here/nevermore-loader.luau"; done
python3 "$here/bundle.py" --values "$T/all.luau" "$here/frameworks.luau" $specs
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== off Roblox, -O2"
$L -O2 "$T/all.luau" -a "$ONLY"
echo "== Rivet's cycle, which does not build, and its fail as \`rivet run\` tells it"
echo "cycle | Rivet | nothing: the build stops | $(echo "$cycle" | sed -n '1p;4p' | sed 's/^ *//' | paste -sd'/' | sed 's|/| / |') | no game to start"
fail=$(cd "$T/rivet/fail" && RIVET_LUAU=$L "$RIVET" run main.rivet 2>&1 || true)
echo "fail | Rivet, rivet run | $(echo "$fail" | grep '^init' | paste -sd',' | sed 's/,/, /g') | $(echo "$fail" | grep -v '^init' | head -1) | the game stops"
[ -n "$ROBLOX" ] || exit 0
echo "== on Roblox, a Luau execution task per framework"
python3 "$here/bundle.py" --values --record "$T/record.luau" "$here/frameworks.luau" $specs
$L -O2 "$T/all.luau" -a "" names | while read -r name; do
  [ -z "$ONLY" ] || echo ",$ONLY," | grep -qF ",$name," || continue
  $L -O2 "$T/record.luau" -a "$name" > "$T/loads"
  # @rbxts/knit reads its version from a StringValue, which a run off Roblox does not record as a load
  case "$name" in
    @rbxts/knit) extra=--keep-mount=node_modules/@rbxts/knit ;;
    *) extra= ;;
  esac
  python3 "$here/bundle.py" --roblox --values --small --keep="$T/loads" $extra --only="$name" "$T/one.luau" "$here/frameworks.luau" $specs
  size=$(wc -c < "$T/one.luau")
  if [ "$size" -gt 1048576 ]; then echo "all | $name | too large for Roblox: $size bytes"; continue; fi
  # Open Cloud answers 429 when tasks come too fast: wait and send again, four times at most
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/one.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "all | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  echo "$out" | grep ' | ' | grep -v '^trace | framework\|^many | framework' || true
done
# Rivet's fail as a Rivet program on Roblox: its place's scripts, the error in Rivet's lines
"$RIVET" place "$T/rivet/fail" > /dev/null
out=$(python3 "$root/tools/roblox-run.py" "$T/rivet/fail" 3 2>&1 || true)
echo "fail | Rivet, on Roblox as a game | $(echo "$out" | grep '^init' | paste -sd',' | sed 's/,/, /g') | $(echo "$out" | grep -m1 'broke') | the game stops"
