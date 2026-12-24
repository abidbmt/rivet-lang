"""land.py <out folder>: the islands one flies over, each another: their shape (land.glb), their ground from above
(land-1.jpg to land-3.jpg), and where they lie (islands.txt, for world.rivet). Metres; x to the east, z to the south."""
import io, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from scipy.spatial import Delaunay
from solid import write_glb

STUD = .28
PICTURE = 4096
# The sea's colour, as world.rivet has it: the shallows end in it.
SEA = np.array([22, 58, 82.])


def noise(shape, cells, dice, octaves=5, rough=.5, ridged=False):
    h, w = shape
    out, much = np.zeros(shape, np.float32), 0
    for o in range(octaves):
        n = max(2, int(cells * 2 ** o))
        if n > min(h, w):
            break
        grid = dice.random((n + 3, n + 3)).astype(np.float32)
        a = np.asarray(Image.fromarray(grid).resize((w, h), Image.BICUBIC))
        if ridged:
            a = 1 - np.abs(a * 2 - 1) * 1.6
        k = rough ** o
        out += a * k
        much += k
    return out / much


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Island:
    """`wide`: how many metres its square is across. `form(x, z, dice)`: how much land there is, 1 inside to 0 outside."""

    def __init__(self, name, at, wide, high, form, seed, peaks=1.0, green=1.0, points=5000, field=None):
        self.__dict__.update(locals())

    def heights(self, n):
        dice = np.random.default_rng(self.seed)
        z, x = np.mgrid[-1:1:n * 1j, -1:1:n * 1j].astype(np.float32)
        wx = (noise((n, n), 3, dice, 8, .62) - .5) * .66
        wz = (noise((n, n), 3, dice, 8, .62) - .5) * .66
        land = self.form(x + wx, z + wz)
        land = land + (noise((n, n), 9, dice, 7, .6) - .5) * .5 * smooth(land, -.32, .02) - .22 * (1 - smooth(land, -.32, .02))
        edge = np.clip(1.0 - np.maximum(np.abs(x), np.abs(z)), 0, .12) / .12
        land = land * smooth(edge, 0, 1) - (1 - smooth(edge, 0, 1)) * .3
        ridge = noise((n, n), 3.2, dice, 7, .52, True)
        roll = noise((n, n), 5, dice, 6, .5)
        up = smooth(land, .10, .95)
        rise = land.clip(-1, .16) * 170
        if self.field:
            fx, fz, half, broad = self.field
            away = np.hypot(np.clip(np.abs(x * self.wide / 2 - fx) - half, 0, None), np.clip(np.abs(z * self.wide / 2 - fz) - broad, 0, None))
            up = up * (.05 + .95 * smooth(away + (roll - .5) * 900, 300, 2600))
        h = rise + up * self.high * (.22 + .95 * self.peaks * np.clip(ridge, 0, 1.2) ** 1.7 + .30 * (roll - .5))
        # Rivers cut in: where the ground lies lower than what is around.
        low = gaussian_filter(h, n / 60)
        h = np.where(h > 6, h - np.clip(low - h, 0, 60) * .55, h)
        if self.field:
            # The airfield's plain.
            fx, fz, half, broad = self.field
            k = 1 - smooth(away, 0, 700)
            h = h * (1 - k) + 9 * k
        return h


def oval(ax, az, turn=0, x0=0, z0=0, soft=.55):
    c, s = math.cos(turn), math.sin(turn)
    def f(x, z):
        x, z = x - x0, z - z0
        r = np.hypot((x * c + z * s) / ax, (z * c - x * s) / az)
        return 1 - smooth(r, 1 - soft, 1.15) * 1.12
    return f


def both(*forms):
    return lambda x, z: np.maximum.reduce([f(x, z) for f in forms])


def ring(r0, thick, gap):
    def f(x, z):
        r, a = np.hypot(x, z), np.arctan2(z, x)
        k = 1 - smooth(np.abs(r - r0) / thick, .3, 1.2) * 1.12
        return k * (1 - np.exp(-((a - gap) / .25) ** 2))
    return f


