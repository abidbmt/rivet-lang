"""Writes art/place/kit.glb: every shape once, in studs, at its own origin, its material named as the place's.   python3 export.py <kit.glb>"""

import sys, os, numpy as np, bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import kit as K, things

STUD = 1 / 0.28
GRAIN = 0.5  # how bright the grain is on the whole, which the points' colours are lifted by


def lift(c):
    c = np.clip(c, 0, 1)
    lin = np.clip(np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4) / GRAIN, 0, 1)
    return np.where(lin <= 0.0031308, lin * 12.92, 1.055 * lin ** (1 / 2.4) - 0.055)


bpy.ops.wm.read_factory_settings(use_empty=True)
total = 0
mats = {}
for n, h in K.kit.items():
    m = bpy.data.meshes.new(n)
    v = np.array(h.v) * STUD
    m.from_pydata(np.stack([-v[:, 0], v[:, 2], v[:, 1]], 1).tolist(), [], [list(map(int, f)) for f in h.f])
    c = np.clip(np.array(h.c), 0, 1)
    c = lift(c) if h.look in ('CryptStone', 'CryptFloor', 'CryptEarth', 'CryptBone') else c
    a = m.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT')
    a.data.foreach_set('color', np.c_[c, np.ones(len(c))].astype(np.float32).ravel())
    m.color_attributes.render_color_index = 0
    if h.look == 'CryptBone' or h.look == 'CryptCloth':
        m.polygons.foreach_set('use_smooth', [True] * len(m.polygons))
    if h.look not in mats:
        mats[h.look] = bpy.data.materials.new(h.look)
    m.materials.append(mats[h.look])
    m.validate()
    o = bpy.data.objects.new(n, m)
    bpy.context.collection.objects.link(o)
    tris = sum(len(f) - 2 for f in h.f)
    total += tris
    if tris > 9000:
        print('large:', n, tris)
bpy.ops.export_scene.gltf(
    filepath=sys.argv[1],
    export_format='GLB',
    export_materials='EXPORT',
    export_vertex_color='ACTIVE',
    export_all_vertex_colors=True,
    export_yup=True,
)
print(len(K.kit), 'shapes,', total, 'triangles,', os.path.getsize(sys.argv[1]) // 1024, 'KB')
