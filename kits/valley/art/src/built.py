"""What people built in the valley: houses, walls, a bridge, a mill, a camp. Each returns its heaps by material."""

import numpy as np
from heap import Heap, turned, unit

STONE = np.array([0.575, 0.555, 0.51])      # the grey limestone of the country
TRIM = np.array([0.66, 0.64, 0.585])
WHITE = np.array([0.90, 0.88, 0.83])
SLATE = np.array([0.40, 0.42, 0.46])
OAK = np.array([0.42, 0.385, 0.34])
GLASS = np.array([0.07, 0.085, 0.10])


class Made:
    def __init__(s, seed, wall='ValleyWall', stone=STONE):
        s.rng = np.random.default_rng(seed)
        s.stone = stone
        s.wall, s.trim, s.roof = Heap(wall), Heap('ValleyStone'), Heap('ValleySlate')
        s.wood, s.dark = Heap('ValleyPlanks'), Heap('Plain')

    def parts(s):
        return {k: h for k, h in (('Wall', s.wall), ('Trim', s.trim), ('Roof', s.roof), ('Wood', s.wood), ('Dark', s.dark)) if h.f}


def worn(y, high):
    """Damp at the foot, dark under the eaves."""
    return (0.62 + 0.38 * np.clip(y / 0.9, 0, 1)) * (1 - 0.22 * np.clip((y - high + 0.5) / 0.5, 0, 1))


def face(m, at, long, high, holes, top=None, tint=1.0):
    """A wall from u=0 to `long`; `at(u, y, d)` puts a place on it, d out of it. holes: left, right, sill, head, what."""
    top = top or (lambda u: high)
    us = sorted({0.0, long, *np.linspace(0, long, max(2, int(long / 1.6) + 1)).round(3), *[x for h in holes for x in h[:2]]})
    ys = sorted({-0.6, 0.0, 0.9, high, *[y for h in holes for y in h[2:4]]})
    for a, b in zip(us, us[1:]):
        for c, d in zip(ys, ys[1:]):
            if any(h[0] <= (a + b) / 2 <= h[1] and h[2] <= (c + d) / 2 <= h[3] for h in holes):
                continue
            m.wall.add([at(a, c, 0), at(b, c, 0), at(b, d, 0), at(a, d, 0)], [(0, 1, 2, 3)], [m.stone * tint * worn(y, 99) for y in (c, c, d, d)])
        if top(a) > high + 0.01 or top(b) > high + 0.01:
            m.wall.add([at(a, high, 0), at(b, high, 0), at(b, top(b), 0), at(a, top(a), 0)], [(0, 1, 2, 3)], m.stone * tint)
    for h in holes:
        opening(m, at, *h)


def opening(m, at, a, b, c, d, what):
    deep = 0.28
    side = STONE * 0.62
    for p, q in (((a, c), (a, d)), ((b, d), (b, c)), ((a, d), (b, d)), ((b, c), (a, c))):
        m.trim.add([at(*p, 0), at(*q, 0), at(*q, -deep), at(*p, -deep)], [(0, 1, 2, 3)], side)

    def bar(u0, u1, y0, y1, d0, d1, heap, color):
        P = [at(u, y, z) for u in (u0, u1) for y in (y0, y1) for z in (d0, d1)]
        for f in ((1, 5, 7, 3), (0, 1, 3, 2), (4, 6, 7, 5), (2, 3, 7, 6), (0, 4, 5, 1)):
            heap.add([P[i] for i in f], [(0, 1, 2, 3)], color)

    # A lintel and a sill of cut stone, and the stones of its sides.
    bar(a - 0.22, b + 0.22, d, d + 0.26, 0, 0.035, m.trim, TRIM)
    if c > 0.2:
        bar(a - 0.12, b + 0.12, c - 0.13, c, 0, 0.09, m.trim, TRIM * 0.95)
    for u0, u1 in ((a - 0.2, a), (b, b + 0.2)):
        y = max(c, 0)
        while y < d - 0.1:
            t = m.rng.uniform(0.28, 0.42)
            bar(u0 if m.rng.random() < 0.5 else (u0 + (0.07 if u0 < a else 0)), u1, y + 0.01, min(y + t, d) - 0.01, 0, 0.025, m.trim, TRIM * m.rng.uniform(0.86, 1.02))
            y += t

    if what in ('window', 'church'):
        m.dark.add([at(a, c, -0.2), at(b, c, -0.2), at(b, d, -0.2), at(a, d, -0.2)], [(0, 1, 2, 3)], [GLASS, GLASS, GLASS * 2.4, GLASS * 2.0])
        frame = np.array([0.72, 0.70, 0.63])
        w = (b - a) / 2
        for u0, u1, y0, y1 in ((a, a + 0.07, c, d), (b - 0.07, b, c, d), (a, b, d - 0.07, d), (a, b, c, c + 0.08), (a + w - 0.04, a + w + 0.04, c, d), *[(a, b, c + (d - c) * k - 0.015, c + (d - c) * k + 0.015) for k in (0.34, 0.67)]):
            bar(u0, u1, y0, y1, -0.2, -0.15, m.dark, frame)
        for u0, s in ((a, -1), (b, 1)):            # shutters, folded back against the wall
            if what == 'window' and m.rng.random() < 0.86:
                p, q = sorted((u0 + s * 0.04, u0 + s * (w + 0.02)))
                paint = np.array([0.30, 0.38, 0.40]) * m.rng.uniform(0.85, 1.1)
                bar(p, q, c, d, 0.03, 0.075, m.dark, paint)
                for y in (c + 0.18, d - 0.28):
                    bar(p, q, y, y + 0.1, 0.075, 0.1, m.dark, paint * 0.75)
    else:
        color = {'door': np.array([0.26, 0.33, 0.30]), 'gate': OAK}.get(what, GLASS * 0.4)
        z = -0.16 if what != 'open' else -deep
        m.wood.add([at(a, c, z), at(b, c, z), at(b, d, z), at(a, d, z)], [(0, 1, 2, 3)], color)
        if what == 'gate':
            for y in (0.4, d - 0.6):
                bar(a, b, y, y + 0.18, z, z + 0.05, m.wood, OAK * 0.8)
            bar((a + b) / 2 - 0.02, (a + b) / 2 + 0.02, c, d, z, z + 0.012, m.wood, OAK * 0.2)


