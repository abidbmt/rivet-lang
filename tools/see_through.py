#!/usr/bin/env python3
"""Whether one can look through what a .glb draws: Roblox shows only the front of a triangle, so a shape without a back is open from behind.

    python3 tools/see_through.py examples/farm/art/place/kit.glb            each shape by itself, looked at from all around
    python3 tools/see_through.py --whole examples/farm/art/place/house.glb  all of it as it stands, from around it and from above
    python3 tools/see_through.py --whole house.glb --from 6,1.6,-6 ...      also from these places in it, in studs, up is Y

    python3 tools/see_through.py --poses 8 examples/crypt/art/*.glb         a body with bones also in poses by chance

Many lines of sight are drawn, and each has to meet the front of something first. It names each shape whose back is met,
and by how many of a thousand lines. Leaves and other see-through things pass. More than `--most`
of a thousand (default 4) fails.

Two see-through faces in one place, each the back of the other, fail too: where Roblox draws both from both sides, the
smallest move of the eye changes which one is seen, and the leaf flickers. A hair between them ends it.
"""

import argparse
import json
import struct
import sys

import numpy as np

KINDS = {5120: np.int8, 5121: np.uint8, 5122: np.int16, 5123: np.uint16, 5125: np.uint32, 5126: np.float32}
WIDE = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
# How far a joint goes round X, Y and Z, in degrees, and on which it hangs: a file may hang all of them on one root.
LIMBS = {
    "Belly": ("Hips", 12, 12, 9), "Chest": ("Belly", 12, 15, 9), "Neck": ("Chest", 9, 15, 7), "Head": ("Neck", 12, 18, 9),
    "Collar": ("Chest", 6, 6, 9), "Arm": ("Collar", 42, 24, 36), "Fore": ("Arm", 42, 6, 6), "Hand": ("Fore", 18, 12, 12),
    "Grip": ("Hand", 0, 0, 0),
    "Thigh": ("Hips", 33, 9, 12), "Shin": ("Thigh", 36, 0, 0), "Foot": ("Shin", 15, 6, 6), "Toe": ("Foot", 12, 0, 0),
}
# Two faces of one leaf lie so close, in studs, that the eye can't tell them apart.
SAME = 0.004


def read(path):
    """Each object that stands in the file: its name and its triangles' corners, in the file's own axes."""
    data = open(path, "rb").read()
    long = struct.unpack("<I", data[12:16])[0]
    told, bulk = json.loads(data[20:20 + long]), data[20 + long + 8:]

    def values(i):
        a = told["accessors"][i]
        view = told["bufferViews"][a["bufferView"]]
        kind, wide = np.dtype(KINDS[a["componentType"]]), WIDE[a["type"]]
        start = view.get("byteOffset", 0) + a.get("byteOffset", 0)
        step = view.get("byteStride", kind.itemsize * wide)
        if step == kind.itemsize * wide:
            return np.frombuffer(bulk, kind, a["count"] * wide, start).reshape(-1, wide)
        return np.stack([np.frombuffer(bulk, kind, wide, start + k * step) for k in range(a["count"])])

    def turn(node):
        if "matrix" in node:
            return np.array(node["matrix"], float).reshape(4, 4).T
        x, y, z, w = node.get("rotation", [0, 0, 0, 1])
        m = np.eye(4)
        m[:3, :3] = np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                              [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                              [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]) @ np.diag(node.get("scale", [1, 1, 1]))
        m[:3, 3] = node.get("translation", [0, 0, 0])
        return m

    shapes, clear, holds = [], set(), []
    for mesh in told["meshes"]:
        parts, held = [], []
        for one in mesh["primitives"]:
            corners, order = values(one["attributes"]["POSITION"]).astype(float), values(one["indices"]).ravel().astype(int)
            parts.append(corners[order].reshape(-1, 3, 3))
            if "JOINTS_0" in one["attributes"]:
                share = values(one["attributes"]["WEIGHTS_0"]).astype(float)
                held.append((values(one["attributes"]["JOINTS_0"]).astype(int)[order], share[order] / share[order].sum(1, keepdims=True)))
            if "material" in one and told["materials"][one["material"]].get("alphaMode", "OPAQUE") != "OPAQUE":
                clear.add(mesh["name"])
        shapes.append(np.concatenate(parts))
        holds.append([np.concatenate(x) for x in zip(*held)])
    found, bones = [], {}

    def walk(i, above):
        node = told["nodes"][i]
        m = above @ turn(node)
        if "mesh" in node and "skin" in node and holds[node["mesh"]]:
            joints = [told["nodes"][k] for k in told["skins"][node["skin"]]["joints"]]
            rests = values(told["skins"][node["skin"]]["inverseBindMatrices"]).reshape(-1, 4, 4).transpose(0, 2, 1).astype(float)
            bones[told["meshes"][node["mesh"]]["name"]] = ([j.get("name", "") for j in joints], np.linalg.inv(rests), *holds[node["mesh"]])
        if "mesh" in node:
            found.append((told["meshes"][node["mesh"]]["name"], shapes[node["mesh"]] @ m[:3, :3].T + m[:3, 3], np.linalg.det(m[:3, :3]) < 0))
        for child in node.get("children", []):
            walk(child, m)

    for i in told["scenes"][told.get("scene", 0)]["nodes"]:
        walk(i, np.eye(4))
    return [(name, t[:, ::-1] if flipped else t) for name, t, flipped in found], clear, bones


