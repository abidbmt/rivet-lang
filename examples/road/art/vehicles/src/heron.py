"""The Heron, built on the plates of heron.rivet.   python3 heron.py <heron.glb> [--size 2048] [--look <folder>]

The armour is the table's: its bodies made one skin. All else is fixed to it: what a shell would go through as if it
weren't there. By photographs of the Daimler Mk I (the Imperial War Museum's H 21767, STT 5280, STT 7942 to 7945).
"""
import argparse, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import *

HERE = os.path.dirname(os.path.abspath(__file__))
WHEEL_X, WHEEL_Y, HUB, ROUND = 0.98, 1.3, 0.52, 0.52
GUN = V((0, 0.4, 2.0))
LONG = 2.0


def armour():
    bodies = table(os.path.join(HERE, "../../../heron.rivet"))
    hull, room, turret = (bodies[n] for n in ("hull", "crew's room", "turret"))
    skin = add("Hull", "paint", hull_of(corners(hull)))
    cut(skin, hull_of(corners(room)), joined=True)
    bm = bmesh.new()
    bm.from_mesh(skin.data)
    bmesh.ops.dissolve_limit(bm, angle_limit=0.002, verts=bm.verts, edges=bm.edges)
    bm.to_mesh(skin.data)
    bm.free()
    top = add("Turret", "paint", hull_of(corners(turret)))
    return {**hull, **room, **turret}, skin, top


def mudguard(front, side):
    """A guard over a wheel: a flat brow, a curve over the tyre and a tail towards the middle of the car."""
    y0, ahead = (WHEEL_Y, 1) if front else (-WHEEL_Y, -1)
    path = smooth([(0.80, 0.70), (0.795, 0.84), (0.755, 0.97), (0.66, 1.10), (0.50, 1.205), (0.30, 1.265), (0.05, 1.285), (-0.22, 1.245),
                   (-0.46, 1.10), (-0.61, 0.88), (-0.675, 0.64), (-0.66, 0.42)], 2)
    rows = bent("Hull", [(y0 + ahead * y, z) for y, z in path], side, 0.60, 1.17, (y0, 0.6))
    at = lambda i, x: V(rows[i][0]).lerp(V(rows[i][2]), x)
    bolts("Hull", [at(i, x) + V((0, 0, 0.004)) for i in (8, 12, 16) for x in (0.12, 0.88)], (0, 0, 1), 0.011)
    if front:
        lamp(side, y0)


def lamp(side, y0):
    """A lamp in a box on the brow, as the photographs have it, and a small one for its side."""
    at = V((side * 0.93, y0 + 0.80, 0.83))
    add("Hull", "paint", tube([(-0.10, 0.075), (0.0, 0.088), (0.03, 0.092), (0.035, 0.078), (0.02, 0.074)], 18, "y"), Matrix.Translation(at), smooth=40)
    add("Hull", "lamp", tube([(0.012, 0.075), (0.022, 0.055), (0.027, 0.0)], 18, "y", cap=False), Matrix.Translation(at), smooth=60)
    # A blackout hood.
    hood = [[(0.09 * math.cos(a) * s, 0.03 + d, 0.09 * math.sin(a) * s) for a in np.linspace(0.12, math.pi - 0.12, 9)] for d, s in ((0, 1), (0.075, 1.0))]
    add("Hull", "paint", sheet(hood, 0.005), Matrix.Translation(at), smooth=60)
    small = V((side * 1.08, y0 + 0.52, 1.245))
    add("Hull", "paint", tube([(-0.035, 0.022), (0.03, 0.028), (0.034, 0.02)], 10, "y"), Matrix.Translation(small), smooth=40)
    add("Hull", "lamp", tube([(0.03, 0.024), (0.04, 0.0)], 10, "y", cap=False), Matrix.Translation(small), smooth=60)
    add("Hull", "paint", pipe([small + V((0, 0, -0.05)), small], 0.009, 6))