def slates(m, long, deep, eave, ridge, over=0.3, gable=0.18, sag=0.09, at=(0, 0, 0), turn=np.eye(3), tint=1.0):
    """Two slopes that have sunk a little in the middle, and the tiles along their ridge."""
    n = max(4, int(long / 1.6))
    xs = np.linspace(-long / 2 - gable, long / 2 + gable, n + 1)
    half = deep / 2
    slope = (ridge - eave) / half
    place = lambda P: (np.asarray(P, float) @ turn.T + np.array(at)).tolist()
    low = lambda x: sag * np.cos(np.pi * np.clip(x / long, -0.5, 0.5))
    for s in (-1, 1):
        rows = [(half + over, eave - over * slope), (half * 0.5, (eave + ridge) / 2), (0, ridge)]
        P, C = [], []
        for k, (z, y) in enumerate(rows):
            for x in xs:
                P.append((x, y + 0.1 - low(x) * (0.4, 1.2, 1.0)[k], z * s))
                C.append(SLATE * tint * m.rng.uniform(0.9, 1.08) * (0.86, 1.0, 1.05)[k])
        w = n + 1
        F = [(k * w + i, k * w + i + 1, (k + 1) * w + i + 1, (k + 1) * w + i) for k in range(2) for i in range(n)]
        m.roof.add(place(P), F if s > 0 else [f[::-1] for f in F], C)
        # Its thickness along the eaves and the gables, and the dark under it.
        e = P[:w]
        f = [(x, y - 0.1, z) for x, y, z in e]
        m.roof.add(place(e + f), [(i, w + i, w + i + 1, i + 1) if s > 0 else (i + 1, w + i + 1, w + i, i) for i in range(n)], SLATE * 0.6)
        for i, flip in ((0, s < 0), (n, s > 0)):
            line = [P[k * w + i] for k in range(3)]
            under = [(x, y - 0.13, z) for x, y, z in line]
            quads = [(k, k + 1, 4 + k, 3 + k) for k in range(2)]
            m.roof.add(place(line + under), quads if not flip else [q[::-1] for q in quads], TRIM * 0.6)
    line = [((x), ridge + 0.13 - low(x), 0) for x in xs]
    m.trim.tube(place(line), 0.11, 6, np.array([0.55, 0.36, 0.27]))


def chimney(m, x, y0, y1, z=0.0, wide=0.85, deep=0.6, at=(0, 0, 0), turn=np.eye(3)):
    place = np.array([x, 0, z]) @ turn.T + np.array(at)
    m.wall.box((-wide / 2, y0, -deep / 2), (wide / 2, y1, deep / 2), m.stone * 0.86, at=place, turn=turn)
    m.trim.box((-wide / 2 - 0.07, y1, -deep / 2 - 0.07), (wide / 2 + 0.07, y1 + 0.13, deep / 2 + 0.07), TRIM * 0.8, at=place, turn=turn)
    for k in (-0.2, 0.2):
        m.trim.tube([place + np.array([k, y1 + 0.1, 0]) @ turn.T, place + np.array([k, y1 + 0.5, 0]) @ turn.T], 0.1, 8, np.array([0.58, 0.34, 0.24]), cap=True)


def house(m, long, deep, eave, ridge, front=(), back=(), left=(), right=(), chimneys=(), at=(0, 0, 0), yaw=0, tint=1.0, sag=0.09):
    """A long house with a gable at each end; its front looks to +z."""
    turn = turned(yaw)
    put = lambda x, y, z: tuple(np.array([x, y, z]) @ turn.T + np.array(at))
    a, b = long / 2, deep / 2
    gable = lambda u: eave + (ridge - eave) * (1 - abs(u - b) / b)
    face(m, lambda u, y, d: put(u - a, y, b + d), long, eave, front, tint=tint)
    face(m, lambda u, y, d: put(a - u, y, -b - d), long, eave, back, tint=tint)
    face(m, lambda u, y, d: put(a + d, y, b - u), deep, eave, right, gable, tint)
    face(m, lambda u, y, d: put(-a - d, y, u - b), deep, eave, left, gable, tint)
    for x in (-a, a):                # cut stones up each corner, long and short in turn
        for z in (-b, b):
            y, k = -0.4, 0
            while y < eave - 0.15:
                t = m.rng.uniform(0.3, 0.42)
                p, q = (0.5, 0.26) if k % 2 else (0.26, 0.5)
                sx, sz = np.sign(x), np.sign(z)
                lo = (min(x + sx * 0.03, x - sx * p), y + 0.01, min(z + sz * 0.03, z - sz * q))
                hi = (max(x + sx * 0.03, x - sx * p), min(y + t, eave) - 0.01, max(z + sz * 0.03, z - sz * q))
                m.trim.box(lo, hi, TRIM * m.rng.uniform(0.82, 1.0) * worn(y, 99), at=at, turn=turn)
                y, k = y + t, k + 1
    slates(m, long, deep, eave, ridge, at=at, turn=turn, tint=tint, sag=sag)
    for x in chimneys:
        chimney(m, x, ridge - 0.9, ridge + 1.1, at=at, turn=turn)


W = lambda x, y=0.95, w=0.95, h=1.35: (x - w / 2, x + w / 2, y, y + h, 'window')
D = lambda x, w=1.05, h=2.1, what='door': (x - w / 2, x + w / 2, 0.0, h, what)


