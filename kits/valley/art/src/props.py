"""Crates, drums, cans, tyres and casks for the camp and the farm: Poly Haven's, with fewer triangles and small pictures.
   python3 props.py <folder of Poly Haven's models> <folder of the .glb files>"""

import os, sys
import bpy, mathutils
import numpy as np

SOURCE, OUT = sys.argv[1:3]
STUD = 1 / 0.28
# Poly Haven's name, ours, and the most triangles it keeps.
PROPS = [
    ('old_military_crate', 'Crate', 700),
    ('wooden_military_crate', 'Ammo', 700),
    ('metal_jerrycan_green', 'Can', 600),
    ('Barrel_01', 'Drum', 600),
    ('old_tyre', 'Tyre', 600),
    ('wine_barrel_01', 'Cask', 700),
]

bpy.ops.wm.read_factory_settings(use_empty=True)
for source, name, most in PROPS:
    had = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=f'{SOURCE}/{source}/{source}.gltf')
    new = [o for o in bpy.data.objects if o not in had]
    meshes = [o for o in new if o.type == 'MESH']
    bpy.ops.object.select_all(action='DESELECT')
    for o in meshes:
        o.select_set(True)
    bpy.context.view_layer.objects.active = meshes[0]
    if len(meshes) > 1:
        bpy.ops.object.join()
    o = bpy.context.view_layer.objects.active
    o.data = o.data.copy()
    o.data.transform(o.matrix_world)
    o.parent, o.matrix_world = None, mathutils.Matrix()
    count = sum(len(p.vertices) - 2 for p in o.data.polygons)
    if count > most:
        less = o.modifiers.new('less', 'DECIMATE')
        less.ratio = most / count
        bpy.ops.object.modifier_apply(modifier='less')
    xs, ys, zs = zip(*(v.co for v in o.data.vertices))
    middle = mathutils.Vector(((min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2, min(zs)))
    o.data.transform(mathutils.Matrix.Scale(STUD, 4) @ mathutils.Matrix.Translation(-middle))
    o.name = o.data.name = name
    print(name, count, '->', len(o.data.polygons), [round(max(a) - min(a), 2) for a in (xs, zs, ys)], [m.name for m in o.data.materials])
    for other in [x for x in bpy.data.objects if x not in had and x != o]:
        bpy.data.objects.remove(other)
for image in bpy.data.images:
    if 'Barrel_01' in image.name and 'diff' in image.name.lower():
        # Red in the picture, and the army's green here.
        a = np.array(image.pixels[:], np.float32).reshape(-1, 4)
        grey = a[:, :3] @ np.float32([0.45, 0.45, 0.1])
        a[:, :3] = grey[:, None] * np.float32([1.02, 1.05, 0.72])
        image.pixels = a.ravel().tolist()
    if image.size[0] > 512:
        image.scale(512, 512)
bpy.ops.export_scene.gltf(filepath=f'{OUT}/props.glb', export_format='GLB', export_yup=True, export_image_format='JPEG', export_image_quality=85)
print(os.path.getsize(f'{OUT}/props.glb') // 1024, 'KB')
