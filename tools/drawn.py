#!/usr/bin/env python3
"""Whether a wall stops a body and a bullet where it is drawn: the rules' boxes against the triangles a player sees.

    python3 tools/drawn.py examples/farm

The game runs on Rivet's stand-in server with one player, as `weigh.py` plays it, and `tools/drawn/<game>.rivet`, put
into a copy of it, prints the boxes of its rules. Then two things are asked, each of places by chance:

- of a box, from outside: is something solid drawn at its face? Where nothing is, a bullet stops in the air.
- of what is drawn solid, as high as a man: is there a box? Where none is, one walks and shoots through a wall.

What is off by more than `--off` metres (0.15) counts, and what is off over more than `--most` square metres (2) of it
is named, the worst first. The game's own file says what is so on purpose, each with its reason:

    PASSES Chair one walks through what is small      nothing is asked of what is called so
    OFF 0.4 Roof it is made of steps                  it may be so many metres off
    MOST 9 one drives here                            so many square metres of a thing may be off
    GROUND x z y                                      how high the ground is there: a net of places, for a game with hills
    LAND Haven x y z larger                           the shape Haven, so many times larger, is land one flies into
    HIGH x z y                                        and there the rules say it is so high

and `-- SECONDS 45` when its world stands only after so long.
"""
import argparse
import collections
import os
import re
import sys

import numpy as np

import watch
import weigh

M = 1 / 0.28
# How high a thing matters to whoever walks, in metres: over a foot, and to the ceiling of a floor above.
LOW, HIGH = 0.3, 5.5
# Places on each square metre, and the ways one looks from each for something drawn near it.
EACH = 20
AROUND = np.array([(x, y, z) for x in (-1, 0, 1) for y in (-1, 0, 1) for z in (-1, 0, 1) if (x, y, z) != (0, 0, 0)], float)
AROUND /= np.linalg.norm(AROUND, axis=1, keepdims=True)


class Scene:
    """What a line of sight meets first."""

    def __init__(self, triangles):
        from embreex.mesh_construction import TriangleMesh
        from embreex.rtcore_scene import EmbreeScene

        self.scene = EmbreeScene()
        self.kept = TriangleMesh(self.scene, triangles.astype(np.float32))

    def far(self, eyes, ways, most):
        """How far along each way, in studs, something is met: `inf` for nothing within `most`."""
        out = self.scene.run(eyes.astype(np.float32), ways.astype(np.float32), dists=np.full(len(eyes), most, np.float32), output=True)
        return np.where(out["primID"] >= 0, out["tfar"], np.inf)


class Box:
    def __init__(self, words):
        self.at, self.size, self.turn, self.what = np.array(words[:3], float), np.array(words[3:6], float), float(words[6]), words[7]
        c, s = np.cos(self.turn), np.sin(self.turn)
        self.axes = np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])

    def holds(self, points, more):
        there = np.abs((points - self.at) @ self.axes) - self.size / 2
        return (there < more).all(1)

    def __str__(self):
        return f"{self.what} at {', '.join(f'{v:.1f}' for v in self.at / M)}, {' × '.join(f'{v:.2f}' for v in self.size / M)} m"


class Ground:
    """How high the ground is: level at 0 where a game says nothing, or between the `GROUND` places it prints."""

    def __init__(self, places):
        if not places:
            self.high = None
            return
        x, z, y = np.array(places, float).T
        self.x, self.z = np.unique(x), np.unique(z)
        self.high = y[np.lexsort((z, x))].reshape(len(self.x), len(self.z))

    def under(self, points):
        if self.high is None:
            return np.zeros(len(points))
        i = np.clip((points[:, 0] - self.x[0]) / (self.x[1] - self.x[0]), 0, len(self.x) - 1.001)
        j = np.clip((points[:, 2] - self.z[0]) / (self.z[1] - self.z[0]), 0, len(self.z) - 1.001)
        a, b = i.astype(int), j.astype(int)
        u, v = i - a, j - b
        return (self.high[a, b] * (1 - v) + self.high[a, b + 1] * v) * (1 - u) + (self.high[a + 1, b] * (1 - v) + self.high[a + 1, b + 1] * v) * u


