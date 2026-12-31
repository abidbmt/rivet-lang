"""A game copied to a folder of its own, for whoever builds, plays or changes it there.

Some files may be used in a game but not handed on, such as bought or free recordings of people: this repository is
public, so they lie in the project's folder, in private/<game>/ under the path that they have in the game. The game has
an empty one in its place, and a copy gets the real one."""

import hashlib
import os
import re
import shutil
import sys


PRIVATE = os.environ.get("RIVET_PRIVATE", "/mnt/project-files/rivet/private")


def private_files(top):
    """The files under a game's private folder, by their path in the game. `kept` holds its earlier versions."""
    found = {}
    for where, folders, files in os.walk(top):
        if where == top and "kept" in folders:
            folders.remove("kept")
        for file in files:
            path = os.path.join(where, file)
            found[os.path.relpath(path, top)] = open(path, "rb").read()
    return found


def lay_over(name, folder, version=None):
    """Lays the game's private files over the empty ones in `folder`, and says which version they are: "" where it has
    none. With a version, those of then."""
    top = os.path.join(PRIVATE, name)
    # The project's folder needs half a second to say that something isn't there, and none for a list of what is.
    if not version and os.path.isdir(PRIVATE) and name not in os.listdir(PRIVATE):
        return ""
    if version:
        top = os.path.join(top, "kept", version)
        if not os.path.isdir(top):
            raise RuntimeError(f"{top} is gone, which a place of {name} was built with")
    sums = hashlib.sha256()
    laid = False
    for file, data in sorted(private_files(top).items()):
        path = os.path.join(folder, file)
        # Code from before the game knew the file does without it.
        if os.path.exists(path):
            os.remove(path)
            with open(path, "wb") as f:
                f.write(data)
            sums.update(file.encode() + b"\0" + data)
            laid = True
    return sums.hexdigest()[:8] if laid else ""


def keep(name, version):
    """Keeps the private files of now under their version, so that a moment played with them can be opened later."""
    top = os.path.join(PRIVATE, name)
    kept = os.path.join(top, "kept", version)
    if version and not os.path.isdir(kept):
        half = f"{kept}.{os.getpid()}"
        for file, data in private_files(top).items():
            os.makedirs(os.path.dirname(os.path.join(half, file)), exist_ok=True)
            with open(os.path.join(half, file), "wb") as f:
                f.write(data)
        os.rename(half, kept)


def copy_game(game, to, leaves=("build",), private=None):
    """Its packages from folders, such as kits/valley, stay where they are and are named by their whole path. Says which
    version of its private files it got; `private` asks for one, and "" for none."""
    game, to = os.path.abspath(game), os.path.abspath(to)
    shutil.copytree(game, to, ignore=shutil.ignore_patterns(*leaves))
    for name in ("rivet.toml", "rivet.lock"):
        path = os.path.join(to, name)
        if os.path.exists(path):
            text = open(path).read()
            text = re.sub(r'"(\.\.?/[^"]*)"', lambda found: '"' + os.path.normpath(os.path.join(game, found[1])) + '"', text)
            open(path, "w").write(text)
    return "" if private == "" else lay_over(os.path.basename(game), to, private)


if __name__ == "__main__":
    print("private files:", copy_game(sys.argv[1], sys.argv[2]) or "none")
