"""Poly Haven's scans, cut down for the crypt: the chest in two pieces and the figure in the shrine.   python3 scans.py <Poly Haven's files> <things.glb>"""

import bpy, sys, os, numpy as np
from mathutils import Matrix

STUD = 1 / 0.28
P = sys.argv[1] + '/'
bpy.ops.wm.read_factory_settings(use_empty=True)


def load(n):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=f'{P}{n}/{n}.gltf')
    return [o for o in bpy.data.objects if o not in before and o.type == 'MESH']


def one(objs, name, tris, size, at=(0, 0, 0), turn=0):
    for o in objs:
        o.data = o.data.copy()
        o.data.transform(o.matrix_world)
        o.parent = None
        o.matrix_world = Matrix.Identity(4)
    bpy.ops.object.select_all(action='DESELECT')
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    o = objs[0]
    o.name = name
    o.data.name = name
    n = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if n > tris:
        m = o.modifiers.new('d', 'DECIMATE')
        m.ratio = tris / n
        bpy.ops.object.modifier_apply(modifier='d')
    o.data.transform(Matrix.Rotation(np.radians(turn), 4, 'Z'))
    return o


def fit(o, k, shift):
    o.data.transform(Matrix.Translation(shift))
    o.data.transform(Matrix.Scale(k * STUD, 4))
    v = np.array([x.co for x in o.data.vertices]) / STUD
    print(o.name, v.min(0).round(2), v.max(0).round(2), sum(len(p.vertices) - 2 for p in o.data.polygons))


c = load('treasure_chest')
get = lambda s: next(o for o in c if s in o.name)
for o in c:
    print(o.name, tuple(round(x, 3) for x in o.matrix_world.translation))
lid = get('lid')
lock = get('lock')
hinge = lid.matrix_world.translation.copy()
box = one([get('bottom'), get('left'), get('right')], 'Chest', 5200, 1)
fit(box, 1.25, (0, 0, 0.018))
l = one([lid, lock], 'Lid', 3600, 1)
fit(l, 1.25, (-hinge.x, -hinge.y, -hinge.z))
print('hinge', [round(x * 1.25, 4) for x in (hinge.x, hinge.y, hinge.z + 0.018)])
s = one(load('gothic_statue'), 'Figure', 7000, 1)
v = np.array([x.co for x in s.data.vertices])
lo, hi = v.min(0), v.max(0)
k = 1.75 / (hi - lo)[2]
fit(s, k, (-(lo[0] + hi[0]) / 2, -(lo[1] + hi[1]) / 2, -lo[2]))
for im in bpy.data.images:
    if im.size[0] > 1024:
        im.scale(1024, 1024)
bpy.ops.export_scene.gltf(
    filepath=sys.argv[2], export_format='GLB', export_image_format='JPEG', export_jpeg_quality=85, export_yup=True
)
print(os.path.getsize(sys.argv[2]) // 1024, 'KB')