def dish(m, at, yaw, r=0.36):
    """A satellite dish on an arm."""
    turn = turned(yaw, -28)
    at = np.array(at, float)
    n, P, C = 14, [], []
    for k, d in ((0, 0.0), (0.6, 0.045), (1, 0.12)):
        for i in range(n):
            a = 2 * np.pi * i / n
            P.append(np.array([np.cos(a) * r * k, np.sin(a) * r * k, d]) @ turn.T + at)
            C.append([0.80, 0.80, 0.78])
    F = [(k * n + i, k * n + (i + 1) % n, (k + 1) * n + (i + 1) % n, (k + 1) * n + i) for k in range(2) for i in range(n)]
    m.dark.add(P, F, C)
    m.dark.add(P, [f[::-1] for f in F], np.array(C) * 0.7)
    m.dark.tube([at, np.array([0, 0.05, 0.42]) @ turn.T + at], 0.014, 5, [0.5, 0.5, 0.5])
    m.dark.tube([at, at - np.array([0, 0.12, 0.3]) @ turned(yaw).T], 0.025, 5, [0.4, 0.4, 0.4])


def cottage():
    """The white house, which one sees from the ford."""
    m = Made(1, 'ValleyLime', WHITE)
    dish(m, (3.9, 3.3, 3.75), 25)
    house(m, 9, 7, 3.0, 5.9, front=[W(1.6), D(3.7), W(6.6, w=1.1)], back=[W(2.4), W(6.4)], right=[W(3.5, 3.2, 0.7, 0.9)], left=[W(3.5, 3.2, 0.7, 0.9)], chimneys=(-4.0,))
    return m


def farmhouse():
    m = Made(2)
    dish(m, (6.5, 5.9, 4.8), 20)
    up = [W(x, 3.55, 0.95, 1.3) for x in (1.7, 4.4, 7, 9.6, 12.3)]
    house(m, 14, 9, 5.6, 9.2, front=[W(1.7), W(4.4), D(7, 1.15, 2.2), W(9.6), W(12.3)] + up, back=[W(3), W(7), W(11)] + up[::2], right=[W(3), W(6, 3.55)], left=[W(3), W(6, 3.55)], chimneys=(-6.4, 6.4), tint=1.06)
    return m


def barn():
    m = Made(3)
    slits = [(x - 0.09, x + 0.09, 1.7, 2.7, 'open') for x in (2.2, 4.4, 13.6, 15.8)]
    house(m, 18, 8, 4.3, 8.3, front=slits + [D(9, 3.6, 3.7, 'gate')], back=slits + [D(9, 3.2, 3.4, 'gate')], right=[D(4, 1.1, 2.0, 'gate'), (3.4, 4.6, 4.6, 6.0, 'open')], left=[(3.4, 4.6, 4.6, 6.0, 'open')], tint=0.9, sag=0.22)
    return m


def stable():
    m = Made(4)
    house(m, 9, 5, 2.7, 4.9, front=[D(1.6, 1.2, 2.1, 'gate'), D(4.5, 1.2, 2.1, 'gate'), D(7.4, 1.2, 2.1, 'gate')], left=[W(2.5, 1.0, 0.7, 0.8)], tint=0.95, sag=0.14)
    return m


def chapel():
    """A small church with a square tower and a pointed roof: it stands on the hill, and is seen from both ends."""
    m = Made(5)
    tall = [(x - 0.42, x + 0.42, 1.5, 3.7, 'church') for x in (2.2, 5.0, 7.8)]
    m.rng = np.random.default_rng(11)
    house(m, 10, 6.4, 4.6, 8.0, front=tall, back=tall, right=[(2.5, 3.9, 1.8, 4.4, 'church')], at=(2.5, 0, 0), tint=1.08, sag=0.05)
    at = np.array([-4.4, 0, 0])
    for yaw, holes in ((0, []), (90, []), (180, []), (270, [D(1.9, 1.3, 2.4)])):
        turn = turned(yaw)
        bell = [(1.2, 2.6, 8.2, 10.0, 'open')]
        face(m, lambda u, y, d, t=turn: tuple(np.array([u - 1.9, y, 1.9 + d]) @ t.T + at), 3.8, 11.0, bell + holes, tint=1.08)
        a = [np.array([-2.15, 10.95, 2.15]) @ turn.T + at, np.array([2.15, 10.95, 2.15]) @ turn.T + at]
        m.roof.add([a[0], a[1], at + [0, 17.5, 0]], [(0, 1, 2)], [SLATE * 0.85, SLATE, SLATE * 1.1])
        for y in (3.6, 7.4, 10.8):
            m.trim.box((-2.0, y, 1.8), (2.0, y + 0.2, 2.02), TRIM * 0.92, at=at, turn=turn)
    m.dark.box((-0.035, 17.3, -0.035), (0.035, 19.0, 0.035), GLASS, at=at)
    m.dark.box((-0.4, 18.35, -0.03), (0.4, 18.42, 0.03), GLASS, at=at)
    return m


def mill():
    """The mill at the ford: tall and narrow, its wheel on the side of the water."""
    m = Made(6)
    house(m, 8, 7, 6.4, 10.0, front=[D(2, 1.2, 2.2), W(5.5), W(2, 3.9), W(5.5, 3.9)], back=[W(4, 3.9)], right=[W(3.5, 6.6, 0.8, 1.1)], left=[W(3.5, 6.6, 0.8, 1.1)], chimneys=(-3.2,), tint=0.94, sag=0.16)
    at = np.array([5.0, 1.0, 0])
    for x in (-0.45, 0.45):
        ring = [at + [x, np.cos(a) * 2.3, np.sin(a) * 2.3] for a in np.linspace(0, 2 * np.pi, 17)]
        m.wood.tube(ring, 0.12, 4, OAK * 0.6)
        for a in np.arange(4) * np.pi / 4:
            m.wood.tube([at + [x, np.cos(a) * 2.3, np.sin(a) * 2.3], at - [-x, np.cos(a) * 2.3, np.sin(a) * 2.3]], 0.07, 4, OAK * 0.65)
    for a in np.linspace(0, 2 * np.pi, 17)[:-1]:
        m.wood.box((-0.5, 1.95, -0.03), (0.5, 2.45, 0.03), OAK * 0.55, at=at, turn=turned(0, np.degrees(a)), bottom=True)
    m.wood.tube([at + [-1.2, 0, 0], at + [0.7, 0, 0]], 0.16, 8, OAK * 0.5, cap=True)
    return m


