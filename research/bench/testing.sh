#!/bin/sh
# Runs research/bench/testing.luau, one test framework a run: off Roblox, interpreted (-O2), each in
# its own Luau process, since some frameworks change the environment their tests run in; with
# ROBLOX=1 also on Roblox, one Luau execution task per framework, holding only the modules a run
# off Roblox loaded.
#   ROBLOX=1 sh research/bench/testing.sh > research/bench/testing.out
#   LIBS="Lest,zest" sh research/bench/testing.sh            # only these
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${ANVIL_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/anvil-bench/testing
mkdir -p "$T"
specs=$(awk '$1 == "testing" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
grep -o '^framework("[^"]*"' "$here/testing.luau" | sed 's/^framework("//; s/"$//' > "$T/names"
while read -r name; do
  [ -z "$LIBS" ] || echo ",$LIBS," | grep -qF ",$name," || continue
  python3 "$here/bundle.py" --only="$name" "$T/one.luau" "$here/testing.luau" $specs
  echo "== $name, off Roblox, interpreted"
  $L -O2 "$T/one.luau" 2>&1 | grep ' | ' || echo "run | $name | no output"
  [ -n "$ROBLOX" ] || continue
  python3 "$here/bundle.py" --record --only="$name" "$T/record.luau" "$here/testing.luau" $specs
  $L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads" || true
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" --only="$name" "$T/small.luau" "$here/testing.luau" $specs
  echo "== $name, on Roblox, a Luau execution task"
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/small.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { echo "run | $name | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  echo "$out" | grep ' | ' || true
done < "$T/names"
