"""Shapes, looks and pictures for the road's vehicles, for Blender's Python (bpy).

Metres. Blender's x is right, y ahead, z up. Each shape goes to one part of the model and has a kind of surface; `bake`
paints every kind into one set of pictures, and `export` writes the model in studs.
"""
import math, os, random, re
import bpy, bmesh, numpy as np
from mathutils import Matrix, Vector

STUD = 1 / 0.28
V = Vector

# A kind of surface: its color (as light, not as a screen's number), how rough, whether metal, how much its edges wear
# and how much dust lies on it. `paint` is grey here: the game gives it the color of its side.
KINDS = {
    "paint": ((0.5, 0.5, 0.5), 0.62, 0, 1, 1),
    "rubber": ((0.022, 0.021, 0.02), 0.9, 0, 0, 1.5),
    "steel": ((0.10, 0.095, 0.09), 0.48, 1, 0.6, 0.6),
    "rust": ((0.10, 0.042, 0.02), 0.9, 0, 0, 0.6),
    "wood": ((0.17, 0.115, 0.065), 0.75, 0, 0.4, 0.8),
    "canvas": ((0.16, 0.135, 0.075), 0.95, 0, 0, 0.8),
    "leather": ((0.07, 0.035, 0.018), 0.7, 0, 0.5, 0.5),
    "glass": ((0.02, 0.03, 0.03), 0.08, 0, 0, 0.15),
    "lamp": ((0.55, 0.55, 0.5), 0.12, 0, 0, 0.2),
    "white": ((0.6, 0.58, 0.52), 0.7, 0, 0.5, 0.7),
    "red": ((0.25, 0.012, 0.008), 0.35, 0, 0, 0.3),
    "black": ((0.012, 0.012, 0.012), 0.8, 0, 0, 0.1),
    "brass": ((0.42, 0.27, 0.085), 0.35, 1, 0.5, 0.3),
    "dark": ((0.055, 0.065, 0.055), 0.55, 0, 0.8, 0.2),
    "inside": ((0.42, 0.42, 0.36), 0.6, 0, 0.6, 0.15),
}
pieces = {}


def fresh():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    pieces.clear()
    for name in KINDS:
        bpy.data.materials.new(name).use_nodes = True


# --- Shapes -----------------------------------------------------------------------------------------------------------


def add(part, kind, bm, at=None, smooth=30, bevel=0, steps=1):
    """Keeps a shape for `part`. `at` moves it, `bevel` breaks its edges, `smooth` is the angle that still looks round."""
    bmesh.ops.remove_doubles(bm, verts=bm.verts, dist=1e-5)
    if at is not None:
        bm.transform(at)
        if at.to_3x3().determinant() < 0:
            bmesh.ops.reverse_faces(bm, faces=bm.faces)
    mesh = bpy.data.meshes.new(part)
    bm.to_mesh(mesh)
    bm.free()
    ob = bpy.data.objects.new(part, mesh)
    bpy.context.scene.collection.objects.link(ob)
    if bevel:
        only(ob)
        mod = ob.modifiers.new("b", "BEVEL")
        mod.width, mod.segments, mod.limit_method, mod.angle_limit = bevel, steps, "ANGLE", math.radians(25)
        bpy.ops.object.modifier_apply(modifier="b")
    only(ob)
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(smooth))
    mesh = ob.data
    mesh.materials.clear()
    mesh.materials.append(bpy.data.materials[kind])
    pieces.setdefault(part, []).append(ob)
    return ob


def only(ob):
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    bpy.context.view_layer.objects.active = ob


def box(size, at=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Translation(at) @ Matrix.Diagonal((*size, 1)))
    return bm