def yard_wall(seed, long=3.0, high=1.15):
    """A dry stone wall, its cap of stones on edge."""
    m = Made(seed)
    m.wall = Heap('ValleyRubble')
    n = 4
    xs = np.linspace(-long / 2, long / 2, n + 1)
    tone = np.array([0.62, 0.60, 0.53])
    for s in (-1, 1):
        P, C = [], []
        for y, d, k in ((-0.5, 0.36, 0.5), (0.0, 0.33, 0.58), (0.35, 0.3, 0.9), (high - 0.18, 0.23, 1.0)):
            for i, x in enumerate(xs):
                P.append((x, y, s * (d + (0 if i in (0, n) else m.rng.uniform(-0.03, 0.03)))))
                C.append(tone * k * m.rng.uniform(0.92, 1.06))
        w = n + 1
        F = [(k * w + i, k * w + i + 1, (k + 1) * w + i + 1, (k + 1) * w + i) for k in range(3) for i in range(n)]
        m.wall.add(P, F if s > 0 else [f[::-1] for f in F], C)
    for s in (-1, 1):
        q = [(s * long / 2, -0.5, 0.36), (s * long / 2, -0.5, -0.36), (s * long / 2, high - 0.18, -0.23), (s * long / 2, high - 0.18, 0.23)]
        m.wall.add(q, [(0, 1, 2, 3) if s > 0 else (3, 2, 1, 0)], tone * 0.8)
    x = -long / 2
    while x < long / 2 - 0.05:
        t = min(m.rng.uniform(0.12, 0.26), long / 2 - x)
        h = m.rng.uniform(0.17, 0.3)
        m.wall.box((x, high - 0.2, -0.25), (x + t - 0.015, high - 0.2 + h, 0.25), tone * m.rng.uniform(0.8, 1.12), rng=m.rng, wear=0.018)
        x += t
    return m


def bridge():
    """The old bridge, two of whose three arches still stand. It runs along x, its broken end at +x."""
    m = Made(8)
    deck = lambda x: 3.0 - 0.0055 * x * x
    arches = [(-7.2, 2.9), (0.0, 3.1)]
    end = 4.6

    def under(x):
        for c, r in arches:
            if abs(x - c) < r:
                return -1.6 + np.sqrt(r * r - (x - c) ** 2) * 1.25
        return -3.0

    xs = sorted({*np.arange(-13, end, 0.45).round(3), end, *[c + s * r for c, r in arches for s in (-0.999, 0.999)]})
    rag = {x: 0.0 for x in xs}
    for x in xs:
        if x > 3.2:
            rag[x] = (x - 3.2) * 1.5 + m.rng.uniform(-0.3, 0.3)
    for z, s in ((1.9, 1), (-1.9, -1)):
        for a, b in zip(xs, xs[1:]):
            if (a + b) / 2 > 3.05 and False:
                continue
            ya, yb = under(a + 1e-4), under(b - 1e-4)
            ta, tb = deck(a) + 0.85 - rag[a], deck(b) + 0.85 - rag[b]
            q = [(a, ya, z), (b, yb, z), (b, tb, z), (a, ta, z)]
            c = [STONE * 0.5, STONE * 0.5, STONE * 0.95, STONE * 0.95]
            m.wall.add(q, [(0, 1, 2, 3) if s > 0 else (3, 2, 1, 0)], c)
            i = [(a, deck(a) - rag[a], z - s * 0.4), (b, deck(b) - rag[b], z - s * 0.4), (b, tb, z - s * 0.4), (a, ta, z - s * 0.4)]
            m.wall.add(i, [(3, 2, 1, 0) if s > 0 else (0, 1, 2, 3)], STONE * 0.7)
            m.trim.add([(a, ta + 0.02, z + s * 0.05), (b, tb + 0.02, z + s * 0.05), (b, tb + 0.02, z - s * 0.45), (a, ta + 0.02, z - s * 0.45)], [(0, 1, 2, 3) if s > 0 else (3, 2, 1, 0)], TRIM * 0.85)
    for a, b in zip(xs, xs[1:]):
        ya, yb = under(a + 1e-4), under(b - 1e-4)
        if ya > -2.9 or yb > -2.9:
            m.wall.add([(a, ya, -1.9), (b, yb, -1.9), (b, yb, 1.9), (a, ya, 1.9)], [(0, 1, 2, 3)], STONE * 0.42)
        m.trim.add([(a, deck(a) - rag[a], 1.5), (b, deck(b) - rag[b], 1.5), (b, deck(b) - rag[b], -1.5), (a, deck(a) - rag[a], -1.5)], [(0, 1, 2, 3)], np.array([0.55, 0.5, 0.4]))
    for c, r in arches:               # the ring of cut stones round each arch
        for t in np.linspace(0.06, np.pi - 0.06, 15):
            p = np.array([c - np.cos(t) * (r + 0.22), -1.6 + np.sin(t) * (r + 0.2) * 1.25, 0])
            for z in (1.9, -1.93):
                m.trim.box((-0.21, -0.24, 0), (0.21, 0.24, 0.05), TRIM * m.rng.uniform(0.8, 1.0), at=p + [0, 0, z if z > 0 else z - 0.02], turn=turned(0, 0, -np.degrees(t) + 90), bottom=True)
    m.wall.add([(end, -3, 1.9), (end, -3, -1.9), (end, deck(end) + 0.85 - rag[end], -1.9), (end, deck(end) + 0.85 - rag[end], 1.9)], [(0, 1, 2, 3)], STONE * 0.6)
    for _ in range(26):                                                    # what fell
        k = m.rng.uniform(0.25, 0.7)
        at = (m.rng.uniform(4.0, 10.5), m.rng.uniform(-2.2, -1.4), m.rng.uniform(-3.2, 3.2))
        m.trim.box((-k, -k * 0.5, -k * 0.6), (k, k * 0.5, k * 0.6), TRIM * m.rng.uniform(0.6, 0.9), at=at, turn=turned(*m.rng.uniform(-40, 40, 3)), rng=m.rng, wear=0.06, bottom=True)
    return m