def pickaxe(part, at, turn, long=0.88):
    m = Matrix.Translation(at) @ turn
    add(part, "wood", pipe([(0, -long / 2, 0), (0, 0, 0), (0, long / 2, 0)], [0.015, 0.018, 0.024], 8), m)
    add(part, "steel", pipe([(-0.27, long / 2 - 0.10, 0), (-0.13, long / 2 - 0.045, 0), (0, long / 2 - 0.03, 0), (0.13, long / 2 - 0.045, 0), (0.27, long / 2 - 0.10, 0)], [0.006, 0.017, 0.024, 0.017, 0.008], 6), m)


def clamps(part, at, turn, places):
    for y in places:
        add(part, "steel", box((0.07, 0.03, 0.045), (0, y, 0)), Matrix.Translation(at) @ turn, bevel=0.006)


def hull(plates, skin):
    drivers = plates["driver's plate"]

    # The driver's flap: a heavy lid in a frame, a slit in it, and what holds it. A part of its own: the driver looks out there.
    at = frame(drivers.on(0, 0.06), drivers.normal)
    add("Flap", "paint", box((0.44, 0.30, 0.012), (0, 0, 0.004)), at, bevel=0.004)
    add("Flap", "paint", box((0.36, 0.215, 0.03), (0, 0, 0.018)), at, bevel=0.007, steps=2)
    add("Flap", "black", box((0.17, 0.018, 0.004), (0, 0.035, 0.0335)), at)
    add("Flap", "paint", box((0.23, 0.02, 0.018), (0, 0.062, 0.036)), at, bevel=0.004)
    for x in (-0.12, 0.12):
        add("Flap", "paint", pipe([(x - 0.045, 0.118, 0.026), (x + 0.045, 0.118, 0.026)], 0.014, 8), at)
    bolts("Flap", [at @ V((x, y, 0.009)) for x in (-0.2, 0.2) for y in (-0.12, 0, 0.12)], drivers.normal, 0.011)

    # The nose: a row of bolts, towing eyes, a bin on its shelf, two hooks.
    nose, under, deck = plates["nose"], plates["nose underside"], plates["nose deck"]
    bolts("Hull", [nose.on(x, 0.10) for x in np.linspace(-0.45, 0.45, 9)] + [nose.on(x, -0.13) for x in np.linspace(-0.45, 0.45, 9)], nose.normal, 0.013)
    words("Hull", "HN 2147", nose, 0, -0.015, 0.085)
    for s in (-1, 1):
        ring = [(0.045 * math.cos(a), 0, 0.045 * math.sin(a) + 0.03) for a in np.linspace(0, 2 * math.pi, 13)]
        add("Hull", "paint", pipe(ring, 0.013, 6, cap=False), frame(under.on(s * 0.40, 0.02), under.normal) @ Matrix.Rotation(math.pi / 2, 4, "Z"), smooth=60)
    crate("Hull", (1.0, 0.26, 0.19), (0, 2.03, 0.56), strap=True)
    for s in (-1, 1):
        add("Hull", "paint", pipe([(s * 0.42, 1.75, 0.50), (s * 0.42, 2.12, 0.455)], 0.016, 6))

    # On the shoulders beside the driver.
    for s in (-1, 1):
        p = V((s * 0.44, 1.52, 0))
        p.z = deck.height(p.x, p.y)
        door("Hull", type("P", (), {"on": lambda self, r, u, p=p: p, "normal": deck.normal})(), 0, 0, 0.17, 0.30, "right" if s > 0 else "left")

    # What hangs at the sides between the wheels. Left the spare wheel, right a door, a bin and tools.
    right, left = plates["right side"], plates["left side"]
    entry = door("Hull", right, 0.06, 0.32, 0.62, 0.44, "right", thick=0.012)
    add("Hull", "black", box((0.12, 0.015, 0.004), (-0.10, 0.10, 0.0135)), entry)
    crate("Hull", (0.27, 0.98, 0.27), (0.985, 0.0, 0.72))
    add("Hull", "paint", box((0.25, 0.9, 0.02), (-0.92, 0.0, 0.565)), bevel=0.004)
    add("Hull", "paint", box((0.27, 1.12, 0.02), (1.0, 0, 0.565)), bevel=0.004)
    add("Hull", "paint", tube([(0, 0.09), (0.03, 0.09), (0.035, 0.03), (0.30, 0.03)], 12, "z"), frame(left.on(0, 0.10), left.normal), smooth=40)
    for name, tool, long, along in (("front right corner", spade, 0.80, -1), ("front left corner", pickaxe, 0.74, 1)):
        slope = plates[name]
        lies = frame((0, 0, 0), slope.normal) @ Matrix.Rotation(along * (math.pi / 2 + 0.16), 4, "Z")
        at = slope.on(along * -0.16, 0.36)
        tool("Hull", at + slope.normal * 0.035, lies, long)
        clamps("Hull", at + slope.normal * 0.02, lies, (-0.16, 0.08))
    for name in ("back right corner", "back left corner"):
        slope = plates[name]
        crate("Hull", (0.42, 0.13, 0.24), slope.on(0, 0.40) + slope.normal * 0.085, turn=frame((0, 0, 0), slope.normal) @ Matrix.Rotation(-math.pi / 2, 4, "X"), lid=False, strap=True)

    # The engine deck: slits, lids and their handles, a filler, a rolled sheet, cans.
    deck = plates["engine deck"]
    for s in (-1, 1):
        louvres("Hull", deck, s * 0.27, 0.30, 0.44, 0.40, 9)
    door("Hull", deck, -0.27, 0.62, 0.44, 0.17, "top", handle=False)
    door("Hull", deck, 0.27, 0.62, 0.44, 0.17, "top", handle=False)
    cap = frame(deck.on(0.40, 0.62) + deck.normal * 0.014, deck.normal, (0, 1, 0))
    add("Hull", "paint", tube([(0, 0.06), (0.02, 0.06), (0.028, 0.05)], 14, "z"), cap, smooth=40)
    y = -2.04
    top = deck.height(0, y)
    rolled("Hull", (-0.60, y, top + 0.10), (0.60, y, top + 0.10), 0.10, (0.18, 0.5, 0.82))

    # The back: slits for the air, the hook, lamps, the pipe and its drum, the number.
    back = plates["back"]
    louvres("Hull", back, 0, 0.10, 0.62, 0.30, 7)
    words("Hull", "HN 2147", back, 0, 0.335, 0.075)
    hook = frame(back.on(0, -0.30), back.normal)
    add("Hull", "steel", box((0.20, 0.13, 0.02), (0, 0, 0.01)), hook, bevel=0.005)
    add("Hull", "steel", pipe([(0, 0.02, 0), (0, 0.02, 0.07), (0, 0.0, 0.12), (0, -0.045, 0.125), (0, -0.06, 0.09)], 0.018, 8), hook, smooth=60)
    bolts("Hull", [hook @ V((x, z, 0.02)) for x in (-0.08, 0.08) for z in (-0.045, 0.045)], back.normal, 0.012, kind="steel")
    for s in (-1, 1):
        at = V((s * 1.06, -1.30 - 0.80, 0.86))
        add("Hull", "paint", tube([(0.03, 0.035), (-0.03, 0.04)], 12, "y"), Matrix.Translation(at), smooth=40)
        add("Hull", "red", tube([(-0.03, 0.034), (-0.042, 0.0)], 12, "y", cap=False), Matrix.Translation(at), smooth=60)
    jerrycan("Hull", (-0.50, back.at.y - 0.11, 0.86), Matrix.Rotation(math.pi / 2, 4, "Z"))
    add("Hull", "rust", tube([(-0.30, 0.03), (-0.28, 0.07), (0.28, 0.07), (0.30, 0.03)], 14, "x"), Matrix.Translation((0.32, -2.36, 0.62)), smooth=40)
    add("Hull", "rust", pipe([(0.60, -2.36, 0.62), (0.70, -2.36, 0.64), (0.74, -2.38, 0.72), (0.74, -2.44, 0.76)], 0.028, 10), smooth=60)
    for x in (0.12, 0.50):
        add("Hull", "paint", box((0.03, 0.16, 0.16), (x, -2.31, 0.62)), bevel=0.004)

    # What carries the wheels: a case in the middle and arms, all in the dark.
    for y in (-WHEEL_Y, WHEEL_Y):
        add("Hull", "steel", tube([(-0.16, 0.12), (0, 0.17), (0.16, 0.12)], 12, "x"), Matrix.Translation((0, y, 0.50)), smooth=50)
        for s in (-1, 1):
            add("Hull", "steel", pipe([(s * 0.12, y, 0.50), (s * 0.84, y, HUB)], 0.035, 8))
            for z, d in ((0.38, 0.17), (0.66, 0.13)):
                for a in (-1, 1):
                    add("Hull", "steel", pipe([(s * 0.42, y + a * d, z), (s * 0.86, y, z + (0.02 if z < 0.5 else -0.02))], 0.022, 6))

    for front in (True, False):
        for s in (-1, 1):
            mudguard(front, s)


