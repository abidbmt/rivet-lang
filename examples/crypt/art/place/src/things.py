"""What says where one is: graves, bones, banners, the steps, torches. Same axes as kit.py: the wall's face is z = 0, the room at +z, so what lies in the wall has z below 0."""

import numpy as np
from heap import *
from kit import *

BONE = np.array([0.74, 0.66, 0.50])
IRON = np.array([0.20, 0.19, 0.19])


# A skull, from what it is: a ball, a face, a jaw, two hollows for the eyes and one for the nose.
def skull(tris=260):
    from skimage.measure import marching_cubes
    import fast_simplification as fs

    n = 56
    s = 0.13
    g = np.linspace(-s, s, n)
    X, Y, Z = np.meshgrid(g, g, g, indexing='ij')
    ball = lambda c, r: (np.sqrt(((X - c[0]) / r[0]) ** 2 + ((Y - c[1]) / r[1]) ** 2 + ((Z - c[2]) / r[2]) ** 2) - 1) * min(r)

    def join(a, b, k=0.015):
        t = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
        return b * (1 - t) + a * t - k * t * (1 - t)

    def cut(a, b, k=0.006):
        return -join(-a, b, k)

    d = ball((0, 0.03, -0.015), (0.072, 0.072, 0.09))
    d = join(d, ball((0, -0.03, 0.045), (0.048, 0.05, 0.04)))
    d = join(d, ball((0, -0.075, 0.045), (0.036, 0.024, 0.036)), 0.01)
    for x in (-1, 1):
        d = join(d, ball((x * 0.05, -0.012, 0.045), (0.02, 0.012, 0.03)), 0.01)
        d = cut(d, ball((x * 0.028, 0.006, 0.082), (0.02, 0.018, 0.03)))
    d = cut(d, ball((0, -0.025, 0.09), (0.011, 0.018, 0.02)))
    d = cut(d, ball((0, -0.062, 0.09), (0.03, 0.0035, 0.03)), 0.003)
    v, f, _, _ = marching_cubes(d, 0, spacing=(g[1] - g[0],) * 3)
    v = v - s
    v, f = fs.simplify(v.astype(np.float32), f.astype(np.int32), target_count=tris)
    P = v.astype(float)
    N = np.zeros_like(P)
    fn = np.cross(P[f[:, 1]] - P[f[:, 0]], P[f[:, 2]] - P[f[:, 0]])
    if (fn * (P[f].mean(1) - P.mean(0))).sum() < 0:
        f = f[:, ::-1]
    hollow = np.minimum.reduce(
        [ball_at(P, (x * 0.028, 0.006, 0.075), (0.022, 0.02, 0.035)) for x in (-1, 1)]
        + [ball_at(P, (0, -0.025, 0.085), (0.013, 0.02, 0.02)), ball_at(P, (0, -0.062, 0.085), (0.03, 0.006, 0.03))]
    )
    c = np.interp(hollow, [0.75, 1.15], [0.16, 1])[:, None] * BONE
    c = c * np.interp(P[:, 1], [-0.1, 0.02], [0.75, 1])[:, None]
    return Heap('CryptBone').add(P, f.tolist(), c)


def ball_at(P, c, r):
    return np.sqrt((((P - c) / r) ** 2).sum(1))


SKULL = skull()
SMALL = skull(84)


def limb(h, a, b, r=0.013, c=BONE):
    a, b = np.array(a, float), np.array(b, float)
    t = np.array([0, 0.04, 0.1, 0.2, 0.8, 0.9, 0.96, 1])
    tube(h, a + (b - a) * t[:, None], r * np.array([0.9, 1.7, 1.5, 1, 1, 1.5, 1.8, 0.9]), 5, c)


