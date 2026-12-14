#!/bin/sh
# The 50,000-mote step on real Roblox: main.rivet's Luau, bar-tables.luau and bar.luau, each sent as
# a Luau execution task in the test place, in turn, interpreted and with --!native, two rounds.
#   sh bench/mote-step/roblox.sh > bench/mote-step/roblox.out
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
T=${TMPDIR:-/tmp}
cargo build -q --release --manifest-path "$root/compiler/Cargo.toml" || exit 1
"$root/compiler/target/release/rivet" luau "$here/main.rivet" > "$T/mote-rivet.luau" || exit 1
cp "$here/bar-tables.luau" "$T/mote-tables.luau"
cp "$here/bar.luau" "$T/mote-bar.luau"
for m in rivet tables bar; do
  (echo "--!native"; cat "$T/mote-$m.luau") > "$T/mote-$m-native.luau"
done
echo "Roblox, $(date -u +%F), through tools/roblox-run.py: each file a Luau execution task in the test place, in turn, two rounds."
for r in 1 2; do
  for m in rivet tables bar; do
    for v in "" "-native"; do
      line=$(python3 "$root/tools/roblox-run.py" "$T/mote-$m$v.luau" 2>&1 | grep "ms a step")
      printf '%-14s %s\n' "$m$v" "${line:-failed}"
    done
  done
done
