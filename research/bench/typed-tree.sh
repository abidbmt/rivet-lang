#!/bin/sh
# Lays out metamethods/typed as ember installs it: the core package, with its engine package in
# packages/luau/engine, where core's .luaurc alias `@packages` looks. Nothing in either is changed.
#   sh research/bench/typed-tree.sh    (once; validators.luau mounts typed-tree/lib)
set -e
REPOS=${REPOS:-/tmp/rc/repos}
src=$REPOS/metamethods_typed/packages
out=$REPOS/typed-tree
rm -rf "$out" && mkdir -p "$out/packages/luau"
cp -r "$src/core/lib" "$src/core/.luaurc" "$src/core/LICENSE" "$out/"
cp -r "$src/engine/lib" "$out/packages/luau/engine"
