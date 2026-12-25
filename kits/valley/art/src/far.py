"""Trees as they look from far off: a card each, cut from one picture of the near ones.
   python3 far.py <the grown shapes' .glb> <folder of the pictures>   draws the picture; the export takes the shapes."""

import sys
import numpy as np
from built import bale
from heap import Heap, unit

SIZE = 1024
DARK = 0.86
# Name: left, top, wide, high in the picture; and what it shows in metres, from the middle out and from the ground up.
# Above a tree the picture stays empty: from far off Roblox takes a small copy, in which the trunks of the row above would
# hang over the crown as a row of dashes. Above the top row comes the lowest one.
CELLS = {
    'Oak1': (0, 16, 256, 240), 'Oak2': (256, 16, 256, 240), 'Oak3': (512, 16, 256, 240), 'Willow1': (768, 16, 256, 240),
    'Poplar1': (0, 272, 128, 496), 'Poplar2': (128, 272, 128, 496), 'Apple1': (256, 264, 256, 184), 'Apple2': (512, 264, 256, 184), 'Willow2': (768, 272, 256, 240),
    'Bush1': (256, 464, 256, 144), 'Bush2': (512, 464, 256, 144), 'Hedge1': (256, 608, 213, 160), 'Hedge2': (480, 608, 213, 160),
    'Low1': (768, 512, 213, 92), 'Low2': (768, 608, 213, 92),
}
WIDE = {'Oak1': 10.4, 'Oak2': 9, 'Oak3': 11.4, 'Willow1': 9, 'Willow2': 9, 'Poplar1': 3.9, 'Poplar2': 3.6, 'Apple1': 6.0, 'Apple2': 6.0, 'Bush1': 4.2, 'Bush2': 5.0, 'Hedge1': 4.0, 'Hedge2': 4.0, 'Low1': 4.0, 'Low2': 4.0}
WOOD = (0, 784, 1024, 240)      # a wood's edge, 44 metres of it
WOOD_HIGH = 44 * WOOD[3] / WOOD[2]


def box(name):
    x, y, w, h = CELLS[name]
    return WIDE[name], WIDE[name] * h / w


def cell(at):
    x, y, w, h = at
    return ((x + 1) / SIZE, (y + 1) / SIZE, (x + w - 1) / SIZE, (y + h - 1) / SIZE)


def stand(h, middle, right, wide, high, at):
    """A card with a side for each eye. It looks out and not up: what looks up mirrors the sun behind it, and turns white."""
    a, b, c, d = at
    for side in (1, -1):
        out = np.cross(right * side, [0, 1, 0])
        h.card(middle, right * side * wide, (0, high, 0), at if side == 1 else (c, b, a, d), unit(out * 0.8 + np.array([0, 0.5, 0])), both=False)


def crown(h, high, wide, at):
    """A card that the game turns to the eye, lit as the round crown is that it shows: brighter toward the sun, darker away
    from it, and dark where the sun is behind it."""
    a, b, c, d = at
    half = (a + c) / 2

    def normal(p):
        t = np.radians(65) * p[0] / (wide / 2)
        return unit([np.sin(t) * 0.8, 0.35 + 0.2 * p[1] / high, np.cos(t) * 0.8])

    for end, mine in ((-1, (a, b, half, d)), (1, (half, b, c, d))):
        h.card((end * wide / 4, high / 2 - 0.15, 0), (wide / 2, 0, 0), (0, high, 0), mine, normal, both=False)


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
        if name.startswith(('Hedge', 'Low')):
            # Longer than its place, and a little askew: the next one goes through it, and the hedge has no gaps.
            stand(h, (0, high / 2 - 0.15, 0), unit([1.0, 0, 0.05]), wide * 1.18, high, cell(CELLS[name]))
        else:
            crown(h, high, wide, cell(CELLS[name]))
        out[name + 'Far'] = h
    h = Heap('far')
    stand(h, (0, WOOD_HIGH / 2 - 0.3, 0), np.array([1.0, 0, 0]), 44, WOOD_HIGH, cell(WOOD))
    out['WoodFar'] = h
    out['PylonFar'] = pylon()
    for k in (1, 2):
        out[f'Bale{k}Far'] = bale(40 + k, n=8, far=True)['Straw']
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
    sheet.paste(shoot(copies, 44, WOOD_HIGH, WOOD[2:]), WOOD[:2])
    a = np.asarray(bleed(sheet)).astype(np.float32) * np.float32([DARK, DARK, DARK, 1])
    Image.fromarray(a.astype(np.uint8), 'RGBA').save(f'{out}/far.png')


if __name__ == '__main__':
    draw(*sys.argv[1:3])