def posed(triangles, bones, luck):
    """A body with each joint turned by chance, as far as it goes: a coat opens, and an arm shows its other side."""
    names, rests, joints, shares = bones
    turned = {}

    def turn(name):
        side, plain = (name[0], name[1:]) if name[:1] in ("L", "R") and name[1:] in LIMBS else ("", name)
        if name in turned or name not in names:
            return turned.get(name, np.eye(4))
        rest, own = rests[names.index(name)], np.eye(4)
        above = np.eye(4)
        if plain in LIMBS:
            up, *far = LIMBS[plain]
            above = turn(side + up if side + up in names else up)
            for axis, most in enumerate(far):
                a, (i, j) = np.radians(luck.uniform(-most, most)), ((1, 2), (2, 0), (0, 1))[axis]
                step = np.eye(4)
                step[i, i] = step[j, j] = np.cos(a)
                step[j, i], step[i, j] = np.sin(a), -np.sin(a)
                own = own @ step
        turned[name] = above @ rest @ own @ np.linalg.inv(rest)
        return turned[name]

    moves = np.stack([turn(n) for n in names])
    at = triangles.reshape(-1, 3)
    out = sum(shares[:, k, None] * (np.einsum("nij,nj->ni", moves[joints[:, k], :3, :3], at) + moves[joints[:, k], :3, 3]) for k in range(joints.shape[1]))
    return out.reshape(-1, 3, 3)


def doubled(triangles):
    """How many of the triangles lie in the very place of another one that looks the other way."""
    at = np.round(triangles, 3) + 0.0
    ways = np.cross(at[:, 1] - at[:, 0], at[:, 2] - at[:, 0])
    ways /= np.linalg.norm(ways, axis=1, keepdims=True) + 1e-12
    # Two halves of a card may be cut along either of its corners' lines, so what counts is where its edges lie.
    known = {}
    for i, t in enumerate(at):
        for a, b in ((0, 1), (1, 2), (2, 0)):
            known.setdefault(tuple(sorted((tuple(t[a]), tuple(t[b])))), []).append(i)
    return sum(any((ways[known[tuple(sorted((tuple(t[a]), tuple(t[b]))))]] @ ways[i]).min() < -0.999 for a, b in ((0, 1), (1, 2), (2, 0))) for i, t in enumerate(at))


def looks(triangles, eyes, ways, chunk=64):
    """For each line of sight the triangle it meets first, whether that is its back, and how far: -1 for nothing."""
    a = triangles[:, 0]
    e1, e2 = triangles[:, 1] - a, triangles[:, 2] - a
    normal = np.cross(e1, e2)
    first, back, far = np.full(len(eyes), -1), np.zeros(len(eyes), bool), np.full(len(eyes), np.inf)
    for s in range(0, len(eyes), chunk):
        o, d = eyes[s:s + chunk, None], ways[s:s + chunk, None]
        against = -(d @ normal.T[None])[:, 0]
        with np.errstate(divide="ignore", invalid="ignore"):
            ao = o - a[None]
            t = np.einsum("ijk,jk->ij", ao, normal) / against
            dao = np.cross(ao, np.broadcast_to(d, ao.shape))
            u = np.einsum("jk,ijk->ij", e2, dao) / against
            v = -np.einsum("jk,ijk->ij", e1, dao) / against
            hit = (np.abs(against) > 1e-12) & (u >= 0) & (v >= 0) & (u + v <= 1) & (t > 1e-3)
        t = np.where(hit, t, np.inf)
        near = t.min(1)
        # A front as near as the nearest back is what one sees.
        front = np.where(against > 0, t, np.inf)
        best = front.argmin(1)
        shows = front[np.arange(len(t)), best] <= near + SAME
        pick = np.where(shows, best, t.argmin(1))
        rows = np.arange(s, s + len(t))
        met = np.isfinite(near)
        first[rows[met]], back[rows[met]], far[rows[met]] = pick[met], ~shows[met], near[met]
    return first, back, far


