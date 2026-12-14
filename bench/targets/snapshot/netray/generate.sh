#!/bin/sh
# Writes Server.luau, Client.luau and Types.luau from snapshot.idl with NetRay's own compiler, which is Luau and
# needs nothing else, run by the Luau command line.
#   sh bench/targets/snapshot/netray/generate.sh      (after research/pains/clone.sh and tools/build-luau.sh)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
REPOS=${REPOS:-/tmp/rc/repos}
WORK=$(mktemp -d)
git -C "$REPOS/AstaWasTaken_NetRay-Compile" archive bf31a77 src | tar -x -C "$WORK"
{
	echo 'local result = require("./src/Compiler").compile([==['
	cat "$HERE/snapshot.idl"
	echo ']==], "NetRay")'
	echo 'print(result[({ ... })[1]])'
} > "$WORK/generate.luau"
for side in Server Client Types; do
	{
		echo "-- Written by NetRay Compiler 0.2.1 (AstaWasTaken/NetRay-Compile, MIT) from snapshot.idl: sh generate.sh"
		(cd "$WORK" && "${RIVET_LUAU:-luau}" generate.luau -a "$(echo $side | tr "SCT" "sct")")
	} > "$HERE/$side.luau"
done
rm -rf "$WORK"
