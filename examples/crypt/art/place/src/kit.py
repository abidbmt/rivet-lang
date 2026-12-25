"""Every shape of the crypt, laid stone by stone. A wall's face is z = 0, its room at +z; a floor's top is y = 0."""

import numpy as np
from heap import *

W, SPRING, TOP = 1.5, 3.2, 6.4  # a square, where the vaults begin, how high a wall goes behind them
H = W / 2
flat = lambda u, v, d: (u, v, d)
kit = {}


def damp(v):
    """Darker at the foot and up in the vault."""
    y = v[:, 1]
    return np.interp(y, [0, 0.12, 0.7, 1.6, 3.2, 6.4], [0.5, 0.62, 0.86, 1, 0.96, 0.7])


def courses(rng, y0, y1, low, high):
    y = [y0]
    while y[-1] < y1 - 0.05:
        t = rng.uniform(low, high)
        y.append(y1 if y1 - y[-1] - t < low * 0.7 else y[-1] + t)
    return y


def wall(h, seed, y0, y1, ys, wide, hole=None, w=W, out=0.02, spread=0.13, chip=0.05, across=1.0, rough=1.0):
    """Courses that go on in the next piece: every second one with a stone across the seam, which looks the same in all pieces."""
    rng = np.random.default_rng(seed)
    half = w / 2
    for i, (a, b) in enumerate(zip(ys, ys[1:])):
        seam = np.random.default_rng(1000 + i * 7 + int(y0 * 10))
        over = seam.uniform(0.16, 0.3) * across
        c = pick(seam, spread)
        d = out * 0.6
        cuts = [-half, half]
        if i % 2:
            cuts = [-half, -half + over, half - over * 0.8, half]
        else:
            d = None
        inner = [cuts[1] if i % 2 else -half, cuts[2] if i % 2 else half]
        n = max(1, round((inner[1] - inner[0]) / (rng.uniform(*wide))))
        parts = np.linspace(*inner, n + 1)
        parts[1:-1] += rng.uniform(-0.2, 0.2, n - 1) * (inner[1] - inner[0]) / n
        spans = [(p, q, False, False, pick(rng, spread), None) for p, q in zip(parts, parts[1:])]
        if i % 2:
            spans += [(cuts[0], cuts[1], True, False, c, d), (cuts[2], cuts[3], False, True, c, d)]
        for p, q, l, r, col, dd in spans:
            for p1, q1, r1, s1 in clip(p, q, a, b, hole):
                split = rough > 1 and s1 - r1 > 0.24 and not l and not r and rng.random() < 0.16
                for r2, s2 in ([(r1, (r1 + s1) / 2), ((r1 + s1) / 2, s1)] if split else [(r1, s1)]):
                    stone(
                        h,
                        rng,
                        p1,
                        q1,
                        r2,
                        s2,
                        flat,
                        col * (rng.uniform(0.9, 1.06) if split else 1),
                        out=out,
                        chip=chip,
                        open_left=l and p1 == p,
                        open_right=r and q1 == q,
                        d=dd,
                    )
    return h


def clip(p, q, a, b, hole):
    if hole is None:
        return [(p, q, a, b)]
    l, r, bottom, top = hole
    if q <= l or p >= r or b <= bottom or a >= top:
        return [(p, q, a, b)]
    out = []
    if l - p > 0.04:
        out.append((p, l, a, b))
    if q - r > 0.04:
        out.append((r, q, a, b))
    lo, hi = max(p, l), min(q, r)
    if bottom - a > 0.04:
        out.append((lo, hi, a, bottom))
    if b - top > 0.04:
        out.append((lo, hi, top, b))
    return out


