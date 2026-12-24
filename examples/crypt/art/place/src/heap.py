"""Points, faces and colours of one shape as it grows. Metres in Roblox's axes: x along, y up, z into the room."""

import numpy as np


class Heap:
    def __init__(s, look='CryptStone'):
        s.v, s.f, s.c, s.look = [], [], [], look

    def add(s, v, f, c):
        k = len(s.v)
        v = np.asarray(v, float)
        s.v.extend(map(tuple, v))
        s.f.extend(tuple(i + k for i in x) for x in f)
        s.c.extend(map(tuple, np.broadcast_to(np.asarray(c, float), (len(v), 3))))
        return s

    def put(s, other, turn=0, at=(0, 0, 0), size=1, tint=1):
        """Another shape, turned about y by degrees."""
        a = np.radians(turn)
        R = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
        return s.add(np.array(other.v) * size @ R.T + np.array(at), other.f, np.array(other.c) * tint)

    def shade(s, fn):
        s.c = [tuple(x) for x in np.array(s.c) * np.asarray(fn(np.array(s.v))).reshape(-1, 1)]
        return s


STONE = np.array([0.56, 0.53, 0.48])


def pick(rng, spread=0.13):
    c = STONE * rng.uniform(1 - spread, 1 + spread)
    k = rng.random()
    if k < 0.16:
        c = c * [1.03, 0.97, 0.87]
    elif k < 0.3:
        c = c * [0.90, 0.94, 1.0]
    return c


def stone(
    h,
    rng,
    p,
    q,
    r,
    s,
    at,
    colour,
    out=0.02,
    deep=-0.02,
    joint=0.007,
    bevel=0.026,
    chip=0.045,
    open_left=False,
    open_right=False,
    edge=0.62,
    d=None,
):
    """One stone from u=p..q and v=r..s. Its corners are chipped, its edges fall back into the joint. An open side goes on
    in the neighbouring piece: no joint there."""
    w, t = q - p, s - r
    j = min(joint, w * 0.1, t * 0.1)
    b = min(bevel, w * 0.2, t * 0.2)
    jl, jr = (0 if open_left else j), (0 if open_right else j)
    bl, br = (0 if open_left else b), (0 if open_right else b)
    lo, hi = np.array([p + jl, r + j]), np.array([q - jr, s - j])

    def ring(a, z, k):
        """Eight points: each corner cut by k (one number for each corner, 0 at an open side)."""
        x0, y0, x1, y1 = a
        return [
            (x0, y0 + k[0]),
            (x0 + k[0], y0),
            (x1 - k[1], y0),
            (x1, y0 + k[1]),
            (x1, y1 - k[2]),
            (x1 - k[2], y1),
            (x0 + k[3], y1),
            (x0, y1 - k[3]),
        ]

    k = rng.uniform(0.15, 1, 4) ** 2 * min(chip, w * 0.25, t * 0.25)
    if open_left:
        k[0] = k[3] = 1e-4
    if open_right:
        k[1] = k[2] = 1e-4
    outer = ring((lo[0], lo[1], hi[0], hi[1]), 0, k * 0.8)
    inner = np.array(ring((lo[0] + bl, lo[1] + b, hi[0] - br, hi[1] - b), 0, k * 1.1))
    face = out * rng.uniform(0.25, 1) if d is None else d
    lean = np.zeros(8) if (open_left or open_right) else rng.uniform(-0.1, 0.1, 8) * out
    c = inner.mean(0) + rng.uniform(-0.12, 0.12, 2) * [w, t]
    pts = (
        [at(u, v, deep) for u, v in outer]
        + [at(u, v, face + l) for (u, v), l in zip(inner, lean)]
        + [at(*c, face + out * rng.uniform(0.0, 0.15))]
    )
    f = []
    for i in range(8):
        n = (i + 1) % 8
        if not (open_left and i == 7) and not (open_right and i == 3):
            f.append((i, n, 8 + n, 8 + i))
        f.append((8 + i, 8 + n, 16))
    col = np.array(
        [colour * edge] * 8 + [colour * rng.uniform(0.88, 1.04) for _ in range(8)] + [colour * rng.uniform(0.97, 1.06)]
    )
    h.add(pts, f, col)


