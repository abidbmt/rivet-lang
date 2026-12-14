#!/bin/sh
# Runs the six tests and the 200 timed tests of research/bench/testing.luau in Jest Roblox 3.20.0,
# through jest-portable (PRMS-magnet) on Lute, off Roblox: research/bench/testing-jest/*.spec.luau.
# Lute is the build in the collection's tools; it runs without network.
#   sh research/bench/testing-jest.sh >> research/bench/testing.out
set -e
here="$(cd "$(dirname "$0")" && pwd)"
REPOS=${REPOS:-/tmp/rc/repos}
LUTE=${LUTE:-/tmp/rc/tools/lute/lute}
T=${TMPDIR:-/tmp}/rivet-bench/jest
mkdir -p "$T"
cp "$here"/testing-jest/*.spec.luau "$T/"
jp=$(python3 -c "import os, sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))" "$REPOS/PRMS-magnet_jest-portable" "$T")
echo "== jest-portable $(git -C "$REPOS/PRMS-magnet_jest-portable" log -1 --format=%h), Lute $($LUTE --version), off Roblox"
for spec in six many; do
  cat > "$T/run-$spec.luau" <<LUAU
require("./$jp/Lute")
local Circus = require("./$jp/packages/jest_portable/src/StandaloneResult/Circus")
local result = Circus.Run("$T/$spec.spec.luau", "$T")
local counts = result.Counts
local name = "jest-portable (Jest Roblox 3.20.0)"
if "$spec" == "six" then
	print(\`suite | {name} | {counts.Passed} passed, {counts.Failed} failed | {if counts.Passed == 4 and counts.Failed == 2 then "right" else "wrong: 4 and 2 is right"}\`)
	for _, case in result.Cases do
		for _, d in case.Diagnostics do
			local at = ""
			for _, frame in (d.Stack and d.Stack.Frames) or {} do
				if string.find(frame.Source, "$spec.spec", 1, true) then at = \`$spec.spec.luau:{frame.Line}: \`; break end
			end
			print(\`said | {name} | {case.NamePath[#case.NamePath]} | {at}{(string.gsub(string.sub(d.Message, 1, 300), "%s+", " "))}\`)
		end
	end
	for _, d in result.Diagnostics do print(\`said | {name} | run | {d.Message}\`) end
end
LUAU
  t0=$(date +%s.%N)
  ( cd "$T" && unshare -n "$LUTE" run "run-$spec.luau" 2>&1 ) | grep ' | ' || echo "run | jest-portable | $spec: no output"
  echo "whole run | jest-portable (Jest Roblox 3.20.0) | $spec.spec.luau | $(python3 -c "import sys; print(f'{float(sys.argv[2]) - float(sys.argv[1]):.2f} s')" "$t0" "$(date +%s.%N)"), Lute started and Jest loaded"
done
