#!/bin/sh
# The 50,000-enemy step off Roblox: main.rivet's Luau, bar-tables.luau and bar.luau, each run five
# times in a process of its own, interpreted at -O2 and native at --codegen -O2, every run printed.
#   sh bench/wave-step/bench.sh > bench/wave-step/bench.out
# with RIVET_LUAU naming luau (eval "$(sh tools/build-luau.sh)"). Each run prints the middle of
# seven timings of 60 steps, and what the world holds after, which must match in every form.
L=${RIVET_LUAU:-luau}
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../.."
T=${TMPDIR:-/tmp}
cargo build -q --release --manifest-path "$root/compiler/Cargo.toml" || exit 1
echo "Luau $(head -1 "$root/tools/luau-version"), $(date -u +%F), $(nproc) cores, a shared cloud machine"
"$root/compiler/target/release/rivet" luau "$here/main.rivet" > "$T/wave-main.luau" || exit 1
cp "$here/bar-tables.luau" "$T/wave-tables.luau"
cp "$here/bar.luau" "$T/wave-bar.luau"
for m in main tables bar; do cat "$here/stand-in.luau" "$T/wave-$m.luau" > "$T/wave-bench-$m.luau"; done
for level in "-O2" "--codegen -O2"; do
  echo "== $level"
  for m in main tables bar; do
    for r in 1 2 3 4 5; do $L $level "$T/wave-bench-$m.luau"; done
  done
done
