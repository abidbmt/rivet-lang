"""The depot's men and vehicles: `python3 art/make/army.py` writes art/army.glb.

Everything is seen from high above, so what counts is the outline: a helmet, shoulders, a pack and a rifle that points
where he fires. One picture holds a grey for each stuff, which the game tints with the side's color. x is ahead, y up,
in studs.
"""
import json, math, os, struct, zlib
import numpy as np

CLOTH, GEAR, DARK, SKIN, LIGHT, RUBBER = range(6)
GREYS = [1.0, 0.62, 0.2, 0.95, 1.0, 0.12]
SKINS = {SKIN: (255, 222, 196), LIGHT: (255, 255, 255)}


def turned(points, x=0, y=0, z=0):
    """Degrees, about each axis: z first, then x, then y."""
    a, b, c = (math.radians(v) for v in (x, y, z))
    rz = np.array([[math.cos(c), -math.sin(c), 0], [math.sin(c), math.cos(c), 0], [0, 0, 1]])
    rx = np.array([[1, 0, 0], [0, math.cos(a), -math.sin(a)], [0, math.sin(a), math.cos(a)]])
    ry = np.array([[math.cos(b), 0, math.sin(b)], [0, 1, 0], [-math.sin(b), 0, math.cos(b)]])
    return points @ (ry @ rx @ rz).T


class Shape:
    def __init__(self):
        self.triangles, self.stuffs = [], []

    def add(self, points, faces, stuff, at, turn):
        points = turned(np.array(points, float), **turn) + np.array(at, float)
        middle = points.mean(0)
        for face in faces:
            for i in range(1, len(face) - 1):
                a, b, c = points[face[0]], points[face[i]], points[face[i + 1]]
                # Every piece bulges, so its outside is away from its middle.
                out = np.dot(np.cross(b - a, c - a), a - middle) > 0
                self.triangles.append([a, b, c] if out else [a, c, b])
                self.stuffs.append(stuff)

    def box(self, at, size, stuff, top=(1, 1), **turn):
        """`top` is how wide the upper side is against the lower one, along x and z."""
        x, y, z = (s / 2 for s in size)
        tx, tz = x * top[0], z * top[1]
        points = [(-x, -y, -z), (x, -y, -z), (x, -y, z), (-x, -y, z), (-tx, y, -tz), (tx, y, -tz), (tx, y, tz), (-tx, y, tz)]
        faces = [(0, 1, 2, 3), (7, 6, 5, 4), (0, 4, 5, 1), (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0)]
        self.add(points, faces, stuff, at, turn)

    def rod(self, a, b, wide, stuff, sides=6, end=None):
        """A round bar from one point to another."""
        a, b = np.array(a, float), np.array(b, float)
        way = (b - a) / np.linalg.norm(b - a)
        side = np.cross(way, [0, 1, 0] if abs(way[1]) < 0.9 else [1, 0, 0])
        side /= np.linalg.norm(side)
        up = np.cross(side, way)
        end = wide if end is None else end
        ring = lambda at, r: [at + (side * math.cos(t) + up * math.sin(t)) * r / 2 for t in (2 * math.pi * k / sides for k in range(sides))]
        points = ring(a, wide) + ring(b, end)
        faces = [(k, (k + 1) % sides, sides + (k + 1) % sides, sides + k) for k in range(sides)]
        faces += [tuple(range(sides - 1, -1, -1)), tuple(range(sides, sides * 2))]
        self.add(points, faces, stuff, (0, 0, 0), {})

    def dome(self, at, size, stuff, sides=8):
        x, y, z = (s / 2 for s in size)
        points, faces = [], []
        for level, (r, h) in enumerate([(1, -0.2), (0.86, 0.45), (0.45, 0.85)]):
            points += [(x * r * math.cos(2 * math.pi * k / sides), y * h, z * r * math.sin(2 * math.pi * k / sides)) for k in range(sides)]
            if level:
                base = (level - 1) * sides
                faces += [(base + k, base + sides + k, base + sides + (k + 1) % sides, base + (k + 1) % sides) for k in range(sides)]
        points.append((0, y, 0))
        faces += [(2 * sides + k, 3 * sides, 2 * sides + (k + 1) % sides) for k in range(sides)]
        faces.append(tuple(range(sides)))
        self.add(points, faces, stuff, at, {})


