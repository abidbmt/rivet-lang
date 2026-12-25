"""Trees, hedges, grass and corn, all of flat pictures on a few branches."""

import numpy as np
from heap import Heap, unit

FULL, ROUND, HANGS, LOOSE = [(x / 2 + 0.004, y / 2 + 0.004, x / 2 + 0.496, y / 2 + 0.496) for x, y in ((0, 0), (1, 0), (0, 1), (1, 1))]
BARK = np.array([0.46, 0.42, 0.36])


def pixels(x, y, w, h, size=1024):
    return ((x + 1) / size, (y + 1) / size, (x + w - 1) / size, (y + h - 1) / size)


TALL, DRY = pixels(0, 0, 512, 384), pixels(512, 0, 512, 384)
NETTLE, REED, FERN = pixels(0, 384, 384, 384), pixels(384, 384, 320, 384), pixels(704, 384, 320, 384)
STRIP = pixels(0, 768, 1024, 256)
CORN, STUBBLE = pixels(0, 0, 512, 256, 512), pixels(0, 256, 512, 256, 512)


def crown(rng, h, middle, size, count, card, cells, tint=1.0, hang=False):
    """Clumps over an egg, most near its skin, each lit as if the egg were solid."""
    middle, size = np.array(middle, float), np.array(size, float)
    for i in range(count):
        y = 1 - 2 * (i + 0.5) / count
        a = i * 2.39996 + rng.uniform(-0.3, 0.3)
        way = np.array([np.cos(a) * np.sqrt(1 - y * y), y, np.sin(a) * np.sqrt(1 - y * y)])
        # Every second one stands on the skin with its tip outward, any way round, so that from every side some are seen
        # whole at the crown's edge. The rest fill it from within: lying on the skin they would be blades at its edge.
        deep = 1 - 0.55 * rng.random() ** 2.2
        if not i % 2:
            deep *= 0.72
        at = middle + way * size * deep
        k = card * rng.uniform(0.8, 1.2)
        out = unit(way * [1, 0.55, 1] + rng.normal(0, 0.35, 3))
        if i % 2:
            out = unit(np.cross([0, 1, 0] if hang else way, rng.normal(0, 1, 3)) + way * rng.normal(0, 0.3))
        right = unit(np.cross([0, 1, 0], out) + rng.normal(0, 0.12, 3))
        up = np.cross(out, right)
        shade = tint * (0.62 + 0.38 * deep) * (0.8 + 0.2 * np.clip((at[1] - middle[1]) / size[1] * 0.7 + 0.6, 0, 1))
        cell = cells[rng.integers(len(cells))]
        if rng.random() < 0.5 and not hang:
            cell = (cell[2], cell[1], cell[0], cell[3])
        h.card(at, right * k, up * k * (1.35 if hang else 1), cell, lambda p: unit((p - middle) / size + [0, 0.35, 0]), shade)


def branches(rng, w, foot, top, thick, ends, color=BARK, lean=0.3):
    """A trunk that bends a little, and a branch to each of `ends`."""
    foot, top = np.array(foot, float), np.array(top, float)
    n = 6
    line = [foot + (top - foot) * t + np.array([np.sin(t * 5) * lean, 0, np.cos(t * 4) * lean - lean]) * t for t in np.linspace(0, 1, n)]
    radii = thick * np.array([1.45, 1.0, 0.92, 0.84, 0.72, 0.5])
    w.tube(line, radii, 8, [color * k for k in np.linspace(0.62, 1, n)])
    for e in ends:
        e = np.array(e, float)
        t = rng.uniform(0.55, 0.95)
        a = foot + (top - foot) * t
        a = line[int(t * (n - 1))]
        mid = (a + e) / 2 + [0, -0.12 * np.linalg.norm(e - a), 0]
        w.tube([a, mid, e], [thick * 0.5, thick * 0.34, thick * 0.12], 5, color * 0.85)


def tree(seed, high, thick, eggs, card, cells, tint=1.0, hang=False, bare=0.3, color=BARK):
    rng = np.random.default_rng(seed)
    w, h = Heap('ValleyBark', smooth=True), Heap('leaves')
    branches(rng, w, (0, -0.5, 0), (0, high * 0.72, 0), thick, [np.array(m) * [0.8, 1, 0.8] for m, _, _ in eggs[1:]], color, lean=0.03 * high * bare)
    for m, size, count in eggs:
        crown(rng, h, m, size, count, card, cells, tint, hang)
    return w, h


