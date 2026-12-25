"""Trees as they look from far off: two crossed cards each, cut from one picture of the near ones.
   python3 far.py <the grown shapes' .glb> <folder of the pictures>   draws the picture; the export takes the shapes."""

import sys
import numpy as np
from heap import Heap, unit

SIZE = 1024
DARK = 0.86
# Name: left, top, wide, high in the picture; and what it shows in metres, from the middle out and from the ground up.
CELLS = {
    'Oak1': (0, 0, 256, 256), 'Oak2': (256, 0, 256, 256), 'Oak3': (512, 0, 256, 256), 'Willow1': (768, 0, 256, 256),
    'Poplar1': (0, 256, 128, 512), 'Poplar2': (128, 256, 128, 512), 'Apple1': (256, 256, 256, 192), 'Apple2': (512, 256, 256, 192), 'Willow2': (768, 256, 256, 256),
    'Bush1': (256, 448, 256, 160), 'Bush2': (512, 448, 256, 160), 'Hedge1': (256, 608, 213, 160), 'Hedge2': (480, 608, 213, 160),
}
WIDE = {'Oak1': 10.4, 'Oak2': 9, 'Oak3': 11.4, 'Willow1': 9, 'Willow2': 9, 'Poplar1': 3.9, 'Poplar2': 3.6, 'Apple1': 6.0, 'Apple2': 6.0, 'Bush1': 4.2, 'Bush2': 5.0, 'Hedge1': 4.0, 'Hedge2': 4.0}
WOOD = (0, 768, 1024, 256)      # a wood's edge, 44 metres of it


def box(name):
    x, y, w, h = CELLS[name]
    return WIDE[name], WIDE[name] * h / w


def cell(at):
    x, y, w, h = at
    return ((x + 1) / SIZE, (y + 1) / SIZE, (x + w - 1) / SIZE, (y + h - 1) / SIZE)


def stand(h, middle, right, wide, high, at, round, side_light):
    """A card whose two sides are lit each from its own side. Did both look up, a low sun behind them would turn them white.
    It is darker than its picture, as a crown is that shades itself."""
    a, b, c, d = at
    for side in (1, -1):
        out = np.cross(right * side, [0, 1, 0])
        h.card(middle, right * side * wide, (0, high, 0), at if side == 1 else (c, b, a, d),
               lambda p: unit(out * side_light + np.array([0, 0.75, 0]) + right * np.dot(p, right) / wide * round * 0.6), both=False)


def cross(h, high, wide, at):
    """Two cards through one another leave four rooms between them, and one looks into one or two of these at a time. All that
    stands round a room is lit from there, as that side of a crown is: a tree has no line down its middle, and against the
    sun it is dark."""
    a, b, c, d = at
    half = (a + c) / 2
    for right in (np.array([1.0, 0, 0]), np.array([0, 0, 1.0])):
        for end in (1, -1):
            for side in (1, -1):
                out, along = np.cross(right * side, [0, 1, 0]), right * end
                mine = (half, b, c, d) if end == 1 else (a, b, half, d)

                def normal(p):
                    share = abs(np.dot(p, right)) / (wide / 2)
                    return unit(along * (0.35 + 0.25 * share) + out * (0.35 - 0.15 * share) + np.array([0, 0.75, 0]))

                h.card(along * wide / 4 + np.array([0, high / 2 - 0.15, 0]), right * side * wide / 2, (0, high, 0),
                       mine if side == 1 else (mine[2], b, mine[0], d), normal, both=False)


def pylon(high=27.0):
    """Only what one sees of a pylon from 150 metres on, and thick enough to be a line there: thinner, it is a row of dots."""
    h = Heap('Plain')
    steel = np.array([0.50, 0.52, 0.53])
    for x, z in ((1, 1), (1, -1), (-1, -1), (-1, 1)):
        h.tube([(x * 2.6, -0.5, z * 2.6), (x * 0.55, 17, z * 0.55), (0, high, 0)], 0.17, 3, steel)
    for y, long in ((17.0, 5.2), (20.2, 6.4), (23.4, 4.6)):
        h.tube([(-long, y, 0), (0, y + 0.7, 0), (long, y, 0)], 0.2, 3, steel)
    return h


def shapes():
    out = {}
    for name in CELLS:
        wide, high = box(name)
        h = Heap('far')
        if name.startswith('Hedge'):
            stand(h, (0, high / 2 - 0.15, 0), np.array([1.0, 0, 0]), wide, high, cell(CELLS[name]), 0.3, 0.6)
        else:
            cross(h, high, wide, cell(CELLS[name]))
        out[name + 'Far'] = h
    h = Heap('far')
    stand(h, (0, 5.5 - 0.3, 0), np.array([1.0, 0, 0]), 44, 11, cell(WOOD), 0, 0.6)
    out['WoodFar'] = h
    out['PylonFar'] = pylon()
    return out


