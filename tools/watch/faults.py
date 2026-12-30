"""What games got wrong three times and more, looked for in what a player saw (the record of `seen.luau`). `watch.py`
asks it of every game it plays.

- **Hidden:** a wall, a pillar or a step stands between the camera and the player's own body, or lies over the lens.
- **A jump:** the picture leaps from one frame to the next.

Both only where the camera stays behind the player's body. What a player walks into is seldom there on an easy way, so
such a game is also asked with `--play walls`.
"""
import collections, copy, os, sys

import numpy as np

EVERY = 0.1          # seconds from one look to the next
METRE = 1 / 0.28     # studs
HIDDEN = 0.4         # seconds that the player is hidden before it counts
LEAP = 2.0           # studs the eye's way changes from one frame to the next
WITHIN = 40.0        # studs: farther than that it's a new place, not a jump
BOXES = 200.0        # studs ahead in which a box that stands for an unknown shape counts
BEHIND = 20.0        # studs the camera is from the player's body at most

# Where the picture is asked whether something lies over the lens, as shares of its half.
GRID = [(x, y) for x in (-0.8, -0.4, 0, 0.4, 0.8) for y in (-0.7, 0, 0.7)]


class Drawn:
    """A part as the record says it: where, how large, which shape, and how much one sees through it."""

    def __init__(self, words, shapes):
        _, _, at, size, _, clear, self.kind, mesh, stuff, self.name, *_ = words
        self.size = np.maximum(np.array(size.split(), float), 1e-4)
        self.far = np.linalg.norm(self.size) / 2
        self.clear, self.shape = float(clear), shapes.get(mesh)
        self.known = self.shape is not None or self.kind == "Block"
        self.put(at)

    def put(self, at):
        at = np.array(at.split(), float)
        self.at, x, y = at[:3], at[3:6], at[6:9]
        self.axes = np.array([x, y, np.cross(x, y)])

    def before(self, eye, way):
        """How far along that way it is met first, as a share of it, or 1."""
        a, d = self.axes @ (eye - self.at) / self.size, self.axes @ way / self.size
        d = np.where(np.abs(d) < 1e-9, 1e-9, d)
        one, two = (-0.5 - a) / d, (0.5 - a) / d
        near, far = np.minimum(one, two).max(), np.maximum(one, two).min()
        if far < max(near, 0) or near > 1:
            return 1.0
        if self.shape is None:
            return max(near, 0.0)
        corners = self.shape.corners
        e1, e2 = corners[:, 1] - corners[:, 0], corners[:, 2] - corners[:, 0]
        p = np.cross(d, e2)
        det = (e1 * p).sum(1)
        det[np.abs(det) < 1e-12] = np.inf
        s = a - corners[:, 0]
        u, q = (s * p).sum(1) / det, np.cross(s, e1)
        v, t = q @ d / det, (e2 * q).sum(1) / det
        met = t[(u >= 0) & (v >= 0) & (u + v <= 1) & (t > 0) & (t < 1)]
        return met.min() if len(met) else 1.0


class Made:
    """A shape the game made itself."""

    def __init__(self, corners):
        self.corners = corners


class Look:
    """One moment, ten times a second."""

    def __init__(self, t, eye, bodies, near, boxes=()):
        self.t, self.eye, self.bodies, self.near, self.boxes = t, eye, bodies, near, boxes

    def met(self, to, less):
        """The names of what stands on that way from the eye, but for its last studs."""
        long, names = np.linalg.norm(to), []
        for part, at, axes in self.near:
            part.at, part.axes = at, axes
            if part.before(self.eye[:3], to) * long < long - less:
                names.append(part.name)
        return names

    def ways(self):
        """Fifteen ways from the eye into the picture, one stud ahead each."""
        right, up = self.eye[3:6], self.eye[6:9]
        way, wide = np.cross(up, right), np.tan(np.radians(self.eye[9]) / 2)
        return [way + right * x * wide * self.eye[10] / self.eye[11] + up * y * wide for x, y in GRID]

    def shapeless(self):
        """What lies over a third of the picture and is drawn as a box, since nobody here knows its shape."""
        names = [next((p.name for p in self.boxes if p.before(self.eye[:3], way * BOXES) < 1), None) for way in self.ways()]
        names = [name for name in names if name]
        return max(names, key=names.count) if len(names) >= len(GRID) / 3 else None

    def over_the_lens(self):
        """What lies over a third of the picture, right before the camera."""
        over = [self.met(way * 1.2, 0) for way in self.ways()]
        names = sum(over, [])
        return max(names, key=names.count) if sum(map(bool, over)) >= len(GRID) / 3 else None


