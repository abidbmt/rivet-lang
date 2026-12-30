#!/usr/bin/env python3
"""What a game gives Roblox to draw, weighed here, without Studio or anybody's computer.

    python3 tools/weigh.py examples/farm
    python3 tools/weigh.py examples/farm --play first --seconds 60 --top 40

The game runs on Rivet's stand-in server with one player, as `watch.py` plays it, and what that player's side holds is
counted: parts, shapes, triangles, and what throws a shadow. Then it names what costs and that nobody can see:

- a shape that stands twice in the very same place,
- one shape that came in under two names or files, which Roblox then loads, keeps and draws apart,
- a part that throws a shadow no light reaches: all of it lies in another's shadow from the sun, and no lamp that throws
  shadows is near, so its own changes nothing.

It says nothing of the look, and nothing of speed: how long a frame takes only a real computer can say.
A model from Roblox (`.rbxm`) has no shape in the game's files, so its triangles are not counted; it says how many.
"""
import argparse, collections, hashlib, json, math, os, re, struct, sys

import numpy as np

import watch
from look import read_past
from see_through import KINDS, WIDE

# A sunbeam every so many studs, or so many beams at most: finer takes longer and finds a little more.
STEP = 0.08
BEAMS = 40_000_000
# How far under another's surface a part has to lie, in studs, before its shadow counts as hidden.
UNDER = 0.06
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


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--play", help="`first`, or a file, as in watch.py")
    ask.add_argument("--seconds", type=int, default=32)
    ask.add_argument("--top", type=int, default=25)
    ask.add_argument("--again", action="store_true", help="weigh what the last run left, without playing")
    ask = ask.parse_args()
    game = os.path.abspath(ask.game)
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