def plinth(h, seed, w=W):
    rng = np.random.default_rng(seed)
    n = round(w / 0.75)
    half = w / 2
    for i in range(n):
        a, b = -half + i * w / n, -half + (i + 1) * w / n
        c = pick(rng) * 0.92
        j = 0.006
        P = [
            (a + j, 0, 0.085),
            (b - j, 0, 0.085),
            (b - j, 0.24, 0.085),
            (a + j, 0.24, 0.085),
            (b - j, 0.33, 0.0),
            (a + j, 0.33, 0.0),
            (a + j, 0, 0),
            (b - j, 0, 0),
            (b - j, 0.24, 0),
            (a + j, 0.24, 0),
        ]
        h.add(
            P,
            [(0, 1, 2, 3), (3, 2, 4, 5), (0, 3, 9, 6), (1, 7, 8, 2), (3, 5, 9), (2, 8, 4)],
            [c * 0.8] * 2 + [c] * 4 + [c * 0.4] * 4,
        )
    return h


DRESSED = courses(np.random.default_rng(3), 0, SPRING, 0.36, 0.46)
ROUGH = courses(np.random.default_rng(4), 0, SPRING, 0.2, 0.33)
UPPER = courses(np.random.default_rng(5), SPRING, TOP, 0.5, 0.6)
for k in range(4):
    kit[f'Wall{k + 1}'] = plinth(wall(Heap(), 20 + k, 0, SPRING, DRESSED, (0.5, 0.85)), 40 + k).shade(damp)
    kit[f'Rough{k + 1}'] = wall(
        Heap(), 30 + k, 0.1, SPRING, ROUGH, (0.26, 0.55), out=0.02, spread=0.17, chip=0.035, rough=2
    ).shade(damp)
for k in range(2):
    kit[f'Upper{k + 1}'] = wall(Heap(), 50 + k, SPRING, TOP, UPPER, (0.6, 0.9), out=0.025).shade(damp)


# The corner between two walls that goes into the room: long and short stones in turn, at x = 0, z = 0, the room at +x and +z.
def corner(y0, y1, seed):
    h, rng = Heap(), np.random.default_rng(seed)
    ys = courses(rng, y0, y1, 0.32, 0.42)
    for i, (a, b) in enumerate(zip(ys, ys[1:])):
        l, s = (0.42, 0.24) if i % 2 else (0.24, 0.42)
        c = pick(rng) * 1.06
        e = 0.035
        P = [(-l, a + 0.008, -0.02), (e, a + 0.008, -0.02 + 0.0), (e, a + 0.008, e), (-l, a + 0.008, e)]
        box(h, (-l, a + 0.008, -s), (e, b - 0.008, e), c, bevel=0.022, rng=rng)
    return h


kit['Corner'] = corner(0, SPRING, 8).shade(damp)
kit['CornerUpper'] = corner(SPRING, TOP, 9).shade(damp)


def arch(t, half, rise, lead=0.2):
    """How high a pointed arch stands above where it springs, t from its middle."""
    R = half * (1 + lead)
    c = half * lead
    f = lambda x: np.sqrt(np.maximum(R * R - (x + c) ** 2, 0))
    return f(np.abs(np.asarray(t, float))) / f(0.0) * rise


