"""car.py <out.glb> [<picture.png>]: the racer's own car, made from the numbers below. Run with Blender's Python (bpy).

Blender's x is right, y forward, z up; one unit is one stud, and the middle is the car's own place, 2.2 above the
road. Each object is one part on Roblox, named for what it is, and the game colors it: Paint, Dark, Glass, Trim, Glow.
The wheels, their covers and the arms stand at the middle, since the game puts them where they are.
"""
import sys, math, bpy, numpy as np

AXLE, TRACK, WHEEL = 4.8, 2.9, 1.25
bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene

COLORS = dict(Paint=(0.0, 0.16, 0.19), Dark=(0.018, 0.02, 0.026), Glass=(0.006, 0.01, 0.018), Trim=(0.88, 0.42, 0.10),
              Glow=(0.35, 0.8, 1.0), Metal=(0.32, 0.31, 0.30), Tyre=(0.012, 0.012, 0.014))
ROUGH = dict(Paint=0.22, Dark=0.5, Glass=0.05, Trim=0.35, Glow=0.5, Metal=0.3, Tyre=0.8)


def material(name):
    if name in bpy.data.materials:
        return bpy.data.materials[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes['Principled BSDF']
    b.inputs['Base Color'].default_value = (*COLORS[name], 1)
    b.inputs['Roughness'].default_value = ROUGH[name]
    b.inputs['Metallic'].default_value = 1.0 if name == 'Metal' else 0.0
    if name == 'Paint':
        b.inputs['Coat Weight'].default_value = 1.0
    if name == 'Glow':
        b.inputs['Emission Color'].default_value = (*COLORS[name], 1)
        b.inputs['Emission Strength'].default_value = 4
    return m


pieces = {}


def add(part, kind, verts, faces, bevel=0.0, smooth=True, crease=40, seen=None):
    """A mesh that will be joined with the others of the same part and kind. `seen` is the side an open one is seen from:
    Roblox doesn't draw the back of a face."""
    mesh = bpy.data.meshes.new(part)
    mesh.from_pydata([tuple(map(float, v)) for v in verts], [], [tuple(f) for f in faces])
    mesh.validate()
    ob = bpy.data.objects.new(part, mesh)
    scene.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    ob.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.mesh.remove_doubles(threshold=1e-4)
    bpy.ops.mesh.normals_make_consistent(inside=False)
    bpy.ops.object.mode_set(mode='OBJECT')
    if seen and sum(p.area * p.normal.dot(seen) for p in ob.data.polygons) < 0:
        ob.data.flip_normals()
    if bevel:
        mod = ob.modifiers.new('b', 'BEVEL')
        mod.width, mod.segments, mod.limit_method, mod.angle_limit = bevel, 1, 'ANGLE', math.radians(35)
        bpy.ops.object.modifier_apply(modifier='b')
    if smooth:
        bpy.ops.object.shade_smooth_by_angle(angle=math.radians(crease))
    ob.data.materials.append(material(kind))
    ob.select_set(False)
    pieces.setdefault((part, kind), []).append(ob)
    return ob


def curve(stations, n):
    """Values between given ones, smooth and without overshoot (monotone cubic)."""
    s = np.array(stations, float)
    x, y = s[:, 0], s[:, 1:]
    h = np.diff(x)[:, None]
    d = np.diff(y, axis=0) / h
    m = np.zeros_like(y)
    m[0], m[-1] = d[0], d[-1]
    for i in range(1, len(x) - 1):
        same = d[i - 1] * d[i] > 0
        w1, w2 = 2 * h[i] + h[i - 1], h[i] + 2 * h[i - 1]
        with np.errstate(divide='ignore', invalid='ignore'):
            m[i] = np.where(same, (w1 + w2) / (w1 / d[i - 1] + w2 / d[i]), 0)
    t = np.linspace(x[0], x[-1], n)
    k = np.clip(np.searchsorted(x, t, side='right') - 1, 0, len(x) - 2)
    f = ((t - x[k]) / (x[k + 1] - x[k]))[:, None]
    hk = (x[k + 1] - x[k])[:, None]
    out = y[k] * (1 + 2 * f) * (1 - f) ** 2 + m[k] * hk * f * (1 - f) ** 2 + y[k + 1] * f * f * (3 - 2 * f) + m[k + 1] * hk * f * f * (f - 1)
    return np.column_stack([t, out])


def ring(w, low, high, mid, n, top, bottom):
    """A section: half as wide as `w` at the height `mid`, up to `high` and down to `low`; the powers square it."""
    pts = []
    for a in np.linspace(0, 2 * math.pi, n, endpoint=False):
        c, s = math.cos(a), math.sin(a)
        p = top if s >= 0 else bottom
        x = w * abs(c) ** (2 / p) * (1 if c >= 0 else -1)
        z = mid + (high - mid if s >= 0 else mid - low) * abs(s) ** (2 / p) * (1 if s >= 0 else -1)
        pts.append((x, z))
    return pts


def loft(sections, cap=True):
    """Sections, each a list of (x, y, z) of the same count, joined."""
    n = len(sections[0])
    verts = [p for s in sections for p in s]
    faces = []
    for i in range(len(sections) - 1):
        for k in range(n):
            a, b = i * n + k, i * n + (k + 1) % n
            faces.append((a, b, b + n, a + n))
    if cap:
        faces.append(tuple(range(n))[::-1])
        faces.append(tuple(range(len(verts) - n, len(verts))))
    return verts, faces


def split(verts, faces, test):
    a, b = [], []
    for f in faces:
        (a if test(np.mean([verts[i] for i in f], axis=0)) else b).append(f)
    return a, b


def strip(faces, n, rows, half):
    """The faces along the top of a loft whose rings have `n` corners, `half` to each side, and the others."""
    a, b = [], []
    for at, f in enumerate(faces):
        i, k = divmod(at, n)
        (a if len(f) == 4 and rows[0] <= i < rows[1] and n // 4 - half <= k < n // 4 + half else b).append(f)
    return a, b


def turned(profile, n, axis='y', at=(0, 0, 0), start=0.0, whole=2 * math.pi):
    """A profile of (radius, along) turned round an axis."""
    verts, faces = [], []
    m = len(profile)
    closed = abs(whole - 2 * math.pi) < 1e-6
    for i in range(n if closed else n + 1):
        a = start + whole * i / n
        for r, l in profile:
            p = {'y': (r * math.cos(a), l, r * math.sin(a)), 'z': (r * math.cos(a), r * math.sin(a), l), 'x': (l, r * math.cos(a), r * math.sin(a))}[axis]
            verts.append(tuple(np.add(p, at)))
    count = n if closed else n + 1
    for i in range(n):
        for k in range(m - 1):
            a, b = i * m + k, ((i + 1) % count) * m + k
            faces.append((a, b, b + 1, a + 1))
    return verts, faces


def box(x0, x1, y0, y1, z0, z1):
    v = [(x, y, z) for x in (x0, x1) for y in (y0, y1) for z in (z0, z1)]
    return v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]


def plate(outline, thick):
    """A flat piece: its outline as (x, y, z) corners in order, `thick` as a vector."""
    n = len(outline)
    v = [tuple(p) for p in outline] + [tuple(np.add(p, thick)) for p in outline]
    f = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(k, (k + 1) % n, (k + 1) % n + n, k + n) for k in range(n)]
    return v, f


