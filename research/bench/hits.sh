#!/bin/sh
# Pain 47, hits and areas: every library in the collection for one job, by hand and in Rivet
# (hits.rivet, at -O1), each a file in hits/<job>/, run by hits-<job>.luau on real Roblox.
#   ROBLOX=1 sh research/bench/hits.sh zones > research/bench/hits-zones.out
# The jobs: zones (areas a body comes into), swings (a melee hit), rays (a hit at once), shots
# (projectiles), near (who is around a point). Each runs its checks one version a task (they count frames, not
# time: CHECKS tasks, 2, for each version) and its costs every version in one task (so all of a
# task's times are on one machine; RUNS tasks, 5, and each time the median of the tasks on one
# server speed, input-merge.py). hits-<job>-runs.out keeps every task. ONLY="a,b" runs those
# versions alone. A cost task runs GROUP versions, 4, so it ends inside a task's two minutes.
# Libraries that step on PostSimulation, PreSimulation or Stepped, which a Luau
# execution task never fires, see frames.luau's `game` (bundle.py --game).
set -e
job=${1:?hits.sh: name a job: zones, swings, rays, shots or near}
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/hits-$job
RUNS=${RUNS:-5}
CHECKS=${CHECKS:-2}
GROUP=${GROUP:-4}
mkdir -p "$T"
rm -rf "$T/game" "$T/runs" && mkdir -p "$T/game" "$T/runs"
cp "$here/hits/world.luau" "$T/game/"
cp -r "$here/hits/$job" "$T/game/$job"

# Rivet's program, built as a game is (its `use rivet.hits` is the framework's), its functions
# handed to the bench.
rivet="$root/compiler/target/release/rivet"
(cd "$root/compiler" && cargo build --release -q)
rm -rf "$T/rivet-game" && mkdir -p "$T/rivet-game" && cp "$here/hits.rivet" "$T/rivet-game/main.rivet"
"$rivet" build "$T/rivet-game" -O1 > /dev/null 2>&1 || { "$rivet" build "$T/rivet-game" -O1; exit 1; }
fns=$(grep -o '^pub fn [a-z_]*' "$here/hits.rivet" | sed 's/^pub fn //' | awk '{ printf "%s%s = %s", (NR > 1 ? ", " : ""), $1, $1 }')
awk -v r="return { $fns }" '/^return nil$/ { print r; exit } { print }' "$T/rivet-game/build/luau/main.luau" > "$T/rivet-program.luau"
grep -q '^return { watch' "$T/rivet-program.luau" || { echo "hits.sh: Rivet's program did not end in return nil"; exit 1; }

# The mounts; Nevermore's modules, each from its package's src as it is, find each other through
# the loader's stand-in (as in events.sh). These see frames.luau's `game`: Rivet's program (for
# its test players) and every library here that steps on the physics step.
specs="Game=$T/game Rivet=$T/rivet-program.luau Nevermore/loader=$here/nevermore-loader.luau Nevermore/Draw=$here/nevermore-draw.luau $(awk -v j="hits-$job" '$1 == j { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")"
game="Rivet,QuickZone,SimplerZone,node_modules/@rbxts/services,node_modules/@rbxts/volume3,playerzone,ShapecastHitbox,flashcast,Vetra,node_modules/@rbxts/projectile,node_modules/@rbxts/projectile-cast"

[ -n "$ROBLOX" ] || exit 0

run() { # run <name> <only>: one task, its lines kept in runs/<name>
  python3 "$here/bundle.py" --roblox --instances --small --game="$game" --only="$2" "$T/roblox.luau" "$here/hits-$job.luau" $specs
  size=$(wc -c < "$T/roblox.luau")
  [ "$size" -le 1048576 ] || { echo "hits.sh: $size bytes, past Roblox's 1 MB"; exit 1; }
  for wait in 30 60 120 240 0; do
    out=$(python3 "$root/tools/roblox-run.py" "$T/roblox.luau" 2>&1) && break
    echo "$out" | grep -q 'answered 429' && [ "$wait" -gt 0 ] || { out="hits | all | failed on Roblox: $(echo "$out" | grep -m1 -E 'ERROR|error')"; break; }
    sleep "$wait"
  done
  echo "$out" | { grep ' | ' || true; } > "$T/runs/$1"
}

names=$(awk '/^local names = \{/ { on = 1; next } on && /^\}/ { exit } on { gsub(/^[ \t]*"|",?$/, ""); print }' "$here/hits-$job.luau")
[ -n "$ONLY" ] && names=$(echo "$ONLY" | tr ',' '\n')
echo "== on Roblox: the checks, one version a task, $CHECKS tasks each; the costs, $GROUP versions a task, $RUNS tasks each"
n=0
echo "$names" | while read -r name; do
  n=$((n + 1))
  for k in $(seq "$CHECKS"); do
    run "check-$n-$k" "$name"
  done
done
groups=$(echo "$names" | awk -v n="$GROUP" '{ g = int((NR - 1) / n); a[g] = a[g] (a[g] == "" ? "" : ",") $0 } END { for (i = 0; i in a; i++) print a[i] }')
for k in $(seq "$RUNS"); do
  g=0
  echo "$groups" | while read -r group; do
    g=$((g + 1))
    run "task-$k-$g" "cost:$group"
  done
done
cat "$T"/runs/check-* "$T"/runs/task-* > "$here/hits-$job-runs.out"
# The checks: each line as every task gave it, once if they agree.
for f in $(ls "$T"/runs/check-* | sort -t- -k2,2n -k3,3n); do cat "$f"; done | grep -E '^(probe|hits) ' | awk '!seen[$0]++'
# The costs: each version's lines from every task, after its task's loop, for input-merge.py.
python3 - "$T/runs" <<'EOF'
import glob, os, sys
folder = sys.argv[1]
names, by, started = [], {}, set()
for path in sorted(glob.glob(os.path.join(folder, "task-*")), key=lambda p: [int(x) for x in os.path.basename(p).split("-")[1:]]):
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
for f in $(ls "$T"/runs/on-* 2>/dev/null | sort -t- -k2 -n); do
  python3 "$here/input-merge.py" on "$f" "$T/runs"
done