def tube(rings, n=16, axis="x", cap=True):
    """Rings of (along, radius) around an axis."""
    bm = bmesh.new()
    loops = []
    for along, r in rings:
        loop = []
        for k in range(n):
            a = 2 * math.pi * (k + 0.5) / n
            c, s = r * math.cos(a), r * math.sin(a)
            loop.append(bm.verts.new({"x": (along, c, s), "y": (s, along, c), "z": (c, s, along)}[axis]))
        loops.append(loop)
    for a, b in zip(loops, loops[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if cap:
        bm.faces.new(loops[0][::-1])
        bm.faces.new(loops[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def pipe(points, r, n=8, cap=True):
    """A round bar along points."""
    bm = bmesh.new()
    points = [V(p) for p in points]
    loops, side = [], None
    for i, p in enumerate(points):
        way = ((points[min(i + 1, len(points) - 1)] - points[max(i - 1, 0)])).normalized()
        side = (side - way * side.dot(way)).normalized() if side else way.orthogonal().normalized()
        up = way.cross(side)
        width = r[i] if isinstance(r, (list, tuple)) else r
        loops.append([bm.verts.new(p + (side * math.cos(a) + up * math.sin(a)) * width) for a in np.linspace(0, 2 * math.pi, n, endpoint=False)])
    for a, b in zip(loops, loops[1:]):
        for k in range(n):
            bm.faces.new((a[k], a[(k + 1) % n], b[(k + 1) % n], b[k]))
    if cap:
        bm.faces.new(loops[0][::-1])
        bm.faces.new(loops[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def sheet(rows, thick):
    """A bent plate: rows of points, made `thick` against its own normal."""
    bm = bmesh.new()
    grid = [[bm.verts.new(p) for p in row] for row in rows]
    for a, b in zip(grid, grid[1:]):
        for k in range(len(a) - 1):
            bm.faces.new((a[k], a[k + 1], b[k + 1], b[k]))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bmesh.ops.solidify(bm, geom=bm.faces[:], thickness=thick)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def hull_of(points):
    bm = bmesh.new()
    for p in points:
        bm.verts.new(p)
    made = bmesh.ops.convex_hull(bm, input=bm.verts)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    bmesh.ops.dissolve_limit(bm, angle_limit=0.003, verts=bm.verts, edges=bm.edges)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def text(words, high):
    """Letters lying in x and y, their middle at 0."""
    curve = bpy.data.curves.new("t", "FONT")
    curve.body, curve.size, curve.align_x, curve.align_y, curve.resolution_u = words, high * 1.4, "CENTER", "CENTER", 1
    ob = bpy.data.objects.new("t", curve)
    mesh = bpy.data.meshes.new_from_object(ob)
    bm = bmesh.new()
    bm.from_mesh(mesh)
    bpy.data.objects.remove(ob)
    return bm


def frame(at, out, up=(0, 0, 1)):
    """A place on a plate: z looks out of it, y goes up along it."""
    z = V(out).normalized()
    x = V(up).cross(z).normalized()
    return Matrix.Translation(at) @ Matrix((x, z.cross(x), z)).transposed().to_4x4()


def bolts(part, places, out, r=0.012, high=0.008, kind="paint"):
    for p in places:
        bm = tube([(0, r), (high, r * 0.8)], n=6, axis="z")
        add(part, kind, bm, frame(p, out, (0, 0, 1) if abs(V(out).normalized().z) < 0.9 else (0, 1, 0)), smooth=20)


def cut(ob, bm, joined=False):
    """Takes a shape out of a piece, or joins it on."""
    mesh = bpy.data.meshes.new("cut")
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    tool = bpy.data.objects.new("cut", mesh)
    bpy.context.scene.collection.objects.link(tool)
    mod = ob.modifiers.new("c", "BOOLEAN")
    mod.operation, mod.solver, mod.object = "UNION" if joined else "DIFFERENCE", "EXACT", tool
    only(ob)
    bpy.ops.object.modifier_apply(modifier="c")
    bpy.data.objects.remove(tool)
    return ob


# --- Things a vehicle carries ---------------------------------------------------------------------------------------------


def finish(ob, bevel, steps):
    only(ob)
    mod = ob.modifiers.new("b", "BEVEL")
    mod.width, mod.segments, mod.limit_method, mod.angle_limit = bevel, steps, "ANGLE", math.radians(12)
    bpy.ops.object.modifier_apply(modifier="b")
    bpy.ops.object.shade_smooth_by_angle(angle=math.radians(50))
    # The plates stay flat to the light, and only their broken edges are round.
    mod = ob.modifiers.new("n", "WEIGHTED_NORMAL")
    mod.weight, mod.keep_sharp = 100, True
    bpy.ops.object.modifier_apply(modifier="n")


def smooth(points, n):
    """The same way with `n` steps between its points, without corners."""
    p = [points[0], *points, points[-1]]
    made = []
    for a, b, c, d in zip(p, p[1:], p[2:], p[3:]):
        for t in np.arange(n) / n:
            made.append(tuple(0.5 * (2 * q + (r - o) * t + (2 * o - 5 * q + 4 * r - s) * t**2 + (3 * q - o - 3 * r + s) * t**3) for o, q, r, s in zip(a, b, c, d)))
    return made + [points[-1]]


def crate(part, size, at, kind="paint", lid=True, turn=None, strap=False):
    """A stowage box: pressed sheet with a lid, its hinges and a catch."""
    w, d, h = size
    m = Matrix.Translation(at) @ (turn or Matrix.Identity(4))
    add(part, kind, box((w, d, h)), m, bevel=0.012, steps=2)
    if lid:
        add(part, kind, box((w + 0.016, d + 0.016, 0.035), (0, 0, h / 2 - 0.004)), m, bevel=0.006)
        for x in (-w * 0.3, w * 0.3):
            for s in (-1, 1):
                add(part, "steel", box((0.045, 0.012, 0.06), (x, s * (d / 2 + 0.008), h / 2 - 0.035)), m, bevel=0.003)
    if strap:
        for x in (-w * 0.28, w * 0.28):
            add(part, "leather", box((0.03, d + 0.012, h + 0.012), (x, 0, 0.002)), m, bevel=0.003)


def jerrycan(part, at, turn=Matrix.Identity(4)):
    m = Matrix.Translation(at) @ turn
    add(part, "paint", box((0.165, 0.345, 0.43)), m, bevel=0.03, steps=2)
    for s in (-1, 1):
        for a in (-1, 1):
            add(part, "paint", box((0.008, 0.40, 0.022), (s * 0.082, 0, 0)), m @ Matrix.Rotation(a * 0.85, 4, "X"), bevel=0.003)
    for x in (-0.045, 0, 0.045):
        add(part, "paint", pipe([(x, 0.10, 0.20), (x, 0.09, 0.255), (x, -0.07, 0.255), (x, -0.085, 0.20)], 0.009, 6), m)
    add(part, "paint", tube([(0, 0.028), (0.045, 0.028), (0.05, 0.02)], 10, "z"), m @ Matrix.Translation((0, 0.135, 0.205)))


def spade(part, at, turn, long=0.95):
    m = Matrix.Translation(at) @ turn
    add(part, "wood", pipe([(0, -long / 2, 0), (0, long / 2 - 0.26, 0)], 0.016, 8), m)
    add(part, "wood", pipe([(-0.055, -long / 2, 0), (0.055, -long / 2, 0)], 0.015, 8), m)
    blade = [[(x * w, y, 0.018 * abs(x) ** 2 - 0.006) for x in (-1, -0.4, 0.4, 1)] for y, w in ((long / 2 - 0.29, 0.07), (long / 2 - 0.27, 0.10), (long / 2 - 0.06, 0.095), (long / 2, 0.03))]
    add(part, "steel", sheet(blade, 0.005), m, smooth=50)


def rolled(part, a, b, r, straps, kind="canvas"):
    """A rolled sheet with straps round it: never quite round."""
    a, b = V(a), V(b)
    n, along = 14, []
    luck = random.Random(4)
    bm = bmesh.new()
    way = (b - a).normalized()
    side, up = way.orthogonal().normalized(), None
    up = way.cross(side)
    loops = []
    for i in range(n):
        t = i / (n - 1)
        pinch = min([abs(t - s) for s in straps] + [1])
        size = r * (0.86 if pinch < 0.05 else 1) * (0.93 if i in (0, n - 1) else 1)
        loops.append([bm.verts.new(a.lerp(b, t) + (side * math.cos(q) + up * math.sin(q)) * size * luck.uniform(0.94, 1.05)) for q in np.linspace(0, 2 * math.pi, 12, endpoint=False)])
    for p, q in zip(loops, loops[1:]):
        for k in range(12):
            bm.faces.new((p[k], p[(k + 1) % 12], q[(k + 1) % 12], q[k]))
    bm.faces.new(loops[0][::-1]), bm.faces.new(loops[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    add(part, kind, bm, smooth=70)
    for s in straps:
        p = a.lerp(b, s)
        add(part, "leather", pipe([p - way * 0.016, p + way * 0.016], r * 0.95, 12), smooth=70)


def louvres(part, plate, right, up, wide, high, n):
    """Slits that let the engine breathe: a raised frame with slats in it."""
    at = frame(plate.on(right, up), plate.normal, (0, 1, 0) if abs(plate.normal.z) > 0.8 else (0, 0, 1))
    for x, y, w, h in ((0, high / 2, wide + 0.05, 0.025), (0, -high / 2, wide + 0.05, 0.025), (wide / 2 + 0.0125, 0, 0.025, high), (-wide / 2 - 0.0125, 0, 0.025, high)):
        add(part, "paint", box((w, h, 0.022), (x, y, 0.008)), at, bevel=0.004)
    add(part, "black", box((wide, high, 0.004), (0, 0, 0.002)), at)
    for i in range(n):
        y = high * ((i + 0.5) / n - 0.5)
        add(part, "paint", box((wide, high / n * 1.05, 0.006)), at @ Matrix.Translation((0, y, 0.011)) @ Matrix.Rotation(-0.5, 4, "X"))


def door(part, plate, right, up, wide, high, hinge="top", thick=0.014, handle=True):
    """A lid on a plate, with its hinges."""
    at = frame(plate.on(right, up), plate.normal, (0, 1, 0) if abs(plate.normal.z) > 0.9 else (0, 0, 1))
    add(part, "paint", box((wide, high, thick), (0, 0, thick / 2)), at, bevel=0.005)
    s = 1 if hinge in ("top", "right") else -1
    for k in (-0.3, 0.3):
        if hinge in ("top", "bottom"):
            c, a, b = (k * wide, s * high / 2, thick), (k * wide - 0.045, s * (high / 2 + 0.004), thick), (k * wide + 0.045, s * (high / 2 + 0.004), thick)
            leaf = box((0.05, 0.09, 0.006), (k * wide, s * (high / 2 - 0.04), thick + 0.003))
        else:
            a, b = (s * (wide / 2 + 0.004), k * high - 0.045, thick), (s * (wide / 2 + 0.004), k * high + 0.045, thick)
            leaf = box((0.09, 0.05, 0.006), (s * (wide / 2 - 0.04), k * high, thick + 0.003))
        add(part, "paint", pipe([a, b], 0.012, 8), at)
        add(part, "paint", leaf, at)
    if handle:
        p = (0, -s * (high / 2 - 0.05)) if hinge in ("top", "bottom") else (-s * (wide / 2 - 0.05), 0)
        grip(part, at @ Matrix.Translation((p[0], p[1], thick)), 0.10, turned=hinge not in ("top", "bottom"))
    return at


def grip(part, at, wide, out=0.035, turned=False):
    if turned:
        at = at @ Matrix.Rotation(math.pi / 2, 4, "Z")
    w = wide / 2
    add(part, "paint", pipe([(-w, 0, -0.004), (-w, 0, out * 0.7), (-w * 0.75, 0, out), (w * 0.75, 0, out), (w, 0, out * 0.7), (w, 0, -0.004)], 0.007, 6), at, smooth=60)


def words(part, text_, plate, right, up, high, kind="white"):
    add(part, kind, text(text_, high), frame(plate.on(right, up) + plate.normal * 0.004, plate.normal, (0, 0, 1)))


def bent(part, path, side, inner, outer, middle):
    """A mudguard: a sheet along `path`, of places ahead and up, from the hull out to a lip that hangs over the wheel."""
    rows = []
    for k, (y, z) in enumerate(path):
        y2, z2 = path[max(k - 1, 0)]
        y3, z3 = path[min(k + 1, len(path) - 1)]
        out = V((0, z2 - z3, y3 - y2)).normalized()
        out = out if out.dot(V((0, y - middle[0], z - middle[1]))) > 0 else -out
        rows.append([(side * x, y - out.y * drop, z - out.z * drop) for x, drop in ((inner, 0), (outer - 0.10, 0), (outer - 0.035, 0.008), (outer, 0.04), (outer + 0.004, 0.10))])
    add(part, "paint", sheet(rows, 0.012), smooth=40)
    return rows


# --- The armour's table -------------------------------------------------------------------------------------------------


class Plate:
    def __init__(self, name, faces, leans, out, high):
        a, b = math.radians(faces), math.radians(leans)
        self.name = name
        self.normal = V((math.sin(a) * math.cos(b), math.cos(a) * math.cos(b), math.sin(b)))
        self.at = V((math.sin(a) * out, math.cos(a) * out, high))

    def off(self, p):
        return self.normal.dot(V(p) - self.at)

    def height(self, x, y):
        """How high the plate is over a place."""
        n = self.normal
        return self.at.z - (n.x * (x - self.at.x) + n.y * (y - self.at.y)) / n.z

    def on(self, right, up):
        """A place on it, from the point its table names."""
        x = V((0, 0, 1)).cross(self.normal).normalized() if abs(self.normal.z) < 0.99 else V((1, 0, 0))
        return self.at + x * right + self.normal.cross(x) * up


def table(path):
    """The bodies of a vehicle's table: their plates by name."""
    code = open(path).read()
    code = code[code.index("bodies: ["):code.index("\n    parts: [")]
    bodies = {}
    for part in code.split("        Body(")[1:]:
        name = re.search(r'name: "([^"]+)"', part).group(1)
        plates = {}
        for line in re.findall(r"Plate\((.*)\),?\n", part):
            number = lambda key: float((re.search(rf"\b{key}: (-?[\d.]+)", line) or [0, 0])[1])
            called = re.search(r'name: "([^"]+)"', line).group(1)
            plates[called] = Plate(called, number("faces"), number("leans"), number("out"), number("high"))
        bodies[name] = plates
    return bodies


def corners(plates):
    plates = list(plates.values())
    found = []
    for i, a in enumerate(plates):
        for j in range(i + 1, len(plates)):
            for c in plates[j + 1:]:
                b = plates[j]
                size = a.normal.dot(b.normal.cross(c.normal))
                if abs(size) < 1e-6:
                    continue
                p = (b.normal.cross(c.normal) * a.normal.dot(a.at) + c.normal.cross(a.normal) * b.normal.dot(b.at) + a.normal.cross(b.normal) * c.normal.dot(c.at)) / size
                if all(q.off(p) < 1e-4 for q in plates) and not any((p - f).length < 1e-4 for f in found):
                    found.append(p)
    return found


def welds(part, ob, r=0.009, least=20, skip=None):
    """A bead along each edge where two plates meet."""
    bm = bmesh.new()
    bm.from_mesh(ob.data)
    for e in bm.edges:
        if len(e.link_faces) == 2 and math.degrees(e.calc_face_angle(0)) > least and e.calc_length() > 0.12:
            a, b = (v.co.copy() for v in e.verts)
            if skip and skip(a, b):
                continue
            out = (e.link_faces[0].normal + e.link_faces[1].normal).normalized()
            add(part, "paint", pipe([a - out * r * 0.45, b - out * r * 0.45], r, n=6), smooth=60)["weld"] = True
    bm.free()


# --- Pictures -------------------------------------------------------------------------------------------------------------


def look(kind, mud):
    """The surface of a kind: its color, worn at the edges, with dust from above and mud from below."""
    color, rough, metal, wear, dusty = KINDS[kind]
    m = bpy.data.materials[kind]
    m.use_nodes = True
    t = m.node_tree
    t.nodes.clear()
    N, L = t.nodes, t.links

    def node(what, **values):
        n = N.new(what)
        for key, value in values.items():
            if isinstance(value, bpy.types.NodeSocket):
                L.new(value, n.inputs[key])
            elif key in n.inputs:
                n.inputs[key].default_value = value
            else:
                setattr(n, key, value)
        return n

    def sums(what, a, b, clamp=False):
        n = N.new("ShaderNodeMath")
        n.operation, n.use_clamp = what, clamp
        for i, v in enumerate((a, b)):
            L.new(v, n.inputs[i]) if isinstance(v, bpy.types.NodeSocket) else setattr(n.inputs[i], "default_value", v)
        return n.outputs[0]

    def between(v, low, high):
        n = node("ShaderNodeMapRange", clamp=True)
        L.new(v, n.inputs[0])
        n.inputs[1].default_value, n.inputs[2].default_value = low, high
        return n.outputs[0]

    def noise(scale, detail=4, rough=0.6, stretch=None):
        at = node("ShaderNodeTexCoord").outputs["Object"]
        if stretch:
            s = N.new("ShaderNodeMapping")
            s.inputs["Scale"].default_value = stretch
            L.new(at, s.inputs[0])
            at = s.outputs[0]
        n = N.new("ShaderNodeTexNoise")
        n.inputs["Scale"].default_value, n.inputs["Detail"].default_value, n.inputs["Roughness"].default_value = scale, detail, rough
        L.new(at, n.inputs["Vector"])
        return n.outputs[0]

    def over(low, high, share):
        n = N.new("ShaderNodeMix")
        n.data_type = "RGBA"
        L.new(share, n.inputs[0]) if isinstance(share, bpy.types.NodeSocket) else setattr(n.inputs[0], "default_value", share)
        for i, v in ((6, low), (7, high)):
            L.new(v, n.inputs[i]) if isinstance(v, bpy.types.NodeSocket) else setattr(n.inputs[i], "default_value", (*v, 1))
        return n.outputs[2]

    geometry = node("ShaderNodeNewGeometry")
    place, facing = node("ShaderNodeSeparateXYZ"), node("ShaderNodeSeparateXYZ")
    L.new(geometry.outputs["Position"], place.inputs[0])
    L.new(geometry.outputs["Normal"], facing.inputs[0])

    # Where edges stick out, and where dirt gathers.
    inner = N.new("ShaderNodeAmbientOcclusion")
    inner.inputs["Distance"].default_value, inner.samples = 0.07, 5
    hidden = between(inner.outputs["AO"], 0.95, 0.45)
    bent = N.new("ShaderNodeBevel")
    bent.inputs["Radius"].default_value, bent.samples = 0.008, 4
    turned = N.new("ShaderNodeVectorMath")
    turned.operation = "DOT_PRODUCT"
    L.new(bent.outputs[0], turned.inputs[0])
    L.new(geometry.outputs["Normal"], turned.inputs[1])
    edge = between(turned.outputs["Value"], 0.996, 0.94)
    edge = sums("MULTIPLY", edge, between(inner.outputs["AO"], 0.7, 0.95))
    worn = sums("MULTIPLY", edge, between(noise(9, 6, 0.7), 0.42, 0.54))
    chips = between(noise(26, 5, 0.75), 0.70, 0.715)
    worn = sums("MULTIPLY", sums("ADD", worn, sums("MULTIPLY", chips, 0.7), True), min(wear, 1))

    # Old paint: patches, and streaks that rain drew down the sides.
    base = over(color, tuple(c * 0.68 for c in color), sums("MULTIPLY", between(noise(1.7, 5), 0.42, 0.68), 0.8))
    base = over(base, tuple(min(c * 1.25, 1) for c in color), sums("MULTIPLY", between(noise(5, 6), 0.5, 0.75), 0.6))
    if kind in ("paint", "white"):
        steep = between(facing.outputs[2], 0.75, 0.3)
        streak = sums("MULTIPLY", between(noise(9, 3, 0.6, (1, 1, 0.05)), 0.54, 0.72), steep)
        base = over(base, tuple(c * 0.42 for c in color), sums("MULTIPLY", streak, 0.75))
    if wear:
        bare = (0.055, 0.035, 0.024) if kind in ("paint", "white") else tuple(min(c * 2.6, 1) for c in color)
        base = over(base, bare, sums("MULTIPLY", worn, 0.85))
    base = over(base, (0.025, 0.021, 0.016), sums("MULTIPLY", hidden, 0.6 if kind != "rubber" else 0.2))

    # Dust on what looks up and in corners, mud from the ground up.
    up = between(facing.outputs[2], 0.2, 1)
    dust = sums("MULTIPLY", sums("ADD", sums("MULTIPLY", up, 0.5), sums("MULTIPLY", hidden, 0.3)), between(noise(3.2, 6), 0.3, 0.7))
    dust = sums("MULTIPLY", sums("ADD", dust, 0.07), dusty, True)
    ragged = sums("ADD", place.outputs[2], sums("MULTIPLY", sums("SUBTRACT", noise(4.5, 7, 0.68), 0.5), 1.3))
    low = between(ragged, *mud[::-1]) if mud else 0.0
    spots = sums("MULTIPLY", between(noise(38, 3, 0.6), 0.63, 0.67), between(place.outputs[2], mud[1] + 0.55, mud[0])) if mud else 0.0
    dirt = sums("MULTIPLY", sums("ADD", low, sums("MULTIPLY", spots, 0.9), True), 0.88 if kind not in ("glass", "lamp") else 0.35)
    soil = over((0.145, 0.105, 0.065), (0.085, 0.058, 0.034), between(noise(7, 5), 0.35, 0.65))
    base = over(over(base, (0.21, 0.165, 0.11), dust), soil, dirt)

    # The small unevenness: rolled steel, cloth, mud.
    grain = {"canvas": (55, 0.004), "rubber": (90, 0.001), "wood": (40, 0.002), "leather": (70, 0.002)}.get(kind, (34, 0.0011))
    uneven = sums("MULTIPLY", noise(grain[0], 5, 0.65), grain[1])
    uneven = sums("ADD", uneven, sums("MULTIPLY", sums("MULTIPLY", dirt, noise(48, 5, 0.7)), 0.008))
    uneven = sums("SUBTRACT", uneven, sums("MULTIPLY", worn, 0.0012))
    bump = N.new("ShaderNodeBump")
    bump.inputs["Strength"].default_value, bump.inputs["Distance"].default_value = 1, 1
    L.new(uneven, bump.inputs["Height"])
    L.new(bent.outputs[0], bump.inputs["Normal"])

    dull = sums("ADD", rough, sums("MULTIPLY", sums("SUBTRACT", noise(6, 5), 0.5), 0.25))
    dull = over((rough,) * 3, (0.5,) * 3, 0) if kind in ("glass", "lamp") else dull
    dull = over(over(dull, (0.42,) * 3, sums("MULTIPLY", worn, 0.8)), (0.95,) * 3, sums("MAXIMUM", dust, dirt))
    metal = sums("MULTIPLY", metal, sums("SUBTRACT", 1.0, sums("MAXIMUM", dirt, dust), True))

    # Paint is what the dirt, the wear and the shade leave of it: the game's own color shows through there.
    out, shader, glow = N.new("ShaderNodeOutputMaterial"), N.new("ShaderNodeBsdfPrincipled"), N.new("ShaderNodeEmission")
    L.new(base, shader.inputs["Base Color"])
    L.new(dull, shader.inputs["Roughness"])
    L.new(metal, shader.inputs["Metallic"])
    L.new(bump.outputs[0], shader.inputs["Normal"])
    L.new(shader.outputs[0], out.inputs["Surface"])
    for name, value in (("color", base), ("rough", dull), ("metal", metal)):
        hold = node("NodeReroute")
        L.new(value, hold.inputs[0])
        hold.label = name
    return m


def joined(parts=None):
    """One object for each part, its pieces' surfaces as they are."""
    made = {}
    for part, obs in pieces.items():
        bpy.ops.object.select_all(action="DESELECT")
        for ob in obs:
            ob.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        bpy.ops.object.join()
        obs[0].name = obs[0].data.name = part
        made[part] = obs[0]
    return made


def unwrap(obs, margin=0.0015):
    bpy.ops.object.select_all(action="DESELECT")
    for ob in obs:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    bpy.ops.object.mode_set(mode="EDIT")
    bpy.ops.mesh.select_all(action="SELECT")
    bpy.ops.uv.smart_project(angle_limit=math.radians(62), island_margin=0, correct_aspect=False)
    bpy.ops.uv.select_all(action="SELECT")
    bpy.ops.uv.average_islands_scale()
    bpy.ops.uv.pack_islands(rotate=True, margin=margin, margin_method="FRACTION", shape_method="AABB")
    bpy.ops.object.mode_set(mode="OBJECT")


def scene(samples):
    s = bpy.context.scene
    s.render.engine = "CYCLES"
    s.cycles.device, s.cycles.samples, s.cycles.use_denoising = "CPU", samples, False
    s.view_settings.view_transform = "Standard"
    return s


def bake(obs, size, mud, samples=6):
    """The pictures of these parts, as numpy: color with how much of the paint is covered, normal, rough, metal."""
    s = scene(samples)
    s.render.bake.margin = max(size // 256, 2)
    for kind in KINDS:
        look(kind, mud)
    image = bpy.data.images.new("bake", size, size, alpha=False, float_buffer=True)
    image.colorspace_settings.name = "Non-Color"

    def take(what, color=None):
        for kind in KINDS:
            t = bpy.data.materials[kind].node_tree
            hold = next((n for n in t.nodes if n.label == what), None)
            glow = next(n for n in t.nodes if n.type == "EMISSION")
            shader = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
            out = next(n for n in t.nodes if n.type == "OUTPUT_MATERIAL")
            if hold:
                t.links.new(hold.outputs[0], glow.inputs[0])
            t.links.new((glow if hold else shader).outputs[0], out.inputs["Surface"])
            goal = next((n for n in t.nodes if n.type == "TEX_IMAGE"), None) or t.nodes.new("ShaderNodeTexImage")
            goal.image = image
            t.nodes.active = goal
        bpy.ops.object.select_all(action="DESELECT")
        for ob in obs:
            ob.select_set(True)
        bpy.context.view_layer.objects.active = obs[0]
        bpy.ops.object.bake(type="EMIT" if what != "normal" else "NORMAL", use_clear=True)
        back = np.empty(size * size * 4, np.float32)
        image.pixels.foreach_get(back)
        return back.reshape(size, size, 4)[::-1, :, :3].copy()

    # Every layer lies over the paint, so the color is `paint * bare + rest`: baked with black paint and with white.
    got = {}
    for shade in (0, 1):
        KINDS["paint"] = ((shade,) * 3, *KINDS["paint"][1:])
        look("paint", mud)
        got[shade] = take("color")
    KINDS["paint"] = ((0.5,) * 3, *KINDS["paint"][1:])
    look("paint", mud)
    bare = np.clip((got[1] - got[0]).mean(2), 0, 1)
    covered = 1 - bare
    rest = np.where(covered[..., None] > 0.004, got[0] / np.maximum(covered, 0.004)[..., None], 0)
    return {"color": rest, "covered": covered, "normal": take("normal"), "rough": take("rough")[..., 0], "metal": take("metal")[..., 0]}


def screen(c):
    c = np.clip(c, 0, 1)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * c ** (1 / 2.4) - 0.055)


def pictures(got, folder, name):
    from PIL import Image

    byte = lambda a: (np.clip(a, 0, 1) * 255 + 0.5).astype(np.uint8)
    os.makedirs(folder, exist_ok=True)
    paths = [os.path.join(folder, f"{name}-{what}") for what in ("color.png", "normal.jpg", "rough.jpg")]
    Image.fromarray(np.dstack([byte(screen(got["color"])), byte(got["covered"])]), "RGBA").save(paths[0])
    Image.fromarray(byte(got["normal"])).save(paths[1], quality=93, subsampling=0)
    Image.fromarray(np.dstack([np.zeros_like(byte(got["rough"])), byte(got["rough"]), byte(got["metal"])])).save(paths[2], quality=90, subsampling=0)
    return paths


def dressed(paths, paint=None):
    """One surface from the pictures. With `paint`, a color, it looks here as the game will show it."""
    m = bpy.data.materials.new("Vehicle")
    m.use_nodes = True
    t = m.node_tree
    shader = next(n for n in t.nodes if n.type == "BSDF_PRINCIPLED")
    images = []
    for path, kind in zip(paths, ("sRGB", "Non-Color", "Non-Color")):
        n = t.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(path)
        n.image.colorspace_settings.name, n.image.alpha_mode = kind, "CHANNEL_PACKED"
        images.append(n)
    color, normal, rough = images
    if paint:
        mix = t.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        mix.inputs[6].default_value = (*paint, 1)
        t.links.new(color.outputs["Alpha"], mix.inputs[0])
        t.links.new(color.outputs["Color"], mix.inputs[7])
        t.links.new(mix.outputs[2], shader.inputs["Base Color"])
    else:
        t.links.new(color.outputs["Color"], shader.inputs["Base Color"])
        t.links.new(color.outputs["Alpha"], shader.inputs["Alpha"])
    split, turn = t.nodes.new("ShaderNodeSeparateColor"), t.nodes.new("ShaderNodeNormalMap")
    t.links.new(rough.outputs["Color"], split.inputs[0])
    t.links.new(split.outputs["Green"], shader.inputs["Roughness"])
    t.links.new(split.outputs["Blue"], shader.inputs["Metallic"])
    t.links.new(normal.outputs["Color"], turn.inputs["Color"])
    t.links.new(turn.outputs[0], shader.inputs["Normal"])
    return m


def wear(obs, material):
    for ob in obs:
        ob.data.materials.clear()
        ob.data.materials.append(material)
        ob.data.polygons.foreach_set("material_index", [0] * len(ob.data.polygons))


def triangles(ob):
    return sum(len(p.vertices) - 2 for p in ob.data.polygons)


def export(obs, path):
    # Rivet reads a file as Studio does: what looks ahead in it looks back in the game, so it is turned round here.
    turn = Matrix.Rotation(math.pi, 4, "Z") @ Matrix.Scale(STUD, 4)
    for ob in obs:
        ob.data.transform(turn)
        for child in ob.children:
            child.location = turn @ child.location
    bpy.ops.object.select_all(action="DESELECT")
    for ob in obs:
        ob.select_set(True)
        for child in ob.children:
            child.select_set(True)
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLB", use_selection=True, export_yup=True, export_image_format="AUTO")
    print(f"{path}: {os.path.getsize(path) / 1e6:.1f} MB,", ", ".join(f"{ob.name} {triangles(ob)}" for ob in obs))


def save(made, names, others, said, name, hub, places=None):
    """Paints the parts, keeps them as a Blender file to look at, and writes the model."""
    obs = [made[n] for n in names]
    print({ob.name: triangles(ob) for ob in obs}, sum(triangles(ob) for ob in obs))
    made["Wheel"].location = (6, 0, hub)
    if places:
        made["Wheel"]["places"] = places
    unwrap(obs)
    os.makedirs(said.keep, exist_ok=True)
    if not said.draft:
        wear(obs, dressed(pictures(bake(obs, said.size, (0.42, 0.98)), said.keep, name)))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(said.keep, name + ".blend"))
    if not said.draft:
        made["Wheel"].location = (0, 0, 0)
        export(obs + others, said.out)
