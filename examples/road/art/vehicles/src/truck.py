"""The Marten truck, built on the plates of truck.rivet.   python3 truck.py <truck.glb> [--size 2048] [--draft]

By photographs of 2.5-ton trucks of the 1940s: a long bonnet between rounded guards, a cab, and an open wooden bed.
"""
import argparse, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import *

HERE = os.path.dirname(os.path.abspath(__file__))
WHEELS = [(0.85, 2.2), (0.85, -1.2), (0.85, -2.2)]
HUB = ROUND = 0.45


def body(plates):
    bonnet, cab, bed = (plates[n] for n in ("bonnet", "cab", "cargo bed"))

    # The bonnet: its table's box, with broken edges, a seam down the middle and slits at the sides.
    nose = add("Hull", "paint", hull_of(corners(bonnet)))
    finish(nose, 0.018, 3)
    grille = bonnet["radiator grille"]
    at = frame(grille.on(0, 0.08), grille.normal)
    add("Hull", "black", box((0.74, 0.62, 0.004), (0, 0, 0.002)), at)
    for x in np.linspace(-0.35, 0.35, 15):
        add("Hull", "paint", box((0.016, 0.64, 0.02), (x, 0, 0.010)), at, bevel=0.003)
    for y in (-0.32, 0, 0.32):
        add("Hull", "paint", box((0.78, 0.03, 0.022), (0, y, 0.012)), at, bevel=0.004)
    add("Hull", "paint", tube([(0, 0.05), (0.03, 0.05), (0.04, 0.03)], 14, "z"), Matrix.Translation((0, 2.72, 1.5)), smooth=40)
    add("Hull", "paint", pipe([(0, 1.64, 1.503), (0, 2.64, 1.503)], 0.008, 6), smooth=60)
    for name in ("bonnet right", "bonnet left"):
        louvres("Hull", bonnet[name], (2.25 if name == "bonnet right" else -2.25), 0.22, 0.62, 0.22, 8)
        side = frame(bonnet[name].on(2.25 if name == "bonnet right" else -2.25, 0.42), bonnet[name].normal)
        for x in (-0.42, 0.42):
            add("Hull", "steel", box((0.03, 0.10, 0.02), (x, -0.02, 0.012)), side, bevel=0.004)

    # The cab: a shell with real windows, so that one sees who sits in it.
    shell = add("Hull", "paint", hull_of(corners(cab)))
    room = hull_of([p + (V((0, 0.95, 1.4)) - p).normalized() * 0.045 for p in corners(cab)])
    cut(shell, room)
    cut(shell, box((3, 0.80, 0.50), (0, 0.98, 1.83)))
    glass = cab["windscreen"]
    for s in (-1, 1):
        cut(shell, bm_at(box((0.80, 0.46, 0.4)), frame(glass.on(s * 0.45, 0.35), glass.normal)))
        add("Glass", "glass", box((0.80, 0.46, 0.006)), frame(glass.on(s * 0.45, 0.35) - glass.normal * 0.02, glass.normal))
        add("Hull", "steel", pipe([glass.on(s * 0.42, 0.595) + glass.normal * 0.02, glass.on(s * 0.50, 0.35) + glass.normal * 0.02], 0.005, 5))
    cut(shell, box((0.9, 0.3, 0.32), (0, 0.32, 1.85)))
    finish(shell, 0.014, 2)
    for name, s in (("right door", 1), ("left door", -1)):
        plate = cab[name]
        panel = door("Hull", plate, s * 0.95, -0.16, 0.80, 0.66, "right" if s > 0 else "left", thick=0.008, handle=False)
        grip("Hull", panel @ Matrix.Translation((-s * 0.30, 0.24, 0.008)), 0.12, 0.03)
        # A mirror on its arm.
        foot = V((s * 1.0, 1.50, 1.75))
        add("Hull", "steel", pipe([foot, foot + V((s * 0.16, 0.08, 0.06)), foot + V((s * 0.18, 0.08, 0.16))], 0.007, 6), smooth=60)
        add("Hull", "paint", tube([(-0.008, 0.075), (0.012, 0.055)], 14, "y"), Matrix.Translation(foot + V((s * 0.18, 0.08, 0.20))), smooth=40)
        words("Hull", "T 8061", plate, s * 0.95, -0.02, 0.07)

    # Inside it: a bench, the board with its dials, the wheel, levers.
    add("Hull", "leather", box((1.7, 0.46, 0.14), (0, 0.72, 1.00)), bevel=0.03, steps=2)
    add("Hull", "leather", box((1.7, 0.12, 0.50), (0, 0.43, 1.32)), bevel=0.03, steps=2)
    add("Hull", "paint", box((1.80, 0.10, 0.20), (0, 1.50, 1.40)), bevel=0.012)
    for x in (-0.60, -0.45, -0.30):
        add("Hull", "black", tube([(0, 0.05), (-0.008, 0.046)], 14, "y"), Matrix.Translation((x, 1.45, 1.41)), smooth=30)
    column = Matrix.Translation((-0.45, 1.24, 1.36)) @ Matrix.Rotation(math.radians(38), 4, "X")
    rim = [(0.21 * math.cos(a), 0.21 * math.sin(a), 0) for a in np.linspace(0, 2 * math.pi, 25)]
    add("Hull", "black", pipe(rim, 0.013, 6, cap=False), column, smooth=60)
    for a in (0.5, 2.6, 4.71):
        add("Hull", "black", pipe([(0, 0, -0.02), (0.21 * math.cos(a), 0.21 * math.sin(a), 0)], 0.009, 5), column)
    add("Hull", "black", pipe([(0, 0, 0), (0, 0, -0.55)], 0.02, 8), column)
    for x, y in ((0.0, 1.2), (0.09, 1.16)):
        add("Hull", "steel", pipe([(x, y + 0.08, 0.66), (x, y, 1.12)], 0.009, 6))
        add("Hull", "black", tube([(-0.022, 0.012), (0, 0.024), (0.022, 0.012)], 8, "z"), Matrix.Translation((x, y, 1.13)), smooth=60)

    # The bed: boards on a frame, inside the table's plates, with posts, hooks and a gate on chains.
    x, y0, y1, low, high = 1.1, -3.0, -0.2, 1.0, 1.70
    add("Hull", "wood", box((2 * x - 0.06, y1 - y0 - 0.06, 0.04), (0, (y0 + y1) / 2, low + 0.02)))
    board = (high - low - 0.03) / 4
    for k in range(4):
        z = low + 0.02 + board * (k + 0.5)
        for s in (-1, 1):
            add("Hull", "wood", box((0.028, y1 - y0, board - 0.014), (s * (x - 0.016), (y0 + y1) / 2, z)), bevel=0.003)
        for y in (y0 + 0.016, y1 - 0.016):
            add("Hull", "wood", box((2 * x - 0.06, 0.028, board - 0.014), (0, y, z)), bevel=0.003)
    for s in (-1, 1):
        for y in np.linspace(y0 + 0.05, y1 - 0.05, 6):
            add("Hull", "paint", box((0.022, 0.065, high - low + 0.10), (s * (x + 0.009), y, (low + high) / 2 - 0.05)), bevel=0.004)
        add("Hull", "paint", box((0.05, y1 - y0 + 0.03, 0.03), (s * (x - 0.012), (y0 + y1) / 2, high)), bevel=0.006)
        add("Hull", "paint", box((0.04, y1 - y0, 0.09), (s * (x - 0.02), (y0 + y1) / 2, low - 0.045)), bevel=0.006)
        for y in np.linspace(y0 + 0.35, y1 - 0.35, 5):
            add("Hull", "steel", pipe([(s * (x + 0.01), y, low - 0.02), (s * (x + 0.04), y, low - 0.045), (s * (x + 0.04), y, low - 0.01)], 0.006, 5))
        # Benches along the sides, folded up.
        add("Hull", "wood", box((0.03, y1 - y0 - 0.25, 0.30), (s * (x - 0.055), (y0 + y1) / 2, 1.42)), bevel=0.005)
        add("Hull", "steel", pipe([(s * 1.05, y0 - 0.012, high - 0.05), (s * 1.0, y0 - 0.02, 1.38), (s * 0.90, y0 - 0.016, 1.20)], 0.007, 5))
    for px in (-0.75, 0, 0.75):
        add("Hull", "paint", box((0.065, 0.022, high - low), (px, y0 - 0.009, (low + high) / 2)), bevel=0.004)
    words("Hull", "T 8061", bed["tailgate"], 0.38, 0.0, 0.10)
    for k, (px, py) in enumerate(((-0.62, -0.50), (-0.18, -0.52), (0.30, -0.48))):
        crate("Hull", (0.40, 0.42, 0.34), (px, py, low + 0.21), kind="wood", lid=False, strap=False)
        for s in (-1, 1):
            add("Hull", "wood", box((0.42, 0.05, 0.025), (px, py + s * 0.12, low + 0.39)), bevel=0.004)
    rolled("Hull", (-0.95, -0.34, 1.80), (0.95, -0.34, 1.80), 0.095, (0.15, 0.5, 0.85))