# Places in metres from where one starts; the first is the large one with the airfield. The map comes again after 72 km.
FIELD = (-4300, 1500, 1750, 330)
ISLANDS = [
    Island('Haven', (6200, -10500), 15000, 1150, both(oval(.62, .42, .35, .16, -.10), oval(.42, .26, -.1, -.46, .20)), 4, 1.0, 1.0, 9500, FIELD),
    Island('Cone', (-7600, -7200), 5200, 980, lambda x, z: 1.05 - np.hypot(x, z) * 1.55, 12, .5, .55, 5000),
    Island('Spine', (-3500, -18500), 8000, 560, oval(.80, .20, .9), 23, 1.1, .9, 5500),
    Island('Ring', (-10500, 5200), 4600, 95, ring(.55, .20, 2.2), 31, .4, 1.1, 4200),
    Island('Flat', (5200, 5600), 5600, 85, oval(.70, .55, .2), 45, .35, 1.2, 4200),
    Island('Twins', (15800, 5200), 6400, 720, both(oval(.38, .34, 0, -.38, -.18), oval(.40, .30, .5, .36, .22)), 52, 1.0, .9, 5200),
    Island('Teeth', (-1700, -4300), 3000, 170, both(oval(.24, .15, .6, -.45, -.2, .7), oval(.30, .2, -.3, .05, .1, .7), oval(.17, .13, 0, .5, -.38, .7), oval(.12, .10, 0, .42, .5, .7)), 66, 1.2, .5, 3600),
    Island('Moor', (-19500, -13500), 7600, 330, oval(.66, .62, 0), 71, .5, .75, 5000),
    Island('Hook', (-3000, 14500), 6200, 420, both(oval(.62, .20, .2, -.05, -.30), oval(.20, .52, .1, .42, .10)), 88, .9, 1.0, 5000),
]
# Which picture each lies in, and where on it: x, y and side as shares of the picture.
LAYOUT = dict(Haven=(1, 0, 0, 1), Cone=(2, 0, 0, .5), Spine=(2, .5, 0, .5), Moor=(2, 0, .5, .5), Twins=(2, .5, .5, .5),
              Ring=(3, 0, 0, .5), Flat=(3, .5, 0, .5), Teeth=(3, 0, .5, .5), Hook=(3, .5, .5, .5))