def lying(seed):
    """Somebody who has lain there for long, 1.6 m along x, the head at -x."""
    h, rng = Heap('CryptBone'), np.random.default_rng(seed)
    j = lambda: rng.uniform(-0.02, 0.02)
    s = Heap('CryptBone')
    P = np.array(SKULL.v)
    s.add(P[:, [0, 2, 1]] * [1, 1, -1], SKULL.f, SKULL.c)
    h.put(s, 90 + rng.uniform(-30, 30), (-0.72, 0.1, j()))
    tube(h, [(-0.6, 0.05, 0), (-0.3, 0.06, j()), (0, 0.06, 0)], [0.018, 0.022, 0.024], 6, BONE * 0.8)
    for i in range(7):
        x = -0.52 + i * 0.052
        w = 0.10 + 0.035 * np.sin(i / 6 * np.pi)
        for z in (-1, 1):
            tube(
                h,
                [(x, 0.06, 0), (x + 0.01, 0.13, z * w * 0.7), (x + 0.02, 0.10, z * w), (x + 0.035, 0.045, z * w * 1.02)],
                [0.008] * 4,
                4,
                BONE * rng.uniform(0.75, 1),
            )
    for z in (-1, 1):
        tube(
            h,
            [(0.0, 0.05, 0), (0.03, 0.1, z * 0.09), (0.1, 0.07, z * 0.11), (0.11, 0.03, z * 0.04)],
            [0.02, 0.028, 0.022, 0.014],
            5,
            BONE * 0.9,
        )
    for z in (-1, 1):
        limb(h, (-0.52, 0.05, z * 0.17), (-0.24, 0.04, z * (0.2 + j())), 0.012)
        limb(h, (-0.23, 0.04, z * 0.2), (0.02, 0.05, z * (0.12 + j())), 0.009)
        limb(h, (0.07, 0.06, z * 0.1), (0.48, 0.05, z * (0.1 + j())), 0.016)
        limb(h, (0.5, 0.05, z * 0.1), (0.86, 0.04, z * (0.07 + j() * 2)), 0.012)
    return h


def shroud(seed):
    """Another, still in the linen."""
    h, rng = Heap('CryptCloth'), np.random.default_rng(seed)
    xs = np.linspace(-0.86, 0.86, 26)
    w = np.interp(
        xs, [-0.86, -0.78, -0.66, -0.56, -0.42, 0, 0.5, 0.74, 0.86], [0.03, 0.10, 0.115, 0.08, 0.2, 0.17, 0.12, 0.10, 0.05]
    )
    t = np.interp(xs, [-0.86, -0.74, -0.56, -0.4, 0, 0.5, 0.78, 0.86], [0.04, 0.19, 0.11, 0.2, 0.17, 0.13, 0.16, 0.05])
    P, C, F = [], [], []
    n = 12
    for i, x in enumerate(xs):
        band = 1 + 0.05 * (i % 4 == 0)
        for k in range(n + 1):
            a = np.pi * k / n
            r = 1 + rng.uniform(-0.045, 0.045)
            P.append((x + rng.uniform(-0.012, 0.012), max(np.sin(a) * t[i] * r * band, 0), np.cos(a) * w[i] * r * band))
            C.append(
                np.array([0.50, 0.44, 0.34]) * rng.uniform(0.8, 1.08) * (0.62 if i % 4 == 0 else 1) * (0.55 + 0.45 * np.sin(a))
            )
    for i in range(len(xs) - 1):
        for k in range(n):
            a = i * (n + 1) + k
            F.append((a, a + n + 1, a + n + 2, a + 1))
    return h.add(P, F, C)


def recess(h, l, r, y0, y1, deep, rng, tone=0.62, arched=0, n=10):
    """The inside of a hole in the wall: back, floor, sides and top."""
    if arched == 0:
        top = [(l, y1), (r, y1)]
    else:
        x = np.linspace(l, r, n + 1)
        m = (l + r) / 2
        top = [(a, y1 + b) for a, b in zip(x, arch(x - m, (r - l) / 2, arched))]
    loop = [(r, y0), (l, y0)] + top
    k = len(loop)
    c = STONE * tone
    P = [(x, y, 0) for x, y in loop] + [(x, y, -deep) for x, y in loop]
    h.add(P, [(i, k + i, k + (i + 1) % k, (i + 1) % k) for i in range(k)], [c] * k + [c * 0.45] * k)
    h.add([(x, y, -deep) for x, y in loop], [tuple(range(k))[::-1]], c * 0.4)


