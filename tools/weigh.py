#!/usr/bin/env python3
"""What a game gives Roblox to draw, weighed here, without Studio or anybody's computer.

    python3 tools/weigh.py examples/farm
    python3 tools/weigh.py examples/farm --play first --seconds 60 --top 40
    python3 tools/weigh.py examples/farm --views      what Roblox draws of it in each of the game's six views

The game runs on Rivet's stand-in server with one player, as `watch.py` plays it, and what that player's side holds is
counted: parts, shapes, triangles, and what throws a shadow. Then it names what costs and that nobody can see:

- a shape that stands twice in the very same place,
- one shape that came in under two names or files, which Roblox then loads, keeps and draws apart,
- a part that throws a shadow no light reaches: all of it lies in another's shadow from the sun, and no lamp that throws
  shadows is near, so its own changes nothing.

It says nothing of the look, and nothing of speed: how long a frame takes only a real computer can say.
A model from Roblox (`.rbxm`) has no shape in the game's files, so its triangles are not counted; it says how many.

All that is for the whole of a player's side, whichever way one looks. With `--views` it counts what Roblox itself counts
for a view, `Stats.SceneTriangleCount` and `Stats.SceneDrawcallCount`, and lays Studio's own numbers beside it
(`watch/studio.tsv`: five rounds on 29 December 2026, 2560 x 1440, graphics level 21). Shadows are counted apart, by Roblox
too. What it leaves out was read off those 42 views:

- what lies outside the view: a part's box, against the four sides of the view, each by itself. The racer comes out to the
  triangle with it, and 13 % too low when two boxes are left out that pass each side but not all of them together,
- what stands behind something: the rectangle round its box lies wholly behind what is nearer. "Highly detailed meshes or
  parts that are small on screen" hide nothing, says Roblox (devforum.roblox.com/t/3300953). So a plain block hides others
  from 0.3 % of the picture on, and a mesh of at most 1,400 triangles from a fifth of it on. What has bones is never hidden.
  A mesh of 1,324 triangles hides much in the racer, and one of 2,240 there nothing.

Draw calls have no such rule that holds, so that count is a guess, fitted to the same 42 views: at most `TOGETHER` parts of one
shape, material and picture in one call, one for each kind among what is seen through, from far to near, one for a picture of
flat stains, one for a beam, and the ground by `EACH_GROUND`. It is 6 to 9 % off in the racer, the evening and on the road, about
25 % in the farm, the crypt and the flight, and 48 % in the depot, whose fog it takes for a few calls and Roblox for fifty more.

Not known from here: how coarse Roblox draws far `Terrain` (it counts as `GROUND` at most, fitted to the evening alone), how
many particles there are, and what has bones and is outside the view: in the crypt Roblox counts knights that nobody sees, and
from round to round exactly one or two more of them.
"""
import argparse, collections, csv, hashlib, json, math, os, re, struct, sys

import numpy as np

import watch
from look import read_past
from see_through import KINDS, WIDE

# A sunbeam every so many studs, or so many beams at most: finer takes longer and finds a little more.
STEP = 0.08
BEAMS = 40_000_000
# How far under another's surface a part has to lie, in studs, before its shadow counts as hidden.
UNDER = 0.06
# What hides others, as shares of the picture and in triangles, and how finely that picture is drawn here.
PLAIN, WIDE_MESH, SIMPLE, FINE = 0.003, 0.2, 1400, (240, 135)
# The most triangles that Roblox draws of a game's `Terrain`. The evening's has three million.
GROUND = 190_000
# How many parts that are alike share a draw call at most, and how many triangles of ground.
TOGETHER, EACH_GROUND = 64, 1600
SOLID = {"Block": 12, "Wedge": 8, "WedgePart": 8, "CornerWedgePart": 6}


def stem(name):
    """Blender calls the second Chair `Chair.001`."""
    return re.sub(r"\.\d+(?=/|$)", "", name)