def around(triangles, count, luck, low):
    """Eyes all round something, each looking at some place on it."""
    lo, hi = triangles.min((0, 1)), triangles.max((0, 1))
    middle, reach = (lo + hi) / 2, np.linalg.norm(hi - lo) / 2
    out = luck.normal(size=(count, 3))
    out /= np.linalg.norm(out, axis=1, keepdims=True)
    out[:, 1] = np.where(out[:, 1] < low, np.abs(out[:, 1]), out[:, 1])
    eyes = middle + out * reach * luck.uniform(1.05, 3, (count, 1))
    at = triangles[luck.integers(len(triangles), size=count)]
    share = luck.dirichlet([1, 1, 1], count)
    ways = np.einsum("ij,ijk->ik", share, at) - eyes
    return eyes, ways / np.linalg.norm(ways, axis=1, keepdims=True)


def check(what, names, owner, triangles, eyes, ways, most):
    first, back, _ = looks(triangles, eyes, ways)
    met = first >= 0
    bad = {}
    for i in first[met & back]:
        bad[names[owner[i]]] = bad.get(names[owner[i]], 0) + 1
    share = 1000 * (met & back).sum() / max(met.sum(), 1)
    fails = share > most
    if fails or len(names) > 1:
        told = ", ".join(f"{n} {1000 * k / met.sum():.0f}" for n, k in sorted(bad.items(), key=lambda x: -x[1])[:12])
        print(f"{'FAIL' if fails else 'ok  '}  {what}: {share:.1f} of 1000 lines meet a back{': ' + told if told else ''}")
    return fails


def check_poses(name, triangles, bones, told, luck):
    """The same in poses by chance, in all of them together."""
    met = backs = 0
    for _ in range(told.poses):
        t = posed(triangles, bones, luck)
        first, back, _ = looks(t, *around(t, max(told.lines // told.poses, 1), luck, -1))
        met, backs = met + (first >= 0).sum(), backs + ((first >= 0) & back).sum()
    share = 1000 * backs / max(met, 1)
    print(f"{'FAIL' if share > told.most else 'ok  '}  {name} in {told.poses} poses: {share:.1f} of 1000 lines meet a back")
    return share > told.most


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("files", nargs="+")
    ask.add_argument("--whole", action="store_true")
    ask.add_argument("--from", dest="places", action="append", default=[])
    ask.add_argument("--lines", type=int, default=1500)
    ask.add_argument("--poses", type=int, default=0, help="in how many poses by chance a body with bones is looked at, besides at rest")
    ask.add_argument("--most", type=float, default=4)
    ask.add_argument("--together", default="", help="shapes that are one thing in two materials: Trunk+Bark,Cart+Load")
    ask.add_argument("--not", dest="without", default="", help="shapes to leave out, by how their names begin: Pane,Hill")
    told = ask.parse_args()
    luck, failed, count = np.random.default_rng(1), 0, 0
    without = tuple(x for x in told.without.split(",") if x)
    for path in told.files:
        all_of_it, clear, bones = read(path)
        things = [(n, t) for n, t in all_of_it if not (without and n.startswith(without))]
        if told.whole:
            triangles, owner = np.concatenate([t for _, t in things]), np.repeat(np.arange(len(things)), [len(t) for _, t in things])
            names = [n for n, _ in things]
            count += 1 + len(told.places)
            failed += check("from around it", names, owner, triangles, *around(triangles, told.lines, luck, 0.02), told.most)
            for place in told.places:
                at = np.array([float(x) for x in place.split(",")])
                # Roblox's axes, in which a place is known, look the other way along X and Z.
                eyes = np.repeat((at * [-1, 1, -1])[None], told.lines, 0) + luck.normal(0, 0.4, (told.lines, 3))
                ways = luck.normal(size=(told.lines, 3))
                failed += check(f"from {place}", names, owner, triangles, eyes, ways / np.linalg.norm(ways, axis=1, keepdims=True), told.most)
            continue
        shapes = {}
        for name, t in things:
            shapes.setdefault(name, t)
        for name in sorted(clear & set(shapes)):
            if twice := doubled(shapes[name]):
                failed += 1
                print(f"FAIL  {name}: {twice} of {len(shapes[name])} see-through faces lie in the very place of their back, and flicker")
            # A leaf has holes, and is a card with two sides.
            shapes.pop(name)
        for group in told.together.split(","):
            if group and all(n in shapes for n in group.split("+")):
                shapes[group] = np.concatenate([shapes.pop(n) for n in group.split("+")])
        for name, t in shapes.items():
            count += 1
            # What stands on the ground is not looked at from below.
            failed += check(name, [name], np.zeros(len(t), int), t, *around(t, told.lines, luck, 0.02), told.most)
            # In all poses together, for a joint can go further by chance than anybody's does.
            if name in bones and told.poses:
                count += 1
                failed += check_poses(name, t, bones[name], told, luck)
    print(f"{count} checked, {failed} wrong")
    sys.exit(1 if failed else 0)


if __name__ == "__main__":
    main()