def cut_arch(h, seed, y0, y1, ys, wide, w, l, r, bottom, spring, rise, voussoir=0.3, across=1.0, out=0.02):
    """A wall with an arched hole: stones up to the cut stones round it."""
    rng = np.random.default_rng(seed)
    m = (l + r) / 2
    half = (r - l) / 2
    tmp = Heap()
    # stones as in any wall, but none in the arch
    half_w = w / 2
    for i, (a, b) in enumerate(zip(ys, ys[1:])):
        mid = np.clip((a + b) / 2, None, None)
        seam = np.random.default_rng(1000 + i * 7 + int(y0 * 10))
        over = seam.uniform(0.16, 0.3) * across
        c = pick(seam)
        lo_free = a

        def edge(y):  # half the hole with its cut stones, at a height
            if y < bottom:
                return 0
            if y <= spring:
                return half + voussoir * 0.62
            t = np.linspace(0, half + voussoir, 200)
            yy = arch(np.minimum(t / (half + voussoir), 1) * half, half, rise + voussoir)
            k = np.nonzero(yy >= y - spring)[0]
            return t[k[-1]] if len(k) else 0

        e = max(edge(min(b, y1) - 0.02), edge(a + 0.02)) if b > bottom + 0.02 else 0
        e = edge(a + 0.02) if a >= spring else e
        e2 = edge(b - 0.02) if a >= spring else e
        spans = [(-half_w, m - (e + e2) / 2), (m + (e + e2) / 2, half_w)] if e > 0 else [(-half_w, half_w)]
        for p, q in spans:
            if q - p < 0.05:
                continue
            cuts = [p, q]
            L = i % 2 and p == -half_w
            R = i % 2 and q == half_w
            a0 = p + over if L else p
            b0 = q - over * 0.8 if R else q
            k = max(1, round((b0 - a0) / rng.uniform(*wide)))
            g = np.linspace(a0, b0, k + 1)
            g[1:-1] += rng.uniform(-0.15, 0.15, k - 1) * (b0 - a0) / k
            for s, t in zip(g, g[1:]):
                if t - s > 0.04:
                    stone(h, rng, s, t, a, b, flat, pick(rng), out=out)
            if L:
                stone(h, rng, p, a0, a, b, flat, c, out=out, open_left=True, d=out * 0.6)
            if R:
                stone(h, rng, b0, q, a, b, flat, c, out=out, open_right=True, d=out * 0.6)
    # mortar behind what the stones leave open beside the arch
    x = np.r_[-half_w, m + np.linspace(-1, 1, 15) * (half + voussoir * 0.5), half_w]
    foot = np.r_[y0, spring + arch(np.linspace(-1, 1, 15) * half, half, rise + voussoir * 0.5), y0]
    for i in range(16):
        a, b = (y0, y0) if i in (0, 15) else foot[i : i + 2]
        quad(h, (x[i], a, -0.015), (x[i + 1], b, -0.015), (x[i + 1], y1, -0.015), (x[i], y1, -0.015), STONE * 0.62)
    n = 14
    t = np.linspace(-1, 1, n + 1) * half
    Y = arch(t, half, rise)
    O = arch(t, half, rise + voussoir)
    ox = t * (half + voussoir) / half
    for i in range(n):
        c = pick(rng) * 1.08
        j = 0.006
        P0, P1 = np.array([m + t[i], spring + Y[i]]), np.array([m + t[i + 1], spring + Y[i + 1]])
        Q0, Q1 = np.array([m + ox[i], spring + O[i]]), np.array([m + ox[i + 1], spring + O[i + 1]])
        d = 0.045
        box8(h, P0, P1, Q0, Q1, -0.12, d, c, j)
    y = bottom
    while y < spring - 0.05:
        t2 = min(rng.uniform(0.3, 0.45), spring - y)
        t2 = spring - y if spring - y - t2 < 0.15 else t2
        for sx in (-1, 1):
            x0, x1 = sorted((m + sx * half, m + sx * (half + voussoir * rng.choice([0.6, 0.95]))))
            box(h, (x0, y + 0.006, -0.12), (x1, y + t2 - 0.006, 0.045), pick(rng) * 1.06, bevel=0.018, rng=rng)
        y += t2
    return h