def both(part, kind, verts, faces, **k):
    add(part, kind, verts, faces, **k)
    add(part, kind, [(-x, y, z) for x, y, z in verts], [f[::-1] for f in faces], **k)


# ---------------------------------------------------------------- the body
def lofted(stations, n, m, x=0.0):
    """A long shape from stations (y, half width, lowest, highest, height of its widest place, square above, below), and its faces with their middles."""
    c = curve(stations, n)
    v, f = loft([[(x + px, y, z) for px, z in ring(w, lo, hi, mid, m, t, b)] for y, w, lo, hi, mid, t, b in c])
    return c, v, f


def sort(v, f, *tests):
    """The faces by the first test their middle passes; the last list is what is left."""
    out = [[] for _ in range(len(tests) + 1)]
    for one in f:
        mid = np.mean([v[i] for i in one], axis=0)
        out[next((k for k, t in enumerate(tests) if t(mid)), len(tests))].append(one)
    return out


def ribbon(faces, m, first, last):
    """The faces of a long shape between two of the corners of its sections, `m` in all, and the others."""
    a, b = [], []
    for one in faces:
        (a if len(one) == 4 and first <= min(one) % m < last else b).append(one)
    return a, b


# The hull ends in front as a mouth for air, between two prongs.
hull, v, f = lofted([
    (-5.3, 0.96, -0.74, 0.90, 0.08, 2.2, 2.6),
    (-4.0, 1.14, -0.94, 0.92, 0.00, 2.3, 3.4),
    (-2.4, 1.20, -1.06, 0.84, -0.10, 2.6, 5.0),
    (-0.4, 1.18, -1.10, 0.62, -0.18, 2.8, 5.0),
    (1.6, 1.08, -1.10, 0.36, -0.28, 2.8, 5.0),
    (3.2, 0.98, -1.08, 0.10, -0.40, 2.8, 4.6),
    (4.3, 0.90, -1.04, -0.08, -0.52, 3.0, 4.0),
], 40, 40)
SEAMS = (-3.9, -1.55, 1.9, 3.3)
opening = lambda c: abs(c[0]) < 0.5 and -1.05 < c[1] < 0.95 and c[2] > 0.2
dark, seam, coat = sort(v, f,
    lambda c: c[2] < np.interp(c[1], hull[:, 0], hull[:, 4]) - 0.34 or c[1] > 4.29 or opening(c),
    lambda c: any(abs(c[1] - s) < 0.075 for s in SEAMS))
