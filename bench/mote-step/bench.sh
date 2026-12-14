#!/bin/sh
# The 50,000-mote step off Roblox: main.rivet's Luau, bar-tables.luau and bar.luau, each run nine
# times in a process of its own, taking turns, interpreted at -O2 and native at --codegen -O2.
#   sh bench/mote-step/bench.sh > bench/mote-step/bench.out
# with RIVET_LUAU naming luau (eval "$(sh tools/build-luau.sh)"). Each run prints the middle of
# five runs' middle step of 300, the slowest step of all, and what the world holds after, which
# must match in every form.
L=${RIVET_LUAU:-luau}
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
T=${TMPDIR:-/tmp}
cargo build -q --release --manifest-path "$root/compiler/Cargo.toml" || exit 1
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
"$root/compiler/target/release/rivet" luau "$here/main.rivet" > "$T/mote-main.luau" || exit 1
cp "$here/bar-tables.luau" "$T/mote-tables.luau"
cp "$here/bar.luau" "$T/mote-bar.luau"
for m in main tables bar; do
  cat "$here/stand-in.luau" "$T/mote-$m.luau" > "$T/mote-bench-$m.luau"
done
for level in "-O2" "--codegen -O2"; do
  echo "== $level"
  for r in 1 2 3 4 5 6 7 8 9; do
    for m in main tables bar; do $L $level "$T/mote-bench-$m.luau"; done
  done > "$T/mote-runs.txt"
  for form in rivet tables bar; do grep "step, worst [0-9.]*, $form:" "$T/mote-runs.txt"; done
done