class Rules:
    """All the boxes, and which of them are near."""

    def __init__(self, boxes):
        self.boxes = boxes
        self.at = np.array([b.at for b in boxes])
        self.reach = np.array([np.linalg.norm(b.size) / 2 for b in boxes])[:, None]

    def held(self, points, more, but=None):
        """Which of the points lie in some box, made larger by `more` studs, other than in `but`."""
        out = np.zeros(len(points), bool)
        near = (self.at + self.reach > points.min(0) - more) & (self.at - self.reach < points.max(0) + more)
        for i in np.flatnonzero(near.all(1)):
            if self.boxes[i] is not but:
                out |= self.boxes[i].holds(points, more)
        return out


def bare(box, rules, ground, scene, off, luck):
    """How many square metres of a box's faces stop a bullet with nothing drawn within `off` metres of them."""
    out = 0.0
    for axis in (0, 1, 2):
        for way in (-1, 1):
            if (axis, way) == (1, -1):
                continue
            a, b = (k for k in range(3) if k != axis)
            area = box.size[a] * box.size[b] / M / M
            count = max(12, int(area * EACH))
            at = luck.uniform(-0.5, 0.5, (count, 3)) * box.size
            at[:, axis] = way * box.size[axis] / 2
            points = at @ box.axes.T + box.at
            # A face against another box, the ground or under it is nobody's to see.
            before = points + way * box.axes[:, axis] * 0.05 * M
            points = points[~rules.held(before, 0, but=box) & (points[:, 1] > ground.under(points) + 0.05 * M)]
            if len(points):
                far = scene.far(np.repeat(points, len(AROUND), 0), np.tile(AROUND, (len(points), 1)), off * M)
                out += np.isinf(far).reshape(len(points), -1).all(1).sum() / count * area
    return out


def open_to(part, rules, ground, off, luck):
    """How many square metres of something drawn, as high as a man, lie in no box."""
    corners = part.corners()
    areas = np.linalg.norm(np.cross(corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0]), axis=1) / 2 / M / M
    whole = areas.sum()
    count = min(4000, max(60, int(whole * EACH)))
    pick = luck.choice(len(corners), count, p=areas / whole)
    points = np.einsum("ij,ijk->ik", luck.dirichlet([1, 1, 1], count), corners[pick])
    over = points[:, 1] - ground.under(points)
    high = (over > LOW * M) & (over < HIGH * M)
    if not high.any():
        return 0.0
    return (~rules.held(points[high], off * M)).sum() / count * whole