def read(record, shapes, only=None, far=0):
    """Every look, or those at the times in `only` with what stands so far away, and where the eye was in each frame."""
    parts, eye, bodies, looks, eyes, t = {}, None, {}, [], [], 0.0

    def close():
        if eye is None or only is not None and t not in only:
            return
        at = eye[:3]
        reach = 16 if only is None else far + 16
        near = [p for p in parts.values() if p.known and p.clear < 0.9 and np.abs(p.at - at).max() < p.far + reach
                and np.linalg.norm(p.at - at) < p.far + reach]
        boxes = [copy.copy(p) for p in parts.values() if not p.known and p.kind == "Mesh" and p.clear < 0.9] if only else ()
        looks.append(Look(t, eye, dict(bodies), [(p, p.at, p.axes) for p in near], boxes))

    for line in open(record, errors="replace"):
        kind = line[:2]
        if kind == "@\t":
            _, one, at = line.rstrip("\n").split("\t")
            if one in parts:
                parts[one].put(at)
        elif kind == "+\t":
            f = line.rstrip("\n").split("\t")
            parts[f[1]] = Drawn(f, shapes)
        elif kind == "M\t":
            _, one, said, *_ = line.rstrip("\n").split("\t")
            # Each corner begins with where it lies. The way it faces follows, then its colour or its place on a picture.
            corners = np.array([side.split(" ") for side in said.split(",")], float)
            if corners.shape[1] not in (24, 27):
                sys.exit(f"{record}: {one} has {corners.shape[1]} numbers a side, and this reads 24 or 27 of them.")
            corners = corners.reshape(len(corners), 3, -1)[:, :, :3]
            shapes[one] = Made(corners)
        elif kind == "-\t":
            parts.pop(line[2:].strip(), None)
        elif kind == "T\t":
            close()
            bodies.clear()
            t = float(line.split("\t")[1])
        elif kind == "P\t":
            eyes.append([float(v) for v in line[2:].split()[:3]])
        elif kind == "C\t":
            eye = np.array(line[2:].split(), float)
        elif kind == "K\t":
            f = line.rstrip("\n").split("\t")
            limbs = np.array([limb.split() for limb in f[2].split(",") if limb], float)
            if len(limbs) > 10 and len(f) > 4:
                bodies[f[4]] = limbs[:, 3:6]
    close()
    return looks, np.array(eyes)


def stretches(moments, least, gap=0.25):
    """(from, to) of what goes on for so long, short gaps left out."""
    out = []
    for at in moments:
        if out and at - out[-1][1] <= EVERY + gap:
            out[-1][1] = at
        else:
            out.append([at, at])
    return [(a, b + EVERY) for a, b in out if b + EVERY - a >= least - 1e-6]


def own(looks):
    """The body the camera stays behind: the one that is a few studs before it nearly all the time."""
    count = collections.Counter()
    for look in looks:
        way = np.cross(look.eye[6:9], look.eye[3:6])
        for one, body in look.bodies.items():
            to = body[0] - look.eye[:3]
            far = np.linalg.norm(to)
            if 3 < far < BEHIND and to @ way > far * 0.7:
                count[one] += 1
    if not count or count.most_common(1)[0][1] < 0.6 * len(looks):
        return None
    return count.most_common(1)[0][0]


def hidden(looks, me):
    behind, lens = collections.defaultdict(list), collections.defaultdict(list)
    for look in looks:
        eye = look.eye[:3]
        if me in look.bodies:
            body = look.bodies[me]
            # The belly, the chest and the head.
            shut = [look.met(body[k] - eye, 0.8) for k in (0, 1, 3)]
            if sum(map(bool, shut)) >= 2:
                behind[max(sum(shut, []), key=sum(shut, []).count)].append(look.t)
        if name := look.over_the_lens():
            lens[name].append(look.t)
    out = []
    for name, moments in behind.items():
        out += [(a, f"`{name}` stands between the camera and the player from {a:.1f} to {b:.1f} s.") for a, b in stretches(moments, HIDDEN)]
    for name, moments in lens.items():
        out += [(a, f"`{name}` lies over a third of the picture, right before the camera, from {a:.1f} to {b:.1f} s.") for a, b in stretches(moments, HIDDEN)]
    return out


def jumps(looks, eyes, me):
    # The last frame is cut short by the test's end, and what moves leaps there.
    ways = np.diff(eyes[:-1], axis=0)
    turn = np.linalg.norm(np.diff(ways, axis=0), axis=1)
    near = [me in look.bodies and np.linalg.norm(look.bodies[me][0] - look.eye[:3]) < BEHIND for look in looks]
    out = []
    # The first second is the game's to begin in.
    for i in np.flatnonzero((turn > LEAP) & (turn < WITHIN)):
        at = (i + 2) / 60
        # Behind the same body before and after: nobody took a seat, and nobody was put elsewhere.
        about = near[max(0, int(at / EVERY) - 2):int(at / EVERY) + 3]
        if at > 1 and all(about) and about and (not out or at - out[-1][0] > 0.5):
            out.append((at, f"The picture jumps by {turn[i] / METRE:.1f} m in one frame at {at:.1f} s."))
    return out


def shapes_of(models):
    sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
    import weigh

    shapes = {}
    for model, path in models.items():
        shapes.update(weigh.shapes_of(path, model))
    return shapes


def stills(record, models, times, on, far):
    """What lies over the lens in the looks at these times, or before the thing `on`, which the camera looks at from so
    far: {time: [sentence]}. And what is drawn as a box all over such a look."""
    out, boxes = {}, set()
    for look in read(record, shapes_of(models), times, far)[0]:
        boxes.add(look.shapeless())
        if name := look.over_the_lens():
            out[look.t] = [f"`{name}` lies right before the camera."]
        # The last third of the way may be the thing's own.
        elif on and (names := look.met(np.cross(look.eye[6:9], look.eye[3:6]) * far, far / 3)):
            out[look.t] = [f"`{names[0]}` stands between the camera and `{on}`."]
    return out, boxes - {None}


def find(record, models):
    """What went wrong, a sentence each, in the order in which it was seen."""
    looks, eyes = read(record, shapes_of(models))
    me = own(looks)
    if me is None:
        return []
    return [said for _, said in sorted(hidden(looks, me) + jumps(looks, eyes, me))]