def cross():
    """A wayside cross on three steps."""
    m = Made(9)
    for k in range(3):
        a = 1.15 - 0.33 * k
        m.trim.box((-a, 0.25 * k - (0.4 if k == 0 else 0), -a), (a, 0.25 * (k + 1), a), TRIM * (0.72 + 0.08 * k), rng=m.rng, wear=0.015)
    m.trim.box((-0.3, 0.75, -0.3), (0.3, 1.5, 0.3), TRIM * 0.9)
    m.trim.box((-0.12, 1.5, -0.1), (0.12, 4.1, 0.1), TRIM * 0.95)
    m.trim.box((-0.62, 3.15, -0.095), (0.62, 3.4, 0.095), TRIM * 0.95, bottom=True)
    return m


def fence(seed=20, long=3.0):
    m = Made(seed)
    m.wood.tube([(-long / 2, -0.5, 0), (-long / 2 + 0.02, 1.2, 0.01)], [0.075, 0.065], 6, [OAK * 0.55, OAK * 0.9], cap=True)
    for y in (0.5, 0.95):
        m.wood.box((-long / 2, y - 0.055, 0.05), (long / 2, y + 0.055, 0.09), OAK * m.rng.uniform(0.8, 1.05), rng=m.rng, wear=0.012, bottom=True)
    return m


def gate(long=3.4):
    m = Made(21)
    for x in (-long / 2 - 0.15, long / 2 + 0.15):
        m.wood.box((x - 0.1, -0.5, -0.1), (x + 0.1, 1.55, 0.1), OAK * 0.8, rng=m.rng, wear=0.01)
    for y in (0.25, 0.5, 0.78, 1.08, 1.3):
        m.wood.box((-long / 2, y - 0.045, -0.02), (long / 2, y + 0.045, 0.02), OAK * m.rng.uniform(0.9, 1.15), bottom=True)
    m.wood.box((-0.04, 0.2, 0.02), (0.04, 1.35, 0.05), OAK, bottom=True)
    return m


SPAN = 42           # metres of wire between two poles, and between two pylons
FAR_SPAN = 130


def sagging(h, a, b, sag, thick, color, parts):
    """A wire from one place to another. Three-sided: nobody gets near it."""
    a, b = np.array(a, float), np.array(b, float)
    t = np.linspace(0, 1, parts + 1)
    line = a + (b - a) * t[:, None]
    line[:, 1] -= sag * 4 * t * (1 - t)
    h.tube(line, thick, 3, color)


def pole():
    m = Made(22)
    m.wood.tube([(0, -0.6, 0), (0, 4, 0), (0.03, 7.6, 0)], [0.14, 0.12, 0.09], 7, [OAK * 0.45, OAK * 0.7, OAK * 0.8], cap=True)
    m.wood.box((-0.06, 7.0, -0.95), (0.06, 7.12, 0.95), OAK * 0.7, bottom=True)
    for z in (-0.85, -0.4, 0.4, 0.85):
        m.dark.tube([(0, 7.12, z), (0, 7.28, z)], [0.045, 0.03], 5, [0.75, 0.78, 0.76], cap=True)
    return m


def pole_wires():
    """From one pole's top to the next one's, along x round its middle."""
    h = Heap('Plain')
    for z in (-0.85, -0.4, 0.4, 0.85):
        sagging(h, (-SPAN / 2, 0, z), (SPAN / 2, 0, z), 0.55, 0.014, [0.10, 0.10, 0.11], 8)
    return {'Dark': h}


def pylon(high=27.0):
    """A lattice of steel, its arms along x."""
    h = Heap('Plain')
    steel = np.array([0.50, 0.52, 0.53])
    wide = lambda y: 2.6 - 2.05 * min(y / 17.0, 1)
    levels = [-0.5, 4.2, 8.2, 11.6, 14.4, 17.0, 20.2, 23.4]
    legs = [(1, 1), (1, -1), (-1, -1), (-1, 1)]
    at = lambda leg, y: (leg[0] * wide(max(y, 0)), y, leg[1] * wide(max(y, 0)))
    for leg in legs:
        h.tube([at(leg, y) for y in levels], 0.095, 4, steel)
        h.tube([at(leg, levels[-1]), (0, high, 0)], 0.07, 4, steel)
    for a, b in zip(levels, levels[1:]):
        for p, q in zip(legs, legs[1:] + legs[:1]):
            h.tube([at(p, a), at(q, b)], 0.045, 3, steel * 0.9)
            h.tube([at(q, a), at(p, b)], 0.045, 3, steel * 0.9)
            h.tube([at(p, b), at(q, b)], 0.045, 3, steel * 0.9)
    for y, long in ((17.0, 5.2), (20.2, 6.4), (23.4, 4.6)):
        for s in (-1, 1):
            tip = (s * long, y, 0)
            for z in (-0.55, 0.55):
                h.tube([(s * 0.55, y, z), tip], 0.06, 3, steel)
                h.tube([(s * 0.55, y + 1.5, z), tip], 0.05, 3, steel * 0.95)
            h.tube([tip, (s * long, y - 1.7, 0)], [0.09, 0.09], 6, [0.30, 0.36, 0.34], cap=True)
    return {'Iron': h}