def bm_at(bm, m):
    bm.transform(m)
    return bm


def under():
    """The frame, axles, guards, boards to step on, the tank, the bumper."""
    for s in (-1, 1):
        add("Hull", "paint", box((0.07, 5.75, 0.15), (s * 0.40, 0.03, 0.80)), bevel=0.01)
        front = smooth([(2.88, 0.72), (2.86, 0.86), (2.74, 1.00), (2.50, 1.08), (2.20, 1.09), (1.90, 1.04), (1.72, 0.90), (1.58, 0.70), (1.42, 0.60), (0.95, 0.585), (0.34, 0.585)], 2)
        bent("Hull", front, s, 0.50, 1.10, (2.2, 0.55))
        for y in (-0.62, -2.80):
            add("Hull", "rubber", box((0.32, 0.012, 0.42), (s * 0.88, y, 0.72)))
            add("Hull", "paint", box((0.36, 0.03, 0.04), (s * 0.88, y, 0.94)), bevel=0.004)
        lamp = Matrix.Translation((s * 0.74, 2.70, 1.16))
        add("Hull", "paint", tube([(-0.12, 0.03), (-0.08, 0.085), (0.02, 0.105), (0.04, 0.105), (0.04, 0.09), (0.01, 0.088)], 18, "y"), lamp, smooth=50)
        add("Hull", "lamp", tube([(0.012, 0.09), (0.03, 0.05), (0.034, 0.0)], 18, "y", cap=False), lamp, smooth=60)
        for a in (-0.06, 0.0, 0.06):
            add("Hull", "paint", pipe([(a, 0.06, -0.12), (a, 0.075, 0), (a, 0.06, 0.12)], 0.006, 5), lamp)
        add("Hull", "paint", pipe([(s * 0.74, 2.64, 1.02), (s * 0.74, 2.64, 1.09)], 0.02, 8))
        tail = Matrix.Translation((s * 0.92, -3.02, 0.86))
        add("Hull", "paint", tube([(0.03, 0.045), (-0.03, 0.05)], 12, "y"), tail, smooth=40)
        add("Hull", "red", tube([(-0.03, 0.042), (-0.042, 0.0)], 12, "y", cap=False), tail, smooth=60)
        for k in range(4):
            add("Hull", "steel", box((0.06, 1.30 - 0.2 * k, 0.014), (s * 0.55, -1.70, 0.46 + 0.016 * k)))
        add("Hull", "steel", box((0.06, 1.0, 0.03), (s * 0.55, 2.2, 0.60)))
        add("Hull", "paint", pipe([(s * 0.40, 2.95, 0.80), (s * 0.40, 3.02, 0.70), (s * 0.40, 2.97, 0.62)], 0.018, 6), smooth=60)
    add("Hull", "paint", box((1.95, 0.07, 0.20), (0, 3.04, 0.78)), bevel=0.015, steps=2)
    # A guard of bars before the lamps and the grille.
    for x in (-0.40, -0.20, 0, 0.20, 0.40):
        add("Hull", "paint", pipe([(x, 3.03, 0.88), (x, 3.03, 1.42)], 0.012, 6))
    for z in (1.0, 1.42):
        add("Hull", "paint", pipe([(-0.42, 3.03, z), (0.42, 3.03, z)], 0.014, 6))
    for x in (-0.42, 0.42):
        add("Hull", "paint", pipe([(x, 3.03, 1.42), (x, 2.91, 1.36)], 0.012, 6))
    for y in (2.2, -1.2, -2.2):
        add("Hull", "steel", pipe([(-0.72, y, HUB), (0.72, y, HUB)], 0.05, 10))
        add("Hull", "steel", tube([(-0.13, 0.08), (0, 0.16), (0.13, 0.08)], 12, "x"), Matrix.Translation((0.12, y, HUB)), smooth=50)
    add("Hull", "steel", pipe([(0.12, -2.1, HUB), (0.12, -1.3, HUB), (0.05, 1.0, 0.72), (0.12, 2.1, HUB)], 0.032, 8))
    # The tank, where the table has it, a box for tools across from it, cans and a spade.
    add("Hull", "paint", tube([(-0.40, 0.19), (-0.38, 0.205), (0.38, 0.205), (0.40, 0.19)], 18, "y"), Matrix.Translation((0.80, -0.30, 0.75)) @ Matrix.Diagonal((0.78, 1, 1, 1)), smooth=40)
    for y in (-0.52, -0.08):
        add("Hull", "steel", tube([(-0.02, 0.212), (0.02, 0.212)], 18, "y"), Matrix.Translation((0.80, y, 0.75)) @ Matrix.Diagonal((0.78, 1, 1, 1)), smooth=60)
    add("Hull", "paint", tube([(0, 0.035), (0.05, 0.035)], 10, "z"), Matrix.Translation((0.86, -0.02, 0.92)), smooth=40)
    crate("Hull", (0.32, 0.72, 0.34), (-0.82, -0.30, 0.76))
    jerrycan("Hull", (-0.98, 0.60, 0.81))
    spade("Hull", (1.02, 0.95, 0.66), Matrix.Rotation(math.pi / 2, 4, "Y") @ Matrix.Rotation(0.0, 4, "Z"), 0.9)