def box8(h, P0, P1, Q0, Q1, back, front, c, j):
    mid = (P0 + P1 + Q0 + Q1) / 4
    s = lambda p, k: p + (mid - p) * k
    a = [s(p, 0.03) for p in (P0, P1, Q1, Q0)]
    b = [s(p, 0.12) for p in (P0, P1, Q1, Q0)]
    P = [(*p, back) for p in a] + [(*p, front - 0.02) for p in a] + [(*p, front) for p in b]
    F = (
        [(4 + i, 4 + (i + 1) % 4, 8 + (i + 1) % 4, 8 + i) for i in range(4)]
        + [(i, (i + 1) % 4, 4 + (i + 1) % 4, 4 + i) for i in range(4)]
        + [(8, 9, 10, 11)]
    )
    h.add(P, F, [c * 0.5] * 4 + [c * 0.85] * 4 + [c] * 4)


T = 2 * W


# Three beds in the wall, one above the other, three metres wide.
def beds(seed, who):
    h, rng = Heap(), np.random.default_rng(seed)
    plinth(h, seed, T)
    holes = [(-1.05, 1.05, 0.42 + i * 0.86, 1.0 + i * 0.86) for i in range(3)]
    ys = [0, 0.42, 1.0, 1.28, 1.86, 2.14, 2.72, SPRING]
    for i, (a, b) in enumerate(zip(ys, ys[1:])):
        bed = i in (1, 3, 5)
        for l, r in ([(-T / 2, -1.05), (1.05, T / 2)] if bed else [(-T / 2, T / 2)]):
            n = 1 if bed else 4
            g = np.linspace(l, r, n + 1)
            g[1:-1] += rng.uniform(-0.12, 0.12, n - 1)
            for p, q in zip(g, g[1:]):
                stone(h, rng, p, q, a, b, flat, pick(rng), out=0.03)
    for l, r, a, b in holes:
        recess(h, l, r, a, b, 0.72, rng)
    b = Heap('CryptBone')
    s = Heap('CryptCloth')
    for i, k in enumerate(who):
        if k == 'b':
            b.put(lying(seed + i), 180 * (i % 2), (0, 0.42 + i * 0.86, -0.34))
        if k == 's':
            s.put(shroud(seed + i), 180 * (i % 2), (0, 0.42 + i * 0.86, -0.34))
        if k == 'h':
            for j in range(9):
                b.put(
                    SKULL,
                    rng.uniform(-40, 40),
                    (-0.85 + (j % 5) * 0.4 + rng.uniform(-0.1, 0.1), 0.42 + i * 0.86 + 0.1, -0.2 - (j // 5) * 0.24),
                )
    return h.shade(damp), b, s


for k, who in enumerate(('bsb', 'shb')):
    a, b, c = beds(110 + k, who)
    kit[f'Beds{k + 1}'] = a
    kit[f'Beds{k + 1}Bones'] = b
    kit[f'Beds{k + 1}Linen'] = c


# A wall of the dead: skulls in rows between the ends of long bones, under an arch.
def dead(seed):
    h, rng = Heap(), np.random.default_rng(seed)
    cut_arch(h, seed, 0, SPRING, DRESSED, (0.5, 0.85), T, -1.1, 1.1, 0.34, 1.75, 0.95)
    recess(h, -1.1, 1.1, 0.34, 1.75, 0.5, rng, arched=0.95)
    plinth(h, seed, T)
    b = Heap('CryptBone')
    y = 0.34
    row = 0
    while y < 2.6:
        half = 1.08 if y < 1.7 else 1.08 * np.sqrt(max(1 - ((y - 1.7) / 1.0) ** 2, 0))
        skulls = row % 3 == 2
        if skulls:
            n = int(half * 2 / 0.165)
            for i in range(n):
                if rng.random() > 0.05:
                    b.put(
                        SMALL,
                        rng.uniform(-16, 16),
                        ((i - (n - 1) / 2) * 0.165 + rng.uniform(-0.012, 0.012), y + 0.1, -0.14 + rng.uniform(-0.02, 0.02)),
                        size=rng.uniform(0.93, 1.08),
                        tint=rng.uniform(0.72, 1.05),
                    )
            y += 0.185
        else:
            n = int(half * 2 / 0.086)
            for i in range(n):
                r = rng.uniform(0.034, 0.044)
                z = -0.12 + rng.uniform(-0.03, 0.03)
                c = BONE * rng.uniform(0.6, 1)
                x = (i - (n - 1) / 2) * 0.086
                yy = y + 0.042 + rng.uniform(-0.006, 0.006)
                k = 5
                P = [
                    (x + r * np.cos(2 * np.pi * t / k), yy + r * np.sin(2 * np.pi * t / k), zz)
                    for zz in (-0.3, z)
                    for t in range(k)
                ] + [(x, yy, z + 0.014)]
                b.add(
                    P,
                    [(t, (t + 1) % k, k + (t + 1) % k, k + t) for t in range(k)]
                    + [(k + t, k + (t + 1) % k, 2 * k) for t in range(k)],
                    [c * 0.2] * k + [c * 0.75] * k + [c],
                )
            y += 0.084
        row += 1
    return h.shade(damp), b


kit['Dead'], kit['DeadBones'] = dead(120)


# A noble's grave under an arch in the wall: a stone chest whose lid has a cross and a sword on it.
def grave(seed):
    h, rng = Heap(), np.random.default_rng(seed)
    cut_arch(h, seed, 0, SPRING, DRESSED, (0.5, 0.85), T, -1.15, 1.15, 0, 1.45, 1.2)
    recess(h, -1.15, 1.15, 0, 1.45, 1.05, rng, arched=1.2, tone=0.7)
    box(h, (-1.12, 0, -1.0), (1.12, 0.16, -0.02), STONE * 0.9, bevel=0.03, rng=rng)
    box(h, (-1.0, 0.16, -0.92), (1.0, 0.72, -0.12), STONE * 1.05, bevel=0.02, rng=rng)
    for i in range(5):  # small arches along its side
        x = -0.8 + i * 0.4
        box(h, (x - 0.15, 0.24, -0.13), (x + 0.15, 0.62, -0.10), STONE * 0.55, bevel=0.0)
        for s in (-1, 1):
            box(h, (x + s * 0.17 - 0.025, 0.2, -0.13), (x + s * 0.17 + 0.025, 0.66, -0.075), STONE * 1.15, bevel=0.008)
    box(h, (-1.08, 0.72, -0.98), (1.08, 0.84, -0.06), STONE * 1.12, bevel=0.025, rng=rng)
    box(h, (-0.95, 0.84, -0.56), (0.85, 0.90, -0.48), STONE * 1.2, bevel=0.02)
    box(h, (-0.62, 0.84, -0.78), (-0.54, 0.90, -0.26), STONE * 1.2, bevel=0.02)  # the cross
    box(h, (-0.45, 0.84, -0.36), (0.75, 0.875, -0.31), STONE * 1.02, bevel=0.012)
    box(h, (-0.5, 0.84, -0.45), (-0.45, 0.885, -0.22), STONE * 1.02, bevel=0.012)
    return h.shade(damp)


kit['Grave'] = grave(130)


# A niche with an arch for a figure and its candles, behind the chest.
def shrine(seed):
    h, rng = Heap(), np.random.default_rng(seed)
    cut_arch(h, seed, 0, SPRING, DRESSED, (0.5, 0.85), T, -0.95, 0.95, 0.5, 1.75, 1.15, voussoir=0.36)
    recess(h, -0.95, 0.95, 0.5, 1.75, 1.0, rng, arched=1.15, tone=1.0)
    plinth(h, seed, T)
    box(h, (-1.05, 0.42, -1), (1.05, 0.56, 0.09), STONE * 1.15, bevel=0.025, bottom=True, rng=rng)
    return h.shade(damp)


kit['Shrine'] = shrine(140)


# Where a passage opens into a room: 3 metres wide, the wall above it up behind the vault.
def mouth(seed):
    h, rng = Heap(), np.random.default_rng(seed)
    n = 13
    half = 1.5
    t = np.linspace(-1, 1, n + 1) * half
    Y = arch(t, half, 1.36)
    vo = 0.34
    O = SPRING + arch(t, half, 1.36 + vo)
    for i in range(n):
        c = pick(rng) * 1.08
        k = (half - 0.0) / half
        box8(
            h,
            np.array([t[i], SPRING + Y[i]]),
            np.array([t[i + 1], SPRING + Y[i + 1]]),
            np.array([t[i], O[i]]),
            np.array([t[i + 1], O[i + 1]]),
            -0.3,
            0.05,
            c,
            0.006,
        )
        P = [
            (t[i], SPRING + Y[i], 0.03),
            (t[i + 1], SPRING + Y[i + 1], 0.03),
            (t[i + 1], SPRING + Y[i + 1], -0.5),
            (t[i], SPRING + Y[i], -0.5),
        ]
        h.add(P, [(3, 2, 1, 0)], c * 0.8)
    for i in range(n):
        quad(h, (t[i], O[i] - 0.1, -0.015), (t[i + 1], O[i + 1] - 0.1, -0.015), (t[i + 1], TOP, -0.015), (t[i], TOP, -0.015), STONE * 0.62)
    ys = [4.0, 4.55, 5.1, 5.65, TOP]
    ys = [SPRING + 0.3] + ys
    for a, b in zip(ys, ys[1:]):
        beside = a < SPRING + 1.36 + vo  # narrow stones that step down along the arch, wide ones over it
        g = np.linspace(-half, half, 10 if beside else 5)
        g[1:-1] += rng.uniform(-0.05, 0.05, len(g) - 2) * (1 if beside else 2.4)
        for p, q in zip(g, g[1:]):
            low = max(a, SPRING + max(arch(p, half, 1.36 + vo), arch(q, half, 1.36 + vo)) - 0.05)
            if b - low > 0.08:
                stone(h, rng, p, q, low, b, flat, pick(rng), out=0.022)
    return h.shade(damp)


kit['Mouth'] = mouth(150)


# The same where a vault comes down in the middle of the opening: a flat arch it can stand on, and the wall over it, seen
# from the room and from the passage. Behind the stones there is dark stone, which throws their shadow.
LOW = 3.0


def flat_mouth(seed):
    h, rng = Heap(), np.random.default_rng(seed)
    half, high, thick = 1.5, 3.5, 0.5

    def face(turn, z):
        f = Heap()
        n = 7
        x = np.linspace(-half, half, n + 1)
        top = x * 1.0
        for i in range(n):
            c = pick(rng) * 1.08
            lean = 0.16 * (x[i : i + 2] / half)  # the joints fan out from below
            q = np.clip(top[i : i + 2] + lean, -half, half)
            box8(f, *(np.array(p) for p in ((x[i], LOW), (x[i + 1], LOW), (q[0], high), (q[1], high))), -0.02, 0.045, c, 0.006)
        ys = [high, 3.98, 4.5, 5.1, 5.7, TOP]
        for k, (a, b) in enumerate(zip(ys, ys[1:])):
            g = np.linspace(-half, half, 5 + k % 2)
            g[1:-1] += rng.uniform(-0.09, 0.09, len(g) - 2)
            for p, r in zip(g, g[1:]):
                stone(f, rng, p, r, a, b, flat, pick(rng), out=0.022)
        h.put(f, turn, (0, 0, z))

    face(0, 0)
    face(180, -thick)
    x = np.linspace(-half, half, 5)
    for a, b in zip(x, x[1:]):
        box(h, (a + 0.006, LOW, -thick + 0.02), (b - 0.006, LOW + 0.2, -0.02), pick(rng) * 0.8, bevel=0.012, bottom=True, rng=rng)
    return h.shade(damp)


kit['MouthFlat'] = flat_mouth(151)
kit['Behind'] = Heap()
box(kit['Behind'], (-1.5, LOW + 0.05, -0.48), (1.5, TOP, -0.02), STONE * 0.3, bottom=True)


# What the vault stands on over a flat arch.
def console():
    h, rng = Heap(), np.random.default_rng(13)
    for y0, y1, r in ((LOW, 3.1, 0.2), (3.1, 3.24, 0.29)):
        box(h, (-r - 0.05, y0, -0.03), (r + 0.05, y1, r), pick(rng) * 1.05, bevel=0.022, bottom=True, rng=rng)
    return h


kit['Console'] = console()


# The way in and out: steps that rise in the wall to where the moon comes in, four and a half metres deep.
def steps(seed):
    h, rng = Heap(), np.random.default_rng(seed)
    n = 13
    deep = 4.3
    rise = 3.0
    half = 1.32
    for i in range(n):
        z1 = -0.02 - i * deep / n
        y0, y1 = i * rise / n, (i + 1) * rise / n
        g = [-half, rng.uniform(-0.4, 0.4), half]
        for p, q in zip(g, g[1:]):
            c = pick(rng) * 1.08
            j = 0.005
            box(h, (p + j, y0 - 0.1, z1 - deep / n - 0.05), (q - j, y1, z1), c, bevel=0.03, rng=rng)
    ys = courses(rng, 0, 6.4, 0.34, 0.46)
    for a, b in zip(ys, ys[1:]):
        for s in (-1, 1):
            g = np.linspace(0, deep + 0.2, 8)
            g[1:-1] += rng.uniform(-0.1, 0.1, 6)
            for p, q in zip(g, g[1:]):
                if b > p * rise / deep - 0.1:
                    one = Heap()
                    stone(one, rng, p, q, a, b, (lambda u, v, d, s=s: (s * (half - d), v, -u)), pick(rng), out=0.02)
                    h.add(one.v, one.f if s < 0 else [f[::-1] for f in one.f], one.c)
    ceil = lambda z: 2.9 + z * 0.74  # a sloping barrel over them
    m = 12
    for i in range(m):
        a0, a1 = np.pi * i / m, np.pi * (i + 1) / m
        for k in range(8):
            z0, z1 = k * 0.56 + 0.006, (k + 1) * 0.56 - 0.006
            c = pick(rng) * 0.9
            q = lambda a, z: (np.cos(a) * half, ceil(z) + np.sin(a) * 0.9, -z)
            h.add([q(a0 + 0.01, z0), q(a1 - 0.01, z0), q(a1 - 0.01, z1), q(a0 + 0.01, z1)], [(0, 1, 2, 3)], c)
    front = Heap()
    cut_arch(front, seed + 1, 0, SPRING, DRESSED, (0.5, 0.85), T, -half, half, 0, 2.55, 1.0, voussoir=0.17)
    up = Heap()
    wall(up, seed + 2, SPRING, TOP, UPPER, (0.6, 0.9), hole=(-1.32, 1.32, SPRING - 0.1, 3.72), w=T)
    h.put(front).put(up)
    return h.shade(lambda v: np.interp(v[:, 1], [0, 0.5, 6.4], [0.8, 1, 0.9]))


kit['Steps'] = steps(160)


# Cloth on the wall, torn at its foot.
def banner(seed, tone):
    h, rng = Heap('CryptCloth'), np.random.default_rng(seed)
    n, m = 9, 15
    P, C, F = [], [], []
    tear = rng.uniform(0, 0.35, n)
    tear[n // 2] = 0
    for j in range(m):
        v = j / (m - 1)
        for i in range(n):
            u = i / (n - 1)
            x = (u - 0.5) * (1.02 - 0.06 * v)
            long = 2.1 - tear[i] - 0.3 * abs(u - 0.5) * 2
            y = 3.0 - v * long
            z = 0.035 + 0.022 * np.sin(u * 15 + v * 1.5) * (0.35 + v)
            edge = u < 0.1 or u > 0.9 or v < 0.05
            cross = abs(u - 0.5) < 0.07 and 0.1 < v < 0.72 or abs(v - 0.3) < 0.045 and abs(u - 0.5) < 0.34
            c = np.array([0.62, 0.50, 0.26]) if edge or cross else tone
            P.append((x, y, z))
            C.append(c * rng.uniform(0.8, 1.05) * (1 - 0.45 * v**3) * (0.82 + 0.18 * np.sin(u * 15 + v * 1.5 + 1.2)))
    F = [(j * n + i, (j + 1) * n + i, (j + 1) * n + i + 1, j * n + i + 1) for j in range(m - 1) for i in range(n - 1)]
    h.add(P, F, C)
    r = Heap('CryptCloth')
    tube(r, [(-0.58, 3.02, 0.04), (0.58, 3.02, 0.04)], [0.018, 0.018], 6, IRON * 1.6)
    return h.put(r)


kit['Banner'] = banner(170, np.array([0.36, 0.07, 0.06]))


# A torch on its bracket, above everybody's head.
def torch():
    h = Heap('CryptIron')
    box(h, (-0.05, 2.05, 0.0), (0.05, 2.4, 0.02), IRON, bevel=0.008)
    tube(h, [(0, 2.1, 0.02), (0, 2.06, 0.12), (0, 2.12, 0.22), (0, 2.2, 0.24)], [0.012] * 4, 6, IRON)
    tube(h, [(0, 2.36, 0.02), (0, 2.38, 0.2)], [0.012] * 2, 6, IRON)
    lathe(h, [(0.045, 0, 0.8), (0.06, 0.03, 1.2), (0.05, 0.05, 0.9)], 8, IRON, at=(0, 2.36, 0.24), cap=False)
    tube(h, [(0, 2.06, 0.22), (0, 2.46, 0.25)], [0.022, 0.032], 7, np.array([0.24, 0.15, 0.09]))
    lathe(
        h,
        [(0.05, 0, 0.5), (0.062, 0.05, 0.5), (0.06, 0.13, 0.35), (0.03, 0.17, 0.3)],
        8,
        np.array([0.16, 0.11, 0.08]),
        at=(0, 2.44, 0.25),
    )
    return h


kit['Torch'] = torch()


def candles(seed, n):
    h, rng = Heap('CryptCloth'), np.random.default_rng(seed)
    for i in range(n):
        t = rng.uniform(0.06, 0.24)
        r = rng.uniform(0.018, 0.03)
        x = (i - (n - 1) / 2) * 0.1 + rng.uniform(-0.02, 0.02)
        lathe(
            h,
            [(r * 1.9, 0, 0.8), (r * 1.2, 0.012, 0.9), (r, 0.03, 1), (r, t, 1.15), (r * 0.4, t - 0.006, 1.3)],
            7,
            np.array([0.80, 0.72, 0.55]),
            at=(x, 0, rng.uniform(-0.07, 0.07)),
        )
    return h


kit['Candles'] = candles(180, 7)


# Candles on an iron ring, on chains from the vault. It hangs above every head and blade.
def ring():
    h = Heap('CryptIron')
    r = 0.52
    n = 16
    p = [(r * np.cos(a), 3.42, r * np.sin(a)) for a in np.linspace(0, 2 * np.pi, n + 1)]
    tube(h, p, [0.022] * (n + 1), 6, IRON, cap=False)
    for a in np.arange(3) * 2 * np.pi / 3:
        tube(h, [(r * np.cos(a), 3.42, r * np.sin(a)), (0.03 * np.cos(a), 4.2, 0.03 * np.sin(a))], [0.009, 0.009], 4, IRON * 0.8)
    tube(h, [(0, 4.18, 0), (0, 6.15, 0)], [0.012, 0.012], 5, IRON * 0.8)
    c = Heap('CryptCloth')
    for a in np.arange(8) * 2 * np.pi / 8 + 0.2:
        x, z = r * np.cos(a), r * np.sin(a)
        lathe(h, [(0.03, 3.43, 0.9), (0.055, 3.46, 1.2)], 7, IRON, at=(x, 0, z), cap=True)
        t = 0.07 + 0.05 * np.sin(a * 5) ** 2
        lathe(c, [(0.022, 3.45, 0.8), (0.02, 3.45 + t, 1.2)], 6, np.array([0.80, 0.72, 0.55]), at=(x, 0, z))
    return h, c


kit['Ring'], kit['RingLinen'] = ring()
