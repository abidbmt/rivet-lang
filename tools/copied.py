"""A game copied to a folder of its own, for whoever builds, plays or changes it there."""

import os
import re
import shutil


def copy_game(game, to, leaves=("build",)):
    """Its packages from folders, such as kits/valley, stay where they are and are named by their whole path."""
    game, to = os.path.abspath(game), os.path.abspath(to)
    shutil.copytree(game, to, ignore=shutil.ignore_patterns(*leaves))
    for name in ("rivet.toml", "rivet.lock"):
        path = os.path.join(to, name)
        if os.path.exists(path):
            text = open(path).read()
            text = re.sub(r'"(\.\.?/[^"]*)"', lambda found: '"' + os.path.normpath(os.path.join(game, found[1])) + '"', text)
            open(path, "w").write(text)