def wheel():
    half, r = 0.115, ROUND - 0.018
    side = [(-half * 0.80, 0.25), (-half * 1.0, 0.29), (-half * 1.05, 0.35), (-half * 0.97, 0.40), (-half * 0.78, r - 0.01), (0, r), (half * 0.78, r - 0.01), (half * 0.97, 0.40), (half * 1.05, 0.35), (half * 1.0, 0.29), (half * 0.80, 0.25)]
    add("Wheel", "rubber", tube(side, 36, "x", cap=False), smooth=60)
    lugs = 24
    for k in range(lugs):
        for s in (-1, 1):
            a = 2 * math.pi * (k + (0.5 if s > 0 else 0)) / lugs
            bar = hull_of([(s * x, w, z) for x, w0, z0 in ((0.006, 0.018, r - 0.006), (half * 0.78, 0.024, r - 0.014), (half * 1.02, 0.024, r - 0.06)) for w, z in ((-w0, z0), (w0, z0), (-w0 * 0.75, z0 + (0.022 if x < half else 0.01)), (w0 * 0.75, z0 + (0.022 if x < half else 0.01)))])
            add("Wheel", "rubber", bar, Matrix.Rotation(a, 4, "X") @ Matrix.Rotation(0.25 * s, 4, "Z"), smooth=20)
    disc = [(half * 0.80, 0.256), (half * 0.90, 0.254), (half * 0.90, 0.236), (half * 0.4, 0.22), (-half * 0.1, 0.17), (half * 0.25, 0.12), (half * 0.25, 0.085), (half * 0.8, 0.07), (half * 1.1, 0.055), (half * 1.12, 0.0)]
    add("Wheel", "paint", tube(disc, 24, "x", cap=False), smooth=35)
    add("Wheel", "steel", tube([(-half * 0.80, 0.254), (-half * 0.6, 0.225), (-half * 0.2, 0.21), (-half * 0.2, 0.10), (-half * 0.9, 0.09), (-half * 0.9, 0.0)], 20, "x", cap=False), smooth=35)
    for k in range(6):
        a = 2 * math.pi * k / 6
        add("Wheel", "paint", tube([(0, 0.013), (0.02, 0.011)], 6, "x"), Matrix.Rotation(a, 4, "X") @ Matrix.Translation((half * 0.23, 0, 0.102)), smooth=20)
        add("Wheel", "black", tube([(0, 0.022), (0.002, 0.0)], 10, "x", cap=False), Matrix.Rotation(a + 0.5, 4, "X") @ Matrix.Translation((half * 0.14, 0, 0.19)) @ Matrix.Rotation(-0.55, 4, "Y"))


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument("out")
    ask.add_argument("--size", type=int, default=2048)
    ask.add_argument("--keep", default="/tmp/truck")
    ask.add_argument("--draft", action="store_true")
    said = ask.parse_args()
    fresh()
    plates = table(os.path.join(HERE, "../../../truck.rivet"))
    body(plates)
    under()
    wheel()
    made = joined()
    save(made, ["Hull", "Glass", "Wheel"], [], said, "truck", HUB, [(x, y, HUB) for a, y in WHEELS for x in (a, -a)])


if __name__ == "__main__":
    main()