# A bay of the vault, six metres square and three high: four webs of stones that meet in the groins. A room stretches it.
def vault(seed=60, half=3.0, rise=3.0, n=11, far=0.75):
    h, rng = Heap(), np.random.default_rng(seed)
    fine = np.linspace(0, half, 400)
    long = np.r_[0, np.cumsum(np.hypot(np.diff(fine), np.diff(arch(fine, half, rise))))]
    cut = np.interp(np.linspace(0, long[-1], n + 1), long, fine)
    for web in range(4):
        a = web * np.pi / 2
        R = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
        for side in (1, -1):
            for i in range(n):
                x0, x1 = cut[i], cut[i + 1]
                m = (x0 + x1) / 2
                z = [x0, half]
                k = max(1, round((half - m) / far))
                z = np.linspace(m, half, k + 1)
                z[1:-1] += rng.uniform(-0.12, 0.12, k - 1)
                for j in range(k):
                    c = pick(rng, 0.1) * 0.9
                    lift = rng.uniform(0, 0.022)
                    g = 0.012
                    za, zb = z[j] + g, z[j + 1] - g
                    xa, xb = x0 + g * 0.7, x1 - g * 0.7
                    first = j == 0  # the first stone is cut along the groin
                    P = [(xa, xa if first else za), (xa, zb), (xb, zb), (xb, xb if first else za)]
                    P = [(x, max(x, zz) if first else zz) for x, zz in P]
                    if zb - max(xa, za if not first else xa) < 0.03:
                        continue
                    V = [np.array((side * x, SPRING + arch(x, half, rise) + lift, zz)) for x, zz in P]
                    mid = sum(V) / 4 - [0, 0.012, 0]
                    up = [v + [side * 0.0, 0.05, 0] for v in V]
                    f = [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)] + [
                        (t, 5 + t, 5 + (t + 1) % 4, (t + 1) % 4) for t in range(4)
                    ]
                    Q = np.array(V + [mid] + up) @ R.T
                    if side < 0:
                        f = [x[::-1] for x in f]
                    h.add(Q, f, [c * rng.uniform(0.9, 1.04) for _ in range(5)] + [c * 0.25] * 4)
        # the mortar behind the stones closes the joints and holds the light
        for side in (1, -1):
            for x0, x1 in zip(cut, cut[1:]):
                V = [(side * x, SPRING + arch(x, half, rise) + 0.035, z) for x, z in ((x0, x0), (x0, half), (x1, half), (x1, x1))]
                f = [(0, 1, 2), (0, 2, 3)]
                h.add(np.array(V, float) @ R.T, f if side > 0 else [x[::-1] for x in f], STONE * 0.4)
    # it is seen from below
    P = np.array(h.v)
    G = []
    for f in h.f:
        nrm = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
        G.append(f)
    h.f = G
    return h


def down(h):
    """Turns every face of the first five points' fans so that it looks down or inwards."""
    P = np.array(h.v)
    for i, f in enumerate(h.f):
        if len(f) == 3 and np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])[1] > 0:
            h.f[i] = f[::-1]
    return h


kit['Vault'] = down(vault())
kit['VaultWide'] = down(vault(61, 6.5, 3.0, 17, 1.1))


def barrel(seed, wide=2 * W, rise=1.5, long=W):
    h, rng = Heap(), np.random.default_rng(seed)
    half = wide / 2
    fine = np.linspace(-half, half, 500)
    L = np.r_[0, np.cumsum(np.hypot(np.diff(fine), np.diff(arch(fine, half, rise))))]
    n = 14
    cut = np.interp(np.linspace(0, L[-1], n + 1), L, fine)
    for i in range(n):
        x0, x1 = cut[i], cut[i + 1]
        z = (
            [-long / 2, rng.uniform(-0.25, 0.25), long / 2]
            if i % 2
            else [-long / 2, rng.uniform(-0.45, -0.15), rng.uniform(0.15, 0.45), long / 2]
        )
        for a, b in zip(z, z[1:]):
            c = pick(rng, 0.14) * 0.9
            g = 0.012
            lift = rng.uniform(0, 0.025)
            V = [
                np.array((x, SPRING + arch(x, half, rise) + lift, zz))
                for x, zz in ((x0 + g, a + g), (x0 + g, b - g), (x1 - g, b - g), (x1 - g, a + g))
            ]
            mid = sum(V) / 4 - [0, 0.015, 0]
            up = [v + [0, 0.05, 0] if abs(v[0]) < half * 0.8 else v + [np.sign(v[0]) * 0.05, 0, 0] for v in V]
            h.add(
                V + [mid] + up,
                [(0, 1, 4), (1, 2, 4), (2, 3, 4), (3, 0, 4)] + [(t, 5 + t, 5 + (t + 1) % 4, (t + 1) % 4) for t in range(4)],
                [c * rng.uniform(0.9, 1.04) for _ in range(5)] + [c * 0.25] * 4,
            )
    return down(h)


for k in range(2):
    kit[f'Barrel{k + 1}'] = barrel(70 + k)


