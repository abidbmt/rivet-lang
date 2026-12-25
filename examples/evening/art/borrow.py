#!/usr/bin/env python3
"""The evening wears the farm's and the road's shapes, which are links to their files. This takes over what those
two games know of the files, their ids on Roblox and whose they are, so nothing is uploaded twice. Run it after the
farm's or the road's shapes have changed:

    python3 art/borrow.py
"""

import pathlib
import re

here = pathlib.Path(__file__).resolve().parent.parent
FROM = {"farm": "art/place/", "road": "art/valley/"}


def entries(file, kind):
    text = file.read_text() if file.exists() else ""
    return [f"[[{kind}]]" + part.rstrip() + "\n" for part in text.split(f"[[{kind}]]")[1:]]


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

locks.sort(key=lambda one: files(one)[0])
head = "# Written by rivet: each file an asset struct names, and its id on Roblox. Keep it beside rivet.toml.\n\n"
(here / "assets.lock").write_text(head + "\n".join(locks))
(here / "credits.toml").write_text("\n".join(credits))
print(f"{len(locks)} files, {len(credits)} credits")
