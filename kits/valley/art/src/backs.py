"""Roblox draws a face from its front alone. This gives a back to each face that somebody could see from behind: under an
eave, through a door, over a broken wall's top."""

import re

import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree

PARTS = re.compile('(Wall|Trim|Roof|Wood|Dark|Straw|Iron|Cloth|Sack|Bank)$')
# Ways to look from, none from under the ground.
WAYS = [Vector((np.cos(e) * np.cos(a), np.sin(e), np.cos(e) * np.sin(a))) for e in (0.03, 0.12, 0.3, 0.6, 1.1) for a in np.arange(0.13, 6.28, 6.28 / 24)]


def seen(tree, at, back):
    return any(way.dot(back) > 0.01 and tree.ray_cast(at + way * 0.004, way)[0] is None for way in WAYS)


def close(shapes, open_to_below=()):
    """Shapes of one thing hide each other's backs, so they are looked at together."""
    things = {}
    for name in shapes:
        things.setdefault(PARTS.sub('', name) or name, []).append(name)
    for thing, names in things.items():
        V, F = [], []
        for name in names:
            k = len(V)
            V += [Vector(p) for p in shapes[name].v]
            F += [[i + k for i in f] for f in shapes[name].f]
        tree = BVHTree.FromPolygons(V, F)
        given = 0
        for name in names:
            h = shapes[name]
            v = np.array(h.v)
            for f in list(h.f):
                P = v[list(f)]
                n = np.cross(P[1] - P[0], P[2] - P[0]) if len(f) == 3 else np.cross(P[2] - P[0], P[3] - P[1])
                size = np.linalg.norm(n)
                middle = P.mean(0)
                if size < 1e-9 or P[:, 1].max() < 0 and thing not in open_to_below:
                    continue
                back = Vector(-n / size)
                spots = [middle] + [middle + (p - middle) * share for p in P for share in (0.5, 0.96)]
                if any(seen(tree, Vector(p), back) for p in spots):
                    # Points of its own, so that its light is its own too.
                    k = len(h.v)
                    h.v += [tuple(p) for p in P]
                    h.c += [h.c[i] for i in f]
                    h.f.append(tuple(k + i for i in reversed(range(len(f)))))
                    given += len(f) - 2
        if given:
            print(f'{thing} +{given}', end='  ')
    print()
