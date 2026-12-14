#!/bin/sh
# Pain 26, attributes, names and tags as untyped strings: builds research/bench/instances.luau with
# every library, loads them off Roblox, and with ROBLOX=1 runs the three jobs on Roblox, in Luau
# execution tasks of their own (attributes and children; binding), since a task stops at 120 seconds.
# Rivet's rows are what instances.rivet compiles to at -O1; what Rivet's build says of a misspelt
# name or a wrong value is printed first. The Roblox build keeps only the modules a run off Roblox
# loads, and the modules named below (`--keep-mount`).
#   ROBLOX=1 sh research/bench/instances.sh > research/bench/instances.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
L=${RIVET_LUAU:-luau}
REPOS=${REPOS:-/tmp/rc/repos}
T=${TMPDIR:-/tmp}/rivet-bench/instances
mkdir -p "$T"
(cd "$root/compiler" && cargo build --release -q)
RIVET="$root/compiler/target/release/rivet"
"$RIVET" luau "$here/instances.rivet" |
  sed 's/^return nil$/return { red_range = red_range, read_range = read_range, set_range = set_range, hooks = hooks, bound_count = bound_count, bodies = bodies, is_body = is_body }/' > "$T/rivet-instances.luau"
grep -q '^return { red_range' "$T/rivet-instances.luau" || { echo "instances.sh: instances.rivet did not compile as expected"; exit 1; }
specs=$(awk '$1 == "instances" { for (i = 2; i <= NF; i++) print $i }' "$here/mounts.txt" | sed "s|=|=$REPOS/|")
specs="$specs RivetInstances=$T/rivet-instances.luau"
# Nevermore's Binder and AttributeValue with what they require, each package's src as it is; its
# packages find each other through a loader beside every folder of modules: a stand-in for it.
for p in baseobject binder brio cancellabledelay canceltoken deferred ducktype instanceutils linkutils maid math promise rx servicebag signal steputils symbol table throttle typeutils attributeutils rxsignal; do
  specs="$specs Nevermore/$p=$REPOS/Quenty_NevermoreEngine/src/$p/src"
  for d in $(cd "$REPOS/Quenty_NevermoreEngine/src/$p/src" && find . -name '*.lua' -o -name '*.luau' | xargs -n1 dirname | sort -u); do
    specs="$specs Nevermore/$p/${d#./}/loader=$here/nevermore-loader.luau"
  done
done
specs=$(echo "$specs" | sed 's|/\./loader=|/loader=|g; s|/\.=|=|g')
# What the libraries reach past what a run off Roblox loads: every module of Nevermore's packages,
# Fabric's (whose two shims are given values off Roblox), and the Rivet file.
keep=$(for s in $specs; do case "$s" in Nevermore/*|node_modules/@rbxts/fabric=*|RivetInstances=*) echo "--keep-mount=${s%%=*}" ;; esac; done)
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
echo "== what Rivet's build says, each line added to instances.rivet"
for snip in 'fn w(t: Turret) { set_range(t, "far") }' 'fn w(t: Turret) { t.range = "far" }' 'fn w(t: Turret) -> number { t.rnge }' 'fn w(m: Model) -> number { let b = m as? Body ?? return 0
    b.Humanod.Health }' 'on Bund.added |b| { print(b) }' 'fn w(p: Part) { p.SetAttribute("range", "far") }'; do
  cp "$here/instances.rivet" "$T/bad.rivet"
  printf '\n%s\n' "$snip" >> "$T/bad.rivet"
  said=$("$RIVET" luau "$T/bad.rivet" 2>&1 >/dev/null | sed -n '1p;/help:/p' | sed 's/^ *//; s/^bad.rivet:[0-9]*:[0-9]*: //' | paste -sd' ' -)
  echo "rivet-build | $(echo "$snip" | paste -sd' ' - | tr -s ' ') | ${said:-builds}"
done
python3 "$here/bundle.py" "$T/all.luau" "$here/instances.luau" $specs
echo "== off Roblox, -O2: the libraries load"
$L -O2 "$T/all.luau"
[ -n "$ROBLOX" ] || exit 0
python3 "$here/bundle.py" --record "$T/record.luau" "$here/instances.luau" $specs
$L -O2 "$T/record.luau" | grep '^bundle-load' > "$T/loads"
# Times on Roblox move with the server a task gets, so the timed jobs of the first task run three
# times, each on a server of its own; the probes say the same each time.
for job in attributes,children binding; do
  python3 "$here/bundle.py" --roblox --small --keep="$T/loads" $keep --only=$job "$T/roblox-$job.luau" "$here/instances.luau" $specs
done
for run in 1 2 3; do
  echo "== on Roblox, a Luau execution task: attributes and children, run $run"
  python3 "$root/tools/roblox-run.py" "$T/roblox-attributes,children.luau" | grep ' | '
done
echo "== on Roblox, a Luau execution task: binding"
python3 "$root/tools/roblox-run.py" "$T/roblox-binding.luau" | grep ' | '