def oak(seed, high=9.5):
    rng = np.random.default_rng(seed)
    k = high / 9.5
    eggs = [((0, 6.4 * k, 0), (2.7 * k, 2.4 * k, 2.7 * k), 58)]
    for i in range(6):
        a = i * 1.05 + rng.uniform(-0.25, 0.25)
        r = rng.uniform(1.9, 2.8) * k
        eggs.append(((np.cos(a) * r, rng.uniform(4.5, 6.6) * k, np.sin(a) * r), (1.95 * k, 1.5 * k, 1.95 * k), 32))
    eggs.append(((0.3, 8.1 * k, -0.2), (1.8 * k, 1.3 * k, 1.8 * k), 20))
    return tree(seed, high, 0.3 * k, eggs, 1.95 * k, [FULL, FULL, ROUND, LOOSE])


def poplar(seed, high=14.0):
    eggs = [((0, high * t, 0), (r, high * 0.13, r), n) for t, r, n in ((0.16, 0.7, 14), (0.3, 1.05, 24), (0.45, 1.2, 28), (0.6, 1.1, 26), (0.75, 0.85, 20), (0.89, 0.45, 12))]
    return tree(seed, high, 0.24, eggs, 1.75, [FULL, FULL, ROUND], tint=0.94, bare=0.05)


def apple(seed):
    rng = np.random.default_rng(seed)
    eggs = [((0, 2.9, 0), (1.5, 1.0, 1.5), 22)] + [((np.cos(a) * 1.2, rng.uniform(2.3, 2.9), np.sin(a) * 1.2), (0.95, 0.75, 0.95), 11) for a in (0.4, 2.3, 4.4)]
    return tree(seed, 4.0, 0.16, eggs, 1.25, [FULL, ROUND], tint=1.0, bare=0.8)


def willow(seed):
    rng = np.random.default_rng(seed)
    eggs = [((0, 5.2, 0), (2.3, 1.7, 2.3), 26)] + [((np.cos(a) * 2.3, rng.uniform(3.2, 4.0), np.sin(a) * 2.3), (1.3, 1.7, 1.3), 15) for a in (0.2, 1.4, 2.7, 3.9, 5.2)]
    return tree(seed, 6.5, 0.38, eggs, 1.7, [HANGS], tint=1.0, hang=True)


def bush(seed, size=1.0):
    h = Heap('leaves')
    crown(np.random.default_rng(seed), h, (0, 0.62 * size, 0), (0.95 * size, 0.75 * size, 0.95 * size), 28, 1.2 * size, [FULL, ROUND, LOOSE], 0.9)
    return h


