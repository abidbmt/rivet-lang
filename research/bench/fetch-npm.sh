#!/bin/sh
# Fetches the npm packages the benchmarks mount (npm/<name> in mounts.txt) into $REPOS/npm, and
# the Wally packages (wally/<name>) into $REPOS/wally.
# The version is the one in npm.lock; a package not in it is fetched at the version
# research/out/npm-packages.json names (the newest on 2026-12-13), or else the newest today, and
# added to npm.lock. `roblox-ts` is the compiler's package, for its RuntimeLib; `flamework-core` is
# @flamework/core and `flamework-components` @flamework/components; the rest are @rbxts. A second
# version of a package that a library requires beside the one in npm.lock is npm/<name>@<version>.
#   sh research/bench/fetch-npm.sh
set -e
here="$(cd "$(dirname "$0")" && pwd)"
REPOS=${REPOS:-/tmp/rc/repos}
lock="$here/npm.lock"
touch "$lock"
mkdir -p "$REPOS/npm"
for p in $(grep -o 'npm/[a-z0-9_.@-]*' "$here/mounts.txt" | sort -u | sed 's|npm/||'); do
  [ -d "$REPOS/npm/$p" ] && continue
  case "${p%@*}" in
    roblox-ts) full=roblox-ts ;;
    flamework-core) full="@flamework/core" ;;
    flamework-components) full="@flamework/components" ;;
    *) full="@rbxts/${p%@*}" ;;
  esac
  case "$p" in
    *@*) v=${p#*@} ;;
    *) v=$(awk -v n="$full" '$1 == n { print $2 }' "$lock") ;;
  esac
  if [ -z "$v" ]; then
    v=$(python3 -c "import json; print(json.load(open('$here/../out/npm-packages.json')).get('$full', {}).get('latest', ''))")
    [ -z "$v" ] && v=$(curl -sf "https://registry.npmjs.org/$full/latest" | python3 -c "import json,sys; print(json.load(sys.stdin)['version'])")
    echo "$full $v" >> "$lock"
  fi
  curl -sf "https://registry.npmjs.org/$full/-/${full##*/}-$v.tgz" -o "$REPOS/npm/$p.tgz"
  mkdir -p "$REPOS/npm/$p" && tar xzf "$REPOS/npm/$p.tgz" -C "$REPOS/npm/$p"
done
sort -o "$lock" "$lock"
# One package from Wally, which miu (screens) requires beside it: revvy02/retained-scope, MIT.
if [ ! -d "$REPOS/wally/retained-scope" ]; then
  mkdir -p "$REPOS/wally/retained-scope"
  curl -sf "https://api.wally.run/v1/package-contents/revvy02/retained-scope/0.1.1" -H "Wally-Version: 0.3.2" -o "$REPOS/wally/retained-scope.zip"
  python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$REPOS/wally/retained-scope.zip" "$REPOS/wally/retained-scope"
fi
# jecs 0.11.0, the version rubine (systems) pins, ukendio/jecs on Wally, MIT; the clone is 1.0.15.
if [ ! -d "$REPOS/wally/jecs@0.11.0" ]; then
  mkdir -p "$REPOS/wally/jecs@0.11.0"
  curl -sf "https://api.wally.run/v1/package-contents/ukendio/jecs/0.11.0" -H "Wally-Version: 0.3.2" -o "$REPOS/wally/jecs@0.11.0.zip"
  python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$REPOS/wally/jecs@0.11.0.zip" "$REPOS/wally/jecs@0.11.0"
fi
# iter 0.1.4, the version R-unic's array (tables) pins in its wally.lock, from the clone's commit
# "Release 0.1.4" (96e9623, MIT); the clone is four commits past it.
if [ ! -d "$REPOS/chriscerie_iter@0.1.4" ]; then
  mkdir -p "$REPOS/chriscerie_iter@0.1.4"
  git -C "$REPOS/chriscerie_iter" archive 96e9623 src | tar -x -C "$REPOS/chriscerie_iter@0.1.4"
fi
