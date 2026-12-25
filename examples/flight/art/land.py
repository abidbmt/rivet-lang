"""land.py <out folder>: the islands one flies over, each another: their shape (land.glb), their ground from above
(land-1.jpg to land-3.jpg), and where they lie (islands.txt, for world.rivet). Metres; x to the east, z to the south."""
import io, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from matplotlib.tri import LinearTriInterpolator, Triangulation
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates
from scipy.interpolate import LinearNDInterpolator
from scipy.spatial import Delaunay
from solid import write_glb

STUD = .28
PICTURE = 4096
# The sea's colour, as world.rivet has it: the shallows end in it.
SEA = np.array([12, 46, 74.])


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
# How many trees stand on each.
TREES = dict(Haven=20000, Cone=3000, Spine=6000, Ring=3500, Flat=4500, Twins=5500, Teeth=1500, Moor=3000, Hook=5500)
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
    grass, dry, wood, rock, sand, snow = c3(74, 92, 46), c3(116, 108, 66), c3(38, 58, 34), c3(88, 82, 75), c3(184, 168, 130), c3(206, 212, 220)
    dryness = np.clip(.45 - .45 * isle.green + H / 1500 + big * 1.2 + .25, 0, 1)[..., None]
    col = grass * (1 - dryness) + dry * dryness
    # Woods: in patches, on slopes not too steep, thinner higher up. Their edge is ragged, and each crown a dot.
    w = smooth(mid * 1.5 + big * .9 + fine * .5 + .10 * isle.green - np.maximum(H - 620, 0) / 700 - np.maximum(12 - H, 0) / 30, .05, .13) * (1 - smooth(S, .75, 1.05))
    crowns = noise((n, n), isle.wide / 22, dice, 2, .7) - .5
    isle.woods, isle.steep = w[::4, ::4], S[::4, ::4]
    isle.houses = []
    col = col * (1 - w[..., None]) + (wood * (1 + crowns[..., None] * 1.1)) * w[..., None]
    # Fields on low, even ground: strips of other greens and yellows.
    if isle.green >= .9:
        cell = 210 / isle.wide * n
        t = dice.random() * 1.2
        yy, xx = np.mgrid[0:n, 0:n].astype(np.float32)
        a, b = (xx * math.cos(t) + yy * math.sin(t)) / cell + big * 2.2, (yy * math.cos(t) - xx * math.sin(t)) / (cell * .62) + mid * .5
        ia, ib = np.floor(a), np.floor(b)
        tone = np.modf(np.abs(np.sin(ia * 127.1 + ib * 311.7) * 43758.5))[0]
        kinds = np.array([[96, 106, 50], [142, 126, 70], [70, 88, 40], [120, 98, 64], [156, 140, 82], [84, 98, 52]], np.float32)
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
                isle.houses.append((px / n, py / n, (box[2] - box[0]) / k, (box[3] - box[1]) / k))
                tile.rectangle(box, fill=tuple(int(q) for q in np.array([(168, 92, 66), (186, 180, 170), (150, 104, 84), (120, 118, 118)][dice.integers(4)]) * dice.uniform(.85, 1.15)))
        a = np.asarray(im, np.float32)[..., None] / 255
        col = col * (1 - a) + np.asarray(roofs, np.float32) * a
    k = smooth(S + fine * .5, .62, .95)[..., None]
    col = col * (1 - k) + rock * (1 + (fine * .6 + mid * .4)[..., None]) * k
    k = (smooth(H + mid * 260 + fine * 90, 830, 960) * (1 - smooth(S, .9, 1.3)))[..., None]
    col = col * (1 - k) + snow * k
    beach = (1 - smooth(H + fine * 5, 2.2, 5.5)) * (1 - smooth(S, .30, .55))
    col = col * (1 - beach[..., None]) + sand * (1 + fine[..., None] * .2) * beach[..., None]
    col = col * (1 + fine[..., None] * .34 + mid[..., None] * .22)
    # What the mesh is too coarse for: small slopes, lit from the south-west and shaded in the gullies.
    small = H - up(gaussian_filter(h, 5)) + fine * 5
    sz, sx = np.gradient(small, isle.wide / n)
    col = col * np.clip(1 + (-sx * .5 + sz * .7) * .55 + np.clip(small, -30, 20) / 180, .62, 1.18)[..., None]
    if isle.field:
        col = airfield(isle, col, n)
    # Under water: sand that shows through, greener and then as dark as the sea.
    deep = np.clip(-H, 0, None)
    clear = c3(96, 176, 168)
    a, b = np.exp(-deep / 2.2)[..., None], np.exp(-(deep / 6) ** 1.6)[..., None]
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
    isle.ground = LinearNDInterpolator(Delaunay(q), np.maximum(y, 0))
    good = (y[tris].max(1) > -13.5) & (depth[q[tris, 1].astype(int), q[tris, 0].astype(int)].max(1) < 60)
    tris = tris[good]
    # What lies under water is drawn as a skin just over the sea, half a metre up and sinking to its edge.
    lift = np.where(y < .6, .6 - np.clip((-y - 9) / 5, 0, 1) * .9, y)
    places = np.c_[(q[:, 0] / m - .5) * isle.wide, lift, (q[:, 1] / m - .5) * isle.wide]
    used, back = np.unique(tris, return_inverse=True)
    return places[used], back.reshape(tris.shape), q[used] / m


