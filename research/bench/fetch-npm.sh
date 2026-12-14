#!/bin/sh
# Fetches the npm packages the benchmarks mount (npm/<name> in mounts.txt) into $REPOS/npm, at the
# version research/out/npm-packages.json names: the newest on 2026-12-13.
#   sh research/bench/fetch-npm.sh
set -e
here="$(cd "$(dirname "$0")" && pwd)"
REPOS=${REPOS:-/tmp/rc/repos}
mkdir -p "$REPOS/npm"
for p in $(grep -o 'npm/[a-z0-9-]*' "$here/mounts.txt" | sort -u | sed 's|npm/||'); do
  [ -d "$REPOS/npm/$p" ] && continue
  v=$(python3 -c "import json,sys; print(json.load(open('$here/../out/npm-packages.json'))['@rbxts/$p']['latest'])")
  curl -sf "https://registry.npmjs.org/@rbxts/$p/-/$p-$v.tgz" -o "$REPOS/npm/$p.tgz"
  mkdir -p "$REPOS/npm/$p" && tar xzf "$REPOS/npm/$p.tgz" -C "$REPOS/npm/$p"
done
