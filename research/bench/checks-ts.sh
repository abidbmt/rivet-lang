#!/bin/sh
# Checks the TypeScript files in research/bench/checks-ts/<folder> with roblox-ts's settings and
# TypeScript 5.5.3, the version roblox-ts 3.0.0 pins, at the package versions in package.json.
# Prints each file's error count and what TypeScript says, lines cut at 300 characters.
#   sh research/bench/checks-ts.sh shapes
set -e
here="$(cd "$(dirname "$0")" && pwd)"
T=${TMPDIR:-/tmp}/anvil-bench/checks-ts
mkdir -p "$T"
cp "$here/checks-ts/package.json" "$here/checks-ts/tsconfig.json" "$T/"
(cd "$T" && npm install --ignore-scripts --no-audit --no-fund --loglevel=error > /dev/null)
echo "TypeScript $("$T/node_modules/.bin/tsc" --version | cut -d' ' -f2), $(date -u +%F)"
for f in "$here/checks-ts/$1"/*.ts; do
  cp "$f" "$T/case.ts"
  printf '{ "extends": "./tsconfig.json", "files": ["case.ts"] }\n' > "$T/one.json"
  out=$(cd "$T" && ./node_modules/.bin/tsc -p one.json 2>&1 | sed 's/^case\.ts/  /') || true
  n=$(printf '%s' "$out" | grep -c 'error TS' || true)
  echo "$1/$(basename "$f") | errors: $n, $(printf '%s' "$out" | wc -c) characters"
  if [ -n "$out" ]; then printf "%s\n" "$out" | cut -c1-300; fi
done
