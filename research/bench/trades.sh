#!/bin/sh
# Runs research/bench/trades.luau for every library: both players stocked, the trade run once to
# the end, then stopped after each of its writes, each stop's stores loaded by a new server and
# read at load and every 30 seconds for 35 minutes.
# One Luau process for each run. Off Roblox only.
#   sh research/bench/trades.sh > research/bench/trades.out
#   sh research/bench/trades.sh Lyra      # one library
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/trades
mkdir -p "$T/game"
rivet="$root/compiler/target/release/rivet"
[ -x "$rivet" ] || (cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/trades.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
awk '/^return nil$/ { print "return { loaded = loaded, sword = sword, coins = coins, stock = stock, trade = trade }"; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { loaded' "$T/game/rivet-program.luau" || { echo "trades.sh: Rivet's program did not end in return nil"; exit 1; }
specs=$(awk '$1 == "trades" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
python3 "$here/bundle.py" "$T/trades.luau" "$here/trades.luau" $specs "Game=$T/game"
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), off Roblox, the stand-in data store"
if [ -n "$1" ]; then libs="$1"; else
  libs=$(grep -o '^add("[^"]*"' "$here/trades.luau" | sed 's/^add("//; s/"$//')
fi
echo "$libs" | while read -r name; do
  run() { timeout 300 "$L" "$T/trades.luau" -a "$@" 2>&1; }
  stock=$(run stock "$name" "" | grep '^stores | ' | sed 's/^stores | //') || true
  if [ -z "$stock" ]; then
    echo "stock | $name | $(run stock "$name" "" | grep -v '^stores' | tail -1)"
    continue
  fi
  out=$(run run "$name" "$stock") || true
  printf "%s\n" "$out" | grep '^trade | \|^run | ' || { echo "trade | $name | did not finish"; continue; }
  end=$(printf "%s\n" "$out" | grep '^stores | ' | sed 's/^stores | //')
  [ -n "$end" ] && echo "end | $name | $(run recover "$name" "$end" | grep '^recover | ' | sed 's/^recover | //')"
  writes=$(printf "%s\n" "$out" | grep '^trade | ' | sed 's/.*writes to the end \([0-9]*\).*/\1/')
  case "$writes" in ''|*[!0-9]*) continue ;; esac
  : > "$T/stops"
  k=1
  while [ "$k" -le "$writes" ]; do
    stop=$(run run "$name" "$stock" "$k" | grep '^stopped | ') || true
    if [ -z "$stop" ]; then echo "stop | $name | after write $k | did not stop"; k=$((k + 1)); continue; fi
    at=$(printf "%s\n" "$stop" | cut -d'|' -f3 | tr -d ' ')
    snap=$(printf "%s\n" "$stop" | cut -d'|' -f4- | sed 's/^ //')
    echo "stop | $name | after write $k, $at s in | $(run recover "$name" "$snap" | grep '^recover | ' | sed 's/^recover | //')" | tee -a "$T/stops"
    k=$((k + 1))
  done
  # Each library in a line: how many stops left the trade whole, and when the half ones were.
  awk -F' [|] ' -v name="$name" '
    { n++; at = $3; sub(/^after write [0-9]+, /, "", at); sub(/ s in$/, "", at); at += 0; o = $4
      if (open) { span += at - since; open = 0 }
      if (o == "in both") both++; else if (o == "in neither") neither++; else { half++; kinds[o]++; open = 1; since = at }
      if ($6 ~ /^at load /) { first = $6; sub(/^at load /, "", first); sub(/, changed within.*/, "", first); if (first != "in both" && first != "in neither") loadhalf++; else loadother++ } }
    END {
      line = "summary | " name " | " n " stops | in both " both + 0 ", in neither " neither + 0 ", half " half + 0
      if (half) { sep = ": "; for (k in kinds) { line = line sep k " " kinds[k]; sep = ", " }
        line = line " | saves half the trade for " sprintf("%.1f", span) " s" (open ? ", and after the last write" : "") }
      if (loadhalf + loadother) line = line " | at load " (loadhalf + loadother) " differ, " loadhalf + 0 " of them half"
      print line
    }' "$T/stops"
done
