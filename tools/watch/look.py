"""Draws a game as Roblox would light it, while it is played here: `tools/look`, a program of our own.

It needs no graphics card, only a driver that does without one (`apt-get update && apt-get install -y mesa-vulkan-drivers`).
The game's shapes come from its `.glb` files, its materials from `place/MaterialService`, and each picture by the id that
`assets.lock` keeps for it. A picture that only Roblox has may lie anywhere under `art/` with its id for a name.

It also guesses how long a graphics card draws a view, from what `tools/look` counted in it. `python3 tools/watch/look.py`
says how far off that is: each of seven games guessed from the six others."""
import csv, glob, os, re, subprocess, sys
import xml.etree.ElementTree as xml
import shapes

HERE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "look")
PICTURES = (".jpg", ".jpeg", ".png")


def pictures(homes):
    """The file behind each id. An id means the same picture everywhere, so another game of ours may have it."""
    out = {os.path.splitext(name)[0]: os.path.join(shapes.PICTURES, name) for name in os.listdir(shapes.PICTURES)}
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


def from_roblox(homes):
    """The shapes of each `.rbxm` that an asset struct names, as `shapes.py` fetched them. Without them the drawer says what is missing."""
    for home in homes:
        for path in sorted(glob.glob(os.path.join(home, "*.rivet"))):
            for struct, body in re.findall(r"asset struct (\w+) \{\n(.*?)\n\}", open(path).read(), re.S):
                for file, field in re.findall(r'@file\("([^"]+\.rbxm)"[^)]*\)\s+(\w+):', body):
                    if os.path.exists(at := shapes.lies(os.path.join(home, file))):
                        yield [f"{struct}/{field}", at]


# Roblox's own pictures, as the owner brought them: only for laying our drawing beside Roblox's. They belong to Roblox, so they
# lie outside this repository, which is public, and go into no game and no page.
THEIRS = os.environ.get("LOOK_THEIRS", "/mnt/project-files/anvil/theirs/drawn")


def brought():
    """Those of Roblox's own pictures that are on this machine, by the address that a game has for them. None on GitHub's machines."""
    found = sorted(glob.glob(os.path.join(THEIRS, "textures/**/*.png"), recursive=True))
    named = {"rbxasset://" + os.path.relpath(path, THEIRS)[: -len(".png")].replace(os.sep, "/"): path for path in found}
    # What flies is written down by its bare name (`fire_main`).
    return {os.path.basename(name) if "/particles/" in name else name: path for name, path in named.items()}


DICE = os.path.join(THEIRS, "noise.png")


def has_dice():
    return os.path.exists(DICE)


def own_materials():
    """The small picture of dice that says how a material lies that nobody shall see repeat. And Roblox's own concrete and slate, but
    only for a drawing with what was read off Roblox's pictures (`LOOK_MEASURED`): without it nobody knows where a piece begins, and
    it stays plain."""
    if not has_dice():
        print(f"This machine has no pictures of Roblox's own ({DICE}): what lies scattered repeats, and concrete and slate stay plain, so don't compare it with a drawing that has them", file=sys.stderr)
        return []
    if not os.environ.get("LOOK_MEASURED"):
        return [["field", DICE]]
    three = {name: [os.path.join(THEIRS, f"materials/{name.lower()}-{what}.png") for what in ("color", "bumps", "rough")] for name in ("Concrete", "Slate")}
    if missing := [path for path in sum(three.values(), []) if not os.path.exists(path)]:
        print(f"This machine has no pictures of Roblox's own ({missing[0]}): concrete and slate stay plain, so don't compare it with a drawing that has them", file=sys.stderr)
        return [["field", DICE]]
    rows = [["field", DICE]]
    for name, paths in three.items():
        rows += [["picture", path, path] for path in paths] + [["material", name, *paths, "8", "bands"]]
    return rows


def files(homes, models):
    """What `look` has to know of a game before it is played."""
    rows = [["model", name, path] for name, path in {**models, **dict(from_roblox(homes))}.items()]
    rows += [["picture", id, path] for id, path in {**pictures(homes), **brought()}.items()]
    rows += [["material", *one] for one in materials(homes)]
    rows += own_materials()
    return "".join("Q\t" + "\t".join(row) + "\n" for row in rows)


def program():
    """The drawer, built if it is older than its text."""
    subprocess.run(["cargo", "build", "-q", "--release", "--manifest-path", os.path.join(HERE, "Cargo.toml")], check=True)
    into = os.environ.get("CARGO_TARGET_DIR") or os.path.join(HERE, "target")
    return os.path.join(into, "release/look")