stripe, coat = ribbon(coat, 40, 6, 9)
add('Body', 'Dark', v, dark + seam, crease=50)
add('Body', 'Trim', v, stripe, crease=50)
add('Body', 'Paint', v, coat, crease=50)
# Slats in the mouth.
for z in (-0.86, -0.62, -0.38):
    add('Body', 'Metal', *box(-0.68, 0.68, 4.25, 4.36, z, z + 0.07))

# The two prongs, each with a light tip and a lamp, and the blade that lies between them.
for side in (-1, 1):
    c, v, f = lofted([
        (1.2, 0.10, -0.90, 0.10, -0.42, 2.2, 3.0),
        (2.6, 0.30, -1.04, 0.16, -0.46, 2.4, 4.0),
        (4.4, 0.33, -1.05, -0.04, -0.54, 2.4, 4.0),
        (6.2, 0.27, -1.02, -0.30, -0.66, 2.2, 3.4),
        (7.5, 0.16, -0.97, -0.56, -0.76, 2.0, 2.6),
        (8.0, 0.05, -0.88, -0.70, -0.79, 2.0, 2.0),
    ], 30, 20)
    v = [(side * (0.94 + x - 0.012 * max(y - 3, 0) ** 1.6), y, z) for x, y, z in v]
    if side < 0:
        f = [k[::-1] for k in f]
    tip, low, coat = sort(v, f, lambda c: c[1] > 6.75, lambda c: c[2] < -0.86)
    add('Body', 'Trim', v, tip, crease=50)
    add('Body', 'Dark', v, low, crease=50)
    add('Body', 'Paint', v, coat, crease=50)
add('Body', 'Dark', *plate([(-0.75, 6.3, -0.95), (0.75, 6.3, -0.95), (0.75, 5.5, -0.84), (-0.75, 5.5, -0.84)], (0, 0, 0.08)), bevel=0.02)
both('Body', 'Dark', *plate([(0.95, 6.6, -1.0), (0.95, 5.5, -0.96), (2.2, 5.6, -0.92), (2.35, 6.0, -0.93)], (0, 0, 0.08)), bevel=0.02)
both('Body', 'Paint', *plate([(2.3, 5.45, -1.03), (2.3, 6.2, -1.03), (2.3, 6.0, -0.62), (2.3, 5.35, -0.52)], (0.08, 0, 0)), bevel=0.02)

