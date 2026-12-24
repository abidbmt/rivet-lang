"""Makes the models tests/art names: `python3 make.py`, with numpy, writes art/carbine.glb
and art/wave.glb; under a Python that has Blender (`pip install bpy`), art/reload.glb too.
A file's bytes are what assets.lock knows it by, so a change here needs
`rivet assets tests/art <scratch>` after it."""
import json, math, pathlib, struct, zlib

import numpy as np

ART = pathlib.Path(__file__).parent / "art"


def png(size, color):
    rows = b"".join(b"\0" + b"".join(bytes(color(x, y)) for x in range(size)) for y in range(size))

    def chunk(tag, data):
        return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag + data))

    head = struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0)
    return b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", head) + chunk(b"IDAT", zlib.compress(rows)) + chunk(b"IEND", b"")


def box(sx, sy, sz, ox=0, oy=0, oz=0):
    """A box of that size about a point: its places, normals, picture places and triangles."""
    places, normals, uvs, triangles = [], [], [], []
    for axis in range(3):
        for side in (-1, 1):
            u, v, first = (axis + 1) % 3, (axis + 2) % 3, len(places)
            for p, q in ((-1, -1), (1, -1), (1, 1), (-1, 1)):
                corner, normal = [0, 0, 0], [0, 0, 0]
                corner[axis], corner[u], corner[v] = side, p * side, q
                normal[axis] = side
                places.append([corner[0] * sx / 2 + ox, corner[1] * sy / 2 + oy, corner[2] * sz / 2 + oz])
                normals.append(normal)
                uvs.append([(p + 1) / 2, (q + 1) / 2])
            triangles += [first, first + 1, first + 2, first, first + 2, first + 3]
    return places, normals, uvs, triangles


class Glb:
    def __init__(self):
        self.bytes, self.views, self.accessors = b"", [], []
        self.g = dict(asset=dict(version="2.0", generator="probe"), scene=0, scenes=[dict(nodes=[])], nodes=[],
                      meshes=[], materials=[], textures=[], images=[], samplers=[{}])

    def view(self, data):
        self.bytes += b"\0" * (-len(self.bytes) % 4)
        self.views.append(dict(buffer=0, byteOffset=len(self.bytes), byteLength=len(data)))
        self.bytes += data
        return len(self.views) - 1

    def accessor(self, form, kind, code, rows, **more):
        flat = [x for r in rows for x in (r if isinstance(r, (list, tuple)) else [r])]
        self.accessors.append(dict(bufferView=self.view(struct.pack(f"<{len(flat)}{form}", *flat)),
                                   componentType=code, count=len(rows), type=kind, **more))
        return len(self.accessors) - 1

    def floats(self, rows, kind, reach=False):
        columns = list(zip(*rows)) if kind != "SCALAR" else [rows]
        more = dict(min=[min(c) for c in columns], max=[max(c) for c in columns]) if reach else {}
        return self.accessor("f", kind, 5126, rows, **more)

    def shorts(self, rows, kind="SCALAR"):
        return self.accessor("H", kind, 5123, rows)

    def mesh(self, name, shape, material, joints=None):
        places, normals, uvs, triangles = shape
        attributes = dict(POSITION=self.floats(places, "VEC3", True), NORMAL=self.floats(normals, "VEC3"),
                          TEXCOORD_0=self.floats(uvs, "VEC2"))
        if joints is not None:
            # Each corner moves with one joint alone.
            attributes.update(JOINTS_0=joints, WEIGHTS_0=self.floats([[1, 0, 0, 0]] * len(places), "VEC4"))
        self.g["meshes"].append(dict(name=name, primitives=[
            dict(attributes=attributes, indices=self.shorts(triangles), material=material)]))
        return len(self.g["meshes"]) - 1

    def picture(self, name, color):
        self.g["images"].append(dict(name=name, mimeType="image/png", bufferView=self.view(png(16, color))))
        self.g["textures"].append(dict(source=len(self.g["images"]) - 1, sampler=0))
        return dict(index=len(self.g["textures"]) - 1)

    def plain(self, name, color):
        self.g["materials"].append(dict(name=name, pbrMetallicRoughness=dict(baseColorFactor=color)))

    def node(self, name, parent=None, **more):
        self.g["nodes"].append(dict(name=name, **more))
        i = len(self.g["nodes"]) - 1
        siblings = self.g["scenes"][0]["nodes"] if parent is None else self.g["nodes"][parent].setdefault("children", [])
        siblings.append(i)
        return i

    def save(self, name):
        g = {k: v for k, v in self.g.items() if v != []}
        self.bytes += b"\0" * (-len(self.bytes) % 4)
        g.update(accessors=self.accessors, bufferViews=self.views, buffers=[dict(byteLength=len(self.bytes))])
        text = json.dumps(g).encode()
        text += b" " * (-len(text) % 4)
        whole = 28 + len(text) + len(self.bytes)
        (ART / name).write_bytes(struct.pack("<4sII", b"glTF", 2, whole) + struct.pack("<I4s", len(text), b"JSON") + text
                                 + struct.pack("<I4s", len(self.bytes), b"BIN\0") + self.bytes)