def paint(isle, h, n):
    """The ground from above. `h` at a quarter of the picture's side."""
    dice = np.random.default_rng(isle.seed + 1000)
    m = h.shape[0]
    step = isle.wide / m
    gz, gx = np.gradient(gaussian_filter(h, .7), step)
    steep = np.hypot(gx, gz)
    up = lambda a: np.asarray(Image.fromarray(a.astype(np.float32)).resize((n, n), Image.BICUBIC))
    H, S = up(h), up(steep)
    fine = noise((n, n), isle.wide / 90, dice, 5, .6) - .5
    mid = noise((n, n), isle.wide / 700, dice, 5, .55) - .5
    big = noise((n, n), isle.wide / 2600, dice, 4) - .5
    c3 = lambda *v: np.array(v, np.float32)
    grass, dry, wood, rock, sand, snow = c3(92, 108, 58), c3(142, 134, 86), c3(38, 58, 34), c3(112, 106, 98), c3(206, 190, 150), c3(236, 240, 244)
    dryness = np.clip(.45 - .45 * isle.green + H / 1500 + big * 1.2 + .25, 0, 1)[..., None]
    col = grass * (1 - dryness) + dry * dryness
    # Woods: in patches, on slopes not too steep, thinner higher up. Their edge is ragged, and each crown a dot.
    w = smooth(mid * 1.5 + big * .9 + fine * .5 + .10 * isle.green - np.maximum(H - 620, 0) / 700 - np.maximum(12 - H, 0) / 30, .05, .13) * (1 - smooth(S, .75, 1.05))
    crowns = noise((n, n), isle.wide / 22, dice, 2, .7) - .5
    col = col * (1 - w[..., None]) + (wood * (1 + crowns[..., None] * 1.1)) * w[..., None]
    # Fields on low, even ground: strips of other greens and yellows.
    if isle.green >= .9:
        cell = 210 / isle.wide * n
        t = dice.random() * 1.2
        yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
        a, b = (xx * math.cos(t) + yy * math.sin(t)) / cell + big * 2.2, (yy * math.cos(t) - xx * math.sin(t)) / (cell * .62) + mid * .5
        ia, ib = np.floor(a), np.floor(b)
        tone = np.modf(np.abs(np.sin(ia * 127.1 + ib * 311.7) * 43758.5))[0]
        kinds = np.array([[118, 126, 62], [168, 152, 88], [86, 104, 50], [146, 120, 80], [186, 170, 104], [104, 118, 66]], np.float32)
        f = kinds[(tone * 5.99).astype(int)]
        edge = np.minimum(np.minimum(a - ia, 1 - a + ia) * cell, np.minimum(b - ib, 1 - b + ib) * cell * .62)
        f = f * (1 - .5 * (1 - smooth(edge, .6, 2.6)))[..., None] * (1 + .10 * np.sin((b * 14 if True else a) * math.tau))[..., None]
        flat = (1 - smooth(S, .07, .14)) * smooth(H, 7, 14) * (1 - smooth(H, 150, 260)) * smooth(big + mid * .6, -.34, -.24) * (1 - w)
        col = col * (1 - flat[..., None]) + f * flat[..., None]
        # Villages: bright roofs where fields are, a road between.
        spots = np.argwhere((h > 12) & (h < 120) & (steep < .06))
        im, roofs = Image.new('L', (n, n), 0), Image.new('RGB', (n, n))
        pen, tile = ImageDraw.Draw(im), ImageDraw.Draw(roofs)
        k, last = n / isle.wide, None
        for v in (spots[dice.choice(len(spots), max(3, int(isle.wide / 900)), replace=False)] if len(spots) > 50 else []):
            cy, cx = v * n / m
            if last is not None and math.hypot(cx - last[0], cy - last[1]) < 3800 * k:
                bow = dice.uniform(-.2, .2, 2) * (cx - last[0], cy - last[1])
                p = [((1 - u) ** 2 * last[0] + 2 * u * (1 - u) * ((cx + last[0]) / 2 + bow[1]) + u * u * cx, (1 - u) ** 2 * last[1] + 2 * u * (1 - u) * ((cy + last[1]) / 2 - bow[0]) + u * u * cy) for u in np.linspace(0, 1, 20)]
                if min(H[int(np.clip(b, 0, n - 1)), int(np.clip(a, 0, n - 1))] for a, b in p) > 4:
                    pen.line(p, fill=200, width=max(1, round(8 * k))); tile.line(p, fill=(150, 144, 132), width=max(1, round(8 * k)) + 2)
            last = (cx, cy)
            for _ in range(int(dice.uniform(60, 190))):
                a, d = dice.uniform(0, math.tau), abs(dice.normal(0, 170)) * k
                px, py = cx + math.cos(a) * d, cy + math.sin(a) * d
                if not (0 < px < n and 0 < py < n) or H[int(py), int(px)] < 5:
                    continue
                s, l = dice.uniform(4, 7) * k, dice.uniform(6, 12) * k
                box = (px - l, py - s, px + l, py + s) if dice.random() < .5 else (px - s, py - l, px + s, py + l)
                pen.rectangle(box, fill=235)
                tile.rectangle(box, fill=tuple(int(q) for q in np.array([(168, 92, 66), (186, 180, 170), (150, 104, 84), (120, 118, 118)][dice.integers(4)]) * dice.uniform(.85, 1.15)))
        a = np.asarray(im, np.float32)[..., None] / 255
        col = col * (1 - a) + np.asarray(roofs, np.float32) * a
    k = smooth(S + fine * .5, .62, .95)[..., None]
    col = col * (1 - k) + rock * (1 + (fine * .9 + mid * .4)[..., None]) * k
    k = (smooth(H + mid * 260 + fine * 90, 830, 960) * (1 - smooth(S, .9, 1.3)))[..., None]
    col = col * (1 - k) + snow * k
    beach = (1 - smooth(H + fine * 5, 2.2, 5.5)) * (1 - smooth(S, .30, .55))
    col = col * (1 - beach[..., None]) + sand * (1 + fine[..., None] * .2) * beach[..., None]
    col = col * (1 + fine[..., None] * .34 + mid[..., None] * .22)
    # What the mesh is too coarse for: small slopes, lit from the south-west and shaded in the gullies.
    small = H - up(gaussian_filter(h, 5)) + fine * 5
    sz, sx = np.gradient(small, isle.wide / n)
    col = col * np.clip(1 + (-sx * .5 + sz * .7) * .9 + np.clip(small, -30, 20) / 130, .45, 1.4)[..., None]
    if isle.field:
        col = airfield(isle, col, n)
    # Under water: sand that shows through, greener and then as dark as the sea.
    deep = np.clip(-H, 0, None)
    clear = c3(96, 176, 168)
    a, b = np.exp(-deep / 2.2)[..., None], np.exp(-(deep / 11) ** 1.5)[..., None]
    water = SEA * (1 - b) + (clear * (1 - a) + sand * .95 * a) * b * (1 + mid[..., None] * .3 * b)
    foam = np.exp(-((H + .5 + fine * 3.0) / .55) ** 2) * .75
    water = water * (1 - foam[..., None]) + 236 * foam[..., None]
    wet = smooth(-H, -.4, .4)[..., None]
    return np.clip(col * (1 - wet) + water * wet, 0, 255).astype(np.uint8)