def quad(h, a, b, c, d, colour):
    h.add([a, b, c, d], [(0, 1, 2, 3)], colour)


def box(h, lo, hi, colour, bevel=0.0, bottom=False, rng=None, dark=1):
    """A block with worn edges."""
    lo, hi = np.array(lo, float), np.array(hi, float)
    b = min(bevel, (hi - lo).min() * 0.45)
    if b == 0:
        P = [(x, y, z) for x in (lo[0], hi[0]) for y in (lo[1], hi[1]) for z in (lo[2], hi[2])]
        F = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
        if not bottom:
            F.pop(2)
        return h.add(P, F, colour)
    P, idx = [], {}
    for sx in (0, 1):
        for sy in (0, 1):
            for sz in (0, 1):
                m = np.where([sx, sy, sz], hi, lo)
                s = np.where([sx, sy, sz], -b, b)
                for ax in range(3):
                    e = m + s
                    e[ax] = m[ax]
                    if rng is not None:
                        e = e + rng.uniform(-0.25, 0.25, 3) * b
                    idx[sx, sy, sz, ax] = len(P)
                    P.append(e)
    F = []
    for ax in range(3):
        o = [a for a in range(3) if a != ax]
        for side in (0, 1):
            if ax == 1 and side == 0 and not bottom:
                continue
            loop = []
            for u, v in ((0, 0), (1, 0), (1, 1), (0, 1)):
                k = [0] * 3
                k[ax] = side
                k[o[0]] = u
                k[o[1]] = v
                loop.append(idx[(*k, ax)])
            F.append(loop)
        for u in (0, 1):
            for v in (0, 1):
                k0 = [0] * 3
                k1 = [0] * 3
                k0[ax] = 0
                k1[ax] = 1
                for k in (k0, k1):
                    k[o[0]] = u
                    k[o[1]] = v
                F.append([idx[(*k0, o[0])], idx[(*k1, o[0])], idx[(*k1, o[1])], idx[(*k0, o[1])]])
    for sx in (0, 1):
        for sy in (0, 1):
            for sz in (0, 1):
                F.append([idx[sx, sy, sz, a] for a in range(3)])
    P = np.array(P)
    mid = (lo + hi) / 2
    G = []
    for f in F:
        n = np.cross(P[f[1]] - P[f[0]], P[f[2]] - P[f[0]])
        G.append(f if n @ (P[f].mean(0) - mid) > 0 else f[::-1])
    return h.add(P, G, colour)


def lathe(h, rings, n, colour, at=(0, 0, 0), cap=True, start=0):
    """rings: (radius, height, colour factor)."""
    P, C, F = [], [], []
    for r, y, k in rings:
        for i in range(n):
            a = 2 * np.pi * (i + start) / n
            P.append((at[0] + r * np.sin(a), at[1] + y, at[2] + r * np.cos(a)))
            C.append(np.asarray(colour) * k)
    for j in range(len(rings) - 1):
        for i in range(n):
            m = (i + 1) % n
            F.append((j * n + i, j * n + m, (j + 1) * n + m, (j + 1) * n + i))
    if cap:
        F.append(tuple((len(rings) - 1) * n + i for i in range(n)))
    return h.add(P, F, C)


def tube(h, pts, radii, n, colour, cap=True):
    """A round thing along points."""
    pts = np.asarray(pts, float)
    P, F, C = [], [], []
    up = np.array([0, 1.0, 0]) if abs((pts[-1] - pts[0])[1]) < 0.9 * np.linalg.norm(pts[-1] - pts[0]) else np.array([1.0, 0, 0])
    for i, (p, r) in enumerate(zip(pts, radii)):
        t = pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]
        t /= np.linalg.norm(t)
        a = np.cross(t, up)
        a /= np.linalg.norm(a)
        b = np.cross(a, t)
        for k in range(n):
            w = 2 * np.pi * k / n
            P.append(p + r * (np.cos(w) * a + np.sin(w) * b))
            C.append(colour)
    for i in range(len(pts) - 1):
        for k in range(n):
            m = (k + 1) % n
            F.append((i * n + k, (i + 1) * n + k, (i + 1) * n + m, i * n + m))
    if cap:
        F += [tuple(range(n)), tuple((len(pts) - 1) * n + k for k in reversed(range(n)))]
    return h.add(P, F, C)