# A pod on each side: an air mouth in front, gills on its flank, four pipes that come out behind them.
c, v, f = lofted([
    (-3.5, 0.12, -0.80, 0.22, -0.26, 2.4, 3.0),
    (-2.6, 0.42, -0.96, 0.36, -0.24, 2.8, 4.0),
    (-1.0, 0.60, -1.02, 0.34, -0.26, 3.2, 4.4),
    (0.8, 0.60, -1.02, 0.22, -0.32, 3.4, 4.4),
    (1.7, 0.54, -0.98, 0.10, -0.38, 3.4, 4.4),
], 26, 28)
v = [(1.42 + x, y, z) for x, y, z in v]
low, mouth, seam, coat = sort(v, f, lambda c: c[2] < -0.70, lambda c: c[1] > 1.69, lambda c: abs(c[1] - 0.95) < 0.09)
both('Body', 'Dark', v, low + mouth + seam, crease=45)
both('Body', 'Paint', v, coat, crease=45)
both('Body', 'Metal', *box(1.0, 1.85, 1.66, 1.76, -0.36, -0.29))
both('Body', 'Trim', *box(1.1, 2.12, -2.2, 1.4, -1.10, -1.02), bevel=0.03)
for k in range(5):
    y = 0.55 - 0.24 * k
    both('Body', 'Dark', *plate([(2.0, y, -0.42), (2.0, y - 0.10, -0.42), (2.0, y - 0.24, 0.02), (2.0, y - 0.14, 0.02)], (0.045, 0, 0)))


def pipe(points, r, n=10):
    """A bent pipe through points, open behind."""
    p = np.array(points, float)
    along = np.gradient(p, axis=0)
    rings = []
    for at, d in zip(p, along):
        d = d / np.linalg.norm(d)
        s = np.cross(d, (0, 0, 1)); s /= np.linalg.norm(s)
        u = np.cross(s, d)
        rings.append([tuple(at + r * (math.cos(a) * s + math.sin(a) * u)) for a in np.linspace(0, 2 * math.pi, n, endpoint=False)])
    return loft(rings)


for k in range(4):
    y = -0.95 - 0.42 * k
    path = [(1.78, y + 0.25, 0.10), (2.06, y + 0.02, 0.17), (2.20, y - 0.30, 0.20), (2.26, y - 0.70, 0.24), (2.30, y - 1.10, 0.30)]
    both('Body', 'Metal', *pipe(path, 0.10), crease=60)
    both('Body', 'Dark', *pipe([(2.299, y - 1.09, 0.299), (2.302, y - 1.12, 0.303)], 0.075, 8))

# An open seat: its rim, a low screen, and the driver's helmet.
rim = [(0.50 * math.cos(a) * (1 + 0.1 * math.sin(a)), -0.05 + 1.02 * math.sin(a)) for a in np.linspace(0, 2 * math.pi, 22, endpoint=False)]
top = lambda x, y: float(np.interp(y, hull[:, 0], hull[:, 3])) - 0.42 * x * x
v = [(x * s, -0.05 + (y + 0.05) * s2, top(x, y) + z) for s, s2, z in ((1.0, 1.0, 0.09), (1.20, 1.10, 0.05), (1.26, 1.13, -0.10)) for x, y in rim]
f = [(r * 22 + k, r * 22 + (k + 1) % 22, (r + 1) * 22 + (k + 1) % 22, (r + 1) * 22 + k) for r in range(2) for k in range(22)]
add('Body', 'Metal', v, f, crease=50, seen=(0, 0, 1))
v = []
for h, back, w in ((0.05, 0.0, 0.60), (0.24, 0.18, 0.54), (0.42, 0.40, 0.44)):
    for a in np.linspace(-1, 1, 11):
        x = w * math.sin(a * 1.35)
        v.append((x, 1.05 - back - 0.75 * (1 - math.cos(a * 1.35)), top(0, 0.95) + h))
f = [(r * 11 + k, r * 11 + k + 1, (r + 1) * 11 + k + 1, (r + 1) * 11 + k) for r in range(2) for k in range(10)]
add('Body', 'Glass', v + [(x, y - 0.03, z) for x, y, z in v], f + [tuple(i + 33 for i in k[::-1]) for k in f], crease=60)
v, f = [], []
for i in range(11):
    p = math.pi * i / 10
    for a in np.linspace(0, 2 * math.pi, 18, endpoint=False):
        v.append((0.35 * math.sin(p) * math.cos(a), -0.42 + 0.41 * math.sin(p) * math.sin(a), 0.86 + 0.37 * math.cos(p)))
