#!/bin/sh
# The owner's pages, into site/build/: the playground's compiler as
# WebAssembly, the page, each game's page data and the games' Rivet files.
# Publish the folder's four files as the "Rivet" artifact (site/README.md).
set -e
here=$(cd "$(dirname "$0")" && pwd)
out="$here/build"
mkdir -p "$out"
(cd "$here/playground" && cargo build -q --release --target wasm32-unknown-unknown)
cp "$here/playground/target/wasm32-unknown-unknown/release/rivet_playground.wasm" "$out/rivet.wasm"
cp "$here/page/index.html" "$here/pages.json" "$out/"
python3 - "$here/../examples" "$out/examples.json" <<'PY'
import json, os, sys
root, dest = sys.argv[1], sys.argv[2]
games = {}
for game in sorted(os.listdir(root)):
    d = os.path.join(root, game)
    # A game with packages needs them, which the playground doesn't have.
    if not os.path.isfile(os.path.join(d, "main.rivet")) or os.path.exists(os.path.join(d, "rivet.toml")):
        continue
    files = []
    for dirpath, dirs, names in os.walk(d):
        dirs[:] = [x for x in dirs if x not in ("build", "packages")]
        for n in sorted(names):
            if n.endswith(".rivet"):
                p = os.path.join(dirpath, n)
                files.append([os.path.relpath(p, d).replace(os.sep, "/"), open(p, encoding="utf-8").read()])
    games[game] = files
json.dump(games, open(dest, "w", encoding="utf-8"))
PY
ls -la "$out"