def pylon_wires():
    """From one pylon to the next, along z round its middle, 19 metres up."""
    h = Heap('Plain')
    half = FAR_SPAN / 2
    for y, long in ((17.0, 5.2), (20.2, 6.4), (23.4, 4.6)):
        for s in (-1, 1):
            sagging(h, (s * long, y - 20.7, -half), (s * long, y - 20.7, half), 4.2, 0.03, [0.13, 0.13, 0.14], 14)
    sagging(h, (0, 8, -half), (0, 8, half), 3.4, 0.022, [0.13, 0.13, 0.14], 14)
    return {'Dark': h}


def bale(seed, r=0.72, long=1.25, n=16, far=False):
    """A round bale as the baler dropped it, its net shining a little. From far off it is a drum."""
    h = Heap('ValleyStraw', smooth=True)
    rng = np.random.default_rng(seed)
    straw = np.array([0.80, 0.75, 0.62])
    P, C = [], []
    rings = ((-0.5, 0.97), (0.5, 0.97)) if far else ((-0.5, 0.93), (-0.44, 1.0), (0, 1.015), (0.44, 1.0), (0.5, 0.93))
    for x, k in rings:
        for i in range(n):
            a = 2 * np.pi * i / n
            y = max(np.sin(a), -0.9) * r * k * (1.0 if np.sin(a) < 0 else 0.97)
            P.append((x * long, y + r * 0.9, np.cos(a) * r * k))
            C.append(straw * (0.62 + 0.38 * (np.sin(a) + 1) / 2) * rng.uniform(0.93, 1.05))
    h.add(P, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i)[::-1] for j in range(len(rings) - 1) for i in range(n)], C)
    end = Heap('ValleyStraw')
    for s in (-1, 1):               # the wound ends, darker toward their middle
        for a, b, k in ((0.97, 0.0, 0.76),) if far else ((0.93, 0.55, 0.86), (0.55, 0.12, 0.7), (0.12, 0.0, 0.5)):
            Q = [(s * long / 2, np.sin(t) * r * q * (1 if np.sin(t) > 0 else 0.95) + r * 0.9, np.cos(t) * r * q) for q in (a, b) for t in np.linspace(0, 2 * np.pi, n, endpoint=False)]
            F = [(i, (i + 1) % n, n + (i + 1) % n, n + i) for i in range(n)]
            end.add(Q, F if s < 0 else [f[::-1] for f in F], straw * k)
    k = len(h.v)
    h.v += end.v; h.c += end.c; h.f += [tuple(i + k for i in f) for f in end.f]
    return {'Straw': h}


def shed(long=18.0, deep=10.0, eave=5.2, rise=1.7):
    """An open barn of steel under a round roof, full of bales on one side."""
    m, roof = Made(40), Heap('ValleyIron', smooth=True)
    steel, rust, green = np.array([0.36, 0.38, 0.38]), np.array([0.46, 0.36, 0.30]), np.array([0.36, 0.44, 0.42])
    for x in np.linspace(-long / 2, long / 2, 5):
        for z in (-deep / 2, deep / 2):
            m.dark.box((x - 0.09, -0.6, z - 0.09), (x + 0.09, eave, z + 0.09), steel)
        ribs = [(x, eave + np.sin(a) * rise, np.cos(a) * deep / 2) for a in np.linspace(0, np.pi, 9)]
        m.dark.tube(ribs, 0.06, 4, steel * 0.9)
        m.dark.tube([ribs[0], ribs[-1]], 0.04, 4, steel * 0.9)
    xs, angles = np.linspace(-long / 2 - 0.4, long / 2 + 0.4, 10), np.linspace(-0.06, np.pi + 0.06, 13)
    P, C = [], []
    for x in xs:
        for a in angles:
            P.append((x, eave + 0.08 + np.sin(a) * rise, np.cos(a) * (deep / 2 + 0.25)))
            C.append((rust * m.rng.uniform(0.9, 1.1) if m.rng.random() < 0.16 else green * m.rng.uniform(0.92, 1.06)))
    w = len(angles)
    F = [(i * w + k, i * w + k + 1, (i + 1) * w + k + 1, (i + 1) * w + k)[::-1] for i in range(len(xs) - 1) for k in range(w - 1)]
    roof.add(P, F, C)
    roof.add(np.array(P) - [0, 0.04, 0], [f[::-1] for f in F], np.array(C) * 0.42)
    # One long side is shut with sheets, and bales lie against it.
    for x0, x1 in zip(xs[:-1], xs[1:]):
        c = green * m.rng.uniform(0.88, 1.04)
        roof.add([(x0, 0.5, -deep / 2 - 0.1), (x1, 0.5, -deep / 2 - 0.1), (x1, eave, -deep / 2 - 0.1), (x0, eave, -deep / 2 - 0.1)], [(3, 2, 1, 0)], [c * 0.7, c * 0.7, c, c])
        roof.add([(x0, 0.5, -deep / 2 - 0.08), (x1, 0.5, -deep / 2 - 0.08), (x1, eave, -deep / 2 - 0.08), (x0, eave, -deep / 2 - 0.08)], [(0, 1, 2, 3)], c * 0.4)
    straw = Heap('ValleyStraw', smooth=True)
    one = [bale(k, n=9)['Straw'] for k in (41, 42)]
    for row, (y, z) in enumerate(((0, -1.2), (1.27, -1.95), (2.54, -2.7))):
        for k in range(12):
            b = one[(row + k) % 2]
            straw.add(np.array(b.v) + [-long / 2 + 1.4 + k * 1.38, y, z], b.f, np.array(b.c) * (0.72 + 0.09 * (y > 0) + 0.12 * (z > -1.5)))
    return {'Iron': roof, 'Dark': m.dark, 'Straw': straw}


