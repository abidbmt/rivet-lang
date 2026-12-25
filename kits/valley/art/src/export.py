"""Writes the valley's shapes, in studs, each at its own origin: what grows to one file, what is built to another, and the
grounds' pictures and the far trees to a third.   python3 export.py <folder of the .glb files> <folder of the pictures>"""

import os, sys
import bpy, numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from backs import close
from kit import kit
from heap import Heap

STUD = 1 / 0.28
OUT, GRAIN = sys.argv[1:3]
# How bright each grain is on the whole, which a point's colour is lifted by.
MEAN = dict(ValleyWall=0.42, ValleyLime=0.74, ValleyRubble=0.42, ValleySlate=0.4, ValleyPlanks=0.42, ValleyBark=0.4, ValleyStraw=0.42, ValleyEarth=0.3, ValleyIron=0.42, ValleyCloth=0.45)
CUT = ('leaves', 'weeds', 'corn', 'far')


def lift(c, mean):
    lin = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4) / mean
    lin = np.clip(lin, 0, 1)
    return np.where(lin <= 0.0031308, lin * 12.92, 1.055 * lin ** (1 / 2.4) - 0.055)


def picture(material, path, slot, plain):
    nodes, links = material.node_tree.nodes, material.node_tree.links
    image = nodes.new('ShaderNodeTexImage')
    image.image = bpy.data.images.load(path, check_existing=True)
    if plain:
        image.image.colorspace_settings.name = 'Non-Color'
    surface = nodes['Principled BSDF']
    if slot == 'Normal':
        bump = nodes.new('ShaderNodeNormalMap')
        links.new(image.outputs['Color'], bump.inputs['Color'])
        links.new(bump.outputs['Normal'], surface.inputs['Normal'])
    elif slot == 'Roughness':
        split = nodes.new('ShaderNodeSeparateColor')
        links.new(image.outputs['Color'], split.inputs[0])
        links.new(split.outputs[1], surface.inputs['Roughness'])
    else:
        links.new(image.outputs['Color'], surface.inputs['Base Color'])
        if slot == 'cut':
            links.new(image.outputs['Alpha'], surface.inputs['Alpha'])
            material.surface_render_method = 'BLENDED'


def material(look):
    found = bpy.data.materials.get(look)
    if found:
        return found
    m = bpy.data.materials.new(look)

    # Every face is seen from its front alone. Else Roblox draws both sides of whatever has holes in its picture.
    m.use_backface_culling = True
    if look in CUT:
        m.use_nodes = True
        picture(m, f'{GRAIN}/{look}.png', 'cut', False)
        m.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value = 1
    elif look.startswith('skin '):
        m.use_nodes = True
        name = look[5:]
        picture(m, f'{GRAIN}/{name}-color.jpg', 'Base Color', False)
        picture(m, f'{GRAIN}/{name}-normal.jpg', 'Normal', True)
        picture(m, f'{GRAIN}/{name}-rough.jpg', 'Roughness', True)
    return m


def put(name, h):
    v = np.array(h.v) * STUD
    m = bpy.data.meshes.new(name)
    m.from_pydata(np.stack([-v[:, 0], v[:, 2], v[:, 1]], 1).tolist(), [], [list(map(int, f)) for f in h.f])
    c = np.clip(np.array(h.c), 0, 1)
    if h.look in MEAN:
        c = lift(c, MEAN[h.look])
    a = m.color_attributes.new('Color', 'FLOAT_COLOR', 'POINT')
    a.data.foreach_set('color', np.c_[c, np.ones(len(c))].astype(np.float32).ravel())
    m.color_attributes.render_color_index = 0
    if h.t:
        t = np.array(h.t)
        uv = m.uv_layers.new(name='UVMap')
        uv.data.foreach_set('uv', np.array([(t[i][0], 1 - t[i][1]) for f in h.f for i in f], np.float32).ravel())
    m.polygons.foreach_set('use_smooth', [h.smooth or bool(h.t)] * len(m.polygons))
    m.update()
    if h.t:
        n = np.array(h.n)
        m.normals_split_custom_set_from_vertices(np.stack([-n[:, 0], n[:, 2], n[:, 1]], 1).tolist())
    m.materials.append(material(h.look))
    o = bpy.data.objects.new(name, m)
    bpy.context.collection.objects.link(o)
    return sum(len(f) - 2 for f in h.f)


def write(file, shapes):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    tris = {n: put(n, h) for n, h in shapes.items()}
    path = f'{OUT}/{file}.glb'
    bpy.ops.export_scene.gltf(filepath=path, export_format='GLB', export_materials='EXPORT', export_vertex_color='ACTIVE', export_all_vertex_colors=True, export_yup=True, export_image_format='AUTO')
    print(file, len(tris), 'shapes,', sum(tris.values()), 'triangles,', os.path.getsize(path) // 1024, 'KB')
    return tris


def skins():
    """A small plate for each ground: the game takes its picture for the ground it makes itself."""
    out = {}
    for name in ('turf', 'stubble', 'soil', 'litter', 'yard', 'gravel', 'mud', 'paved'):
        h = Heap('skin ' + name)
        h.add([(0, 0, 0), (0, 0, 1), (1, 0, 1), (1, 0, 0)], [(0, 1, 2, 3)], (1, 1, 1), [(0, 0), (0, 1), (1, 1), (1, 0)], (0, 1, 0))
        out['Skin' + name.capitalize()] = h
    return out


if __name__ == '__main__':
    grown = {n: h for n, h in kit.items() if h.look in ('leaves', 'weeds', 'corn', 'ValleyBark', 'ValleyEarth')}
    built = {n: h for n, h in kit.items() if n not in grown}
    close(built, open_to_below=('Bridge',))
    close({n: h for n, h in grown.items() if h.look == 'ValleyEarth'})
    tris = write('grown', grown)
    tris |= write('built', built)
    far = {}
    if os.path.exists(f'{GRAIN}/far.png'):
        import far as F
        far = F.shapes()
    tris |= write('ground', skins() | far)
    for n, t in sorted(tris.items(), key=lambda q: -q[1])[:24]:
        print(n, t, end='  ')
    print()
