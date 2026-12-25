"""What the Heron's driver sees round him.   python3 cabin.py ../cabin.glb

The inside of the crew's room, made from the same table as its armour, with a hole where the flap is. The dials' faces and
the steering wheel's middle are where `inside.rivet` has them.
"""
import argparse, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import *

HERE = os.path.dirname(os.path.abspath(__file__))
FLAP = (0.46, 0.36)       # the hole in the driver's plate: how wide, and how high along it
BOARD = frame((0, 1.545, 1.415), (0, -0.82, 0.57))
DIALS = [(-0.143, 0, 0.043), (0.143, 0, 0.043), (-0.063, -0.010, 0.028), (0, -0.010, 0.028), (0.063, -0.010, 0.028)]
STEER = frame((0, 1.47, 1.14), (0, -0.55, 0.83))


def within(plates, by):
    return {name: moved(p, by) for name, p in plates.items()}


def moved(plate, by):
    made = object.__new__(Plate)
    made.name, made.normal, made.at = plate.name, plate.normal, plate.at - plate.normal * by
    return made


def shell(room):
    """The walls from inside, with their thickness where the hole is cut."""
    walls = add("Cabin", "inside", hull_of(corners(within(room, 0.012))))
    cut(walls, hull_of(corners(within(room, 0.030))))
    front = room["driver's plate"]
    at = frame(front.on(0, -0.01), front.normal)
    cut(walls, moved_shape(box((*FLAP, 0.4)), at))
    # Up to the turret: a round hole in the roof, and its ring.
    cut(walls, moved_shape(tube([(1.6, 0.56), (2.0, 0.56)], 32, "z"), Matrix.Translation((0, -0.1, 0))))
    bm = bmesh.new()
    bm.from_mesh(walls.data)
    outside = [f for f in bm.faces if any(abs(p.off(f.calc_center_median()) + 0.012) < 1e-3 and f.normal.dot(p.normal) > 0.9 for p in room.values())]
    bmesh.ops.delete(bm, geom=outside, context="FACES")
    bm.to_mesh(walls.data)
    bm.free()
    finish(walls, 0.006, 2)

    # The frame of the flap, its rubber, and the arms that hold the lid.
    w, h = FLAP
    deep = Matrix.Translation((0, 0, -0.034))
    for x, y, a, b in ((0, h / 2 + 0.014, w + 0.056, 0.028), (0, -h / 2 - 0.014, w + 0.056, 0.028), (w / 2 + 0.014, 0, 0.028, h), (-w / 2 - 0.014, 0, 0.028, h)):
        add("Cabin", "rubber", box((a, b, 0.018), (x, y, 0)), at @ deep, bevel=0.005, steps=2)
    for s in (-1, 1):
        add("Cabin", "steel", pipe([(s * (w / 2 + 0.05), h / 2 - 0.02, -0.05), (s * (w / 2 + 0.05), -h / 2 + 0.05, -0.055)], 0.009, 8), at, smooth=60)
        add("Cabin", "steel", tube([(-0.02, 0.016), (0.02, 0.016)], 10, "x"), at @ Matrix.Translation((s * (w / 2 + 0.05), -h / 2 + 0.05, -0.055)), smooth=40)


def moved_shape(bm, at):
    bm.transform(at)
    return bm