def carbine():
    """Parts in parts, points, a look of three pictures, and a wall shown twice."""
    g = Glb()
    color = g.picture("gun-color", lambda x, y: (x * 16, y * 16, 90))
    normal = g.picture("gun-normal", lambda x, y: (128, 128, 255))
    rough = g.picture("gun-rough", lambda x, y: (0, 120, 30))
    g.g["materials"].append(dict(name="Gun", pbrMetallicRoughness=dict(baseColorTexture=color, metallicRoughnessTexture=rough),
                                 normalTexture=normal))
    g.plain("Plain", [.8, .1, .1, 1])
    body, magazine = g.mesh("BodyMesh", box(1, 2, 6), 0), g.mesh("MagMesh", box(.5, 2, 1), 1)
    wall = g.mesh("WallMesh", box(4, 4, .5, 2, 0, 0), 1)
    quarter = [0, .7071068, 0, .7071068]

    root = g.node("Carbine")
    b = g.node("Body", root, mesh=body, translation=[0, 1, 0])
    g.node("Muzzle", b, translation=[0, .5, -3.5])
    g.node("Magazine", b, mesh=magazine, translation=[0, -2, .5])
    g.node("Grip", root, translation=[1, 0, 2], rotation=quarter)
    g.node("WallA", mesh=wall, translation=[10, 0, 0])
    g.node("WallB", mesh=wall, translation=[20, 0, 0], rotation=quarter, scale=[1, 2, 1])
    g.save("carbine.glb")


def placed(node):
    """A node's place under its parent, as a matrix."""
    x, y, z, w = node.get("rotation", [0, 0, 0, 1])
    m = np.eye(4)
    m[:3, 3] = node.get("translation", [0, 0, 0])
    m[:3, :3] = [[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                 [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                 [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]]
    return m


def wave():
    """A body on three bones, something held in its hand, and a move with a moment."""
    g = Glb()
    shape = box(1, 4, 1, 0, 2, 0)
    g.plain("Plain", [.8, .1, .1, 1])
    rig = g.node("Rig")
    root = g.node("root", rig, translation=[0, 0, 0])
    arm = g.node("arm", root, translation=[0, 1, 0], rotation=[0, 0, math.sin(.25), math.cos(.25)])
    hand = g.node("hand", arm, translation=[.5, 1, .25], rotation=[math.sin(.2), 0, 0, math.cos(.2)])
    g.node("Muzzle", hand, translation=[0, 0, 1])
    g.node("Prop", hand, mesh=g.mesh("PropMesh", box(.3, .3, .3), 0), translation=[0, .5, 0])

    bones = [placed(g.g["nodes"][root])]
    for bone in (arm, hand):
        bones.append(bones[-1] @ placed(g.g["nodes"][bone]))

    joints = g.shorts([[0 if p[1] < 2 else 1, 0, 0, 0] for p in shape[0]], "VEC4")
    body = g.mesh("BodyMesh", shape, 0, joints)
    rest = g.floats([np.linalg.inv(b).T.ravel().tolist() for b in bones], "MAT4")
    g.g["skins"] = [dict(joints=[root, arm, hand], inverseBindMatrices=rest, skeleton=root)]
    g.node("Body", rig, mesh=body, skin=0)

    times = g.floats([0, .5, 1], "SCALAR", True)
    turns = g.floats([[0, 0, math.sin(a / 2), math.cos(a / 2)] for a in (.5, 1.5, .5)], "VEC4")
    g.g["animations"] = [dict(name="Wave", channels=[dict(sampler=0, target=dict(node=arm, path="rotation"))],
                              samplers=[dict(input=times, output=turns, interpolation="LINEAR")], extras=dict(mag_out=.5))]
    g.save("wave.glb")


def reload():
    """A move as Blender writes it, its moments custom properties of the action."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.mesh.primitive_cube_add(size=1)
    body = bpy.context.object
    body.name, body.scale = "Body", (1, 3, .5)
    bpy.ops.object.empty_add(location=(0, -2, 0))
    muzzle = bpy.context.object
    muzzle.name, muzzle.parent = "Muzzle", body
    copy = bpy.data.objects.new("Copy", body.data)
    bpy.context.collection.objects.link(copy)
    copy.location = (5, 0, 0)
    body.keyframe_insert("location", frame=1)
    body.location = (0, 0, 1)
    body.keyframe_insert("location", frame=24)
    action = body.animation_data.action
    action.name, action["mag_out"], action["mag_in"] = "Reload", .33, 1.8
    bpy.ops.export_scene.gltf(filepath=str(ART / "reload.glb"), export_format="GLB", export_extras=True)


carbine()
wave()
try:
    import bpy
except ImportError:
    print("no Blender in this Python: art/reload.glb stays as it is")
else:
    reload()