# The dark stone round a passage's barrel: it closes the joints, and no light of a room comes in over the vault.
def haunch(half=W, rise=1.5, long=W - 0.04, n=14):
    h = Heap()
    x = np.linspace(-1, 1, n + 1)
    low = np.c_[x * (half + 0.08), SPRING + arch(x * half, half, rise) + 0.1]
    low[[0, -1], 1] = SPRING
    loop = np.r_[low, [[half + 0.08, TOP], [-half - 0.08, TOP]]]
    m = len(loop)
    for z in (-long / 2, long / 2):
        h.add([(*p, z) for p in loop], [], STONE * 0.3)
    for i in range(m):
        h.f.append((i, (i + 1) % m, m + (i + 1) % m, m + i))
    for i in range(n):  # its two ends, strip by strip up to the top
        for z in (-long / 2, long / 2):
            (x0, y0), (x1, y1) = low[i], low[i + 1]
            k = [(x0, y0, z), (x1, y1, z), (x1, TOP, z), (x0, TOP, z)]
            quad(h, *(k if z > 0 else k[::-1]), STONE * 0.3)
    return h


kit['Haunch'] = haunch()


def rib(half, rise, deep, thick, seed, n=22, lead=0.2, stilt=0.0, scale_z=1.0):
    """An arch of cut stones in the plane z = 0, hanging `deep` below the vault."""
    h, rng = Heap(), np.random.default_rng(seed)
    s = np.linspace(-1, 1, 600) * half
    y = arch(s, half, rise, lead)
    L = np.r_[0, np.cumsum(np.hypot(np.diff(s), np.diff(y)))]
    T = np.linspace(0, L[-1], n + 1)
    X, Y = np.interp(T, L, s), np.interp(T, L, y)

    def ring(t):
        x, yy = np.interp(t, L, s), np.interp(t, L, y)
        dx, dy = np.interp(t + 0.02, L, s) - np.interp(t - 0.02, L, s), np.interp(t + 0.02, L, y) - np.interp(t - 0.02, L, y)
        m = np.hypot(dx, dy)
        nx, ny = dy / m, -dx / m  # points to the inside of the arch
        t2 = thick / 2
        out = []
        for zz, d in ((-t2, -0.03), (-t2, deep * 0.45), (-t2 * 0.45, deep), (t2 * 0.45, deep), (t2, deep * 0.45), (t2, -0.03)):
            out.append((x + nx * d, SPRING + yy + ny * d, zz * scale_z))
        return out

    for i in range(n):
        c = pick(rng, 0.1) * 1.05
        g = 0.006
        A, B = ring(T[i] + g), ring(T[i + 1] - g)
        h.add(
            A + B,
            [(k, k + 1, 7 + k, 6 + k) for k in range(5)] + [(5, 4, 3, 2, 1, 0), (6, 7, 8, 9, 10, 11)],
            [c * 0.75, c, c, c, c, c * 0.75] * 2,
        )
    P = np.array(h.v)
    for i, f in enumerate(h.f):
        if len(f) == 4:
            v = P[list(f)]
            nn = np.cross(v[1] - v[0], v[2] - v[0])
            m = v.mean(0)
            inward = np.array(
                [-m[0] * 0.6, -1 if abs(m[0]) < half * 0.7 else -0.2, np.sign(m[2]) * 3 if abs(m[2]) > thick * 0.4 else 0]
            )
            if nn @ inward < 0:
                h.f[i] = f[::-1]
    return h


kit['Rib'] = rib(3.0, 3.0, 0.2, 0.42, 80, n=18)  # between two bays, six metres wide
kit['RibLow'] = rib(1.5, 1.5, 0.14, 0.4, 81, n=11)  # across a passage
g = rib(3.0, 3.0, 0.16, 0.26, 82, n=18)  # along a groin: turned by code, so it is stretched with its bay


