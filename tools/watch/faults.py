"""What games got wrong three times and more, looked for in what a player saw (`seen.luau`). `watch.py` asks it of
every film, and says what it finds.

- **Hidden:** a wall, a pillar or a tree stands between the camera and the player's own body, or lies over the lens.
- **A jump:** the picture leaps from one frame to the next, and nobody died or changed seats.
- **Nowhere:** somebody walks, and their feet go, but they stay where they are.
- **Words on words:** two texts lie on each other, or a sign's edge runs through one.

A game with a camera behind the player is also asked with `--play walls`: a player backs into walls and turns round.
"""
import collections, os, re, sys

import numpy as np

sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import weigh

EVERY = 0.1          # seconds from one look to the next
METRE = 1 / 0.28     # studs
HIDDEN = 0.4         # seconds that the player is hidden before it counts
LEAP = 2.0           # studs the eye's way changes from one frame to the next
WITHIN = 40.0        # studs: farther than that it's a new place, not a jump
NOWHERE = 4.0        # seconds somebody walks on the spot
OVER = 1.0           # seconds words lie on others

# Where the picture is asked whether something lies over the lens, as shares of its half.
GRID = [(x, y) for x in (-0.8, -0.4, 0, 0.4, 0.8) for y in (-0.7, 0, 0.7)]


class Drawn:
    """A part as the record says it: where, how large, which shape, and how much one sees through it."""

    def __init__(self, words, shapes):
        _, _, at, size, _, clear, self.kind, mesh, stuff, self.name = words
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


class Look:
    """One moment, ten times a second."""

    def __init__(self, t, eye, bodies, near):
        self.t, self.eye, self.bodies, self.near = t, eye, bodies, near


def read(record, shapes):
    """Every look, where the eye was in each frame, and the moments at which words lay on others."""
    parts, eye, bodies, looks, eyes, words, t = {}, None, {}, [], [], [], 0.0

    def close():
        if eye is None:
            return
        at = eye[:3]
        near = [p for p in parts.values() if p.known and p.clear < 0.9 and np.abs(p.at - at).max() < p.far + 16
                and np.linalg.norm(p.at - at) < p.far + 16]
        looks.append(Look(t, eye, dict(bodies), [(p, p.at, p.axes) for p in near]))

    for line in open(record, errors="replace"):
        kind = line[:2]
        if kind == "@\t":
            _, one, at = line.rstrip("\n").split("\t")
            if one in parts:
                parts[one].put(at)
        elif kind == "+\t":
            f = line.rstrip("\n").split("\t")
            parts[f[1]] = Drawn(f, shapes)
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
        elif kind == "O\t":
            words.append((t, {re.sub(r"\d+", "0", one) for one in line[2:].rstrip("\n").split(" || ") if one}))
    close()
    return looks, np.array(eyes), words, t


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
            if 3 < far < 20 and to @ way > far * 0.7:
                count[one] += 1
    if not count or count.most_common(1)[0][1] < 0.6 * len(looks):
        return None
    return count.most_common(1)[0][0]


def hidden(looks):
    me, behind, lens = own(looks), collections.defaultdict(list), collections.defaultdict(list)
    if me is None:
        return []
    for look in looks:
        eye, right, up = look.eye[:3], look.eye[3:6], look.eye[6:9]
        way, wide = np.cross(up, right), np.tan(np.radians(look.eye[9]) / 2)

        def met(to, less):
            """The names of what stands there, and how near the first is."""
            long, names, first = np.linalg.norm(to), [], 1.0
            for part, at, axes in look.near:
                part.at, part.axes = at, axes
                share = part.before(eye, to)
                if share * long < long - less:
                    names.append(part.name)
                    first = min(first, share)
            return names, first * long

        if me in look.bodies:
            body = look.bodies[me]
            # The belly, the chest and the head.
            shut = [met(body[k] - eye, 0.8)[0] for k in (0, 1, 3)]
            if sum(map(bool, shut)) >= 2:
                behind[max(sum(shut, []), key=sum(shut, []).count)].append(look.t)
        over = [met((way + right * x * wide * look.eye[10] / look.eye[11] + up * y * wide) * 1.2, 0)[0] for x, y in GRID]
        if sum(map(bool, over)) >= len(GRID) / 3:
            lens[max(sum(over, []), key=sum(over, []).count)].append(look.t)
    out = []
    for name, moments in behind.items():
        out += [(a, f"`{name}` stands between the camera and the player from {a:.1f} to {b:.1f} s.") for a, b in stretches(moments, HIDDEN)]
    for name, moments in lens.items():
        out += [(a, f"`{name}` lies over a third of the picture, right before the camera, from {a:.1f} to {b:.1f} s.") for a, b in stretches(moments, HIDDEN)]
    return out


def jumps(eyes):
    if len(eyes) < 3:
        return []
    ways = np.diff(eyes, axis=0)
    turn = np.linalg.norm(np.diff(ways, axis=0), axis=1)
    out = []
    # The first second is the game's to begin in.
    for i in np.flatnonzero((turn > LEAP) & (turn < WITHIN)):
        at = (i + 2) / 60
        if at > 1 and (not out or at - out[-1][0] > 0.5):
            out.append((at, f"The picture jumps by {turn[i] / METRE:.1f} m in one frame at {at:.1f} s."))
    return out


def nowhere(looks):
    """Whoever's feet go on for so long while the body stays in one spot."""
    kept = collections.defaultdict(list)
    for look in looks:
        for one, body in look.bodies.items():
            kept[one].append((look.t, body))
    out = []
    for one, rows in kept.items():
        times, joints = np.array([t for t, _ in rows]), [b for _, b in rows]
        if len(rows) < NOWHERE / EVERY or len({len(b) for b in joints}) != 1:
            continue
        joints = np.array(joints)
        hips = joints[:, 0]
        # The ends of the legs are the lowest two.
        rest = np.sort(np.linalg.norm(np.diff(joints - hips[:, None], axis=0), axis=2), axis=1)[:, -2:].mean(1) / np.maximum(np.diff(times), EVERY)
        yield one, times, hips, rest


def on_words(words, end):
    since, long = {}, collections.defaultdict(list)
    for t, now in words + [(end, set())]:
        for one in [one for one in since if one not in now]:
            long[one].append((since.pop(one), t))
        for one in now:
            since.setdefault(one, t)
    out = []
    for one, times in long.items():
        a, b = max(times, key=lambda ab: ab[1] - ab[0])
        if b - a >= OVER:
            low, top = one.split(" ~~ ", 1)
            what = f"the edge of `{top[1:]}` runs" if top.startswith("=") else f"\"{top}\" lies"
            out.append((a, f"On \"{low}\" {what} for {b - a:.1f} s, from {a:.1f} s."))
    return out