def turret(plates, skin):
    front, roof = plates["turret front"], plates["turret roof"]

    # The commander's hatch: a hole with a rim, two lids thrown open, and the dark below.
    x0, x1, y0, y1 = 0.06, 0.58, -0.62, -0.12
    cut(skin, box((x1 - x0, y1 - y0, 0.9), ((x0 + x1) / 2, (y0 + y1) / 2, 2.35)))
    room = box((x1 - x0 + 0.02, y1 - y0 + 0.02, 0.62), ((x0 + x1) / 2, (y0 + y1) / 2, 2.35 - 0.31))
    bmesh.ops.delete(room, geom=[f for f in room.faces if f.calc_center_median().z > 2.34], context="FACES_ONLY")
    bmesh.ops.reverse_faces(room, faces=room.faces)
    add("Turret", "inside", room)
    for a, b in (((x0, y0), (x1, y0)), ((x1, y0), (x1, y1)), ((x1, y1), (x0, y1)), ((x0, y1), (x0, y0))):
        a, b = V((*a, 2.355)), V((*b, 2.355))
        add("Turret", "paint", pipe([a, b], 0.014, 6))
    for x, w, lean in ((x0, 0.27, 1.95), (x1, 0.27, -1.95)):
        m = Matrix.Translation((x, (y0 + y1) / 2, 2.37)) @ Matrix.Rotation(-lean, 4, "Y")
        s = 1 if x == x0 else -1
        add("Turret", "paint", box((w, y1 - y0, 0.014), (s * w / 2, 0, 0)), m, bevel=0.004)
        add("Turret", "leather", box((w * 0.62, (y1 - y0) * 0.6, 0.03), (s * w * 0.52, 0, -0.02)), m, bevel=0.01)
        grip("Turret", m @ Matrix.Translation((s * w * 0.8, 0, 0.007)), 0.12, turned=True)
        for y in (-0.16, 0.16):
            add("Turret", "paint", pipe([(0, y - 0.04, 0), (0, y + 0.04, 0)], 0.014, 8), m)

    # Where the gun comes out: a cast collar on the plate, and the shield in it goes with the gun.
    at = frame(front.on(0, 0.215), front.normal)
    ring = []
    for d, grow in ((-0.012, 0.045), (0.035, 0.03), (0.055, 0.0), (0.02, -0.005)):
        row = []
        for a in np.linspace(0, 2 * math.pi, 28, endpoint=False):
            x, y = (abs(v) ** 0.35 * (1 if v >= 0 else -1) for v in (math.cos(a), math.sin(a)))
            row.append((x * (0.30 + grow), y * (0.165 + grow), d))
        ring.append(row)
    ring = [r + r[:1] for r in ring]
    add("Turret", "paint", sheet(ring, 0.006), at, smooth=50)
    bolts("Turret", [at @ V((x, y, 0.036)) for x in (-0.29, 0.29) for y in (-0.09, 0.09)], front.normal, 0.016, 0.01)

    # The gunner's sight and his periscope, a lamp, the vent, eyes to lift it by.
    sight = V((-0.30, front.at.y - 0.0, 2.22))
    sight.y = 0.8 - math.tan(math.radians(20)) * (2.22 - 1.8)
    add("Turret", "paint", box((0.13, 0.10, 0.10), sight + V((0, 0.0, 0))), bevel=0.014, steps=2)
    add("Turret", "black", box((0.05, 0.006, 0.036), sight + V((0, 0.051, 0))))
    peri = V((-0.33, 0.20, 2.35))
    add("Turret", "paint", tube([(0, 0.085), (0.02, 0.085), (0.026, 0.07)], 16, "z"), Matrix.Translation(peri), smooth=40)
    add("Turret", "paint", box((0.15, 0.10, 0.11), peri + V((0, 0, 0.075))), bevel=0.012, steps=2)
    add("Turret", "glass", box((0.115, 0.004, 0.05), peri + V((0, 0.051, 0.082))))
    vent = V((0.24, 0.18, 2.35))
    add("Turret", "paint", tube([(0, 0.075), (0.022, 0.075), (0.03, 0.10), (0.045, 0.10), (0.06, 0.05), (0.062, 0.0)], 16, "z", cap=False), Matrix.Translation(vent), smooth=45)
    for x, y in ((-0.40, 0.44), (0.40, 0.44), (-0.44, -0.62), (0.44, -0.70)):
        eye = [(0, 0.032 * math.cos(a), 0.03 + 0.032 * math.sin(a)) for a in np.linspace(-0.6, math.pi + 0.6, 8)]
        add("Turret", "paint", pipe(eye, 0.01, 6), Matrix.Translation((x, y, 2.345)) @ Matrix.Rotation(0.6 * (1 if x * y > 0 else -1), 4, "Z"), smooth=60)

    # Left: a port to fire a pistol from, the lamp. Right: two tubes for smoke.
    left, right = plates["turret left"], plates["turret right"]
    port = frame(left.on(0.18, 0.28), left.normal)
    add("Turret", "paint", tube([(0, 0.085), (0.014, 0.085), (0.02, 0.075)], 16, "z"), port, smooth=40)
    add("Turret", "paint", pipe([(-0.05, 0, 0.02), (0.05, 0, 0.02)], 0.011, 6), port)
    beam = left.on(-0.42, 0.44) + left.normal * 0.13
    add("Turret", "paint", pipe([left.on(-0.42, 0.36), left.on(-0.42, 0.36) + left.normal * 0.12, beam], 0.013, 8), smooth=60)
    add("Turret", "paint", tube([(-0.09, 0.03), (-0.06, 0.075), (0.03, 0.095), (0.05, 0.097), (0.052, 0.085), (0.02, 0.08)], 18, "y"), Matrix.Translation(beam + V((0, 0, 0.06))), smooth=50)
    add("Turret", "lamp", tube([(0.025, 0.084), (0.035, 0.05), (0.038, 0.0)], 18, "y", cap=False), Matrix.Translation(beam + V((0, 0, 0.06))), smooth=60)
    for k in (0, 1):
        at = right.on(-0.02 + 0.15 * k, 0.20) + right.normal * 0.075
        m = Matrix.Translation(at) @ Matrix.Rotation(0.75, 4, "X")
        add("Turret", "paint", tube([(-0.11, 0.045), (0.12, 0.05), (0.125, 0.043), (0.04, 0.042)], 14, "y"), m, smooth=40)
        add("Turret", "black", tube([(0.05, 0.043), (0.051, 0.0)], 14, "y", cap=False), m)
        add("Turret", "paint", pipe([right.on(-0.02 + 0.15 * k, 0.17), at], 0.02, 8))
    words("Turret", "4", right, -0.36, 0.27, 0.20)
    words("Turret", "4", left, 0.42, 0.27, 0.20)

    # The back: a bin across it, a rolled blanket on top, the wireless and its rod.
    back = plates["turret back"]
    crate("Turret", (0.86, 0.24, 0.30), (0, -0.90, 2.02))
    rolled("Turret", (-0.38, -0.90, 2.25), (0.34, -0.90, 2.25), 0.065, (0.22, 0.78))
    foot = V((-0.47, -0.52, 2.35))
    add("Turret", "paint", tube([(0, 0.05), (0.03, 0.05), (0.05, 0.028), (0.10, 0.028), (0.12, 0.018)], 12, "z"), Matrix.Translation(foot), smooth=40)
    add("Turret", "black", pipe([foot + V((0, 0, 0.11)), foot + V((0, -0.02, 0.7)), foot + V((0, -0.08, 1.5))], [0.008, 0.006, 0.004], 5))


