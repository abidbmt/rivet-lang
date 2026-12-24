"""Pictures of a vehicle without Roblox, to judge its shape and its surface.   python3 look.py <kept folder> <name> <out.png> [views...]"""
import math, os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import *

# Where the eye is, what it looks at, and how wide it sees, in degrees.
VIEWS = {
    "front": ((4.2, 5.7, 1.9), (0, 0.2, 1.25), 42),
    "back": ((-4.4, -5.9, 2.7), (0, 0.0, 1.2), 40),
    "side": ((-8.5, 0.0, 1.6), (0, 0.0, 1.2), 38),
    "right": ((8.5, 0.0, 1.6), (0, 0.0, 1.2), 38),
    "top": ((0.01, 0, 9), (0, 0, 1), 34),
    "low": ((1.9, 3.3, 0.7), (0.3, 0.9, 1.1), 48),
    "turret": ((1.9, 1.9, 3.0), (0, 0, 2.1), 42),
    "deck": ((-1.7, -3.2, 2.9), (0, -1.2, 1.4), 44),
    "nose": ((0.5, 4.2, 1.5), (0, 1.6, 1.1), 36),
    "far": ((60, 80, 4), (0, 0, 1.2), 5),
}


def main():
    kept, name, out = sys.argv[1:4]
    views = sys.argv[4:] or ["front", "back"]
    bpy.ops.wm.open_mainfile(filepath=os.path.join(kept, name + ".blend"))
    paths = [os.path.join(kept, f"{name}-{what}") for what in ("color.png", "normal.jpg", "rough.jpg")]
    paint = tuple(float(v) for v in os.environ.get("PAINT", "0.075,0.088,0.04").split(","))
    obs = [ob for ob in bpy.data.objects if ob.type == "MESH" and ob.name != "Armour"]
    if os.path.exists(paths[0]) and "DRAFT" not in os.environ:
        wear(obs, dressed(paths, paint))
    else:
        for kind, (color, rough, metal, _, _) in ((k, v) for k, v in KINDS.items() if k in bpy.data.materials):
            shader = next(n for n in bpy.data.materials[kind].node_tree.nodes if n.type == "BSDF_PRINCIPLED")
            shader.inputs["Base Color"].default_value = (*(paint if kind == "paint" else color), 1)
            shader.inputs["Roughness"].default_value, shader.inputs["Metallic"].default_value = rough, metal
    hub = bpy.data.objects["Wheel"]
    places = [V(p) for p in hub.get("places") or [(0.98, 1.3, 0.52), (-0.98, 1.3, 0.52), (0.98, -1.3, 0.52), (-0.98, -1.3, 0.52)]]
    turn = math.radians(float(os.environ.get("STEER", 0)))
    for i, p in enumerate(places):
        ob = hub if i == 0 else hub.copy()
        if i:
            bpy.context.scene.collection.objects.link(ob)
        ob.matrix_world = Matrix.Translation(p) @ Matrix.Rotation((0 if p.x > 0 else math.pi) + (turn if p.y > 1 else 0), 4, "Z") @ Matrix.Rotation(i * 0.7, 4, "X")
    if name == "heron":
        spare = hub.copy()
        bpy.context.scene.collection.objects.link(spare)
        lean = math.radians(20)
        spare.matrix_world = Matrix.Translation((-0.95 + 0.10 * math.sin(lean) - 0.15 * math.cos(lean) + 0.02, 0, 1.09 + 0.05)) @ Matrix.Rotation(math.pi, 4, "Z") @ Matrix.Rotation(-lean, 4, "Y")

    s = scene(int(os.environ.get("SAMPLES", 24)))
    s.cycles.use_denoising = True
    s.view_settings.view_transform = "AgX"
    world = bpy.data.worlds.new("sky")
    s.world = world
    world.use_nodes = True
    light = world.node_tree.nodes["Background"]
    light.inputs[0].default_value, light.inputs[1].default_value = (0.55, 0.68, 0.9, 1), 0.75
    sun = bpy.data.objects.new("sun", bpy.data.lights.new("sun", "SUN"))
    sun.data.energy, sun.data.angle, sun.data.color = 4.2, 0.01, (1, 0.93, 0.82)
    sun.rotation_euler = (math.radians(52), 0, math.radians(float(os.environ.get("SUN", 130))))
    s.collection.objects.link(sun)
    ground = bpy.data.objects.new("ground", bpy.data.meshes.new("ground"))
    bm = bmesh.new()
    bmesh.ops.create_grid(bm, size=200)
    fine = bmesh.ops.create_grid(bm, size=12, x_segments=500, y_segments=500)["verts"]
    from mathutils import noise as rough

    for v in fine:
        near = min(1, max(0, (11.5 - max(abs(v.co.x), abs(v.co.y))) / 3))
        ruts = -0.05 * max(0, 1 - abs(abs(v.co.x) - 0.98) / 0.22)
        v.co.z = 0.004 + near * (0.05 * rough.noise(v.co * 0.9) + 0.022 * rough.noise(v.co * 4) + 0.012 * rough.noise(v.co * 13) + ruts + 0.02)
    bm.to_mesh(ground.data)
    dirt = bpy.data.materials.new("dirt")
    dirt.use_nodes = True
    t = dirt.node_tree
    ramp, spots = t.nodes.new("ShaderNodeValToRGB"), t.nodes.new("ShaderNodeTexNoise")
    spots.inputs["Scale"].default_value, spots.inputs["Detail"].default_value = 900, 9
    ramp.color_ramp.elements[0].color, ramp.color_ramp.elements[1].color = (0.075, 0.055, 0.034, 1), (0.23, 0.18, 0.115, 1)
    ramp.color_ramp.elements[0].position, ramp.color_ramp.elements[1].position = 0.35, 0.68
    t.links.new(spots.outputs[0], ramp.inputs[0])
    t.links.new(ramp.outputs[0], t.nodes["Principled BSDF"].inputs["Base Color"])
    t.nodes["Principled BSDF"].inputs["Roughness"].default_value = 0.95
    ground.data.materials.append(dirt)
    ground.data.polygons.foreach_set("use_smooth", [True] * len(ground.data.polygons))
    s.collection.objects.link(ground)
    eye = bpy.data.objects.new("eye", bpy.data.cameras.new("eye"))
    s.collection.objects.link(eye)
    s.camera = eye
    s.render.resolution_x, s.render.resolution_y = (int(v) for v in os.environ.get("SIZE", "960x600").split("x"))
    s.render.image_settings.file_format = "PNG"
    from PIL import Image

    made = []
    for view in views:
        at, to, wide = VIEWS[view]
        eye.location, eye.data.angle = at, math.radians(wide)
        eye.rotation_euler = (V(to) - V(at)).to_track_quat("-Z", "Y").to_euler()
        s.render.filepath = f"/tmp/look-{view}.png"
        bpy.ops.render.render(write_still=True)
        made.append(Image.open(s.render.filepath).convert("RGB"))
    across = 1 if len(made) == 1 else 2
    w, h = made[0].size
    sheet_ = Image.new("RGB", (w * across, h * -(-len(made) // across)))
    for i, m in enumerate(made):
        sheet_.paste(m, (i % across * w, i // across * h))
    sheet_.save(out)


main()