f = [(i * 18 + k, i * 18 + (k + 1) % 18, (i + 1) * 18 + (k + 1) % 18, (i + 1) * 18 + k) for i in range(10) for k in range(18)]
visor, band, shell = sort(v, f, lambda c: c[1] > -0.28 and 0.76 < c[2] < 1.0, lambda c: abs(c[0]) < 0.09 and c[2] > 0.8)
add('Helmet', 'Glass', v, visor, crease=70)
add('Helmet', 'Paint', v, band, crease=70)
add('Helmet', 'Trim', v, shell, crease=70)

# The head rest runs back into one tall blade on the middle line, cut off behind.
c, v, f = lofted([
    (-5.0, 0.10, 0.5, 1.02, 0.7, 2.0, 2.0),
    (-3.2, 0.26, 0.4, 1.12, 0.7, 2.2, 2.0),
    (-1.6, 0.44, 0.3, 1.22, 0.7, 2.6, 2.0),
    (-1.0, 0.40, 0.3, 1.10, 0.7, 2.6, 2.0),
], 16, 22)
front, coat = sort(v, f, lambda c: c[1] > -1.02)
add('Body', 'Dark', v, front)
add('Body', 'Paint', v, coat, crease=45)
for kind, a, b in (('Paint', 0.0, 0.62), ('Dark', 0.62, 0.68), ('Trim', 0.68, 1.0)):
    lead, trail = ((-2.2, 1.0), (-4.75, 2.55)), ((-5.35, 0.8), (-6.05, 2.55))
    at = lambda e, k: (0, e[0][0] + (e[1][0] - e[0][0]) * k, e[0][1] + (e[1][1] - e[0][1]) * k)
    q = [at(lead, a), at(trail, a), at(trail, b), at(lead, b)]
    add('Body', kind, *plate([(-0.055, y, z) for _, y, z in q], (0.11, 0, 0)), bevel=0.03)
# Two short planes low on the tail.
both('Body', 'Paint', *plate([(0.95, -3.7, 0.10), (0.95, -5.1, 0.10), (1.85, -5.65, 0.34), (1.85, -4.95, 0.34)], (0, 0, 0.10)), bevel=0.03)
both('Body', 'Trim', *plate([(1.85, -4.85, 0.20), (1.85, -5.75, 0.20), (1.85, -5.85, 0.72), (1.85, -5.25, 0.72)], (0.09, 0, 0)), bevel=0.03)

# The jet: a mouth of metal petals round a throat that glows.
jet = [(0.66, -5.1), (1.02, -5.15), (1.10, -5.5), (0.98, -6.15), (0.86, -6.2), (0.82, -5.9), (0.62, -5.3)]
add('Body', 'Metal', *turned(jet, 24, at=(0, 0, 0.08)), crease=30)
for k in range(12):
    a = 2 * math.pi * k / 12
    v, f = box(-0.13, 0.13, -6.05, -5.35, 1.03, 1.12)
    v = [(x * math.cos(a) + (z + (y + 5.35) * 0.14) * math.sin(a), y, -x * math.sin(a) + (z + (y + 5.35) * 0.14) * math.cos(a) + 0.08) for x, y, z in v]
    add('Body', 'Dark', v, f)
add('Heat', 'Glow', *turned([(0.02, -5.3), (0.74, -5.42), (0.80, -5.75)], 24, at=(0, 0, 0.08)), seen=(0, -1, 0))

# Its flame, one long, which the game stretches by how hard the jet pushes: a hot heart in a wider veil.
for name, r in (('Veil', 0.80), ('Core', 0.46)):
    add(name, 'Glow', *turned([(r * w, -l) for l, w in ((0, 0.86), (0.08, 1.0), (0.22, 0.94), (0.42, 0.72), (0.65, 0.42), (0.85, 0.17), (1.0, 0.01))], 18))

# Lamps: a thin line on each prong, and one along the edge of each tail plane.
both('Lamps', 'Glow', *plate([(1.20, 5.2, -0.42), (1.08, 6.5, -0.56), (1.08, 6.5, -0.63), (1.20, 5.2, -0.52)], (0.05, 0, 0)))
both('Lamps', 'Glow', *box(1.15, 1.84, -5.62, -5.54, 0.20, 0.27))
# What carries the back wheels.
both('Body', 'Dark', *plate([(0.9, -2.9, -0.2), (0.9, -4.9, -0.2), (1.75, -4.2, -0.12), (1.9, -3.4, -0.12)], (0, 0, 0.14)), bevel=0.03)

