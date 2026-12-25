#!/usr/bin/env python3
"""The evening wears the farm's shapes, which are links to its files. This takes over what the farm knows
of the files, their ids on Roblox and whose they are, so nothing is uploaded twice. Run it after its shapes have changed:

    python3 art/borrow.py
"""

import pathlib
import re

here = pathlib.Path(__file__).resolve().parent.parent
FROM = {"farm": "art/place/"}


def entries(file, kind):
    text = file.read_text() if file.exists() else ""
    return [part.rstrip() + "\n" for part in re.split(r"^(?=\[\[)", text, flags=re.M) if part.startswith(f"[[{kind}]]")]


def files(entry):
    return re.findall(r'"([^"]+)"', re.search(r"^files? = (\[.*?\]|\".*?\")", entry, re.M | re.S)[1])


def borrowed(name):
    return any(name.startswith(start) for start in FROM.values())


locks = [one for one in entries(here / "assets.lock", "asset") if not borrowed(files(one)[0])]
credits = [one for one in entries(here / "credits.toml", "credit") if not any(borrowed(name) for name in files(one))]

for game, start in FROM.items():
    there = here.parent / game
    locks += [one for one in entries(there / "assets.lock", "asset") if files(one)[0].startswith(start)]

    for one in entries(there / "credits.toml", "credit"):
        wanted = [name for name in files(one) if name.startswith(start)]

        if wanted:
            listed = "files = [" + ", ".join(f'"{name}"' for name in wanted) + "]"
            credits.append(re.sub(r"^files = \[.*?\]", lambda _: listed, one, count=1, flags=re.M | re.S))

# How many triangles each shape on Roblox has, by its id.
meshes = sorted({one for game in (here, *(here.parent / name for name in FROM)) for one in entries(game / "assets.lock", "mesh")})
locks.sort(key=lambda one: files(one)[0])
head = "# Written by rivet: each file an asset struct names, and its id on Roblox. Keep it beside rivet.toml.\n\n"
(here / "assets.lock").write_text(head + "\n".join(locks + meshes))
(here / "credits.toml").write_text("\n".join(credits))
print(f"{len(locks)} files, {len(credits)} credits")
