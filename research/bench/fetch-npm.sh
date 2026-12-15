#!/bin/sh
# Fetches the npm packages the benchmarks mount (npm/<name> in mounts.txt) into $REPOS/npm, the
# Forest ones (forest/<name>) into $REPOS/forest, and
# the Wally packages (wally/<name>) into $REPOS/wally.
# The version is the one in npm.lock; a package not in it is fetched at the version
# research/out/npm-packages.json names (the newest on 2026-12-13), or else the newest today, and
# added to npm.lock. `roblox-ts` is the compiler's package, for its RuntimeLib; `flamework-core` is
# @flamework/core, `flamework-components` @flamework/components and `rbxutil-signal` @rbxutil/signal;
# the rest are @rbxts. A second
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
    rbxutil-signal) full="@rbxutil/signal" ;;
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
# @quentystudios/t 3.0.0, Quenty's copy of t, which Nevermore's player-mock (camera) requires as
# ^3.0.0: ISC, the newest.
if [ ! -d "$REPOS/npm/quentystudios-t" ]; then
  mkdir -p "$REPOS/npm/quentystudios-t"
  curl -sf "https://registry.npmjs.org/@quentystudios/t/-/t-3.0.0.tgz" -o "$REPOS/npm/quentystudios-t.tgz"
  tar xzf "$REPOS/npm/quentystudios-t.tgz" -C "$REPOS/npm/quentystudios-t"
fi
# smartraycast 2.1.1, which ShiftUnlocked (camera) requires beside it: yiannis123git/smartraycast
# on Wally, MIT, the newest matching its ^2.1.0; it has no repository in the collection.
if [ ! -d "$REPOS/wally/smartraycast" ]; then
  mkdir -p "$REPOS/wally/smartraycast"
  curl -sf "https://api.wally.run/v1/package-contents/yiannis123git/smartraycast/2.1.1" -H "Wally-Version: 0.3.2" -o "$REPOS/wally/smartraycast.zip"
  python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$REPOS/wally/smartraycast.zip" "$REPOS/wally/smartraycast"
fi
# Cellar 0.1.0, which Echo (moves) requires beside it: fadeluc-123/cellar on Wally, Apache-2.0,
# the one version there; it has no repository in the collection.
if [ ! -d "$REPOS/wally/cellar" ]; then
  mkdir -p "$REPOS/wally/cellar"
  curl -sf "https://api.wally.run/v1/package-contents/fadeluc-123/cellar/0.1.0" -H "Wally-Version: 0.3.2" -o "$REPOS/wally/cellar.zip"
  python3 -I -c "import sys, zipfile; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$REPOS/wally/cellar.zip" "$REPOS/wally/cellar"
fi
# @rbxts/spr 2.1.1 (ISC), Fractality's spr for roblox-ts, which the census lists (moves).
if [ ! -d "$REPOS/npm/spr" ]; then
  mkdir -p "$REPOS/npm/spr"
  curl -sf "https://registry.npmjs.org/@rbxts/spr/-/spr-2.1.1.tgz" -o "$REPOS/npm/spr.tgz"
  tar xzf "$REPOS/npm/spr.tgz" -C "$REPOS/npm/spr"
fi
# iter 0.1.4, the version R-unic's array (tables) pins in its wally.lock, from the clone's commit
# "Release 0.1.4" (96e9623, MIT); the clone is four commits past it.
if [ ! -d "$REPOS/chriscerie_iter@0.1.4" ]; then
  mkdir -p "$REPOS/chriscerie_iter@0.1.4"
  git -C "$REPOS/chriscerie_iter" archive 96e9623 src | tar -x -C "$REPOS/chriscerie_iter@0.1.4"
fi
# Two packages from Forest (forest.dev), which DataStream (synced) requires and which have no public
# repository: stratiz/Signal 1.1.1 and stratiz/Cleaner 1.1.0, both MIT. An archive is named by its
# SHA-256, which the registry's metadata gives and which is checked here.
for p in "signal 1.1.1 73b0e11275f60547042a508caf7b08c61c27f25096a54119d6a272177b508e37" \
         "cleaner 1.1.0 703940d5dbeecb51606d632a77849a10bfddf072f060cd69b8c4ba551272b93a"; do
  set -- $p
  [ -d "$REPOS/forest/$1" ] && continue
  mkdir -p "$REPOS/forest/$1"
  curl -sf "https://registry.forest.dev/public/$3.tgz" -o "$REPOS/forest/$1.tgz"
  echo "$3  $REPOS/forest/$1.tgz" | sha256sum -c --quiet
  tar xzf "$REPOS/forest/$1.tgz" -C "$REPOS/forest/$1"
done
# caveful_games/threadpool 0.1.9 (MIT), which LimeSignal 0.2.0 (events) requires beside it, from the
# pesde registry: its repository starts at 0.2.0. The archive is checked by its SHA-256.
if [ ! -d "$REPOS/pesde/threadpool-0.1.9" ]; then
  mkdir -p "$REPOS/pesde/threadpool-0.1.9"
  curl -sf "https://registry.pesde.daimond113.com/v1/packages/caveful_games%2Fthreadpool/0.1.9/roblox/archive" -o "$REPOS/pesde/threadpool-0.1.9.tar.gz"
  echo "abc30505fcb95386aa32c746d98134b998c40b892caf3ec4bf698f17fba2e5dc  $REPOS/pesde/threadpool-0.1.9.tar.gz" | sha256sum -c --quiet
  tar xzf "$REPOS/pesde/threadpool-0.1.9.tar.gz" -C "$REPOS/pesde/threadpool-0.1.9"
fi
