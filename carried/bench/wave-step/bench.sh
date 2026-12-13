#!/bin/sh
# Times stage 1's step on 50,000 enemies (bench.luau) in each form of its Luau, each run in a process
# of its own, five times, interpreted at -O2 and native at --codegen -O2, and prints every run.
# `sh bench.sh >> bench.out` three times, with RIVET_LUAU naming luau and the compiler built: bench.out
# holds three full runs. The compiler's Luau is built afresh from ../step.rivet.
L=${RIVET_LUAU:-luau}
here="$(cd "$(dirname "$0")" && pwd)"
root="$here/../../../.."
rivet="$root/compiler/target/release/rivet"
T=${TMPDIR:-/tmp}
echo "Luau $(cat "$root/tools/luau-version" | head -1), $(date -u +%F), $(nproc) cores, a shared cloud machine"
"$rivet" build "$here/../step.rivet" > "$T/stage1-step.luau"
RIVET_KIND_TABLES=on "$rivet" build "$here/../step.rivet" > "$T/stage1-tables.luau"
cp "$here/bar.luau" "$T/stage1-bar.luau"
for m in step tables bar; do cat "$root/tests/stage1/roblox.luau" "$T/stage1-$m.luau" "$here/bench.luau" > "$T/stage1-bench-$m.luau"; done
for level in "-O2" "--codegen -O2"; do
  echo "== $level"
  for m in step tables bar; do
    for r in 1 2 3 4 5; do $L $level "$T/stage1-bench-$m.luau" -a $m; done
  done
done