def airfield(isle, col, n):
    fx, fz, half, broad = isle.field
    im = Image.fromarray(np.clip(col, 0, 255).astype(np.uint8))
    pen = ImageDraw.Draw(im)
    k = n / isle.wide
    q = lambda x, z: ((x + isle.wide / 2) * k, (z + isle.wide / 2) * k)
    box = lambda x0, z0, x1, z1, c: pen.rectangle((*q(x0, z0), *q(x1, z1)), fill=c)
    # Mown grass around it, its edge soft.
    lawn = Image.new('L', im.size, 0)
    ImageDraw.Draw(lawn).rounded_rectangle((*q(fx - half * .95, fz - 210), *q(fx + half * .95, fz + 300)), radius=60 * k, fill=255)
    im.paste((106, 122, 66), mask=lawn.filter(ImageFilter.GaussianBlur(12 * k)))
    pen = ImageDraw.Draw(im)
    grey, light = (92, 94, 96), (124, 126, 126)
    box(fx - 1500, fz - 30, fx + 1500, fz + 30, grey)                    # the runway, 3 km by 60 m
    box(fx - 1500, fz + 168, fx + 1500, fz + 192, light)                 # what one rolls along beside it
    for x in (-1490, -700, 100, 900, 1466):
        box(fx + x, fz + 28, fx + x + 24, fz + 170, light)
    box(fx - 380, fz + 190, fx + 520, fz + 250, (140, 140, 138))
    return np.asarray(im, np.float32)