class Shape:
    """One mesh as it lies on its part: corners from -0.5 to 0.5, three to a triangle, and `middle`, where that lies in the file."""

    def __init__(self, corners, box, material, solid, middle):
        self.corners, self.box, self.material, self.solid, self.middle = corners, box, material, solid, middle
        self.triangles = len(corners)
        laid = np.round(corners.reshape(-1, 9) * 2000).astype(np.int32)
        self.sign = hashlib.sha1(laid[np.lexsort(laid.T)].tobytes() + np.round(box * 100).astype(np.int32).tobytes()).hexdigest()[:12]


def shapes_of(path, model):
    """Every mesh of a .glb by the names above it and which of those it is, as `watch/seen-files.luau` marks them."""
    data = open(path, "rb").read()
    long = struct.unpack("<I", data[12:16])[0]
    told, bulk = json.loads(data[20:20 + long]), data[28 + long:]

    def values(i):
        a = told["accessors"][i]
        view, kind, wide = told["bufferViews"][a["bufferView"]], np.dtype(KINDS[a["componentType"]]), WIDE[a["type"]]
        start, step = view.get("byteOffset", 0) + a.get("byteOffset", 0), view.get("byteStride", kind.itemsize * wide)
        rows = np.lib.stride_tricks.as_strided(np.frombuffer(bulk, np.uint8, offset=start), (a["count"], kind.itemsize * wide), (step, 1))
        out = np.ascontiguousarray(rows).view(kind).reshape(-1, wide)
        return out / np.iinfo(kind).max if a.get("normalized") else out

    def local(node):
        if "matrix" in node:
            return np.array(node["matrix"], float).reshape(4, 4).T
        x, y, z, w = node.get("rotation", [0, 0, 0, 1])
        m = np.eye(4)
        m[:3, :3] = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                              [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                              [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) * node.get("scale", [1, 1, 1])
        m[:3, 3] = node.get("translation", [0, 0, 0])
        return m

    half, found, count, kept = np.diag([-1.0, 1, -1, 1]), {}, collections.Counter(), {}

    def add(name, world, one):
        if one.get("mode", 4) != 4:
            return
        count[name] += 1
        # A part stands as its node is turned; the size is the part's own.
        own = (half @ world @ half)[:3, :3]
        x = own[:, 0] / np.linalg.norm(own[:, 0])
        y = own[:, 1] - x * (own[:, 1] @ x)
        y /= np.linalg.norm(y)
        axes = np.array([x, y, np.cross(x, y)])
        turned = axes @ (half @ world)[:3, :3]
        key = (id(one), np.round(turned, 4).tobytes())
        if key not in kept:
            place = values(one["attributes"]["POSITION"]).astype(float) @ turned.T
            order = values(one["indices"]).ravel().astype(int) if "indices" in one else np.arange(len(place))
            low, top = place.min(0), place.max(0)
            box = np.maximum(top - low, 1e-6)
            stuff = told["materials"][one["material"]] if "material" in one else {}
            kept[key] = Shape(((place - (low + top) / 2) / box)[order].reshape(-1, 3, 3), box, stuff.get("name", ""),
                              stuff.get("alphaMode", "OPAQUE") == "OPAQUE", (low + top) / 2)
        found[f"{model}|{name}|{count[name]}"] = kept[key]

    nodes = told["nodes"]

    def shows(i):
        return "mesh" in nodes[i] or any(shows(k) for k in nodes[i].get("children", []))

    def walk(i, above, up):
        node = nodes[i]
        world, name = up @ local(node), above + node.get("name", "")
        if "mesh" in node:
            parts = told["meshes"][node["mesh"]]["primitives"]
            for k, one in enumerate(parts):
                add(name if len(parts) == 1 else f"{name}/{told['materials'][one['material']]['name'] if 'material' in one else f'Part{k + 1}'}", world, one)
        for k in node.get("children", []):
            walk(k, name + "/", world)

    tops, world = told["scenes"][told.get("scene", 0)]["nodes"], np.eye(4)
    while len(tops) == 1 and "mesh" not in nodes[tops[0]] and shows(tops[0]) and nodes[tops[0]].get("children"):
        world, tops = world @ local(nodes[tops[0]]), nodes[tops[0]]["children"]
    for i in tops:
        walk(i, "", world)
    return found


BLOCK = np.array([[[a, b, c] for a, b, c in t] for t in (
    lambda p: [(p[i], p[j], p[k]) for f in ((0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)) for i, j, k in ((f[0], f[1], f[2]), (f[0], f[2], f[3]))])(
    [(x, y, z) for x in (-0.5, 0.5) for y in (-0.5, 0.5) for z in (-0.5, 0.5)])], float)


class Part:
    def __init__(self, words, shapes):
        self.id, at, size, self.kind, self.mesh, self.stuff, clear, cast, solid, self.name = words
        at = np.array(at.split(), float)
        self.at, self.turn, self.size = at[:3], at[3:].reshape(3, 3), np.array(size.split(), float)
        self.clear, self.cast, self.collides = float(clear), cast == "1", solid == "1"
        # What has bones stands otherwise than in its file: it counts, and is asked for no shadow.
        self.bends, self.mesh = self.mesh.startswith("skin:"), self.mesh.removeprefix("skin:")
        self.shape = shapes.get(self.mesh)
        self.triangles = self.shape.triangles if self.shape else SOLID.get(self.kind, 0)
        self.known = self.shape is not None or self.kind == "Block"

    @property
    def called(self):
        return stem(self.mesh.split("|")[1]) if self.shape else f"{self.kind} of {self.stuff}"

    @property
    def hides(self):
        return self.known and not self.bends and self.clear < 0.01 and (self.shape is None or self.shape.solid)

    def corners(self):
        return ((self.shape.corners if self.shape else BLOCK) * self.size) @ self.turn + self.at


class Eye:
    """Where a view is taken from, as `watch/still.luau` writes it down."""

    def __init__(self, said):
        n = np.array(said.split(), float)
        self.at, self.right, self.up = n[:3], n[3:6], n[6:9]
        self.back = np.cross(self.right, self.up)
        self.high = math.tan(math.radians(n[9]) / 2)
        self.wide = self.high * n[10] / n[11]
        self.sides = [-self.back, *(-self.back * far + way for far, way in (
            (self.wide, self.right), (self.wide, -self.right), (self.high, self.up), (self.high, -self.up)))]

    def meets(self, part):
        """Whether its box is in the view, asked of each side by itself."""
        away = part.at - self.at
        return all(away @ side > -(np.abs(part.turn @ side) * part.size).sum() / 2 for side in self.sides)

    def frame(self, part):
        """How near its box comes, and the rectangle round it, from 0 to 1. None if it reaches behind the eye."""
        corners = (np.array([(x, y, z) for x in (-0.5, 0.5) for y in (-0.5, 0.5) for z in (-0.5, 0.5)]) * part.size) @ part.turn + part.at - self.at
        far = -(corners @ self.back)
        if far.min() < 0.1:
            return None
        x, y = corners @ self.right / far / self.wide, -(corners @ self.up) / far / self.high
        return far.min(), *np.clip([x.min() / 2 + 0.5, x.max() / 2 + 0.5, y.min() / 2 + 0.5, y.max() / 2 + 0.5], 0, 1)

    def depth(self, triangles):
        """How far away the first thing is in each dot of a small picture."""
        from embreex.mesh_construction import TriangleMesh
        from embreex.rtcore_scene import EmbreeScene

        across, down = FINE
        x, y = np.meshgrid(((np.arange(across) + 0.5) / across * 2 - 1) * self.wide, (1 - (np.arange(down) + 0.5) / down * 2) * self.high)
        ways = (x[..., None] * self.right + y[..., None] * self.up - self.back).reshape(-1, 3).astype(np.float32)
        scene = EmbreeScene()
        kept = TriangleMesh(scene, triangles.astype(np.float32))  # noqa: F841, the scene needs it alive
        met = scene.run(np.repeat(self.at[None].astype(np.float32), len(ways), 0), ways, dists=np.full(len(ways), 1e6, np.float32), output=True)
        return np.where(met["primID"] >= 0, met["tfar"], np.inf).reshape(down, across)

    def sees(self, parts):
        """Those that Roblox draws: in the view, and not behind something plain."""
        parts = [p for p in parts if self.meets(p)]
        frames = [self.frame(p) for p in parts]
        share = [1 if f is None else (f[2] - f[1]) * (f[4] - f[3]) for f in frames]
        hide = [p for p, large in zip(parts, share) if not p.bends and p.clear <= 0.02 and (
            p.kind == "Block" and large >= PLAIN if p.shape is None else p.shape.solid and p.triangles <= SIMPLE and large >= WIDE_MESH)]
        if not hide:
            return parts
        depth, (across, down) = self.depth(np.concatenate([p.corners() for p in hide])), FINE

        def hidden(frame):
            if frame is None:
                return False
            near, left, right, top, low = frame
            behind = depth[int(top * down):math.ceil(low * down), int(left * across):math.ceil(right * across)]
            return behind.size > 0 and bool((behind < near).all())

        return [p for p, frame in zip(parts, frames) if p.bends or not hidden(frame)]


def read(record, shapes):
    """The last two looks at the player's side, ten seconds apart."""
    looks, now = [], None
    for line in open(record, errors="replace"):
        kind, *rest = line.rstrip("\n").split("\t")
        if kind == "T":
            now = {"parts": {}, "kinds": {}, "lamps": []}
        elif kind == "L":
            now["sun"] = float(rest[0]), float(rest[1])
        elif kind == "P":
            now["parts"][rest[0]] = Part(rest, shapes)
        elif kind == "S":
            now["lamps"].append((np.array(rest[0].split(), float), float(rest[1])))
        elif kind == "K":
            now["kinds"][rest[0]] = int(rest[1])
        elif kind == "!":
            print("the recorder: " + rest[0])
        elif kind == "E":
            looks.append(now)
    return looks


def to_the_sun(clock, latitude):
    """The way to Roblox's sun, as its own `GetSunDirection` says it (asked of a real server on 25 December 2026)."""
    hour, tilt = clock * math.pi / 12, math.radians(latitude - 23.5)
    way = np.array([math.sin(hour) * math.cos(tilt), -math.cos(hour) * math.cos(tilt), math.sin(tilt)])
    return way if way[1] > 0 else -way  # by night the moon shines from the other side


def spread(corners, step):
    """Points over the triangles, no more than `step` apart, and which triangle each is of."""
    a, b, c = corners[:, 0], corners[:, 1], corners[:, 2]
    long = np.sqrt(np.maximum(np.maximum(((b - a) ** 2).sum(1), ((c - a) ** 2).sum(1)), ((c - b) ** 2).sum(1)))
    cuts = np.maximum(np.ceil(long / step).astype(int), 1)
    for n in np.unique(cuts):
        own = np.flatnonzero(cuts == n)
        i, j = np.meshgrid(np.arange(n + 1), np.arange(n + 1), indexing="ij")
        keep = i + j <= n
        i, j = i[keep] / n, j[keep] / n
        for k in range(0, len(own), max(1, 2_000_000 // len(i))):
            t = own[k:k + max(1, 2_000_000 // len(i))]
            yield t, (a[t, None] * (1 - i - j)[None, :, None] + b[t, None] * i[None, :, None] + c[t, None] * j[None, :, None])


def unlit(parts, still, way, lamps):
    """The parts whose every point lies in the shadow of others that stay where they are, and that no lamp reaches."""
    side = np.cross(way, [0, 0, 1.0])
    side /= np.linalg.norm(side)
    flat = np.stack([side, np.cross(way, side)])
    casts = [p for p in parts if p.cast and p.known and not p.bends and p.clear < 0.99]
    if not casts:
        return []
    mids = np.array([flat @ p.at for p in casts])
    reach = np.array([np.linalg.norm(p.size) / 2 for p in casts])
    low, top = (mids - reach[:, None]).min(0) - 1, (mids + reach[:, None]).max(0) + 1
    step = max(STEP, math.sqrt((top - low).prod() / BEAMS))
    wide, high = (int(v) + 1 for v in (top - low) / step)
    first = np.full(wide * high, -np.inf, np.float32)

    def cells(points):
        at = (points @ flat.T - low) / step
        return at[..., 0].astype(np.int64) * high + at[..., 1].astype(np.int64), (points @ way).astype(np.float32)

    for p in casts:
        if p.hides and p.id in still:
            for _, points in spread(p.corners(), step * 0.7):
                cell, near = cells(points.reshape(-1, 3))
                np.maximum.at(first, cell, near)
    # What hides has to do so with a cell to spare all around: the least of each cell and its eight neighbours.
    first = first.reshape(wide, high)
    for axis in (0, 1):
        least = first.copy()
        cut = [slice(None), slice(None)]
        for one, other in ((slice(1, None), slice(None, -1)), (slice(None, -1), slice(1, None))):
            here, there = list(cut), list(cut)
            here[axis], there[axis] = one, other
            np.minimum(least[tuple(here)], first[tuple(there)], out=least[tuple(here)])
        first = least
    first = first.ravel()
    out = []
    for p in casts:
        if p.id in still and all(np.linalg.norm(p.at - at) > far + np.linalg.norm(p.size) / 2 for at, far in lamps):
            for _, points in spread(p.corners(), step):
                cell, near = cells(points.reshape(-1, 3))
                if (first[cell] < near + UNDER).any():
                    break
            else:
                out.append(p)
    return out


def table(rows, heads):
    rows = [heads, *rows]
    wide = [max(len(str(r[i])) for r in rows) for i in range(len(heads))]
    return "\n".join("  ".join(str(c).ljust(w) if i == 0 else str(c).rjust(w) for i, (c, w) in enumerate(zip(r, wide))).rstrip() for r in rows)


class Made:
    """A shape that the game made itself, from a line of the record."""
    solid = True

    def __init__(self, words):
        sides = [[float(v) for v in side.split()] for side in words.split(",") if side]
        self.corners = np.array([[side[k:k + 3] for k in range(0, len(side), len(side) // 3)] for side in sides if side]).reshape(-1, 3, 3)
        self.triangles, self.sign = len(self.corners), hashlib.sha1(words.encode()).hexdigest()[:12]


def met(beam, eye):
    """Whether any of a beam lies in the view."""
    first, last, how = beam.split("\t")[:3]
    line = np.linspace(*(np.array(end.split(), float)[:3] for end in (first, last)), 33) - eye.at
    wide = max(map(float, how.split()[:2])) / 2
    return bool(np.all([line @ side > -wide for side in eye.sides], axis=0).any())


def drawn_in(parts, eye):
    """In how many calls. Parts of one shape, material and picture share one, `TOGETHER` at most. What is seen through is drawn
    one behind the other, so there a call ends where the next is another kind. Flat stains cost no more than one for each picture."""
    alike = lambda p: (p.shape.sign if p.shape else p.kind, p.stuff, p.wears)
    clear = sorted((p for p in parts if p.clear > 0.02), key=lambda p: -np.linalg.norm(p.at - eye.at))
    solid = [p for p in parts if p.clear <= 0.02]
    stains = [p for p in solid if p.shape and not p.shape.solid and p.size.min() < 0.01 * np.linalg.norm(p.size)]
    apart = {id(p) for p in stains}
    counts = collections.Counter(alike(p) for p in solid if id(p) not in apart)
    return (sum(math.ceil(n / TOGETHER) for n in counts.values()) + len({(p.shape.material, p.wears) for p in stains})
            + sum(k == 0 or alike(p) != alike(clear[k - 1]) for k, p in enumerate(clear)))


def views(game, again):
    """What Roblox draws of a game in each of its six views, beside what it said itself."""
    import still

    record = os.path.join(watch.CACHE, os.path.basename(game)) + ".seen"
    if not again:
        record = still.ours(game)
    shapes = {}
    for _, what, name, path in (line.rstrip("\n").split("\t", 3) for line in open(record + ".files") if line.startswith("Q\tmodel\t")):
        if path.endswith(".glb"):
            shapes |= shapes_of(path, name)
    looks, said = still.moments(record)
    ground = 0
    for line in looks[max(looks)]["stays"]:
        word = line.rstrip("\n").split("\t")
        if word[0] == "M":
            shapes[word[1]] = Made(word[2])
        elif word[0] == "H":
            ground += word[3].count(",") + 1

    def part(id, at, size, kind, mesh, stuff, clear, name, wears, skin=False):
        n = np.array(at.split(), float)
        one = Part((id, " ".join(map(str, [*n, *np.cross(n[3:6], n[6:9])])), size, kind, ("skin:" if skin else "") + mesh.replace(" from both sides", ""),
                    stuff, clear, "1", "0", name), shapes)
        one.wears = wears
        return one

    real = {int(row["view"]): row for row in csv.DictReader(open(os.path.join(watch.HERE, "studio.tsv")), delimiter="\t") if row["game"] == os.path.basename(game)}
    rows, off, strange = [], [], set()
    for n, which in enumerate(sorted(looks), 1):
        look, eye = looks[which], Eye(next(line[2:] for line in said[which] if line.startswith("C ")))
        parts = []
        for id, (at, about) in look["parts"].items():
            size, _, clear, kind, mesh, stuff, name, _, variant, wears, *_ = about.split("\t")
            parts.append(part(id, at, size, kind, mesh, variant or stuff, clear, name, wears))
        for line in look["J"]:
            id, mesh, at, size, _, wears, _, clear, *_ = line.split("\t")
            parts.append(part(id, at, size, "Mesh", mesh, "", clear, mesh, wears, skin=True))
        parts = [p for p in parts if p.clear < 0.99]
        there = [p for p in parts if eye.meets(p)]
        strange |= {p.kind + (" " + p.mesh if p.mesh else "") for p in there if not p.triangles}
        drawn, beams = eye.sees(parts), [beam for beam in look["L"] if met(beam, eye)]
        count = sum(p.triangles for p in drawn) + min(ground, GROUND) + sum(2 * int(beam.split("\t")[2].split()[4]) for beam in beams)
        calls = drawn_in(drawn, eye) + len(beams) + min(ground, GROUND) // EACH_GROUND + 4
        row = [str(n), f"{sum(p.triangles for p in there):,}", f"{count:,}"]
        if n in real:
            draws, threes = float(real[n]["draws"]), float(real[n]["triangles"])
            off.append((count / threes - 1, calls / draws - 1))
            rows.append([*row, f"{threes:,.0f}", f"{100 * off[-1][0]:+.0f} %", str(calls), f"{draws:.0f}", f"{100 * off[-1][1]:+.0f} %"])
        else:
            rows.append([*row, "", "", str(calls), "", ""])
    print(table(rows, ("view", "in the view", "triangles", "Studio's", "off", "draw calls", "Studio's", "off")))
    if strange:
        print(f"{len(strange)} kinds have no shape here, so the numbers above are too low: " + ", ".join(sorted(strange)[:8]))
    if off:
        print("In the mean {:.0f} % off in triangles and {:.0f} % in draw calls.".format(*(100 * np.abs(off).mean(0))))


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--play", help="`first`, or a file, as in watch.py")
    ask.add_argument("--seconds", type=int, default=32)
    ask.add_argument("--top", type=int, default=25)
    ask.add_argument("--again", action="store_true", help="weigh what the last run left, without playing")
    ask.add_argument("--views", action="store_true", help="what Roblox draws in each of the game's six views, in triangles and draw calls")
    ask = ask.parse_args()
    game = os.path.abspath(ask.game)
    if ask.views:
        return views(game, ask.again)
    folder = os.path.join(watch.CACHE, os.path.basename(game))
    record = folder + ".weighed"
    if not ask.again:
        play = ask.play
        if play and not os.path.exists(play):
            play = os.path.join(watch.HERE, f"{os.path.basename(game)}-{play}.rivet")
        os.makedirs(watch.CACHE, exist_ok=True)
        folder = watch.copy_of(game, play, ask.seconds)
        if os.path.exists(record):
            os.remove(record)
        os.environ["WATCH_BY"] = "weighed.luau"
        said = watch.play_it(folder, record)
        if not os.path.exists(record) or os.path.getsize(record) == 0:
            sys.exit("the player's side didn't run:\n" + said[-3000:])
    shapes = {}
    for model, path in watch.models(folder).items():
        shapes |= shapes_of(path, model)
    looks = read(record, shapes)
    if not looks:
        sys.exit("the game ended before the first look, ten seconds in")
    last, before = looks[-1], looks[-2] if len(looks) > 1 else looks[-1]
    parts = [p for p in last["parts"].values() if p.clear < 0.99]
    still = {p.id for p in parts if (o := before["parts"].get(p.id)) and np.abs(o.at - p.at).max() < 1e-3 and np.abs(o.turn - p.turn).max() < 1e-4}

    total, shadow = sum(p.triangles for p in parts), sum(p.triangles for p in parts if p.cast)
    print(f"{len(parts):,} parts in sight, {total:,} triangles; {sum(p.cast for p in parts):,} parts throw a shadow, {shadow:,} triangles; "
          f"{sum(p.collides for p in last['parts'].values()):,} of all {len(last['parts']):,} parts can be bumped into")
    unknown = collections.Counter(p.kind + (" " + p.mesh if p.mesh else "") for p in parts if not p.triangles)
    if unknown:
        print(f"{sum(unknown.values()):,} of them have no shape here, so the numbers above are too low: " + ", ".join(f"{n:,} {name}" for name, n in unknown.most_common(8)))
        for one in read_past({p.mesh or p.kind for p in parts if not p.triangles}):
            print(f"not weighed, {one}")
    print("also there: " + ", ".join(f"{n:,} {k}" for k, n in sorted(last["kinds"].items(), key=lambda k: -k[1])[:14]))

    by = collections.defaultdict(list)
    for p in parts:
        by[p.called].append(p)
    rows = sorted(by.items(), key=lambda kv: -sum(p.triangles for p in kv[1]))
    print("\n" + table([(name, len(ps), f"{max(p.triangles for p in ps):,}", f"{sum(p.triangles for p in ps):,}", f"{100 * sum(p.triangles for p in ps) / max(total, 1):.1f}",
                         f"{sum(p.triangles for p in ps if p.cast):,}") for name, ps in rows[:ask.top]],
                       ("shape", "parts", "each", "triangles", "%", "in shadow maps")))

    twice = collections.defaultdict(list)
    for p in parts:
        if p.id in still and p.shape:
            twice[p.shape.sign, tuple(np.round(p.at, 2)), tuple(np.round(p.size, 2))].append(p)
    double = [ps for ps in twice.values() if len(ps) > 1]
    if double:
        names = collections.Counter(tuple(sorted(f"{p.called} ({p.mesh.split('|')[0]})" for p in ps)) for ps in double)
        print(f"\nStands twice in the same place: {sum(len(ps) - 1 for ps in double):,} parts, {sum(sum(p.triangles for p in ps[1:]) for ps in double):,} triangles for nothing")
        for names, count in names.most_common(12):
            print(f"  {count:,} × {' and '.join(names)}")

    same = collections.defaultdict(set)
    for name, shape in shapes.items():
        model, names, _ = name.split("|")
        same[shape.sign].add((model, stem(names)))
    apart = collections.Counter(tuple(sorted(names)) for names in same.values() if len({m for m, _ in names}) > 1)
    if apart:
        print(f"\nThe same shape in more than one file: {sum(apart.values()):,}")
        for names, count in apart.most_common(12):
            print(f"  {count:,} × " + " and ".join(f"{n} ({m})" for m, n in names))

    # A lamp somebody carries may reach anything.
    stay = len(last["lamps"]) == len(before["lamps"]) and all(np.abs(a - b).max() < 0.5 for (a, _), (b, _) in zip(last["lamps"], before["lamps"]))
    dark = unlit(parts, still, to_the_sun(*last["sun"]), last["lamps"]) if stay else []
    if not stay:
        print("\nLamps that throw shadows move here, so nothing is said of shadows")
    if dark:
        by = collections.defaultdict(list)
        for p in dark:
            by[p.called].append(p)
        print(f"\nThrows a shadow nobody can see: {len(dark):,} parts, {sum(p.triangles for p in dark):,} triangles")
        for name, ps in sorted(by.items(), key=lambda kv: -sum(p.triangles for p in kv[1]))[:ask.top]:
            print(f"  {len(ps):,} of {sum(p.cast for p in parts if p.called == name):,} × {name}, {sum(p.triangles for p in ps):,} triangles")


if __name__ == "__main__":
    main()
