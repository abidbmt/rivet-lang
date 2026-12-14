#!/bin/sh
# Fetches the npm packages the benchmarks mount (npm/<name> in mounts.txt) into $REPOS/npm.
# The version is the one in npm.lock; a package not in it is fetched at the version
# research/out/npm-packages.json names (the newest on 2026-12-13), or else the newest today, and
# added to npm.lock. `roblox-ts` is the compiler's package, for its RuntimeLib; the rest are @rbxts.
#   sh research/bench/fetch-npm.sh
set -e
here="$(cd "$(dirname "$0")" && pwd)"
REPOS=${REPOS:-/tmp/rc/repos}
lock="$here/npm.lock"
touch "$lock"
mkdir -p "$REPOS/npm"
for p in $(grep -o 'npm/[a-z0-9-]*' "$here/mounts.txt" | sort -u | sed 's|npm/||'); do
  [ -d "$REPOS/npm/$p" ] && continue
  if [ "$p" = roblox-ts ]; then full=roblox-ts; else full="@rbxts/$p"; fi
  v=$(awk -v n="$full" '$1 == n { print $2 }' "$lock")
  if [ -z "$v" ]; then
    v=$(python3 -c "import json; print(json.load(open('$here/../out/npm-packages.json')).get('$full', {}).get('latest', ''))")
    [ -z "$v" ] && v=$(curl -sf "https://registry.npmjs.org/$full/latest" | python3 -c "import json,sys; print(json.load(sys.stdin)['version'])")
    echo "$full $v" >> "$lock"
  fi
  curl -sf "https://registry.npmjs.org/$full/-/$p-$v.tgz" -o "$REPOS/npm/$p.tgz"
  mkdir -p "$REPOS/npm/$p" && tar xzf "$REPOS/npm/$p.tgz" -C "$REPOS/npm/$p"
done
sort -o "$lock" "$lock"