def mesh(isle, h):
    """Corners where the ground bends, at the shore and here and there; none in deep water."""
    dice = np.random.default_rng(isle.seed + 7)
    m = h.shape[0]
    g = gaussian_filter(h, 2)
    bend = np.abs(np.gradient(np.gradient(g, axis=0), axis=0)) + np.abs(np.gradient(np.gradient(g, axis=1), axis=1))
    depth = distance_transform_edt(g < -14) * isle.wide / m
    on = depth < 60
    shore = np.exp(-(g / 5) ** 2)
    p = (np.minimum(bend / np.percentile(bend[g > 0], 97), 1.5) * (g > 0) + .10 + shore * .8 * (g < 8)) * on
    p[0] = p[-1] = 0; p[:, 0] = p[:, -1] = 0
    # Spread evenly at each density: a jittered pick along the running sum of blocks.
    flat = p.ravel() / p.sum()
    pick = dice.choice(m * m, isle.points * 3, replace=False, p=flat)
    keep, taken = [], np.zeros((m, m), bool)
    for i in pick:
        y, x = divmod(int(i), m)
        r = max(1, int(1.2 / math.sqrt(p[y, x] + .02) * m / 1024 * 2.0))
        if not taken[max(0, y - r):y + r + 1, max(0, x - r):x + r + 1].any():
            taken[y, x] = True
            keep.append((x, y))
        if len(keep) >= isle.points:
            break
    q = np.array(keep, float)
    if isle.field:
        # The runway stays even.
        fx, fz, half, broad = isle.field
        k = m / isle.wide
        inside = (np.abs(q[:, 0] / k - isle.wide / 2 - fx) < 1560) & (np.abs(q[:, 1] / k - isle.wide / 2 - fz) < 270)
        q = q[~inside]
        grid = [((fx + x + isle.wide / 2) * k, (fz + z + isle.wide / 2) * k) for x in np.linspace(-1560, 1560, 14) for z in (-270, -60, 60, 270)]
        q = np.vstack([q, grid])
    tris = Delaunay(q).simplices
    y = map_coordinates(g, [q[:, 1], q[:, 0]], order=1)
    peak = map_coordinates(h, [q[:, 1], q[:, 0]], order=1)
    y = np.where(y > 25, peak, y)
    if isle.field:
        inside = (np.abs(q[:, 0] / k - isle.wide / 2 - fx) < 1570) & (np.abs(q[:, 1] / k - isle.wide / 2 - fz) < 280)
        y[inside] = 9
    good = (y[tris].max(1) > -13.5) & (depth[q[tris, 1].astype(int), q[tris, 0].astype(int)].max(1) < 60)
    tris = tris[good]
    # What lies under water is drawn as a skin just over the sea, half a metre up and sinking to its edge.
    lift = np.where(y < .6, .6 - np.clip((-y - 9) / 5, 0, 1) * .9, y)
    places = np.c_[(q[:, 0] / m - .5) * isle.wide, lift, (q[:, 1] / m - .5) * isle.wide]
    used, back = np.unique(tris, return_inverse=True)
    return places[used], back.reshape(tris.shape), q[used] / m


def main(out):
    size = 1024
    sheets = {k: np.zeros((PICTURE, PICTURE, 3), np.uint8) for k in (1, 2, 3)}
    solids, lines = [], []
    for isle in ISLANDS:
        sheet, sx, sy, side = LAYOUT[isle.name]
        n = int(PICTURE * side)
        h = isle.heights(size)
        x, y = int(sx * PICTURE), int(sy * PICTURE)
        sheets[sheet][y:y + n, x:x + n] = paint(isle, h, n)
        v, f, uv = mesh(isle, h)
        print(isle.name, 'top', round(float(h.max())), 'm', len(f), 'triangles')
        solids.append(Plain(isle.name, v, f, np.c_[sx + uv[:, 0] * side, sy + uv[:, 1] * side]))
        lines.append(f'{isle.name} {sheet} {isle.at[0]} {isle.at[1]}')
    write_glb(os.path.join(out, 'land.glb'), solids, None, dict(Ground=dict(color=(.4, .45, .3, 1), rough=.95)), [])
    for k, im in sheets.items():
        Image.fromarray(im).save(os.path.join(out, f'land-{k}.jpg'), quality=82)
    open(os.path.join(out, 'islands.txt'), 'w').write('\n'.join(lines))


class Plain:
    """A mesh with its spots on the picture given, for write_glb. Small, since Roblox takes meshes to 2,048 studs: world.rivet draws
    it a hundred times larger."""
    kind = 'Ground'

    def __init__(self, name, v, f, uv):
        self.name, self.v, self.f, self.uv = name, v / 100, f, uv
        self.hinge = np.eye(4)

    def triangles(self):
        v, f = self.v, self.f
        face = np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]])
        turn = face[:, 1] < 0
        f = np.where(turn[:, None], f[:, ::-1], f)
        face = np.where(turn[:, None], -face, face)
        n = np.zeros_like(v)
        for k in range(3):
            np.add.at(n, f[:, k], face)
        n /= np.linalg.norm(n, axis=1)[:, None]
        return v, n, [(None, a, b) for a, b in self.uv], f.reshape(-1)


if __name__ == '__main__':
    main(sys.argv[1])