# The small picture trees and houses take their colours from: a square each.
SWATCHES = [(34, 56, 30), (44, 68, 34), (58, 78, 38), (30, 48, 32), (72, 88, 44), (170, 92, 66), (188, 180, 168), (150, 104, 84), (122, 120, 120), (214, 206, 190)]


def swatch(k):
    return (np.asarray(k) + .5) / len(SWATCHES)


def ground(places, tris):
    """How high the drawn ground is at a place: the triangle it stands on, not the smooth hill the triangles follow."""
    tri = Triangulation(places[:, 0], places[:, 2], tris)
    return LinearTriInterpolator(tri, places[:, 1]), tri


def growth(isle, places, tris, trees):
    """Trees and houses that stand on the ground, each a list of things alike: where, which way their corners face, their
    colours, and the triangles of one. A tree is a tapering crown of three sides, a house a box with a roof."""
    dice = np.random.default_rng(isle.seed + 40)
    high, _ = ground(places, tris)
    m = isle.woods.shape[0]
    # Trees by how thick the wood is there, and more of them at its edge.
    p = np.clip(isle.woods, 0, 1) ** 1.5
    edge = np.clip(p - gaussian_filter(p, 12), 0, 1)
    p = p * .5 + edge * 2.2

    def cleared(x, z):
        """The airfield stays free."""
        return isle.field and abs(x - isle.field[0]) < 1750 and -230 < z - isle.field[1] < 340

    if isle.field:
        gz, gx = (np.mgrid[0:m, 0:m] + .5) / m * isle.wide - isle.wide / 2
        gx, gz = gx - isle.field[0], gz - isle.field[1]
        p = p * (1 + 3 * np.exp(-np.hypot(np.clip(abs(gx) - 1500, 0, None), gz) / 1500)) * ~((abs(gx) < 1770) & (gz > -250) & (gz < 360))
    p = p.ravel()
    at = dice.choice(m * m, trees, p=p / p.sum())
    x = ((at % m + dice.random(trees)) / m - .5) * isle.wide
    z = ((at // m + dice.random(trees)) / m - .5) * isle.wide
    y = high(x, z).filled(-99)
    good = y > 4
    x, y, z = x[good], y[good], z[good]
    n = len(x)
    tall, wide, a = dice.uniform(9, 20, n), dice.uniform(3.2, 5.8, n), dice.uniform(0, 2.1, n)
    V, N = np.zeros((n, 4, 3)), np.zeros((n, 4, 3))
    for k in range(3):
        c, s = np.cos(a + k * math.tau / 3), np.sin(a + k * math.tau / 3)
        V[:, k] = np.c_[x + c * wide, y - 1, z + s * wide]
        N[:, k] = np.c_[c * .85, np.full(n, .5), s * .85]
    V[:, 3], N[:, 3] = np.c_[x, y + tall, z], (0, 1, 0)
    wood = V, N, np.repeat(swatch(dice.integers(0, 5, n))[:, None], 4, 1), np.array([(0, 3, 1), (1, 3, 2), (2, 3, 0)])

    # Every other house of those whose roofs the picture has.
    V, N, U = [], [], []
    for hx, hz, w, d in isle.houses[::2]:
        hx, hz = (hx - .5) * isle.wide, (hz - .5) * isle.wide
        if cleared(hx, hz):
            continue
        hy = high(hx, hz)
        if np.ma.is_masked(hy) or hy < 4:
            continue
        hy, wall, roof, w, d = float(hy) - 1, dice.uniform(4, 6.5), dice.uniform(2, 3.5), w / 2, d / 2
        turn = d > w
        w, d = max(w, d), min(w, d)
        c = lambda i, j, up: (hx + (j * d if turn else i * w), hy + up, hz + (i * w if turn else j * d))
        pale, tile = swatch(dice.choice([6, 9])), swatch(dice.choice([5, 5, 7, 8]))
        faces = [((-1, 1, 0), (1, 1, 0), (1, 1, wall), (-1, 1, wall), pale), ((1, -1, 0), (-1, -1, 0), (-1, -1, wall), (1, -1, wall), pale),
                 ((1, 1, 0), (1, -1, 0), (1, -1, wall), (1, 1, wall), pale), ((-1, -1, 0), (-1, 1, 0), (-1, 1, wall), (-1, -1, wall), pale),
                 ((-1, 1.15, wall), (1, 1.15, wall), (1, 0, wall + roof), (-1, 0, wall + roof), tile), ((1, -1.15, wall), (-1, -1.15, wall), (-1, 0, wall + roof), (1, 0, wall + roof), tile)]
        v, nn, u = [], [], []
        for *q, tone in faces:
            q = np.array([c(*r) for r in q], float)
            out = np.cross(q[1] - q[0], q[2] - q[0])
            if out @ (q.mean(0) - np.array([hx, hy + wall / 2, hz])) < 0:
                q, out = q[::-1], -out
            v.append(q); nn.append(np.repeat(out[None] / np.linalg.norm(out), 4, 0)); u.append(np.full(4, tone))
        V.append(np.concatenate(v)); N.append(np.concatenate(nn)); U.append(np.concatenate(u))
    one = np.concatenate([np.array([(0, 1, 2), (0, 2, 3)]) + 4 * k for k in range(6)])
    return [wood] + ([(np.array(V), np.array(N), np.array(U), one)] if V else [])


class Grown:
    """Some thousand trees or houses in one mesh, a hundred times smaller like the ground they stand on."""
    kind = 'Growth'

    def __init__(self, name, V, N, U, one):
        self.name, self.V, self.N, self.U, self.one = name, V / 100, N, U, one
        self.hinge = np.eye(4)

    def triangles(self):
        n, k = self.V.shape[:2]
        index = (self.one[None] + np.arange(n)[:, None, None] * k).reshape(-1)
        v = self.V.reshape(-1, 3)
        return v, self.N.reshape(-1, 3), [(None, a, .5) for a in self.U.reshape(-1)], index


# Two letters a height, in fifths of a metre. The quote, `<`, the backslash and the braces mean something in Rivet.
LETTERS = [chr(c) for c in range(35, 127) if chr(c) not in '<\\{}']
APART = 40
HEIGHTS = """-- Written by art/land.py: how high the drawn land stands, each 40 m. hills.rivet reads it.

-- `from`: how many points of the row are sea before its land begins. Two letters a height, in fifths of a metre.
pub struct Row {
    from: int
    heights: string
}

-- An island: where its middle lies from where one starts, and how wide its square is, in metres.
pub struct Table {
    name: string
    middle: Vector3
    wide: int
    rows: [Row]
}

pub let TABLES = [
"""


def table(isle):
    """The heights of the drawn land, 40 m apart, for heights.rivet: a row is where its land begins and its letters."""
    n = isle.wide // APART + 1
    # From the island's middle, in metres, to the mesh's own points, which count in squares of the shape.
    at = lambda x, z: isle.ground((x / isle.wide + .5) * 1024, (z / isle.wide + .5) * 1024)
    axis = np.arange(n) * APART - isle.wide / 2
    X, Z = np.meshgrid(axis, axis)
    fifths = np.round(np.nan_to_num(at(X, Z)) * 5).astype(int)
    rows = []
    for row in fifths:
        land = np.flatnonzero(row)
        first, last = (land[0], land[-1] + 1) if len(land) else (0, 0)
        rows.append(f'        Row(from: {first}, heights: "' + ''.join(LETTERS[v // len(LETTERS)] + LETTERS[v % len(LETTERS)] for v in row[first:last]) + '"),')
    # How far it is off between its points.
    dice = np.random.default_rng(3)
    x, z = dice.uniform(-.499, .499, (2, 40000)) * isle.wide
    real = np.nan_to_num(at(x, z))
    a, b = (x + isle.wide / 2) / APART, (z + isle.wide / 2) / APART
    i, j = np.minimum(a.astype(int), n - 2), np.minimum(b.astype(int), n - 2)
    a, b = a - i, b - j
    read = ((fifths[j, i] * (1 - a) + fifths[j, i + 1] * a) * (1 - b) + (fifths[j + 1, i] * (1 - a) + fifths[j + 1, i + 1] * a) * b) / 5
    off = np.abs(read - real)[real > 1]
    print('  table', n, 'wide, off by', *(f'{np.percentile(off, p):.1f}' for p in (50, 90, 99, 100)), 'm (half, 9 of 10, 99 of 100, most)')
    return f'    Table(name: "{isle.name}", middle: Vector3({isle.at[0]}, 0, {isle.at[1]}), wide: {isle.wide}, rows: [\n' + '\n'.join(rows) + '\n    ]),'


def main(out):
    size = 1024
    sheets = {k: np.zeros((PICTURE, PICTURE, 3), np.uint8) for k in (1, 2, 3)}
    solids, lines, grown, tables = [], [], [], []
    for isle in ISLANDS:
        sheet, sx, sy, side = LAYOUT[isle.name]
        n = int(PICTURE * side)
        h = isle.heights(size)
        x, y = int(sx * PICTURE), int(sy * PICTURE)
        sheets[sheet][y:y + n, x:x + n] = paint(isle, h, n)
        v, f, uv = mesh(isle, h)
        print(isle.name, 'top', round(float(h.max())), 'm', len(f), 'triangles')
        tables.append(table(isle))
        solids.append(Plain(isle.name, v, f, np.c_[sx + uv[:, 0] * side, sy + uv[:, 1] * side]))
        # In squares, so that Roblox draws those in sight, and none has more triangles than it takes.
        part = 0
        for V, N, U, one in growth(isle, v, f, TREES[isle.name]):
            square = np.floor(V.mean(1)[:, [0, 2]] / 3000).astype(int)
            for key in np.unique(square, axis=0):
                on = np.flatnonzero((square == key).all(1))
                for some in np.array_split(on, len(on) * len(one) // 15000 + 1):
                    part += 1
                    grown.append(Grown(f'{isle.name}_{part}', V[some], N[some], U[some], one))
        print('  trees', TREES[isle.name], 'houses', len(isle.houses))
        lines.append(f'{isle.name} {sheet} {isle.at[0]} {isle.at[1]}')
    write_glb(os.path.join(out, 'land.glb'), solids, None, dict(Ground=dict(color=(.4, .45, .3, 1), rough=.95)), [])
    write_glb(os.path.join(out, 'growth.glb'), grown, None, dict(Growth=dict(color=(1, 1, 1, 1), rough=.95)), [])
    print(len(grown), 'squares of trees,', sum(len(g.V) * len(g.one) for g in grown), 'triangles')
    Image.fromarray(np.repeat(np.repeat(np.array([SWATCHES], np.uint8), 16, 0), 16, 1)).save(os.path.join(out, 'growth.png'))
    for k, im in sheets.items():
        Image.fromarray(im).save(os.path.join(out, f'land-{k}.jpg'), quality=82)
    open(os.path.join(out, 'heights.rivet'), 'w').write(HEIGHTS + '\n'.join(tables) + '\n]\n')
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