def walls(room):
    """What is on them: ribs, sights to the sides, racks, boxes, pipes and cables."""
    inner = within(room, 0.030)
    for side, name in ((1, "right side"), (-1, "left side")):
        upper, low = inner[name], inner[name + ", low"]
        for y in (-0.75, 0.05, 0.62):
            points = []
            for plate, z in ((upper, 1.78), (upper, 1.01), (low, 0.97), (low, 0.60)):
                n = plate.normal
                points.append(V(((n.dot(plate.at) - n.y * y - n.z * z) / n.x, y, z)))
            for a, b in zip(points, points[1:]):
                if (a - b).length > 0.1:
                    add("Cabin", "inside", pipe([a, b], 0.018, 6), smooth=20)

    for side, name in ((1, "front right corner"), (-1, "front left corner")):
        # A slit with a block of glass, to see to the side.
        plate = inner[name]
        at = frame(plate.on(0, 0.52), -plate.normal)
        add("Cabin", "inside", box((0.24, 0.12, 0.05), (0, 0, 0.02)), at, bevel=0.01, steps=2)
        add("Cabin", "glass", box((0.17, 0.035, 0.004), (0, 0.004, 0.047)), at)
        add("Cabin", "leather", box((0.22, 0.026, 0.03), (0, 0.045, 0.055)), at, bevel=0.01, steps=2, smooth=60)
        for x in (-0.10, 0.10):
            bolts("Cabin", [at @ V((x, -0.045, 0.045))], at.to_3x3() @ V((0, 0, 1)), 0.008, 0.006, "steel")

    # Left: shells in their clips. Right: a fire extinguisher, a tin of bandages, a hand lamp.
    left, right = inner["left side"], inner["right side"]
    for row in range(2):
        for k in range(5):
            y, z = 0.10 + k * 0.105, 1.13 + row * 0.40
            n = left.normal
            x = (n.dot(left.at) - n.y * y - n.z * z) / n.x + 0.055
            lean = Matrix.Translation((x, y, z)) @ Matrix.Rotation(math.radians(20), 4, "Y")
            add("Cabin", "brass", tube([(-0.17, 0.026), (-0.165, 0.030), (-0.155, 0.026), (0.06, 0.025), (0.09, 0.021)], 14, "z"), lean, smooth=40)
            add("Cabin", "black", tube([(0.09, 0.0205), (0.13, 0.019), (0.16, 0.013), (0.18, 0.003)], 14, "z", cap=False), lean, smooth=60)
            for h in (-0.10, 0.03):
                add("Cabin", "steel", pipe([(0.027 * math.cos(a), 0.029 * math.sin(a), h) for a in np.linspace(-2.2, 2.2, 9)], 0.004, 5), lean, smooth=60)
        for h in (-0.10, 0.03):
            z = 1.13 + row * 0.40 + h
            n = left.normal
            ends = [V(((n.dot(left.at) - n.y * y - n.z * z) / n.x + 0.022, y, z)) for y in (0.03, 0.60)]
            add("Cabin", "inside", pipe(ends, 0.010, 4), smooth=20)
    n = right.normal
    on = lambda y, z, off: V(((n.dot(right.at) - n.y * y - n.z * z) / n.x - off, y, z))
    lean = Matrix.Rotation(math.radians(-20), 4, "Y")
    add("Cabin", "red", tube([(-0.16, 0.045), (-0.15, 0.052), (0.13, 0.052), (0.155, 0.035), (0.165, 0.016)], 18, "z"), Matrix.Translation(on(0.42, 1.25, 0.065)) @ lean, smooth=40)
    add("Cabin", "steel", tube([(0.165, 0.014), (0.20, 0.014), (0.205, 0.022), (0.215, 0.022)], 12, "z"), Matrix.Translation(on(0.42, 1.25, 0.065)) @ lean, smooth=40)
    for h in (-0.09, 0.08):
        add("Cabin", "steel", tube([(h, 0.055), (h + 0.02, 0.055)], 18, "z"), Matrix.Translation(on(0.42, 1.25, 0.065)) @ lean, smooth=40)
    tin = Matrix.Translation(on(0.18, 1.34, 0.045)) @ lean
    add("Cabin", "inside", box((0.08, 0.24, 0.17)), tin, bevel=0.008, steps=2)
    for size in ((0.004, 0.09, 0.026), (0.004, 0.026, 0.09)):
        add("Cabin", "red", box(size, (-0.041, 0, 0)), tin)
    add("Cabin", "inside", box((0.07, 0.30, 0.10)), Matrix.Translation(on(0.20, 1.13, 0.05)) @ lean, bevel=0.01, steps=2)
    # Cables along the roof's edge and down to the board.
    for s in (-1, 1):
        for k in range(2):
            way = [(s * (0.60 + k * 0.022), -0.6, 1.75), (s * (0.60 + k * 0.022), 0.75, 1.75), (s * (0.50 + k * 0.02), 1.10, 1.70), (s * (0.285 + k * 0.012), 1.36, 1.50), (s * (0.24 + k * 0.012), 1.50, 1.36), (s * (0.13 - k * 0.012), 1.60, 1.42)]
            add("Cabin", "black", pipe(smooth(way, 4), 0.007, 6), smooth=60)
    ring = [(0.575 * math.cos(a), -0.1 + 0.575 * math.sin(a), 1.755) for a in np.linspace(0, 2 * math.pi, 41)]
    add("Cabin", "steel", pipe(ring, 0.022, 6, cap=False), smooth=40)


