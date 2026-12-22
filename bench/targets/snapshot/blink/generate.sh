#!/bin/sh
# Writes server.luau and client.luau from snapshot.blink with Blink's own compiler, which is Luau,
# run by the Luau command line with stand-ins for the three Lune libraries it reaches for.
#   sh bench/targets/snapshot/blink/generate.sh      (after research/pains/clone.sh and tools/build-luau.sh)
set -e
HERE=$(cd "$(dirname "$0")" && pwd)
REPOS=${REPOS:-/tmp/rc/repos}
WORK=$(mktemp -d)
git -C "$REPOS/1axen_blink" archive 86b04ef src | tar -x -C "$WORK"
mkdir "$WORK/lune"
echo '{ "aliases": { "lune": "./lune", "compiler": "./src" } }' > "$WORK/.luaurc"
# STAND-IN, for the compiler only: it reads no file and asks nothing here.
echo 'return { isFile = function() return false end, isDir = function() return true end }' > "$WORK/lune/fs.luau"
echo 'return { color = function() return "" end, style = function() return "" end, write = function() end }' > "$WORK/lune/stdio.luau"
echo 'return { exit = function(code) error("exit " .. tostring(code)) end, args = {} }' > "$WORK/lune/process.luau"
{
	echo 'local Parser, Generator = require("./src/Parser"), require("./src/Generator")'
	echo 'local ast = Parser.new("./", "snapshot.blink"):Parse([==['
	cat "$HERE/snapshot.blink"
	echo ']==])'
	echo 'print(Generator.Generate(({ ...  })[1], ast))'
} > "$WORK/generate.luau"
for side in Server Client; do
	lower=$(echo $side | tr "SC" "sc")
	{
		echo "-- Written by Blink 0.18.9 (1axen/blink, MIT) from snapshot.blink: sh generate.sh"
		(cd "$WORK" && "${ANVIL_LUAU:-luau}" generate.luau -a $side)
	} > "$HERE/$lower.luau"
done
rm -rf "$WORK"
