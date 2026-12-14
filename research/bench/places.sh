#!/bin/sh
# Pain 31, Roblox's Instances off Roblox: real places from the collection read and written back
# by Lune's roblox library (the baseline), by luau-roblox on Zune, and by Rivet's own place code
# (`rivet place examples/hello --template <place>`, which puts the Rivet folders in and writes the
# place out; its time is the whole command). Times are the median of 3.
# Then every scriptable property of every Instance is printed from the place before and after
# (places-dump.luau, read by Lune), and the values that changed are counted by property.
#   sh research/bench/fetch-tools.sh; sh research/bench/places.sh > research/bench/places.out
HERE=$(cd "$(dirname "$0")" && pwd)
RIVET=${RIVET:-$HERE/../../compiler/target/release/rivet}
TOOLS=${TOOLS:-/tmp/rc/tools}
REPOS=${REPOS:-/tmp/rc/repos}
WORK=${WORK:-/tmp/rivet-bench/places}
LUNE=$TOOLS/lune/lune
ZUNE=$TOOLS/zune-rel/zune
LR=$REPOS/Scythe-Technology_luau-roblox
rm -rf "$WORK" && mkdir -p "$WORK"
cp "$HERE/places-zune.luau" "$WORK/"
cp -r "$HERE/../../examples/hello" "$WORK/hello" && rm -rf "$WORK/hello/build"
printf '{ "aliases": { "roblox": "%s/src", "polyfill": "%s/src/polyfill" } }\n' "$LR" "$LR" > "$WORK/.luaurc"
echo "$(date -u +%F), $(nproc) cores; Lune 0.11.2; luau-roblox at $(git -C "$LR" rev-parse --short HEAD) on Zune 0.5.9; rivet from $(git -C "$HERE" rev-parse --short HEAD)"
for place in berezaa_minershaven/minershaven.rbxl Wharkk_titanium/Titanium_Framework_V1.01.rbxl imezx_Warp/WarpPlayground.rbxl; do
  repo=${place%%/*}
  name=$(basename "$place" .rbxl)
  src=$REPOS/$place
  echo "== $repo at $(git -C "$REPOS/$repo" rev-parse --short HEAD): $(basename "$place"), $(wc -c < "$src") bytes"
  unshare -n "$LUNE" run "$HERE/places-dump.luau" "$src" > "$WORK/$name.before"
  for tool in lune luau-roblox rivet; do
    for i in 1 2 3; do
      case $tool in
        lune) unshare -n "$LUNE" run "$HERE/places-lune.luau" "$src" "$WORK/$name.$tool.rbxl" ;;
        luau-roblox) unshare -n "$ZUNE" run "$WORK/places-zune.luau" "$src" "$WORK/$name.$tool.rbxl" ;;
        rivet)
          t0=$(date +%s%N)
          unshare -n "$RIVET" place "$WORK/hello" --template "$src" > /dev/null || echo "rivet place failed"
          printf '%s\t-\t-\n' "$(( ($(date +%s%N) - t0) / 1000000 ))"
          cp "$WORK/hello/build/place.rbxl" "$WORK/$name.$tool.rbxl" ;;
      esac
    done > "$WORK/$name.$tool.times" 2>&1
    unshare -n "$LUNE" run "$HERE/places-dump.luau" "$WORK/$name.$tool.rbxl" > "$WORK/$name.$tool.after"
    python3 -I - "$tool" "$WORK/$name.$tool.times" "$WORK/$name.before" "$WORK/$name.$tool.after" <<'PY'
import collections, statistics, sys
tool, times, before, after = sys.argv[1:]
rows = [l.split("\t") for l in open(times).read().split("\n") if l.count("\t") == 2]
if not rows:
    print(f"place | {tool} | failed: {open(times).read().strip()[-200:]}")
    sys.exit()
read = statistics.median(float(r[0]) for r in rows)
write = None if rows[0][1] == "-" else statistics.median(float(r[1]) for r in rows)
def load(path):
    vals = {}
    for line in open(path):
        at, _, pair = line.rstrip("\n").partition("\t")
        name, _, value = pair.partition("=")
        vals[(at, name)] = value
    return vals
b, a = load(before), load(after)
changed = collections.Counter(k[1] for k in b if k in a and a[k] != b[k])
gone = sum(1 for k in b if k not in a)
total = sum(changed.values())
took = f"read {read:.0f} ms | write {write:.0f} ms" if write is not None else f"the whole command {read:.0f} ms"
print(f"place | {tool} | {took} | {rows[0][2]} Instances | "
      f"{len(b)} values | {total} changed | {gone} gone")
for name, n in changed.most_common(14):
    ex = next(k for k in b if k[1] == name and k in a and a[k] != b[k])
    print(f"changed | {tool} | {name} | {n} | {ex[0]}: {b[ex][:70]} -> {a[ex][:70]}")
PY
  done
done
echo "== two IntValues of minershaven.rbxl, as each gives them to a script (places-values.luau)"
cp "$HERE/places-values.luau" "$WORK/"
printf 'values | lune | %s\n' "$(unshare -n "$LUNE" run "$HERE/places-values.luau" "$REPOS/berezaa_minershaven/minershaven.rbxl" 2>&1)"
printf 'values | luau-roblox | %s\n' "$(unshare -n "$ZUNE" run "$WORK/places-values.luau" "$REPOS/berezaa_minershaven/minershaven.rbxl" 2>&1)"