# ---------------------------------------------------------------- one wheel, its cover, its arm
R, W = WHEEL, 0.52
tyre = [(0.80, -W + 0.02), (1.02, -W), (1.17, -W + 0.07), (R, -W + 0.24), (R, W - 0.24), (1.17, W - 0.07), (1.02, W), (0.80, W - 0.02)]
add('Tyre', 'Tyre', *turned(tyre, 28, axis='x'), crease=35)
for sgn in (-1, 1):
    add('Rim', 'Dark', *turned([(0.0, sgn * (W - 0.20)), (0.5, sgn * (W - 0.22)), (0.82, sgn * (W - 0.12))], 24, axis='x'), seen=(sgn, 0, 0))
    add('Rim', 'Trim', *turned([(0.74, sgn * (W - 0.12)), (0.76, sgn * (W + 0.015)), (0.84, sgn * (W + 0.015)), (0.86, sgn * (W - 0.12))], 24, axis='x'), crease=30, seen=(sgn, 0, 0))
    add('Rim', 'Trim', *turned([(0.0, sgn * (W + 0.03)), (0.14, sgn * (W + 0.02)), (0.2, sgn * (W - 0.1))], 10, axis='x'), crease=30, seen=(sgn, 0, 0))
    for k in range(5):
        a = 2 * math.pi * k / 5
        v, f = box(min(sgn * (W - 0.14), sgn * (W - 0.01)), max(sgn * (W - 0.14), sgn * (W - 0.01)), -0.085, 0.085, 0.1, 0.8)
        v = [(x, y * math.cos(a) + z * math.sin(a), -y * math.sin(a) + z * math.cos(a)) for x, y, z in v]
        add('Rim', 'Trim', v, f)

# The cover is a blade bent close over the tyre, whose tail runs out behind: it turns with the wheel, so that one sees
# from far where that points.
def bent(stations, n, m):
    """Stations of (angle from ahead over the top in degrees, distance from the hub, half width, thickness)."""
    out = []
    for a, r, w, t in curve(stations, n):
        a = math.radians(a)
        o = np.array((0, math.cos(a), math.sin(a)))
        out.append([tuple(o * (r + z) + np.array((x, 0, 0))) for x, z in ring(w, 0, t, t * 0.35, m, 2.6, 4.0)])
    return loft(out)


cv, cf = bent([(12, 1.40, 0.22, 0.05), (28, 1.38, 0.50, 0.12), (60, 1.36, 0.62, 0.20), (100, 1.36, 0.63, 0.24),
               (135, 1.42, 0.52, 0.24), (158, 1.72, 0.32, 0.18), (170, 2.15, 0.06, 0.08)], 30, 24)
cut, coat = sort(cv, cf, lambda c: c[1] > 1.12 and c[2] < 0.95)
mark, coat = ribbon(coat, 24, 4, 6)
add('Cover', 'Paint', cv, coat, crease=50)
add('Cover', 'Trim', cv, mark, crease=50)
add('Cover', 'Dark', cv, cut, crease=50)
# What holds the wheel: a fork on each side.
both('Cover', 'Dark', *plate([(0.575, -0.42, 1.36), (0.575, 0.42, 1.36), (0.60, 0.13, 0.0), (0.60, -0.13, 0.0)], (0.06, 0, 0)), bevel=0.02)
both('Cover', 'Dark', *turned([(0.0, 0.70), (0.20, 0.70), (0.24, 0.60)], 12, axis='x'), crease=30)

# The arm reaches from the body to the top of the cover's middle; it lies along x, one long.
add('Arm', 'Dark', *plate([(0, -0.42, -0.06), (0, 0.42, -0.06), (1, 0.20, -0.05), (1, -0.20, -0.05)], (0, 0, 0.12)), bevel=0.0)

# ---------------------------------------------------------------- joined, counted, written
total = 0
objects = []
for (part, kind), obs in pieces.items():
    bpy.ops.object.select_all(action='DESELECT')
    for ob in obs:
        ob.select_set(True)
    bpy.context.view_layer.objects.active = obs[0]
    if len(obs) > 1:
        bpy.ops.object.join()
    ob = bpy.context.view_layer.objects.active
    ob.name = ob.data.name = part + kind if kind not in (part, 'Glow') else part
    ob.data.calc_loop_triangles()
    total += len(ob.data.loop_triangles) * (4 if part in ('Tyre', 'Rim', 'Cover', 'Arm') else 1)
    objects.append(ob)
    print(ob.name, len(ob.data.loop_triangles), [round(x, 2) for x in ob.dimensions])
