#!/bin/sh
# Runs the six tests of research/bench/testing.luau in runtest (hardlyardi) on Lune, off Roblox,
# and times it on 200 tests: research/bench/testing-runtest/. Lune is the build in the collection's
# tools; it runs without network.
#   sh research/bench/testing-runtest.sh >> research/bench/testing.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
REPOS=${REPOS:-/tmp/rc/repos}
LUNE=${LUNE:-/tmp/rc/tools/lune/lune}
T=${TMPDIR:-/tmp}/anvil-bench/runtest
mkdir -p "$T"
# runtest reads only aliases that point inside the folder it runs in, so its source is copied there.
rm -rf "$T/runtest" && cp -r "$REPOS/hardlyardi_runtest/src" "$T/runtest"
# A spec sits in a folder below the one with .luaurc, as in runtest's own README.
mkdir -p "$T/specs"
cp "$here"/testing-runtest/six.spec.luau "$T/specs/"
cp "$here"/testing-runtest/run.luau "$T/"
printf '{ "aliases": { "runtest": "./runtest" } }\n' > "$T/.luaurc"
for n in one fifty many; do
  count=$(case $n in one) echo 1 ;; fifty) echo 50 ;; *) echo 200 ;; esac)
  { printf 'local runtest = require("@runtest/")\nlocal spec = runtest.test.spec.init(...)\n'
    i=1; while [ $i -le $count ]; do printf 'spec.test("t%d", function(t)\n\tt:expect_exactly_equal(%d, %d)\nend)\n' $i $i $i; i=$((i + 1)); done
    printf 'return spec.done()\n'; } > "$T/specs/$n.spec.luau"
done
echo "== runtest $(git -C "$REPOS/hardlyardi_runtest" log -1 --format=%h), $($LUNE --version), off Roblox"
( cd "$T" && unshare -n "$LUNE" run run.luau 2>&1 ) | grep ' | ' || echo "run | runtest | no output"