def groin():
    h = Heap()
    for a in (45, -45):
        r = Heap()
        P = np.array(g.v)
        P[:, 0] *= np.sqrt(2)
        r.add(P, g.f, g.c)
        h.put(r, a)
    b = Heap()
    lathe(b, [(0.24, 0.2, 0.5), (0.24, 0.06, 0.9), (0.2, 0, 1)], 10, STONE * 1.05, at=(0, SPRING + 3 - 0.26, 0))
    b.f = [f[::-1] for f in b.f]
    return h.put(b)


kit['Groin'] = groin()
g = rib(6.5, 3.0, 0.18, 0.32, 83, n=30)
kit['GroinWide'] = groin()
kit['RibWide'] = rib(6.5, 3.0, 0.22, 0.46, 84, n=30)


# What a vault stands on where no pillar is: a corbel.
def corbel():
    h, rng = Heap(), np.random.default_rng(12)
    for y0, y1, r in ((2.62, 2.78, 0.07), (2.78, 2.95, 0.14), (2.95, 3.06, 0.2), (3.06, 3.24, 0.27)):
        box(h, (-r - 0.05, y0, -0.03), (r + 0.05, y1, r), pick(rng) * 1.05, bevel=0.025, bottom=True, rng=rng)
    return h


kit['Corbel'] = corbel()


def pillar():
    """A bundle of shafts on a square foot, as large as the map's stone."""
    h, rng = Heap(), np.random.default_rng(14)
    box(h, (-0.74, 0, -0.74), (0.74, 0.2, 0.74), STONE * 0.85, bevel=0.03, rng=rng)
    box(h, (-0.7, 0.2, -0.7), (0.7, 0.34, 0.7), STONE * 0.92, bevel=0.05, rng=rng)
    cs = [STONE * rng.uniform(0.95, 1.05) for _ in range(20)]

    def shaft(x, z, r, n):
        rings = [(r * 1.28, 0.34, 0.7), (r * 1.3, 0.4, 1), (r * 1.12, 0.46, 0.8), (r * 1.12, 0.5, 1), (r, 0.56, 0.9)]
        ys = np.arange(0.56, 2.64, 0.413)
        for i, (a, b) in enumerate(zip(ys, ys[1:])):
            rings += [(r, a + 0.006, cs[i][0] / 0.56), (r, b - 0.006, cs[i][0] / 0.56 * 0.97), (r - 0.008, b, 0.4)]
        rings += [
            (r, 2.63, 0.9),
            (r * 1.15, 2.67, 1),
            (r * 1.15, 2.71, 0.8),
            (r * 1.03, 2.74, 0.8),
            (r * 1.12, 2.86, 1),
            (r * 1.4, 3.02, 1.05),
            (r * 1.4, 3.05, 0.7),
        ]
        lathe(h, rings, n, STONE, at=(x, 0, z), cap=False)

    shaft(0, 0, 0.5, 14)
    for x, z in ((0.5, 0), (-0.5, 0), (0, 0.5), (0, -0.5)):
        shaft(x, z, 0.16, 10)
    for x, z in ((0.4, 0.4), (-0.4, 0.4), (0.4, -0.4), (-0.4, -0.4)):
        shaft(x, z, 0.11, 8)
    box(h, (-0.8, 3.03, -0.8), (0.8, 3.12, 0.8), STONE, bevel=0.03, bottom=True, rng=rng)
    box(h, (-0.72, 3.12, -0.72), (0.72, 3.24, 0.72), STONE * 1.05, bevel=0.02, bottom=True, rng=rng)
    return h.shade(damp)


kit['Pillar'] = pillar()


