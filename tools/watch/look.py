"""Draws a game as Roblox would light it, while it is played here: `tools/look`, a program of our own.

It needs no graphics card, only a driver that does without one (`apt install mesa-vulkan-drivers`). The game's shapes come
from its `.glb` files, its materials from `place/MaterialService`, and each picture by the id that `assets.lock` keeps for
it. A picture that only Roblox has may lie anywhere under `art/` with its id for a name."""
import glob, os, re, subprocess, sys
import xml.etree.ElementTree as xml

HERE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "look")
PICTURES = (".jpg", ".jpeg", ".png")


def pictures(homes):
    """The file behind each id. An id means the same picture everywhere, so another game of ours may have it."""
    out = {}
    root = os.path.dirname(os.path.dirname(HERE))
    others = sorted(glob.glob(os.path.join(root, "examples/*")) + glob.glob(os.path.join(root, "kits/*")))
    for home in [one for one in others if one not in homes] + list(homes):
        for path in glob.glob(os.path.join(home, "art/**/*"), recursive=True):
            name, kind = os.path.splitext(os.path.basename(path))
            if name.isdigit() and kind in PICTURES:
                out[name] = path
        lock = os.path.join(home, "assets.lock")
        if os.path.exists(lock):
            for file, id in re.findall(r'^file = "([^"]+)"\nhash = "[^"]*"\nid = (\d+)', open(lock).read(), re.M):
                if file.endswith(PICTURES) and os.path.exists(os.path.join(home, file)):
                    out[id] = os.path.join(home, file)
    return out


def materials(homes):
    """What each `MaterialVariant` with pictures is: its name, their ids, how many studs each spans, laid in pieces or not."""
    for home in homes:
        for path in sorted(glob.glob(os.path.join(home, "place/MaterialService/*.rbxmx"))):
            for item in xml.parse(path).iter("Item"):
                if item.get("class") != "MaterialVariant":
                    continue
                said = {one.get("name"): "".join(one.itertext()).strip() for one in item.find("Properties")}
                ids = [re.sub(r"\D", "", said.get(f"{what}Map") or said.get(f"{what}MapContent") or "") for what in ("Color", "Normal", "Roughness")]
                if ids[0]:
                    yield [said["Name"], *ids, said.get("StudsPerTile", "8"), said.get("MaterialPattern", "0")]


def files(homes, models):
    """What `look` has to know of a game before it is played."""
    rows = [["model", name, path] for name, path in models.items()]
    rows += [["picture", id, path] for id, path in pictures(homes).items()]
    rows += [["material", *one] for one in materials(homes)]
    return "".join("Q\t" + "\t".join(row) + "\n" for row in rows)


def program():
    """The drawer, built if it is older than its text."""
    subprocess.run(["cargo", "build", "-q", "--release", "--manifest-path", os.path.join(HERE, "Cargo.toml")], check=True)
    into = os.environ.get("CARGO_TARGET_DIR") or os.path.join(HERE, "target")
    return os.path.join(into, "release/look")


class Drawing:
    """Draws every look that is asked for of a record, from when the game begins until `end`."""

    def __init__(self, record, homes, models, out, size=(1280, 720)):
        with open(record + ".files", "w") as f:
            f.write(files(homes, models))
        open(record, "w").close()
        self.out = out
        self.run = subprocess.Popen([program(), record + ".files", record, out, *map(str, size)],
                                    stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True)

    def end(self):
        """The game is over. What was drawn: [{n, t, light, spread}], and what is missing in it."""
        said, _ = self.run.communicate()
        if self.run.returncode:
            sys.exit("tools/look stopped:\n" + said)
        drawn, missing = [], set()
        for line in said.splitlines():
            word = line.split("\t")
            if word[0] == "drawn":
                drawn.append({"n": int(word[1]), "t": float(word[2]), "light": float(word[3]), "spread": float(word[4])})
            elif word[0] == "missing":
                missing.add(word[3])
        return drawn, sorted(missing)