print('one whole car:', total, 'triangles')
# A .glb looks the other way than it was drawn here, and Roblox turns it back: its nose is to point ahead there.
half = __import__('mathutils').Matrix.Rotation(math.pi, 4, 'Z')
for ob in objects:
    ob.data.transform(half)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=sys.argv[1], export_format='GLB', use_selection=True, export_apply=True, export_yup=True)
for ob in objects:
    ob.data.transform(half)

if len(sys.argv) > 2:
    # A picture: the wheels put where the game has them, turned a little, on a dark floor.
    def put(ob, x, y, z, turn):
        new = ob.copy()
        scene.collection.objects.link(new)
        new.location, new.rotation_euler = (x, y, z), (0, 0, turn)
        return new
    moving = [o for o in objects if o.name.startswith(('Tyre', 'Rim', 'Cover', 'Arm', 'Veil', 'Core'))]
    lean = float(sys.argv[3]) if len(sys.argv) > 3 else 0.0
    for x in (-TRACK, TRACK):
        for y in (-AXLE, AXLE):
            for o in moving:
                if o.name.startswith(('Veil', 'Core')):
                    continue
                if o.name.startswith('Arm'):
                    base = 0.9 * (1 if x > 0 else -1)
                    a = put(o, base, y * 0.80, -0.3, 0)
                    d = (x - base, y - y * 0.80, 0.45)
                    a.scale = (math.dist(d, (0, 0, 0)), 1, 1)
                    a.rotation_euler = (0, -math.atan2(d[2], abs(d[0])) * (1 if x > 0 else -1), math.atan2(d[1], d[0]))
                else:
                    put(o, x, y, -0.95, lean)
    for o in moving:
        o.hide_render = True
    scene.render.engine = 'CYCLES'
    scene.cycles.samples, scene.cycles.use_denoising = 12, True
    scene.render.resolution_x, scene.render.resolution_y = 960, 540
    world = bpy.data.worlds.new('w')
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    grad = nt.nodes.new('ShaderNodeTexGradient'); co = nt.nodes.new('ShaderNodeTexCoord'); mp = nt.nodes.new('ShaderNodeMapping'); ramp = nt.nodes.new('ShaderNodeValToRGB')
    mp.inputs['Rotation'].default_value = (0, math.pi / 2, 0)
    nt.links.new(co.outputs['Generated'], mp.inputs[0]); nt.links.new(mp.outputs[0], grad.inputs[0]); nt.links.new(grad.outputs[0], ramp.inputs[0])
    ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = (0.9, 0.75, 0.6, 1), (0.16, 0.32, 0.7, 1)
    nt.links.new(ramp.outputs[0], nt.nodes['Background'].inputs[0])
    sun = bpy.data.objects.new('sun', bpy.data.lights.new('sun', 'SUN')); sun.data.energy = 3.5; sun.data.angle = 0.03; sun.data.color = (1, 0.88, 0.72)
    sun.rotation_euler = (math.radians(48), 0, math.radians(-140)); scene.collection.objects.link(sun)
    bpy.ops.mesh.primitive_plane_add(size=400, location=(0, 0, -2.2)); bpy.context.object.data.materials.append(bpy.data.materials.new('f'))
    f = bpy.context.object.data.materials[0]; f.use_nodes = True; f.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value = (0.045, 0.05, 0.065, 1); f.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 0.5
    cam = bpy.data.objects.new('cam', bpy.data.cameras.new('cam')); scene.collection.objects.link(cam); scene.camera = cam
    import mathutils
    views = [((0, -21, 7.2), 45), ((15, 15, 7), 45)]
    for i, (at, fov) in enumerate(views):
        cam.location = at; cam.data.angle = math.radians(fov)
        cam.rotation_euler = (mathutils.Vector((0, 0.8, -0.4)) - mathutils.Vector(at)).to_track_quat('-Z', 'Y').to_euler()
        scene.render.filepath = f'{sys.argv[2]}{i}.png'
        bpy.ops.render.render(write_still=True)
