"""What shells leave on a plate: a hole, a gouge, a shell that stuck, the star of a burst.   python3 marks.py ../marks.glb

Drawn by rule, not by hand. The rest of the picture is clear, so a mark has no edge.
"""
import os, sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from forge import *

SIZE = 512
WIDE = {"Hole": 0.17, "Gouge": 0.22, "Stuck": 0.14, "Blast": 0.42}    # metres from its middle to its edge


def noise(seed, cells, octaves=4):
    """Even noise from 0 to 1 over the picture."""
    luck, made, share, total = np.random.default_rng(seed), np.zeros((SIZE, SIZE)), 1, 0
    for _ in range(octaves):
        grid = luck.random((cells + 1, cells + 1))
        t = np.linspace(0, cells, SIZE, endpoint=False)
        i, f = t.astype(int), t % 1
        f = f * f * (3 - 2 * f)
        a = grid[i][:, i] * (1 - f) + grid[i][:, i + 1] * f
        b = grid[i + 1][:, i] * (1 - f) + grid[i + 1][:, i + 1] * f
        made += share * (a * (1 - f[:, None]) + b * f[:, None])
        total += share
        share, cells = share / 2, cells * 2
    return made / total


def step(v, low, high):
    t = np.clip((v - low) / (high - low), 0, 1)
    return t * t * (3 - 2 * t)


def round_noise(seed, angle, waves):
    luck = np.random.default_rng(seed)
    made = np.zeros_like(angle)
    for k in range(1, waves):
        made += luck.normal() * np.cos(k * angle + luck.random() * 6.3) / k**0.7
    return made / np.abs(made).max()


def drawn(name, wide):
    """Height in metres, color, how much is covered, how rough, how much is metal."""
    y, x = np.meshgrid(np.linspace(wide, -wide, SIZE), np.linspace(-wide, wide, SIZE), indexing="ij")
    r, angle = np.hypot(x, y), np.arctan2(y, x)
    fine, coarse = noise(3, 40), noise(5, 7)
    rag = round_noise(7, angle, 14)
    rays = np.clip(round_noise(11, angle, 40) + 0.2, 0, 1)
    bright, dark, rust, soot = (np.array(c) for c in ((0.50, 0.48, 0.45), (0.10, 0.095, 0.09), (0.115, 0.048, 0.022), (0.012, 0.011, 0.010)))
    if name == "Hole":
        hole = r + 0.004 * rag
        high = 0.013 * np.exp(-((hole - 0.036) / 0.009) ** 2) * (0.7 + 0.5 * rag) + 0.004 * np.exp(-((r - 0.07) / 0.03) ** 2)
        bare, edge, black = step(hole, 0.066 + 0.012 * coarse, 0.052), step(r + 0.02 * rag + 0.02 * coarse, 0.105, 0.085), step(hole, 0.029, 0.026)
        smoke = 0.75 * step(r, 0.165, 0.05) * (0.5 + 0.5 * rays)
    elif name == "Stuck":
        high = 0.010 * np.exp(-((r - 0.045) / 0.010) ** 2) * (0.8 + 0.4 * rag)
        bare, edge, black = step(r + 0.006 * rag, 0.068, 0.056), step(r + 0.015 * rag + 0.01 * coarse, 0.088, 0.074), step(np.abs(r - 0.029), 0.004, 0.001)
        smoke = 0.35 * step(r, 0.13, 0.06)
    elif name == "Gouge":
        # Deepest where it came in, at the left, and thrown out to the right.
        along = np.clip((x + 0.15) / 0.30, 0, 1)
        half = 0.020 * np.sqrt(np.clip(np.sin(np.pi * along**0.6), 0, 1)) + 1e-4
        off = np.abs(y + 0.003 * rag) / half
        inside = step(off, 1.15, 0.9) * (np.abs(x) < 0.15)
        high = 0.006 * np.exp(-((off - 1.25) / 0.3) ** 2) * (np.abs(x) < 0.15) - 0.004 * inside
        bare, edge = inside, step(np.hypot(x / 1.6, y) + 0.012 * rag + 0.02 * coarse, 0.092, 0.075) * step(np.abs(y + 0.03 * (coarse - 0.5) + 0.006 * rag), 0.055, 0.03)
        black = np.zeros_like(r)
        smoke = 0.3 * step(np.hypot(x / 1.8, y), 0.11, 0.03)
        bare = np.clip(bare * (0.75 + 0.25 * np.sin(y * 1800)), 0, 1)
    else:
        luck = np.random.default_rng(2)
        high, bare = -0.004 * step(r, 0.05, 0.0), step(r + 0.01 * rag, 0.058, 0.03) * 0.8
        for _ in range(150):
            a, d, size = luck.random() * 6.3, 0.05 + 0.33 * luck.random() ** 1.3, luck.uniform(0.002, 0.006)
            stretch = np.hypot((x - d * math.cos(a)) * math.cos(a) + (y - d * math.sin(a)) * math.sin(a), 2.2 * (-(x - d * math.cos(a)) * math.sin(a) + (y - d * math.sin(a)) * math.cos(a)))
            pit = step(stretch, size * 1.8, size)
            high, bare = high - 0.0015 * pit, np.maximum(bare, pit * luck.uniform(0.5, 1))
        edge = np.maximum(step(r + 0.03 * rag + 0.03 * coarse, 0.12, 0.09), bare)
        black = np.zeros_like(r)
        smoke = 0.92 * step(r - 0.12 * rays, 0.30, 0.04)
    color = np.broadcast_to(rust, (SIZE, SIZE, 3)) * (0.7 + 0.8 * fine[..., None])
    color = color * (1 - bare[..., None]) + (bright * (0.55 + 0.7 * fine[..., None])) * bare[..., None]
    covered = np.maximum(edge, bare)
    whole = 1 - (1 - covered) * (1 - smoke)
    color = (color * (covered * (1 - 0.55 * smoke))[..., None] + soot * (whole - covered * (1 - 0.55 * smoke))[..., None]) / np.maximum(whole, 1e-3)[..., None]
    color = color * (1 - black[..., None]) + 0.003 * black[..., None]
    # Roblox keeps few steps of how much is covered, and a soft rim would show each as a line: so it is grain.
    grain = 0.6 * noise(21, 128) + 0.4 * np.random.default_rng(22).random((SIZE, SIZE))
    whole = np.clip(whole + 1.5 * (grain - grain.mean()) * np.sqrt(whole * (1 - whole)) * 2, 0, 1)
    whole = np.maximum(whole, black) * step(np.maximum(np.abs(x), np.abs(y)), wide, wide * 0.93)
    metal = bare * (1 - black) * 0.9
    rough = 0.8 - 0.4 * bare * (1 - black)
    high = high + 0.0012 * (fine - 0.5) * edge
    return high, color, whole, rough, metal