def counted(path):
    """What a view asks of a graphics card, from what the drawer counted: triangles by what they are for, without those that
    Roblox leaves out (`look/src/hidden.rs`), and dots of what has holes or lets one see through it: glass, smoke and leaves."""
    of = {word[0]: [int(n) for n in word[1:]] for word in (line.split("\t") for line in open(path))}
    corners = lambda *kinds: sum(of.get(kind, [0])[0] for kind in kinds) / 3
    of["glass"] = [a + b // 2 for a, b in zip(of.get("glass", [0] * 3), of.get("panes", [0] * 3))]  # panes are drawn twice here
    return {"solid": corners("seen", "leaves", "glass", "smoke") - corners("hidden"), "ground": corners("ground"),
            "shadows": corners("sun"), "lamps": corners("all lamps"),
            "soft": sum(of.get(kind, [0, 0, 0])[2] for kind in ("glass", "smoke", "leaves"))}


def asked_of_the_card(row):
    """1, for what each picture costs, however little is on it; its triangles; those in shadows that are drawn again; its dots
    that one sees through. All but the first in millions. Roblox draws far ground with fewer triangles than we do, and what a
    lamp sees too."""
    of = {kind: float(row[kind] or 0) for kind in ("solid", "ground", "shadows", "lamps", "soft")}
    return [1, (of["solid"] + min(of["ground"], 150e3)) / 1e6, (of["shadows"] + 0.78 * of["lamps"]) / 1e6, of["soft"] / 1e6]


def measured():
    """How long the card of the owner's PC took for a view in the app, how many triangles Roblox itself counted there, and what our
    own drawer counts: the six views of our seven games (29 December 2026), and of a forest of 30,000 trees and a dense city
    (31 December, `trials/forest` of the private repository). The dots of leaves in our games were
    counted again on 31 December, when the drawer began to draw leaves once and not twice; the forest's and the city's weren't. Our count of the city isn't kept, since its cars were made anew."""
    return list(csv.DictReader(open(os.path.join(HERE, "prices.tsv")), delimiter="\t"))


def really_asked(row):
    """The same with the triangles that Roblox counted: from these the prices are learned."""
    return [1, float(row["roblox"]) / 1e6, *asked_of_the_card(row)[2:]]


def prices(rows):
    """What one of each costs, in milliseconds: those that are the least off in all of these views, each as a share."""
    import numpy as np

    took = np.array([float(row["ms"]) for row in rows])
    asked = np.array([really_asked(row) for row in rows])
    return np.linalg.lstsq(asked / took[:, None], np.ones(len(rows)), rcond=None)[0]


def how_far_off(rows):
    """Each place guessed with prices that are learned from all others: by how much each of its views is off, as a share."""
    off = {}
    for game in dict.fromkeys(row["game"] for row in rows):
        others = prices([row for row in rows if row["game"] != game])
        off[game] = [float(others @ (asked_of_the_card(row) if row["solid"] else really_asked(row))) / float(row["ms"]) - 1
                     for row in rows if row["game"] == game]
    return off


def card_takes(paths):
    """How many milliseconds a picture of each counted view would take."""
    each = prices(measured())
    return [float(each @ asked_of_the_card(counted(path))) for path in paths]


def read_past(missing):
    """What a picture was drawn without, each with the reason why that is known (`look/missing.tsv`). Anything else stops here,
    and no picture comes out: for a day "missing Weapon/carbine" stood under each picture of the farm, and nobody read it."""
    known = {row[0]: row[1] for row in csv.reader(open(os.path.join(HERE, "missing.tsv")), delimiter="\t")}
    whole = {one: next((name for name in (one, one.split("|")[0]) if name in known), None) for one in missing}
    if unknown := sorted(one for one, name in whole.items() if name is None):
        sys.exit("Not drawn, since its file isn't here: " + ", ".join(unknown) + ".\nBring the file, or write into tools/look/missing.tsv why it may be missing and what one sees instead.")
    return [f"{name}: {known[name]}" for name in sorted(set(whole.values()))]


def missing_in(said):
    """The names after `missing` in what the drawer printed."""
    return {line.split("\t")[3] for line in said.splitlines() if line.startswith("missing\t")}


class Drawing:
    """Draws every look that is asked for of a record, from when the game begins until `end`."""

    def __init__(self, record, homes, models, out, size=(1280, 720)):
        with open(record + ".files", "w") as f:
            f.write(files(homes, models))
        open(record, "w").close()
        self.out = out
        self.run = subprocess.Popen([program(), record + ".files", record, out, *map(str, size)],
                                    stdin=subprocess.PIPE, stdout=subprocess.PIPE, text=True, env={**os.environ, "LOOK_COUNT": "1"},
                                    # The game goes first: it runs on one core, and until its first picture nothing else can go on.
                                    preexec_fn=lambda: os.nice(10))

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
        return drawn, read_past(missing)


def main():
    rows = measured()
    each = prices(rows)
    print(f"A picture costs {each[0]:.2f} ms, a million triangles {each[1]:.2f} ms, a million of them in shadows {each[2]:.2f} ms, "
          f"a million dots that one sees through {each[3]:.2f} ms.")
    off = how_far_off(rows)
    for game, views in off.items():
        print(f"  {game}, guessed from the others: {100 * sum(views) / len(views):+.0f} %, a view {100 * sum(map(abs, views)) / len(views):.0f} % off")
    all_of = [abs(one) for views in off.values() for one in views]
    print(f"In the mean a view is {100 * sum(all_of) / len(all_of):.0f} % off.")


if __name__ == "__main__":
    main()