def ruin():
    """What is left of a house whose roof fell in long ago: a gable with its chimney, and walls that end anywhere."""
    m = Made(43)
    m.wall = Heap('ValleyWall')
    a, b = 5.0, 3.4
    line = {}

    def broken(u, long, low, high, seed):
        rng = np.random.default_rng(seed)
        us = np.linspace(0, long, int(long / 0.8) + 1)
        tops = np.interp(us, [0, long], [high, low]) + rng.uniform(-0.45, 0.45, len(us))
        tops[0] = high
        return us, tops

    def wall(p, q, us, tops, thick=0.5):
        p, q = np.array(p, float), np.array(q, float)
        way = (q - p) / np.linalg.norm(q - p)
        out = np.array([way[2], 0, -way[0]])
        for u0, u1, t0, t1 in zip(us, us[1:], tops, tops[1:]):
            for s in (0, 1):
                base = p + out * (-thick * s)
                P = [base + way * u0 + [0, -0.6, 0], base + way * u1 + [0, -0.6, 0], base + way * u1 + [0, min(0.5, t1), 0], base + way * u0 + [0, min(0.5, t0), 0], base + way * u1 + [0, t1, 0], base + way * u0 + [0, t0, 0]]
                F = [(0, 1, 2, 3), (3, 2, 4, 5)]
                k = 1.0 if s == 0 else 0.8
                m.wall.add(P, [f[::-1] for f in F] if s == 0 else F, [m.stone * j * k for j in (0.5, 0.5, 0.85, 0.85, 1, 1)])
            top = [p + way * u0 + [0, t0, 0], p + way * u1 + [0, t1, 0], p + way * u1 - out * thick + [0, t1, 0], p + way * u0 - out * thick + [0, t0, 0]]
            m.wall.add(top, [(0, 1, 2, 3), (3, 2, 1, 0)], m.stone * [0.72, 0.78, 0.62])      # moss
        for u, t, flip in ((us[0], tops[0], 0), (us[-1], tops[-1], 1)):
            e = [p + way * u + [0, -0.6, 0], p + way * u - out * thick + [0, -0.6, 0], p + way * u - out * thick + [0, t, 0], p + way * u + [0, t, 0]]
            m.wall.add(e, [(0, 1, 2, 3), (3, 2, 1, 0)], m.stone * 0.8)

    us = np.linspace(0, 2 * b, 9)
    wall((-a, 0, -b), (-a, 0, b), us, 3.1 + 2.9 * (1 - np.abs(us - b) / b))
    wall((-a, 0, b), (1.2, 0, b), *broken(0, 6.2, 0.7, 3.1, 2))
    wall((3.0, 0, b), (a, 0, b), *broken(0, 2.0, 1.0, 1.4, 3))
    wall((a, 0, -b), (-a, 0, -b), *[x[::-1] if k else x for k, x in enumerate(broken(0, 10.0, 1.6, 3.1, 4))])
    chimney(m, -a + 0.35, 4.6, 7.0)
    for _ in range(26):             # fallen stones
        x, z = m.rng.uniform(-3.8, 5.8), m.rng.uniform(-2.9, 4.6)
        s = m.rng.uniform(0.14, 0.34, 3)
        m.trim.box(-s, s, TRIM * m.rng.uniform(0.6, 0.85), at=(x, s[1] * 0.5, z), turn=turned(m.rng.uniform(0, 360), m.rng.uniform(-14, 14)), rng=m.rng, wear=0.04)
    for x0, y0, x1, y1, z in ((-4.4, 4.2, 1.5, 0.1, -1.2), (-4.4, 3.6, -0.4, 0.1, 1.5)):       # two rafters, one end down
        m.wood.tube([(x0, y0, z), (x1, y1, z + 0.6)], 0.09, 5, OAK * 0.6, cap=True)
    return m


def silo(r=2.1, high=9.0):
    """A tall steel bin for grain."""
    h = Heap('ValleyIron', smooth=True)
    steel, n = np.array([0.60, 0.62, 0.62]), 18
    rows = [(1, -0.5, 0.5), (1, 0.6, 0.85), (1, high * 0.5, 0.95), (1, high, 1.0), (0.12, high + 1.5, 0.9)]
    P = [(np.cos(a) * r * k, y, -np.sin(a) * r * k) for k, y, _ in rows for a in np.linspace(0, 2 * np.pi, n, endpoint=False)]
    C = [steel * c for _, _, c in rows for _ in range(n)]
    h.add(P, [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i) for j in range(len(rows) - 1) for i in range(n)] + [tuple((len(rows) - 1) * n + i for i in range(n))], C)
    d = Heap('Plain')
    for z in (-0.25, 0.25):
        d.tube([(r + 0.12, 0.3, z), (r + 0.12, high, z)], 0.03, 4, steel * 0.6)
    for y in np.arange(0.6, high, 0.45):
        d.tube([(r + 0.12, y, -0.25), (r + 0.12, y, 0.25)], 0.018, 3, steel * 0.6)
    return {'Iron': h, 'Dark': d}


CLOTH = np.array([0.44, 0.42, 0.30])


