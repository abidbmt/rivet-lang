"""Points, faces and colours of one shape as it grows. Metres in Roblox's axes: x along, y up, z towards you."""

import numpy as np


def turned(yaw=0.0, pitch=0.0, roll=0.0):
    a, b, c = np.radians([yaw, pitch, roll])
    ry = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]])
    rx = np.array([[1, 0, 0], [0, np.cos(b), -np.sin(b)], [0, np.sin(b), np.cos(b)]])
    rz = np.array([[np.cos(c), -np.sin(c), 0], [np.sin(c), np.cos(c), 0], [0, 0, 1]])
    return ry @ rx @ rz


class Heap:
    """`look` is a material of the place, or a picture that the points are pinned to (then each has a place in it)."""

    def __init__(s, look, smooth=False):
        s.look, s.smooth = look, smooth
        s.v, s.f, s.c, s.t, s.n = [], [], [], [], []

    def add(s, v, f, c, t=None, n=None):
        k = len(s.v)
        v = np.asarray(v, float)
        s.v.extend(map(tuple, v))
        s.f.extend(tuple(i + k for i in x) for x in f)
        s.c.extend(map(tuple, np.broadcast_to(np.asarray(c, float), (len(v), 3))))
        if t is not None:
            s.t.extend(map(tuple, t))
            s.n.extend(map(tuple, np.broadcast_to(np.asarray(n, float), (len(v), 3))))
        return s

    def quad(s, a, b, c, d, color):
        return s.add([a, b, c, d], [(0, 1, 2, 3)], color)

    def box(s, lo, hi, color, at=(0, 0, 0), turn=None, rng=None, wear=0.0, bottom=False):
        """A block; `wear` moves its corners a little."""
        x, y, z = zip(lo, hi)
        P = np.array([(a, b, c) for a in x for b in y for c in z], float)
        if rng is not None and wear:
            P += rng.uniform(-wear, wear, P.shape)
        if turn is not None:
            P = P @ np.asarray(turn).T
        F = [(0, 1, 3, 2), (4, 6, 7, 5), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)] + ([(0, 4, 5, 1)] if bottom else [])
        k = np.array([0.72 if b == 0 else 1 for a in (0, 1) for b in (0, 1) for c in (0, 1)])[:, None]
        # Points of its own for each side, so that its edges stay sharp.
        for f in F:
            s.add(P[list(f)] + np.array(at), [(0, 1, 2, 3)], (np.asarray(color, float) * k)[list(f)])
        return s

    def tube(s, points, radii, sides, colors, cap=False):
        points = np.asarray(points, float)
        colors = np.broadcast_to(np.asarray(colors, float), (len(points), 3))
        P, C, F = [], [], []
        for i, (p, r) in enumerate(zip(points, np.broadcast_to(radii, len(points)))):
            way = points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)]
            way /= np.linalg.norm(way)
            a = np.cross(way, [1.0, 0, 0] if abs(way[1]) > 0.8 else [0, 1.0, 0])
            a /= np.linalg.norm(a)
            b = np.cross(a, way)
            for k in range(sides):
                w = 2 * np.pi * k / sides
                P.append(p + r * (np.cos(w) * a + np.sin(w) * b))
                C.append(colors[i])
        for i in range(len(points) - 1):
            for k in range(sides):
                m = (k + 1) % sides
                F.append((i * sides + k, (i + 1) * sides + k, (i + 1) * sides + m, i * sides + m))
        if cap:
            F += [tuple(range(sides)), tuple((len(points) - 1) * sides + k for k in reversed(range(sides)))]
        return s.add(P, F, C)

    def turned(s, normal, out):
        """The normal of a card's side that looks `out`. Lit as the crown is, the back of a leaf on the sunny side would
        be white for whoever looks against the sun; and what looks straight up mirrors it from the side."""
        if s.look == 'leaves':
            return unit(normal + out * (0.45 + 1.3 * max(0, -np.dot(normal, out))))
        return unit(normal + out * 0.5) if s.look in ('weeds', 'corn') else normal

    def card(s, middle, right, up, cell, normal, color=1.0, both=True):
        """A flat picture round `middle`; `cell` is its left, top, right and bottom in the whole picture, 0 to 1."""
        m, r, u = (np.asarray(x, float) for x in (middle, right, up))
        P = [m - r / 2 - u / 2, m + r / 2 - u / 2, m + r / 2 + u / 2, m - r / 2 + u / 2]
        a, b, c, d = cell
        T = [(a, d), (c, d), (c, b), (a, b)]
        N = [normal(p) if callable(normal) else normal for p in P]
        K = np.broadcast_to(np.asarray(color, float).reshape(-1, 1) if np.ndim(color) else np.full((4, 1), color), (4, 3))
        # Its back lies behind it by a hair: in one place Roblox would draw now this one and now that one, and it flickers.
        apart = np.cross(r, u)
        apart *= (0.005 if s.look in ('weeds', 'corn') else 0.025) / 2 / (np.linalg.norm(apart) + 1e-9)
        out = unit(apart)
        s.add([p + apart for p in P], [(0, 1, 2, 3)], K, T, [s.turned(n, out) for n in N])
        if both:
            s.add([p - apart for p in P], [(3, 2, 1, 0)], K, T, [s.turned(n, -out) for n in N])
        return s


def unit(v):
    v = np.asarray(v, float)
    return v / (np.linalg.norm(v) + 1e-9)