def draw(glb, out):
    import bpy
    from PIL import Image
    from foliage import bleed

    sheet = Image.new('RGBA', (SIZE, SIZE))
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=glb)
    scene = bpy.context.scene
    for m in bpy.data.materials:            # colours without light: the game lights the card
        if not m.use_nodes:
            continue
        t = m.node_tree
        end = next(n for n in t.nodes if n.type == 'OUTPUT_MATERIAL')
        glow, tint = t.nodes.new('ShaderNodeEmission'), t.nodes.new('ShaderNodeVertexColor')
        tint.layer_name = bpy.data.meshes[0].color_attributes[0].name
        image = next((n for n in t.nodes if n.type == 'TEX_IMAGE'), None)
        if image:
            mix, cut, clear = t.nodes.new('ShaderNodeMix'), t.nodes.new('ShaderNodeMixShader'), t.nodes.new('ShaderNodeBsdfTransparent')
            mix.data_type, mix.blend_type = 'RGBA', 'MULTIPLY'
            mix.inputs[0].default_value = 1
            t.links.new(image.outputs['Color'], mix.inputs[6])
            t.links.new(tint.outputs['Color'], mix.inputs[7])
            t.links.new(mix.outputs[2], glow.inputs['Color'])
            t.links.new(image.outputs['Alpha'], cut.inputs[0])
            t.links.new(clear.outputs[0], cut.inputs[1])
            t.links.new(glow.outputs[0], cut.inputs[2])
            t.links.new(cut.outputs[0], end.inputs['Surface'])
        else:
            dim = t.nodes.new('ShaderNodeRGB')
            dim.outputs[0].default_value = (0.09, 0.075, 0.06, 1) if 'Bark' in m.name else (0.075, 0.095, 0.03, 1)
            t.links.new(dim.outputs[0], glow.inputs['Color'])
            t.links.new(glow.outputs[0], end.inputs['Surface'])
    cam = bpy.data.cameras.new('c')
    eye = bpy.data.objects.new('c', cam)
    bpy.context.collection.objects.link(eye)
    cam.type, cam.clip_end = 'ORTHO', 500
    scene.camera = eye
    scene.render.engine = 'CYCLES'
    scene.cycles.samples, scene.cycles.use_denoising = 16, False
    scene.cycles.transparent_max_bounces, scene.cycles.max_bounces = 48, 0
    scene.render.film_transparent = True
    scene.view_settings.view_transform = 'Standard'
    scene.render.image_settings.file_format, scene.render.image_settings.color_mode = 'PNG', 'RGBA'
    shapes = [o for o in bpy.data.objects if o.type == 'MESH']
    stud = 1 / 0.28

    def shoot(shown, wide, high, size):
        for o in shapes:
            o.hide_render = o not in shown
        cam.sensor_fit = 'HORIZONTAL'
        cam.ortho_scale = wide * stud
        eye.location = (0, -150, (high / 2 - 0.15) * stud)
        eye.rotation_euler = (np.pi / 2, 0, 0)
        scene.render.resolution_x, scene.render.resolution_y = size
        scene.render.filepath = '/tmp/far.png'
        bpy.ops.render.render(write_still=True)
        return Image.open('/tmp/far.png').convert('RGBA')

    def parts(name):
        return [o for o in shapes if o.name.startswith(name) and not o.name[len(name)].isdigit()]

    for name, (x, y, w, h) in CELLS.items():
        sheet.paste(shoot(parts(name), *box(name), (w, h)), (x, y))
    rng = np.random.default_rng(5)
    copies = []
    for i in range(42):                      # a wood's edge: trees behind one another, with brushwood before them
        for o in parts(['Oak1', 'Oak2', 'Oak3', 'Bush1', 'Bush2'][i % 5]):
            c = o.copy()
            bpy.context.collection.objects.link(c)
            c.location = ((-24 + 48 * ((i * 0.618) % 1)) * stud, rng.uniform(0, 14) * stud, 0)
            k = rng.uniform(0.7, 0.95)
            c.scale = (k, k, k)
            copies.append(c)
    shapes += copies
    sheet.paste(shoot(copies, 44, 11, (1024, 256)), (0, 768))
    a = np.asarray(bleed(sheet)).astype(np.float32) * np.float32([DARK, DARK, DARK, 1])
    Image.fromarray(a.astype(np.uint8), 'RGBA').save(f'{out}/far.png')


if __name__ == '__main__':
    draw(*sys.argv[1:3])