def gun():
    """The shield in the turret's front, the barrel, and the machine gun beside it. All turn about the hinge."""
    wide = 0.27
    rows = []
    for a in np.radians([-24, -20, -10, 0, 10, 20, 24]):
        r = 0.405 if abs(a) < 0.4 else 0.33
        rows.append([(x, r * math.cos(a), r * math.sin(a)) for x in (-wide, -wide * 0.5, 0, wide * 0.5, wide)])
    add("Gun", "paint", sheet(rows, 0.03), Matrix.Translation(GUN), smooth=50)
    add("Gun", "paint", tube([(0.36, 0.125), (0.43, 0.12), (0.52, 0.092), (0.60, 0.084), (0.62, 0.068)], 18, "y"), Matrix.Translation(GUN), smooth=40)
    add("Gun", "paint", tube([(0.58, 0.060), (1.02, 0.053), (1.03, 0.049), (LONG - 0.09, 0.037), (LONG - 0.08, 0.043), (LONG - 0.004, 0.043), (LONG, 0.039), (LONG, 0.0205), (LONG - 0.10, 0.02)], 18, "y", cap=False), Matrix.Translation(GUN), smooth=35)
    add("Gun", "black", tube([(LONG - 0.08, 0.0205), (LONG - 0.081, 0.0)], 12, "y", cap=False), Matrix.Translation(GUN))
    beside = GUN + V((0.19, 0, 0.01))
    add("Gun", "paint", tube([(0.36, 0.045), (0.44, 0.043), (0.46, 0.03)], 14, "y"), Matrix.Translation(beside), smooth=40)
    add("Gun", "steel", tube([(0.42, 0.020), (0.60, 0.020), (0.61, 0.027), (0.66, 0.030), (0.66, 0.012), (0.63, 0.0)], 12, "y", cap=False), Matrix.Translation(beside), smooth=40)


