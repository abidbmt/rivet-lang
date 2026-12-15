#!/bin/sh
# Pain 61, clocks and timers: every clock and timer library in the collection, by hand three ways
# and Rivet (clocks.rivet, at -O1), each a file in clocks/ (clocks/ts/ for the roblox-ts ones,
# compiled by roblox-ts 3.0.0), run by clocks.luau. On Roblox every version runs in one Luau
# execution task, so all of a task's times are on one machine; RUNS tasks (10), and each time is the
# median of the tasks on one server speed (input-merge.py, each version's lines with its task's
# fixed loop). clocks-runs.out keeps every task. ONLY="a,b" runs those versions alone, and keeps its
# tasks in $TMPDIR instead; with only the versions by hand and Rivet, it needs no library or npm.
#   ROBLOX=1 sh research/bench/clocks.sh > research/bench/clocks.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/clocks
RUNS=${RUNS:-10}
mkdir -p "$T"
rm -rf "$T/game" "$T/runs" && mkdir -p "$T/game" "$T/runs"
cp "$here"/clocks/*.luau "$T/game/"

# Rivet's program, built as a game is (its `use rivet.time` is the framework's), its functions
# handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/clocks.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
fns=$(grep -o '^pub fn [a-z_]*' "$here/clocks.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return nil$/ { print r; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/game/rivet-program.luau"
grep -q '^return { after_one' "$T/game/rivet-program.luau" || { echo "clocks.sh: Rivet's program did not end in return nil"; exit 1; }

# Whether ONLY names only versions written here, by hand and Rivet, which need no library.
own=yes
if [ -n "$ONLY" ]; then
  echo "$ONLY" | tr ',' '\n' | while read -r name; do
    case "$name" in "by hand: task"|"by hand: Heartbeat"|"by hand: the usual way"|"Rivet") ;; *) exit 1 ;; esac
  done || own=
else
  own=
fi

# The roblox-ts versions.
if [ -z "$own" ]; then
  rm -rf "$T/ts" && cp -r "$here/clocks/ts" "$T/ts"
  (cd "$T/ts" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null && ./node_modules/.bin/rbxtsc > "$T/rbxtsc.out" 2>&1) ||
    { echo "clocks.sh: roblox-ts did not compile the versions"; cat "$T/rbxtsc.out"; exit 1; }
  for f in "$T"/ts/out/*.luau; do cp "$f" "$T/game/"; done
fi

# The mounts; Nevermore's modules, each from its package's src as it is, find each other through
# the loader's stand-in (as in events.sh).
specs="Game=$T/game"
[ -n "$own" ] || specs="$specs Nevermore/loader=$here/nevermore-loader.luau $(awk '$1 == "clocks" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")"

[ -n "$ROBLOX" ] || exit 0

python3 "$here/bundle.py" --roblox --instances --small ${ONLY:+--only="$ONLY"} "$T/roblox.luau" "$here/clocks.luau" $specs
size=$(wc -c < "$T/roblox.luau")
[ "$size" -le 1048576 ] || { echo "clocks.sh: $size bytes, past Roblox's 1 MB"; exit 1; }
echo "== on Roblox, every version in one Luau execution task, $RUNS tasks; each time the median of the tasks on one server speed"
for run in $(seq "$RUNS"); do
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { out="clocks | all | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  echo "$out" | { grep ' | ' || true; } > "$T/runs/task-$run"
done
if [ -n "$ONLY" ]; then cat "$T"/runs/task-* > "$T/clocks-runs.out"; else cat "$T"/runs/task-* > "$here/clocks-runs.out"; fi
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
