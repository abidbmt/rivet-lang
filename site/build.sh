#!/bin/sh
# The owner's pages, into site/build/: the playground's compiler as
# WebAssembly, the page, each game's page data and the games' Rivet files.
# and the docs. Publish the folder's five files as the artifact (site/README.md).
set -e
here=$(cd "$(dirname "$0")" && pwd)
out="$here/build"
mkdir -p "$out"
(cd "$here/playground" && cargo build -q --release --target wasm32-unknown-unknown)
cp "$here/playground/target/wasm32-unknown-unknown/release/rivet_playground.wasm" "$out/rivet.wasm"
cp "$here/page/index.html" "$out/"
(cd "$here/../compiler" && RIVET_PAGES="$out/pages.json" cargo test -q --test site)
python3 - "$here/../examples" "$out/examples.json" <<'PY'
import json, os, sys
root, dest = sys.argv[1], sys.argv[2]
games = {}
for game in sorted(os.listdir(root)):
    d = os.path.join(root, game)
    # Only games with a page open there. One with packages needs them, which
    # the playground doesn't have.
    if not os.path.isfile(os.path.join(root, "..", "site", "games", game + ".md")):
        continue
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
python3 - "$here/.." "$out/docs.json" <<'PY'
import json, os, re, sys
root, dest = sys.argv[1], sys.argv[2]
docs = os.path.join(root, "docs")
found = []
for dirpath, dirs, names in os.walk(docs):
    dirs.sort()
    for n in sorted(names):
        if n.endswith(".md"):
            found.append(os.path.relpath(os.path.join(dirpath, n), root).replace(os.sep, "/"))
def linked(readme):
    # The pages a README links, in its order.
    text = open(os.path.join(root, readme), encoding="utf-8").read()
    out = []
    for link in re.findall(r"\]\(([^)#]+\.md)", text):
        p = os.path.normpath(os.path.join(os.path.dirname(readme), link)).replace(os.sep, "/")
        if p in found + ["language.md"] and p not in out:
            out.append(p)
    return out
order = ["docs/README.md", "docs/start.md"]
for part in ("tour", "guides", "reference"):
    readme = f"docs/{part}/README.md"
    order.append(readme)
    order += [p for p in linked(readme) if p not in order and (p.startswith(f"docs/{part}/") or p == "language.md")]
    order += [f for f in found if f.startswith(f"docs/{part}/") and f not in order]
order += [f for f in ("docs/from-luau.md", "docs/errors.md") if f not in order]
order += [f for f in found if f not in order]
pages = []
for p in order:
    text = open(os.path.join(root, p), encoding="utf-8").read()
    title = next((l[2:].strip() for l in text.splitlines() if l.startswith("# ")), p)
    pages.append({"path": p, "title": title, "text": text})
json.dump(pages, open(dest, "w", encoding="utf-8"))
PY
ls -la "$out"