def wheel(part="Wheel", kind="rubber"):
    """A tyre with bars across it, on a split rim. Its outer side is +x, its hub at 0."""
    half, r = 0.135, ROUND - 0.022
    n = 40
    side = [(-half * 0.80, 0.285), (-half * 0.98, 0.33), (-half * 1.04, 0.40), (-half * 0.97, 0.455), (-half * 0.80, r - 0.012), (-half * 0.4, r), (half * 0.4, r), (half * 0.80, r - 0.012), (half * 0.97, 0.455), (half * 1.04, 0.40), (half * 0.98, 0.33), (half * 0.80, 0.285)]
    add(part, "rubber", tube(side, n, "x", cap=False), smooth=60)
    lugs = 22
    for k in range(lugs):
        for s in (-1, 1):
            a = 2 * math.pi * (k + (0.5 if s > 0 else 0)) / lugs
            bar = hull_of([(s * x, w, z) for x, w0, z0 in ((0.008, 0.020, r - 0.006), (half * 0.80, 0.030, r - 0.016), (half * 1.03, 0.030, r - 0.075)) for w, z in ((-w0, z0), (w0, z0), (-w0 * 0.75, z0 + (0.027 if x < half else 0.012)), (w0 * 0.75, z0 + (0.027 if x < half else 0.012)))])
            add(part, "rubber", bar, Matrix.Rotation(a, 4, "X") @ Matrix.Rotation(0.32 * s, 4, "Z"), smooth=20)
    # The rim, its disc, holes, nuts and the hub's cap.
    disc = [(half * 0.80, 0.292), (half * 0.88, 0.292), (half * 0.90, 0.272), (half * 0.70, 0.262), (half * 0.30, 0.245), (half * 0.18, 0.20), (half * 0.42, 0.15), (half * 0.52, 0.13), (half * 0.52, 0.075), (half * 1.05, 0.068), (half * 1.12, 0.05), (half * 1.14, 0.0)]
    add(part, "paint", tube(disc, 24, "x", cap=False), smooth=35)
    add(part, "steel", tube([(-half * 0.80, 0.290), (-half * 0.6, 0.262), (0.0, 0.250), (0.0, 0.10), (-half * 0.9, 0.09), (-half * 0.9, 0.0)], 20, "x", cap=False), smooth=35)
    for k in range(8):
        a = 2 * math.pi * k / 8
        add(part, "paint", tube([(0, 0.013), (0.02, 0.011)], 6, "x"), Matrix.Rotation(a, 4, "X") @ Matrix.Translation((half * 0.5, 0, 0.105)), smooth=20)
    for k in range(12):
        a = 2 * math.pi * (k + 0.5) / 12
        add(part, "paint", tube([(0, 0.011), (0.016, 0.009)], 6, "x"), Matrix.Rotation(a, 4, "X") @ Matrix.Translation((half * 0.86, 0, 0.277)), smooth=20)