def rifle(s, at, way=(1, 0, 0), long=4.4, big=False):
    at, way = np.array(at, float), np.array(way, float)
    way /= np.linalg.norm(way)
    wide = 0.52 if big else 0.36
    s.rod(at - way * long * 0.42, at + way * long * 0.12, wide * 1.5, DARK, 4)
    s.rod(at + way * long * 0.1, at + way * long * (0.75 if big else 0.6), wide, DARK, 5)


def upright(step, big=False):
    """A man who runs, one leg ahead. `step` is 1 or -1."""
    s = Shape()
    s.rod((0, 3.1, 0.55), (0.95 * step, 1.6, 0.6), 0.95, CLOTH, 5)
    s.rod((0.95 * step, 1.6, 0.6), (0.7 * step - 0.35, 0.1, 0.6), 0.75, GEAR, 5)
    s.rod((0, 3.1, -0.55), (-0.95 * step, 1.6, -0.6), 0.95, CLOTH, 5)
    s.rod((-0.95 * step, 1.6, -0.6), (-0.7 * step - 0.35, 0.1, -0.6), 0.75, GEAR, 5)
    s.box((0.25, 4.2, 0), (1.35, 2.5, 2.1), CLOTH, top=(1.1, 1.2), z=-12)
    s.box((-0.95, 4.5, 0), (0.95, 1.8, 1.7), GEAR, z=-12)
    s.box((0.8, 5.85, 0), (0.85, 0.7, 0.8), SKIN)
    s.dome((0.7, 6.1, 0), (1.75, 1.5, 1.65), GEAR)
    if big:
        s.rod((0.4, 5.0, 1.3), (1.2, 4.1, 1.35), 0.7, CLOTH, 5)
        rifle(s, (0.3, 5.5, 1.15), (1, 0.12, 0), 6.0, True)
    else:
        s.rod((0.45, 5.0, 1.25), (1.35, 4.0, 0.8), 0.68, CLOTH, 5)
        s.rod((0.45, 5.0, -1.25), (1.9, 4.2, -0.1), 0.68, CLOTH, 5)
        rifle(s, (1.4, 4.25, 0.35), (1, 0.05, -0.35))
    return s


def kneels():
    s = Shape()
    s.rod((-0.2, 1.7, 0.55), (-0.5, 0.3, 0.6), 0.95, CLOTH, 5)
    s.rod((-0.5, 0.35, 0.6), (-2.0, 0.35, 0.6), 0.75, GEAR, 5)
    s.rod((-0.2, 1.7, -0.55), (1.2, 1.7, -0.6), 0.95, CLOTH, 5)
    s.rod((1.2, 1.7, -0.6), (1.0, 0.1, -0.6), 0.75, GEAR, 5)
    s.box((0.1, 2.9, 0), (1.35, 2.5, 2.1), CLOTH, top=(1.1, 1.2), z=-10)
    s.box((-1.05, 3.1, 0), (0.95, 1.8, 1.7), GEAR, z=-10)
    s.box((0.75, 4.45, 0.1), (0.85, 0.7, 0.8), SKIN)
    s.dome((0.65, 4.7, 0.1), (1.75, 1.5, 1.65), GEAR)
    s.rod((0.3, 3.7, 1.2), (1.2, 3.3, 0.75), 0.68, CLOTH, 5)
    s.rod((0.3, 3.7, -1.2), (2.1, 3.7, -0.05), 0.68, CLOTH, 5)
    rifle(s, (1.75, 4.05, 0.35))
    return s


def lies(big=False):
    s = Shape()
    s.rod((-1.2, 0.5, 0.5), (-4.0, 0.4, 1.25), 0.95, CLOTH, 5, end=0.75)
    s.rod((-1.2, 0.5, -0.5), (-4.0, 0.4, -1.05), 0.95, CLOTH, 5, end=0.75)
    s.box((0, 0.75, 0), (2.7, 1.2, 2.1), CLOTH, top=(0.9, 0.85), z=6)
    s.box((-0.1, 1.5, 0), (1.7, 0.8, 1.5), GEAR, z=6)
    s.box((1.9, 1.25, 0.15), (0.8, 0.8, 0.8), SKIN)
    s.dome((1.75, 1.45, 0.15), (1.7, 1.45, 1.65), GEAR)
    s.rod((1.0, 0.9, 1.1), (2.2, 0.5, 0.9), 0.68, CLOTH, 5)
    s.rod((1.0, 0.9, -1.1), (2.9, 0.8, -0.2), 0.68, CLOTH, 5)
    if big:
        rifle(s, (3.0, 1.1, 0.35), (1, 0, 0), 6.0, True)
        s.rod((5.4, 1.1, 0.35), (5.6, 0, 1.1), 0.22, DARK, 4)
        s.rod((5.4, 1.1, 0.35), (5.6, 0, -0.4), 0.22, DARK, 4)
        s.box((2.7, 0.55, 1.6), (1.1, 0.9, 0.8), GEAR)
    else:
        rifle(s, (2.7, 1.0, 0.35))
    return s