def hedge(seed, long=4.0, high=2.5, bank=0.75, cards=80, tint=0.95):
    """A hedge that has grown on its bank for three hundred years."""
    rng = np.random.default_rng(seed)
    e, h = Heap('ValleyEarth', smooth=True), Heap('leaves')
    if bank:
        ring = [(-1.15, -0.5), (-0.8, bank * 0.55), (-0.45, bank), (0.45, bank), (0.8, bank * 0.55), (1.15, -0.5)]
        xs = np.linspace(-long / 2, long / 2, 5)
        P, C = [], []
        for i, x in enumerate(xs):
            for z, y in ring:
                j = 0 if i in (0, 4) else rng.uniform(-0.1, 0.1)
                P.append((x, y + j, z + j))
                C.append(np.minimum(1, np.array([0.53, 0.56, 0.49]) * (1 - 0.25 * max(y, 0) / bank) * rng.uniform(0.92, 1.08)))
        n = len(ring)
        F = [(i * n + k, i * n + k + 1, (i + 1) * n + k + 1, (i + 1) * n + k) for i in range(4) for k in range(n - 1)]
        e.add(P, F, C)
        # Growth that hangs over it here and there down to the ground, or a hedge would end in a straight line.
        for i in range(int(long * 6)):
            side = 1 if i % 2 else -1
            low = rng.uniform(0.15, 0.8)
            out = unit([rng.normal(0, 0.5), 0.45, side])
            right = unit(np.cross([0, 1, 0], out))
            up = np.cross(out, right)
            h.card(((i + rng.random()) / 6 - long / 2, low, side * (1.2 - 0.6 * low)), right * rng.uniform(0.9, 1.3), up * rng.uniform(0.8, 1.2), [FULL, ROUND, LOOSE][rng.integers(3)], lambda p: unit([0, 0.8, side]), tint * 0.78)
    thick = 0.62 if bank else 0.45
    for i in range(cards):
        x = (i + 0.5) / cards * long - long / 2
        t = rng.random() ** 0.7
        side = 1 if i % 2 else -1
        y = bank * 0.7 + t * (high - bank * 0.7 - 0.25)
        out = unit([rng.normal(0, 0.45), 0.25 + 0.5 * t, side])
        right = unit(np.cross([0, 1, 0], out))
        k = rng.uniform(1.0, 1.4) * min(1, high / 1.7)
        up = np.cross(out, right)
        cell = [FULL, ROUND, LOOSE][rng.integers(3)]
        h.card((x, y, side * thick * (1 - 0.6 * t) * rng.uniform(0.6, 1.1)), right * k, up * k, cell, lambda p: unit([0, 0.55 + 0.5 * t, side]), tint * (0.68 + 0.32 * t))
    for i in range(int(long * 2)):
        x = (i + 0.5) / 2 - long / 2
        h.card((x, high - 0.3 + rng.normal(0, 0.14), rng.normal(0, 0.12)), unit([1, 0, rng.normal(0, 0.5)]) * 1.3, np.array([0, 1.05, 0]), [ROUND, LOOSE][i % 2], (0, 1, 0), tint)
    return e, h


def tuft(cell, wide, high, cards=3, seed=0, tint=1.0, look='weeds'):
    """Cards through one middle; all of it is lit as the ground is, or its sides would turn black."""
    h = Heap(look)
    rng = np.random.default_rng(seed)
    for i in range(cards):
        a = np.pi * i / cards + rng.uniform(-0.2, 0.2)
        h.card((rng.normal(0, 0.06), high / 2 - 0.03, rng.normal(0, 0.06)), np.array([np.cos(a), 0, np.sin(a)]) * wide, (0, high, 0), cell, (0, 1, 0), [0.8 * tint, 0.8 * tint, tint, tint])
    return h


def sward(seed, side=2.4, rows=7, high=0.3, tint=1.0, dry=0.25):
    """A patch of a meadow: short rows of blades every way, and tufts that stand out of them."""
    h = Heap('weeds')
    rng = np.random.default_rng(seed)
    a0, b0, c0, d0 = STRIP
    low = np.array([0.86, 0.86, 1, 1]) * tint
    for i in range(rows * 5):
        t = (i * 0.618) % 1
        x, z = ((i + 0.5) / (rows * 5) - 0.5) * side, (t - 0.5) * side
        a = rng.uniform(0, np.pi)
        k = rng.uniform(0.75, 1.3) * high
        way = np.array([np.cos(a), 0, np.sin(a)])
        if rng.random() < dry * 0.6:
            h.card((x, k * 0.72, z), way * k * 2.6, (0, k * 1.5, 0), [TALL, DRY][rng.integers(2)], (0, 1, 0), low)
        else:
            from_ = rng.uniform(a0, c0 - 0.26)
            h.card((x, k * 0.45, z), way * 0.85, (0, k, 0), (from_, b0, from_ + 0.25, d0), (0, 1, 0), low)
    return h


def crop(seed, cell, side=2.4, rows=6, high=0.85, tint=1.0):
    h = Heap('corn')
    rng = np.random.default_rng(seed)
    for i in range(rows):
        z = (i + 0.5) / rows * side - side / 2
        a = rng.normal(0, 0.06)
        h.card((0, high / 2 - 0.02, z), np.array([np.cos(a), 0, np.sin(a)]) * side, (0, high * rng.uniform(0.92, 1.06), rng.normal(0, 0.06)), cell, (0, 1, 0), np.array([0.66, 0.66, 1, 1]) * tint)
    for i in range(2):
        x = (i + 0.5) / 2 * side - side / 2
        h.card((x, high / 2 - 0.02, 0), (0, 0, side), (0, high, 0), cell, (0, 1, 0), np.array([0.66, 0.66, 1, 1]) * tint)
    return h