def normal_of(high, wide):
    step_ = 2 * wide / SIZE
    dy, dx = np.gradient(high, step_)
    n = np.dstack([-dx, dy, np.ones_like(dx)])
    return n / np.linalg.norm(n, axis=2, keepdims=True) * 0.5 + 0.5


def patch(name, wide, high, corner):
    """A round sheet on the plate, as high as the picture says, its rim under the skin."""
    bm = bmesh.new()
    uv = bm.loops.layers.uv.new("UVMap")
    rings, n = [0.10, 0.19, 0.25, 0.32, 0.45, 0.7, 1.0], 24
    at = lambda f, k: (f * wide * 0.99 * math.cos(2 * math.pi * k / n), f * wide * 0.99 * math.sin(2 * math.pi * k / n))
    lift = lambda x, y: max(float(high[min(int((1 - y / wide) / 2 * SIZE), SIZE - 1), min(int((1 + x / wide) / 2 * SIZE), SIZE - 1)]), 0) + 0.003

    def corner_at(f, k):
        x, y = at(f, k)
        return bm.verts.new((x, y, -0.002 if f == 1 else lift(x, y)))

    middle = bm.verts.new((0, 0, lift(0, 0)))
    loops = [[corner_at(f, k) for k in range(n)] for f in rings]
    for k in range(n):
        bm.faces.new((middle, loops[0][k], loops[0][(k + 1) % n]))
    for a, b in zip(loops, loops[1:]):
        for k in range(n):
            bm.faces.new((a[k], b[k], b[(k + 1) % n], a[(k + 1) % n]))
    for f in bm.faces:
        for loop in f.loops:
            loop[uv].uv = ((corner[0] + (1 + loop.vert.co.x / wide) / 2) / 2, (corner[1] + (1 + loop.vert.co.y / wide) / 2) / 2)
    if name == "Stuck":
        # The shell's foot, which looks out of the plate.
        plug = tube([(0.0, 0.026), (0.016, 0.026), (0.019, 0.022), (0.019, 0.0)], 16, "z", cap=False)
        shell = bpy.data.meshes.new("plug")
        plug.to_mesh(shell)
        first = len(bm.faces)
        bm.from_mesh(shell)
        bm.faces.ensure_lookup_table()
        for f in bm.faces[first:]:
            for loop in f.loops:
                loop[uv].uv = ((corner[0] + (1 + 0.050 / wide * math.cos(loop.vert.index)) / 2) / 2, (corner[1] + (1 + 0.050 / wide * math.sin(loop.vert.index)) / 2) / 2)
        plug.free()
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    mesh.polygons.foreach_set("use_smooth", [True] * len(mesh.polygons))
    ob = bpy.data.objects.new(name, mesh)
    bpy.context.scene.collection.objects.link(ob)
    return ob


def main():
    fresh()
    keep = "/tmp/marks"
    whole = {"color": np.zeros((2 * SIZE, 2 * SIZE, 3)), "normal": np.zeros((2 * SIZE, 2 * SIZE, 3)), "covered": np.zeros((2 * SIZE,) * 2), "rough": np.zeros((2 * SIZE,) * 2), "metal": np.zeros((2 * SIZE,) * 2)}
    obs = []
    for (name, wide), corner in zip(WIDE.items(), ((0, 0), (1, 0), (0, 1), (1, 1))):
        high, color, covered, rough, metal = drawn(name, wide)
        part = (slice((1 - corner[1]) * SIZE, (2 - corner[1]) * SIZE), slice(corner[0] * SIZE, (corner[0] + 1) * SIZE))
        for key, value in (("color", color), ("covered", covered), ("rough", rough), ("metal", metal), ("normal", normal_of(high, wide))):
            whole[key][part] = value
        obs.append(patch(name, wide, high, corner))
    wear(obs, dressed(pictures(whole, keep, "marks")))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(keep, "marks.blend"))
    export(obs, sys.argv[1])


if __name__ == "__main__":
    main()