def tent():
    """A ridge tent for a section, 4 by 5 metres, its walls a little slack."""
    h, m = Heap('ValleyCloth', smooth=True), Made(24)
    xs = np.linspace(-2.6, 2.6, 7)
    for s in (-1, 1):
        P, C = [], []
        for z, y, slack in ((2.3, 0.0, 0), (2.15, 0.85, 0.05), (1.1, 1.75, 0.12), (0, 2.65, 0)):
            for i, x in enumerate(xs):
                P.append((x, y - (slack if i % 2 else 0) - (0.08 if y > 2 and 0 < i < 6 else 0), s * z))
                C.append(CLOTH * (0.7 + 0.12 * y) * (0.9 if i % 2 else 1.0))
        w = len(xs)
        F = [(k * w + i, k * w + i + 1, (k + 1) * w + i + 1, (k + 1) * w + i) for k in range(3) for i in range(w - 1)]
        h.add(P, F if s > 0 else [f[::-1] for f in F], C)
        for x, d in ((2.6, 1), (-2.6, -1)):
            q = [(x, 0, s * 2.3), (x, 0.85, s * 2.15), (x, 2.6, 0), (x - d * 0.5, 0, s * 0.35)]
            for f in ((0, 1, 2, 3), (3, 2, 1, 0)):
                h.add(q, [f], CLOTH * [0.72])
            m.wood.tube([(x + d * 0.02, 2.6, 0), (x + d * 1.9, -0.05, 0)], 0.012, 4, [0.7, 0.66, 0.5])
        for x in (-2, 0, 2):
            m.wood.tube([(x, 0.85, s * 2.15), (x, -0.05, s * 3.2)], 0.012, 4, [0.7, 0.66, 0.5])
    h.add([(-2.2, 0.02, 1.2), (2.2, 0.02, 1.2), (2.2, 0.02, -1.2), (-2.2, 0.02, -1.2)], [(0, 1, 2, 3)], CLOTH * 0.2)
    return {'Cloth': h, 'Wood': m.wood}


def hut():
    """Half a tube of corrugated iron, as armies have long put them up in a day. 12 by 7 metres."""
    h, m = Heap('ValleyIron', smooth=True), Made(25)
    iron = np.array([0.40, 0.42, 0.34])
    xs, r = np.linspace(-6, 6, 13), 3.4
    P, C = [], []
    angles = np.linspace(-0.08, np.pi + 0.08, 15)
    for x in xs:
        for a in angles:
            P.append((x, np.sin(a) * r + 0.12, np.cos(a) * r))
            C.append(iron * m.rng.uniform(0.9, 1.05) * (0.6 + 0.4 * min(1, np.sin(max(a, 0.05)) * 2)))
    w = len(angles)
    h.add(P, [(i * w + k, i * w + k + 1, (i + 1) * w + k + 1, (i + 1) * w + k)[::-1] for i in range(12) for k in range(w - 1)], C)
    for s in (-1, 1):
        x = s * 5.85
        line = [(x, max(np.sin(a), 0) * (r - 0.05) + 0.1, np.cos(a) * (r - 0.05)) for a in np.linspace(0, np.pi, 13)]
        line = [(x, -0.4, r - 0.05)] + line + [(x, -0.4, -r + 0.05)]
        F = [tuple(range(len(line)))]
        m.wood.add(line, F if s < 0 else [F[0][::-1]], OAK * 1.05)
        for z, a, b, c, dark in ((0, 0.6, -0.1, 2.1, 0), (-1.9, 0.42, 1.0, 1.9, 1), (1.9, 0.42, 1.0, 1.9, 1)):
            for g, k in ((0.07, 1.4), (0, 0.6 if not dark else 0)):
                m.dark.box((x - 0.04 - (0.02 if g == 0 else 0), a and b - g, z - a - g), (x + 0.04 + (0.02 if g == 0 else 0), c + g, z + a + g), GLASS if (dark and g == 0) else OAK * k)
    return {'Iron': h, 'Wood': m.wood, 'Dark': m.dark}


def sandbags(seed, long=3.0, rows=5):
    h = Heap('ValleySack', smooth=True)
    rng = np.random.default_rng(seed)
    sack = np.array([0.60, 0.53, 0.38])
    for k in range(rows):
        for d in ((-0.2, 0.2) if k < rows - 1 else (0,)):
            x = -long / 2 + (0.3 if k % 2 else 0)
            while x < long / 2 - 0.2:
                at = np.array([x + 0.3, 0.1 + k * 0.19, d + rng.normal(0, 0.02)])
                P, C, n = [], [], 6
                for u, r in ((-0.31, 0.5), (-0.2, 0.95), (0.2, 0.95), (0.31, 0.5)):
                    for i in range(n):
                        a = 2 * np.pi * i / n
                        P.append(at + [u, np.sin(a) * 0.115 * r, np.cos(a) * 0.21 * r])
                        C.append(sack * (0.62 + 0.38 * (np.sin(a) + 1) / 2))
                F = [(j * n + i, j * n + (i + 1) % n, (j + 1) * n + (i + 1) % n, (j + 1) * n + i)[::-1] for j in range(3) for i in range(n)]
                h.add(P, F + [tuple(range(n)), tuple(3 * n + i for i in reversed(range(n)))], np.array(C) * rng.uniform(0.85, 1.08))
                x += 0.6
    return {'Sack': h}


def sign():
    """A post with a board to each side."""
    m = Made(27)
    m.wood.tube([(0, -0.5, 0), (0, 2.7, 0)], [0.07, 0.06], 6, [OAK * 0.6, OAK], cap=True)
    for y, yaw, s in ((2.4, 6, 1), (2.05, -5, -1)):
        t = turned(yaw)
        m.dark.box((0.06 if s > 0 else -1.2, y - 0.13, -0.02), (1.2 if s > 0 else -0.06, y + 0.13, 0.02), [0.80, 0.78, 0.70], turn=t, bottom=True)
        for a in np.arange(0.2, 1.05, 0.13):
            m.dark.box((s * a - 0.035, y - 0.06, -0.026), (s * a + 0.035, y + 0.06, 0.026), GLASS, turn=t)
    return m


def mast():
    m = Made(28)
    m.dark.tube([(0, -0.5, 0), (0, 9, 0)], [0.07, 0.045], 8, [0.72, 0.72, 0.68], cap=True)
    return m
