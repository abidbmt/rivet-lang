#!/bin/sh
# Writes server.luau and client.luau from snapshot.zap with Zap's own command, built from the clone
# at the census's commit (0.6.29).
#   sh bench/targets/snapshot/zap/generate.sh      (after research/pains/clone.sh)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
REPOS=${REPOS:-/tmp/rc/repos}
WORK=$(mktemp -d)
git -C "$REPOS/red-blox_zap" archive 8cd17ab | tar -x -C "$WORK"
(cd "$WORK" && cargo build --release -q -p cli)
"$WORK/target/release/zap" "$HERE/snapshot.zap"
rm -rf "$WORK"