def drum():
    """The older kind: thick and round, under a plain block."""
    h, rng = Heap(), np.random.default_rng(15)
    box(h, (-0.74, 0, -0.74), (0.74, 0.26, 0.74), STONE * 0.85, bevel=0.04, rng=rng)
    rings = [(0.74, 0.26, 0.6), (0.75, 0.33, 1), (0.7, 0.4, 0.8), (0.66, 0.44, 1)]
    for i in range(6):
        y = 0.44 + i * 0.36
        k = rng.uniform(0.94, 1.05)
        rings += [(0.65, y + 0.008, k), (0.655, y + 0.18, k), (0.65, y + 0.352, k * 0.95), (0.635, y + 0.36, 0.35)]
    rings += [(0.66, 2.62, 1), (0.71, 2.67, 1), (0.66, 2.72, 0.7), (0.68, 2.8, 0.95), (0.76, 2.98, 1.05), (0.76, 3.0, 0.7)]
    lathe(h, rings, 18, STONE, cap=False)
    box(h, (-0.8, 2.98, -0.8), (0.8, 3.24, 0.8), STONE * 1.03, bevel=0.04, bottom=True, rng=rng)
    return h.shade(damp)


kit['Drum'] = drum()


# Floors, a square each, that go on in the next one.
def flags(seed, cuts, tone=1.0, wear=0.012, look='CryptFloor'):
    h, rng = Heap(look), np.random.default_rng(seed)
    for x0, x1, z0, z1 in cuts:
        c = pick(rng, 0.16) * tone
        stone(
            h,
            rng,
            x0 - H,
            x1 - H,
            z0 - H,
            z1 - H,
            lambda u, v, d: (u, d, -v),
            c,
            out=wear,
            deep=-0.05,
            joint=0.011,
            bevel=0.018,
            chip=0.06,
            d=-rng.uniform(0.0, wear),
            edge=0.22,
        )
    return h


A = [(0, 0.75, 0, 1), (0.75, 1.5, 0, 0.5), (0.75, 1.5, 0.5, 1.5), (0, 0.75, 1, 1.5)]
B = [(0, 1, 0, 0.75), (1, 1.5, 0, 0.75), (0, 0.5, 0.75, 1.5), (0.5, 1.5, 0.75, 1.5)]
C = [(0, 0.9, 0, 0.9), (0.9, 1.5, 0, 0.45), (0.9, 1.5, 0.45, 1.5), (0, 0.45, 0.9, 1.5), (0.45, 0.9, 0.9, 1.5)]
for k, c in enumerate((A, B, C)):
    kit[f'Flags{k + 1}'] = flags(90 + k, c)


def tiles(seed, turned):
    h, rng = Heap('CryptFloor'), np.random.default_rng(seed)
    n = 5
    for i in range(n):
        for j in range(n):
            red = (i + j + turned) % 2
            c = np.array([0.33, 0.21, 0.17] if red else [0.47, 0.43, 0.36]) * rng.uniform(0.8, 1.1)
            s = W / n
            stone(
                h,
                rng,
                i * s - H,
                (i + 1) * s - H,
                j * s - H,
                (j + 1) * s - H,
                lambda u, v, d: (u, d, -v),
                c,
                out=0.006,
                joint=0.004,
                bevel=0.007,
                chip=0.03,
                d=-rng.uniform(0, 0.008),
                edge=0.3,
            )
    return h


# odd by odd, so the pattern of two neighbours goes on when every second one is turned the other way
for k in range(2):
    kit[f'Tiles{k + 1}'] = tiles(95 + k, k)


def earth(seed):
    h, rng = Heap('CryptEarth'), np.random.default_rng(seed)
    n = 15
    g = np.linspace(-H, H, n)
    bump = np.zeros((n, n))
    bump[1:-1, 1:-1] = rng.uniform(-0.012, 0.0, (n - 2, n - 2))
    P = [(g[i], bump[i, j], g[j]) for i in range(n) for j in range(n)]
    F = [(i * n + j, i * n + j + 1, (i + 1) * n + j + 1, (i + 1) * n + j) for i in range(n - 1) for j in range(n - 1)]
    C = [np.array([0.33, 0.31, 0.27]) * (1 + bump[i, j] * 26) for i in range(n) for j in range(n)]
    h.add(P, F, C)
    return h


kit['Earth'] = earth(97)  # stretched over a whole room, so that no square shows