def board(part, at_):
    """Five dials, their glass left out so that the needles are seen, switches and small lamps."""
    add(part, "dark", box((0.40, 0.112, 0.014), (0, 0.0, -0.007)), at_, bevel=0.005, steps=2)
    add(part, "dark", box((0.37, 0.10, 0.05), (0, -0.005, -0.045)), at_, bevel=0.01)
    for i, (x, y, r) in enumerate(DIALS):
        at = at_ @ Matrix.Translation((x, y, 0))
        add(part, "black", tube([(0, r), (0.0015, r)], 32, "z"), at, smooth=20)
        add(part, "steel", ring(r, 0.006, 0.010), at, smooth=50)
        # From 225 degrees on the left, over the top, 270 round. The numbers are what `inside.rivet` turns the needles by.
        marks = [["0", "20", "40", "60", "80", "100"], ["0", "1", "2", "3", "4"], ["40", "", "90", "", "140"], ["0", "", "", "", "", "5"], ["E", "", "F"]][i]
        fine = [20, 20, 20, 10, 8][i]
        for k in range(fine + 1):
            a = math.radians(225 - 270 * k / fine)
            big = k % (fine // (len(marks) - 1)) == 0
            long, wide = (0.18, 0.0022) if big else (0.10, 0.0011)
            m = at @ Matrix.Rotation(a - math.pi / 2, 4, "Z") @ Matrix.Translation((0, r * (0.94 - long / 2), 0.0022))
            add(part, "white", box((wide * r / 0.06, long * r, 0.0006)), m)
        for k, word in enumerate(marks):
            if word:
                a = math.radians(225 - 270 * k / (len(marks) - 1))
                add(part, "white", text(word, 0.17 * r if i < 2 else 0.24 * r), at @ Matrix.Translation((math.cos(a) * r * 0.60, math.sin(a) * r * 0.60, 0.0022)))
        name = ["km/h", "x 1000", "water", "oil", "fuel"][i]
        add(part, "white", text(name, 0.12 * r if i < 2 else 0.16 * r), at @ Matrix.Translation((0, -r * (0.42 if i < 2 else 0.62), 0.0022)))
    for x in (-0.075, 0, 0.075):
        add(part, "steel", tube([(0, 0.008), (0.006, 0.008), (0.008, 0.004), (0.022, 0.0035)], 8, "z"), at_ @ Matrix.Translation((x, 0.041, 0)), smooth=40)
    for x, kind in ((-0.03, "red"), (0.03, "lamp")):
        add(part, kind, tube([(0, 0.009), (0.006, 0.008), (0.010, 0.0)], 12, "z", cap=False), at_ @ Matrix.Translation((x, 0.041, 0)), smooth=60)


def ring(r, wide, high):
    """A rim round a dial."""
    bm = bmesh.new()
    loops = []
    for radius, z in ((r - 0.001, 0), (r - 0.001, high * 0.7), (r + wide * 0.4, high), (r + wide, high * 0.6), (r + wide, 0)):
        loops.append([bm.verts.new((radius * math.cos(a), radius * math.sin(a), z)) for a in np.linspace(0, 2 * math.pi, 32, endpoint=False)])
    for a, b in zip(loops, loops[1:]):
        for k in range(32):
            bm.faces.new((a[k], a[(k + 1) % 32], b[(k + 1) % 32], b[k]))
    return bm


def seat():
    """The wheel's column, the levers beside him, the pedals and the floor's ribs."""
    m = STEER
    add("Cabin", "steel", pipe([m @ V((0, 0, -0.02)), m @ V((0, 0, -0.55))], 0.022, 12), smooth=60)
    add("Cabin", "dark", tube([(-0.10, 0.034), (-0.03, 0.036), (-0.022, 0.028)], 16, "z"), m, smooth=40)
    for x, top, knob in ((0.36, (0.33, 1.30, 1.10), "black"), (-0.36, (-0.33, 1.22, 1.06), "black"), (0.43, (0.42, 1.12, 1.02), "red")):
        foot = V((x, 1.42, 0.60))
        add("Cabin", "steel", pipe([foot, foot.lerp(V(top), 0.5) + V((0, 0.02, 0)), top], [0.012, 0.010, 0.008], 8), smooth=60)
        add("Cabin", knob, tube([(-0.022, 0.008), (-0.012, 0.019), (0.004, 0.022), (0.018, 0.015), (0.023, 0.0)], 12, "z", cap=False), Matrix.Translation(top), smooth=70)
    for x in (-0.14, 0.02, 0.15):
        add("Cabin", "steel", pipe([(x, 1.72, 0.60), (x, 1.66, 0.80)], 0.010, 6), smooth=60)
        add("Cabin", "rubber", box((0.075, 0.10, 0.018)), Matrix.Translation((x, 1.64, 0.82)) @ Matrix.Rotation(0.9, 4, "X"), bevel=0.005)
    for y in np.linspace(-0.9, 1.3, 12):
        add("Cabin", "steel", box((0.9, 0.012, 0.006), (0, y, 0.585)), bevel=0.002)
    add("Cabin", "leather", box((0.44, 0.42, 0.10), (0, 1.04, 0.72)), bevel=0.03, steps=2, smooth=60)
    add("Cabin", "leather", box((0.42, 0.09, 0.42), (0, 0.80, 0.98)), Matrix.Identity(4), bevel=0.03, steps=2, smooth=60)


def wheel(r=0.19):
    """The steering wheel, round its own middle: it looks along its column."""
    rim = [(r * math.cos(a), r * math.sin(a), 0) for a in np.linspace(0, 2 * math.pi, 41)]
    add("Steer", "black", pipe(rim, 0.0125, 10, cap=False), smooth=70)
    for k in range(3):
        a = math.radians(90 + 120 * k)
        far = V((math.cos(a), math.sin(a), 0))
        add("Steer", "steel", pipe([far * 0.03 + V((0, 0, -0.012)), far * r * 0.58 + V((0, 0, -0.010)), far * (r - 0.004)], [0.010, 0.008, 0.007], 8), smooth=60)
    add("Steer", "black", tube([(-0.025, 0.030), (0.0, 0.036), (0.012, 0.034), (0.020, 0.018), (0.021, 0.0)], 20, "z", cap=False), smooth=60)


def main():
    ask = argparse.ArgumentParser()
    ask.add_argument("out")
    ask.add_argument("--size", type=int, default=2048)
    ask.add_argument("--keep", default="/tmp/cabin")
    ask.add_argument("--draft", action="store_true")
    said = ask.parse_args()
    fresh()
    room = table(os.path.join(HERE, "../../../heron.rivet"))["crew's room"]
    shell(room)
    walls(room)
    board("Cabin", BOARD)
    seat()
    wheel()
    made = joined()
    obs = [made["Cabin"], made["Steer"]]
    print({ob.name: triangles(ob) for ob in obs})
    unwrap(obs)
    os.makedirs(said.keep, exist_ok=True)
    if not said.draft:
        wear(obs, dressed(pictures(bake(obs, said.size, None), said.keep, "cabin")))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(said.keep, "cabin.blend"))
    if not said.draft:
        export(obs, said.out)


if __name__ == "__main__":
    main()