def fallen():
    s = Shape()
    s.rod((-1.0, 0.45, 0.5), (-2.7, 0.4, 1.9), 0.95, CLOTH, 5, end=0.75)
    s.rod((-1.0, 0.45, -0.5), (-3.6, 0.35, -0.9), 0.95, CLOTH, 5, end=0.75)
    s.box((0.1, 0.55, 0), (2.7, 1.0, 2.1), CLOTH, y=8)
    s.box((1.9, 0.5, -0.35), (0.9, 0.8, 0.8), SKIN)
    s.rod((0.9, 0.45, 1.0), (1.6, 0.3, 2.8), 0.68, CLOTH, 5)
    s.rod((0.9, 0.45, -1.0), (-0.4, 0.3, -2.3), 0.68, CLOTH, 5)
    s.dome((3.2, 0.3, 0.7), (1.6, 1.2, 1.6), GEAR)
    rifle(s, (0.6, 0.25, 3.3), (0.8, 0, 0.6), 4.0)
    return s


def wheels(s, xs, z, high, wide):
    for x in xs:
        for side in (-1, 1):
            s.rod((x, high / 2, side * (z - wide / 2)), (x, high / 2, side * (z + wide / 2)), high, RUBBER, 10)
            s.rod((x, high / 2, side * z), (x, high / 2, side * (z + wide / 2 + 0.12)), high * 0.45, GEAR, 8)


def car():
    s = Shape()
    wheels(s, (-4.1, 0, 4.1), 3.3, 3.0, 1.3)
    s.box((0, 2.6, 0), (13.0, 2.0, 5.6), CLOTH, top=(1.0, 1.15))
    s.box((-0.4, 4.4, 0), (11.6, 1.7, 6.4), CLOTH, top=(0.72, 0.68))
    s.box((5.9, 3.5, 0), (1.4, 0.9, 5.0), GEAR)
    s.box((-4.6, 5.0, 0), (2.4, 0.6, 3.2), GEAR)
    s.box((2.9, 4.95, 0), (1.0, 0.5, 2.4), DARK, z=-32)
    s.box((-1.6, 4.1, 3.05), (3.4, 1.0, 0.7), GEAR)
    s.box((-1.6, 4.1, -3.05), (3.4, 1.0, 0.7), GEAR)
    return s


def turret():
    """The car's: it turns about x = 0."""
    s = Shape()
    s.box((-0.3, 0.75, 0), (4.4, 1.5, 3.6), CLOTH, top=(0.7, 0.72))
    s.dome((-1.0, 1.5, 0.6), (1.5, 1.0, 1.5), GEAR)
    s.rod((1.4, 0.8, 0), (3.2, 0.85, 0), 0.95, GEAR, 6)
    s.rod((3.0, 0.85, 0), (8.6, 0.95, 0), 0.55, DARK, 6)
    return s


def field_gun():
    s = Shape()
    wheels(s, (0.2,), 3.0, 3.8, 0.9)
    s.box((0.2, 1.9, 0), (1.0, 0.8, 5.4), GEAR)
    s.rod((0, 1.6, 0.6), (-7.2, 0.3, 2.6), 0.7, CLOTH, 5)
    s.rod((0, 1.6, -0.6), (-7.2, 0.3, -2.6), 0.7, CLOTH, 5)
    s.box((1.3, 3.1, 1.75), (0.35, 3.0, 2.1), CLOTH, z=-10)
    s.box((1.3, 3.1, -1.75), (0.35, 3.0, 2.1), CLOTH, z=-10)
    s.box((-3.6, 0.6, 3.6), (2.4, 1.2, 1.4), GEAR)
    s.box((-5.0, 0.6, -3.9), (1.8, 1.2, 1.4), GEAR)
    return s


def field_barrel():
    s = Shape()
    s.rod((-2.8, 0, 0), (1.6, 0, 0), 1.5, CLOTH, 8)
    s.rod((1.4, 0, 0), (9.0, 0, 0), 0.95, GEAR, 8, end=0.75)
    s.rod((9.0, 0, 0), (10.2, 0, 0), 1.25, DARK, 8)
    return s


