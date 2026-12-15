#!/bin/sh
# Pain 59, signals: every signal library in the collection, by hand two ways and Rivet's `event fn`
# (events.rivet, at -O1), each a file in events/ (events/ts/ for the roblox-ts ones, compiled by
# roblox-ts 3.0.0), run by events.luau. On Roblox every version runs in one Luau execution task,
# the versions in turn, so all of a task's times are on one machine; RUNS tasks (10), and each
# time is the median of the tasks on one server speed (input-merge.py, each version's lines with
# its task's fixed loop). events-runs.out keeps every task. ONLY="a,b" runs those versions alone.
#   ROBLOX=1 sh research/bench/events.sh > research/bench/events.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/events
RUNS=${RUNS:-10}
mkdir -p "$T"
rm -rf "$T/game" "$T/runs" && mkdir -p "$T/game" "$T/runs"
cp "$here"/events/*.luau "$T/game/"

# Rivet's program, its functions handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
"$rivet" luau "$here/events.rivet" 2> /dev/null > "$T/rivet-whole.luau"
fns=$(grep -o '^pub fn [a-z_]*' "$here/events.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return (nil|\{)$/ { print r; exit } { print }' "$T/rivet-whole.luau" > "$T/game/rivet-program.luau"
grep -q '^return { reset' "$T/game/rivet-program.luau" || { echo "events.sh: Rivet's program did not end in return nil or its module's table"; exit 1; }

# The roblox-ts versions.
rm -rf "$T/ts" && cp -r "$here/events/ts" "$T/ts"
(cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
  { echo "events.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done

# Nevermore's Signal with what it requires, each package's src as it is, found through the
# loader's stand-in (as in camera.sh).
specs="Game=$T/game StratizSignal=$REPOS/forest/signal $(awk '$1 == "events" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")"
for p in signal maid; do
  specs="$specs Nevermore/$p=$REPOS/Quenty_NevermoreEngine/src/$p/src"
  for d in $(cd "$REPOS/Quenty_NevermoreEngine/src/$p/src" && find . \( -name '*.lua' -o -name '*.luau' \) ! -name '*.spec.lua' ! -name '*.story.lua' | xargs -n1 dirname | sort -u); do
    specs="$specs Nevermore/$p/${d#./}/loader=$here/nevermore-loader.luau"
  done
done
specs=$(echo "$specs" | sed 's|/\./loader=|/loader=|g; s|/\.=|=|g')

[ -n "$ROBLOX" ] || exit 0

python3 "$here/bundle.py" --roblox --instances --small ${ONLY:+--only="$ONLY"} "$T/roblox.luau" "$here/events.luau" $specs
size=$(wc -c < "$T/roblox.luau")
[ "$size" -le 1048576 ] || { echo "events.sh: $size bytes, past Roblox's 1 MB"; exit 1; }
echo "== on Roblox, every version in one Luau execution task, $RUNS tasks; each time the median of the tasks on one server speed"
for run in $(seq "$RUNS"); do
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { out="events | all | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  echo "$out" | { grep ' | ' || true; } > "$T/runs/task-$run"
done
cat "$T"/runs/task-* > "$here/events-runs.out"
# Each version's lines from every task, after its task's loop, for input-merge.py.
python3 - "$T/runs" <<'EOF'
import glob, os, sys
folder = sys.argv[1]
names, by, started = [], {}, set()
for path in sorted(glob.glob(os.path.join(folder, "task-*")), key=lambda p: int(p.rsplit("-", 1)[1])):
    lines = open(path, encoding="utf-8").read().splitlines()
    loop = next((l.split(" | ")[3] for l in lines if l.startswith("server | all | a fixed loop")), None)
    for line in lines:
        parts = line.split(" | ")
        if len(parts) < 3 or parts[1] == "all":
            continue
        name = parts[1]
        if name not in by:
            names.append(name)
            by[name] = []
        if loop and (name, path) not in started:
            started.add((name, path))
            by[name].append(f"server | {name} | a fixed loop | {loop}")
        by[name].append(line)
for n, name in enumerate(names, 1):
    with open(os.path.join(folder, f"on-{n}"), "w", encoding="utf-8") as f:
        for line in by[name]:
            f.write(line + "\n")
EOF
grep -h '^probe | all' "$T"/runs/task-* | sort -u
for f in $(ls "$T"/runs/on-* | sort -t- -k2 -n); do
  python3 "$here/input-merge.py" on "$f" "$T/runs"
done