def lands(told, shapes):
    """Whether the land one sees is as high as the land one hits: gives whether it is not."""
    drawn = []
    for name, x, y, z, larger in (w[1:6] for w in told if w[:1] == ["LAND"]):
        shape = next(s for key, s in shapes.items() if key.split("|")[1] == name)
        drawn.append((shape.corners * shape.box + shape.middle) * float(larger) + np.array([x, y, z], float))
    x, z, high = np.array([w[1:4] for w in told if w[:1] == ["HIGH"]], float).T
    top = 5000 * M
    far = Scene(np.concatenate(drawn)).far(np.c_[x, np.full(len(x), top), z], np.tile([0.0, -1.0, 0.0], (len(x), 1)), top)
    seen = np.where(np.isinf(far), 0, top - far)
    land = (seen > M) | (high > M)
    off = np.abs(seen - high)[land] / M
    wrong = (off > 20).mean()
    print(f"{len(drawn)} islands, {land.sum():,} places on land")
    print(f"{'FAIL' if wrong > 0.01 else 'ok  '}  Land one sees is land one hits: off by {np.median(off):.1f} m at half the places, by more than 20 m at {wrong:.1%} of them, at most {off.max():.0f} m")
    return bool(wrong > 0.01)


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--off", type=float, default=0.15)
    ask.add_argument("--most", type=float)
    ask.add_argument("--again", action="store_true", help="look at what the last run left, without playing")
    ask = ask.parse_args()
    game = os.path.abspath(ask.game)
    name = os.path.basename(game)
    folder = os.path.join(watch.CACHE, name)
    record, said = folder + ".weighed", folder + ".boxes"
    if not ask.again:
        os.makedirs(watch.CACHE, exist_ok=True)
        play = os.path.join(watch.ROOT, "tools/drawn", name + ".rivet")
        seconds = re.search(r"^-- SECONDS (\d+)", open(play).read(), re.M)
        folder = watch.copy_of(game, play, int(seconds[1]) if seconds else 21)
        os.environ["WATCH_BY"] = "weighed.luau"
        out = watch.play_it(folder, record)
        open(said, "w").write(out)
    told = [line.split() for line in open(said)]
    shapes = {}
    for model, path in watch.models(folder).items():
        shapes |= weigh.shapes_of(path, model)
    if any(w[:1] == ["LAND"] for w in told):
        sys.exit(lands(told, shapes))
    if not os.path.exists(record) or os.path.getsize(record) == 0:
        sys.exit("the player's side didn't run:\n" + open(said).read()[-3000:])
    boxes = [Box(w[1:]) for w in told if w[:1] == ["BOX"]]
    passes = {w[1]: " ".join(w[2:]) for w in told if w[:1] == ["PASSES"]}
    offs = {w[2]: float(w[1]) for w in told if w[:1] == ["OFF"]}

    most = ask.most or next((float(w[1]) for w in told if w[:1] == ["MOST"]), 2)

    def off_of(what):
        return next((far for word, far in offs.items() if re.fullmatch(word, what)), ask.off)

    if not boxes:
        sys.exit(f"tools/drawn/{name}.rivet printed no box:\n" + open(said).read()[-2000:])

    looks = weigh.read(record, shapes)
    before, last = looks[-2:]
    parts = [p for p in last["parts"].values() if p.hides and (o := before["parts"].get(p.id)) and np.abs(o.at - p.at).max() < 1e-3]
    luck = np.random.default_rng(1)
    passed = collections.Counter()

    def named(what):
        """The word that lets it pass, if there is one: `Fern` for `Fern2`."""
        word = next((w for w in passes if re.fullmatch(w, what)), None)
        if word:
            passed[word] += 1
        return word

    rules, scene = Rules(boxes), Scene(np.concatenate([p.corners() for p in parts]))
    ground = Ground([w[1:4] for w in told if w[:1] == ["GROUND"]])
    empty = [(bare(b, rules, ground, scene, off_of(b.what), luck), str(b)) for b in boxes if not named(b.what)]
    loose = [(open_to(p, rules, ground, off_of(p.called), luck), f"{p.called} at {', '.join(f'{v:.1f}' for v in p.at / M)}") for p in parts if not named(p.called)]
    print(f"{len(boxes):,} boxes, {len(parts):,} parts that stay and hide")
    failed = False
    for what, rows in (("A bullet stops where nothing is drawn", empty), ("Drawn solid, and no box is there", loose)):
        over = sorted((r for r in rows if r[0] > most), reverse=True)
        failed |= bool(over)
        print(f"{'FAIL' if over else 'ok  '}  {what}: {len(over)} of {len(rows):,}, {sum(r[0] for r in rows):.1f} m² in all")
        for area, one in over[:10]:
            print(f"      {area:5.1f} m² of {one}")
    for word in passes:
        print(f"      let pass, {passed[word]:,} × {word}: {passes[word]}" if passed[word] else f"FAIL  nothing is called {word} any more: take it out of tools/drawn/{name}.rivet")
        failed |= not passed[word]
    sys.exit(failed)


if __name__ == "__main__":
    main()