SHAPES = dict(
    Step=upright(1), Stride=upright(-1), Kneels=kneels(), Lies=lies(), Fallen=fallen(),
    GunnerStep=upright(1, True), GunnerStride=upright(-1, True), GunnerLies=lies(True),
    Car=car(), Turret=turret(), FieldGun=field_gun(), FieldBarrel=field_barrel(),
)


def picture():
    """A field of its color for each stuff, side by side."""
    size, rows = 8, []
    for _ in range(size):
        row = b"\0"
        for stuff, grey in enumerate(GREYS):
            row += bytes(SKINS.get(stuff, (round(grey * 255),) * 3)) * size
        rows.append(row)
    part = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
    head = struct.pack(">IIBBBBB", size * len(GREYS), size, 8, 2, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + part(b"IHDR", head) + part(b"IDAT", zlib.compress(b"".join(rows), 9)) + part(b"IEND", b"")


def main():
    data, views, accessors, meshes, nodes = b"", [], [], [], []

    def put(array, target, kind, code):
        nonlocal data
        raw = array.tobytes()
        views.append(dict(buffer=0, byteOffset=len(data), byteLength=len(raw), target=target))
        accessors.append(dict(bufferView=len(views) - 1, componentType=code, count=len(array), type=kind))
        if kind == "VEC3":
            accessors[-1].update(min=array.min(0).tolist(), max=array.max(0).tolist())
        data += raw + b"\0" * (-len(raw) % 4)
        return len(accessors) - 1

    for k, (name, shape) in enumerate(SHAPES.items()):
        points = np.array(shape.triangles)
        normals = np.cross(points[:, 1] - points[:, 0], points[:, 2] - points[:, 0])
        keep = np.linalg.norm(normals, axis=1) > 1e-6
        points, normals = points[keep], normals[keep]
        normals /= np.linalg.norm(normals, axis=1)[:, None]
        stuffs = np.array(shape.stuffs)[keep]
        # Roblox turns a file half way round.
        half = np.array([-1, 1, -1])
        at = (points * half).reshape(-1, 3).astype("<f4")
        facing = np.repeat(normals * half, 3, 0).astype("<f4")
        uv = np.repeat(np.stack([(stuffs + 0.5) / len(GREYS), np.full(len(stuffs), 0.5)], 1), 3, 0).astype("<f4")
        order = np.arange(len(at)).astype("<u2")
        prim = dict(attributes=dict(POSITION=put(at, 34962, "VEC3", 5126), NORMAL=put(facing, 34962, "VEC3", 5126),
                                    TEXCOORD_0=put(uv, 34962, "VEC2", 5126)), indices=put(order, 34963, "SCALAR", 5123), material=0)
        meshes.append(dict(name=name, primitives=[prim]))
        # Side by side, so that the file can be looked at.
        nodes.append(dict(name=name, mesh=k, translation=[0, 0, k * 12]))
        print(f"{name}: {len(points)} triangles, {np.round(points.reshape(-1, 3).max(0) - points.reshape(-1, 3).min(0), 1)}, "
              f"middle {np.round((points.reshape(-1, 3).max(0) + points.reshape(-1, 3).min(0)) / 2, 2).tolist()}")
    image = picture()
    views.append(dict(buffer=0, byteOffset=len(data), byteLength=len(image)))
    data += image + b"\0" * (-len(image) % 4)
    # A tint that isn't white makes Rivet give each part a picture whose color the game can set.
    material = dict(name="Stuff", pbrMetallicRoughness=dict(baseColorTexture=dict(index=0), baseColorFactor=[0.5, 0.5, 0.5, 1],
                                                             metallicFactor=0, roughnessFactor=0.9))
    head = dict(asset=dict(version="2.0", generator="depot/art/make/army.py"), scene=0, scenes=[dict(nodes=list(range(len(nodes))))],
                nodes=nodes, meshes=meshes, materials=[material], textures=[dict(source=0)],
                images=[dict(bufferView=len(views) - 1, mimeType="image/png")], accessors=accessors, bufferViews=views,
                buffers=[dict(byteLength=len(data))])
    text = json.dumps(head, separators=(",", ":")).encode()
    text += b" " * (-len(text) % 4)
    out = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "army.glb")
    with open(out, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(text) + len(data)))
        f.write(struct.pack("<I4s", len(text), b"JSON") + text + struct.pack("<I4s", len(data), b"BIN\0") + data)


main()