def touched(plates, raw, skins):
    """Where a shell that comes straight at a plate meets the finished skin: points in the model, which the game's test
    holds against the table."""
    from mathutils.bvhtree import BVHTree

    trees = [BVHTree.FromObject(ob, bpy.context.evaluated_depsgraph_get()) for ob in skins]
    points = []
    for middle, around, normal in raw:
        for p in [middle] + [middle.lerp(c, 0.8) for c in around]:
            hits = [h for h in (t.ray_cast(p + normal * 0.05, -normal, 0.2)[0] for t in trees) if h]
            if hits and not (0.04 < p.x < 0.6 and -0.64 < p.y < -0.1 and p.z > 2.3):
                points.append(min(hits, key=lambda h: (h - p).length))
    mark = bpy.data.objects.new("Armour", bpy.data.meshes.new("Armour"))
    mark.data.from_pydata([(0, 0, 0), (0.05, 0, 0), (0, 0.05, 0), (0, 0, 0.05)], [], [(0, 2, 1), (0, 1, 3), (0, 3, 2), (1, 2, 3)])
    mark.data.materials.append(bpy.data.materials["black"])
    bpy.context.scene.collection.objects.link(mark)
    for i, p in enumerate(points):
        at = bpy.data.objects.new(f"Point{i + 1}", None)
        at.location, at.parent = p, mark
        bpy.context.scene.collection.objects.link(at)
    print(len(points), "points of the skin, the furthest", max(min(abs(plate.off(p)) for plate in plates.values()) for p in points), "m off its plate")
    return mark


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument("out")
    ask.add_argument("--size", type=int, default=2048)
    ask.add_argument("--keep", default="/tmp/heron")
    ask.add_argument("--draft", action="store_true")
    said = ask.parse_args()
    fresh()
    plates, skin, top = armour()
    raw = [(p.center.copy(), [skin_.data.vertices[v].co.copy() for v in p.vertices], p.normal.copy()) for skin_ in (skin, top) for p in skin_.data.polygons]
    welds("Hull", skin, skip=lambda a, b: a.z < 0.56 and b.z < 0.56)
    welds("Turret", top, 0.012, skip=lambda a, b: a.z < 1.8 and b.z < 1.8 or abs(a.z - b.z) < 0.02 and a.z > 2.3)
    hull(plates, skin)
    turret(plates, top)
    finish(skin, 0.006, 1)
    finish(top, 0.018, 2)
    armour_points = touched(plates, raw, (skin, top))
    gun()
    wheel()
    made = joined()
    save(made, ["Hull", "Flap", "Turret", "Gun", "Wheel"], [armour_points], said, "heron", HUB)


if __name__ == "__main__":
    main()
