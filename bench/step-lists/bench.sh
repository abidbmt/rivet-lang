#!/bin/sh
# A list made each step, off Roblox: every way and case of lists.luau, each run nine times in a
# process of its own, taking turns so a busy spell on the machine slows all alike, with Luau's
# LuauFastTableClear off (as every Roblox server has it) and on, interpreted at -O2 and native at
# --codegen -O2. Prints every run, then each one's middle and its time over `made`'s, run by run.
#   sh bench/step-lists/bench.sh > bench/step-lists/off.out
# with RIVET_LUAU naming a Luau of 0.751 or later, which has the flag (sh tools/build-luau.sh 0.751).
L=${RIVET_LUAU:-luau}
here="$(cd "$(dirname "$0")" && pwd)"
T=${TMPDIR:-/tmp}
echo "Luau ${LUAU_VERSION:-0.751}, $(date -u +%F), $(nproc) cores, a shared cloud machine; µs a step, the middle of nine runs"
for flag in false true; do
  for level in "-O2" "--codegen -O2"; do
    for r in 1 2 3 4 5 6 7 8 9; do
      for case in "10" "100" "1000" "10 after 1000"; do
        for way in made kept capped; do
          printf 'flag %s, %s, run %s: ' "$flag" "$level" "$r"
          $L $level --fflags=LuauFastTableClear=$flag "$here/lists.luau" -a $way "$case"
        done
      done
    done
  done
done > "$T/step-lists-runs.txt"
python3 - "$T/step-lists-runs.txt" <<'PY'
import collections, re, statistics, sys
runs = collections.defaultdict(list)
for line in open(sys.argv[1]):
    m = re.match(r"flag (\w+), (.+), run (\d+): ([\d.]+) us a step, (\w+) (.+)$", line.strip())
    flag, level, r, t, way, case = m.groups()
    runs[(flag, level, case, way)].append(float(t))
print("flag  level           case           made us   kept us  over made  capped us  over made")
for flag in ("false", "true"):
    for level in ("-O2", "--codegen -O2"):
        for case in ("10", "100", "1000", "10 after 1000"):
            m = runs[(flag, level, case, "made")]
            row = f"{flag:5} {level:15} {case:14} {statistics.median(m):7.3f}"
            for way in ("kept", "capped"):
                k = runs[(flag, level, case, way)]
                over = sorted(b / a for a, b in zip(m, k))
                row += f"  {statistics.median(k):8.3f}  {statistics.median(over):5.2f} ({sum(o < 1 for o in over)}/9)"
            print(row)
PY
