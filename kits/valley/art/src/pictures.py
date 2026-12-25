"""The valley's pictures, made from Poly Haven's: grounds and walls evenly bright, so that a shape's own colours show
through, and two roads whose edges are the field's own grass.   python3 pictures.py <Poly Haven's files> <folder>"""

import sys, numpy as np
from PIL import Image

PH, OUT = sys.argv[1:3]
SIZE = 1024
WIDE = 10.4         # metres the road's picture is wide, and long
LONG = 12.0
GREY = np.float32([0.21, 0.72, 0.07])


def light(x):
    return np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4).astype(np.float32)


def shown(x):
    return np.where(x <= 0.0031308, x * 12.92, 1.055 * np.clip(x, 1e-9, None) ** (1 / 2.4) - 0.055).astype(np.float32)


def read(name, what, size=SIZE):
    picture = Image.open(f'{PH}/{name}/{what}.jpg').convert('RGB').resize((size, size), Image.LANCZOS)
    return np.asarray(picture).astype(np.float32) / 255


def save(name, x):
    Image.fromarray((np.clip(x, 0, 1) * 255 + 0.5).astype(np.uint8).squeeze()).save(f'{OUT}/{name}.jpg', quality=88)


def smooth(x, size):
    """The large light and dark patches of a picture, which would show that it repeats."""
    small = Image.fromarray((np.clip(x, 0, 1) * 255).astype(np.uint8)).resize((size, size), Image.BOX)
    big = small.resize((x.shape[1], x.shape[0]), Image.BICUBIC)
    return np.asarray(big).astype(np.float32) / 255 + 1e-3


class Ground:
    """A picture's colours, bumps and roughness, its mean brightness set, as a tile that repeats."""

    def __init__(self, name, mean, keep=1.0, tint=(1, 1, 1), contrast=1.0, flat=4, bump=1.0, rough=(1.0, 0.0), size=SIZE):
        c = light(read(name, 'Diffuse', size))
        grey = (c @ GREY)[..., None]
        c = grey + (c - grey) * keep
        c = c / smooth(grey[..., 0], flat)[..., None] * grey.mean()
        middle = c.mean((0, 1))
        c = middle * (np.clip(c, 1e-4, None) / middle) ** contrast * np.float32(tint)
        self.color = c * mean / (c @ GREY).mean()
        v = (read(name, 'nor_gl', size) - 0.5) * 2
        v[..., :2] *= bump
        self.normal = v / np.linalg.norm(v, axis=-1, keepdims=True)
        self.rough = np.clip(read(name, 'Rough', size)[..., 0] * rough[0] + rough[1], 0, 1)

    def tiled(self, across, along):
        """Repeated so often over a new picture of the usual size."""
        i = (np.arange(SIZE) / SIZE * along * len(self.color)).astype(int) % len(self.color)
        j = (np.arange(SIZE) / SIZE * across * len(self.color)).astype(int) % len(self.color)
        for what in ('color', 'normal', 'rough'):
            setattr(self, what, getattr(self, what)[np.ix_(i, j)])
        return self

    def ploughed(self, furrows):
        """Turned over in furrows, none quite straight: their crests are dry and light, and it is dark between them."""
        y = np.arange(SIZE)[:, None] / SIZE
        bent = (noise(11, 3) - 0.5) * 0.5 + (noise(12, 24) - 0.5) * 0.55
        high = 0.5 + 0.5 * np.cos(2 * np.pi * (y * furrows + bent))
        high = high**0.8 * (0.75 + 0.25 * noise(13, 40))
        self.color = self.color * (0.52 + 0.75 * high)[..., None]
        steep = np.stack([np.roll(high, 1, k) - np.roll(high, -1, k) for k in (1, 0)], -1) * SIZE / 2 / (5 / 0.09)
        self.normal[..., 0] += steep[..., 0]
        self.normal[..., 1] -= steep[..., 1]
        self.normal /= np.linalg.norm(self.normal, axis=-1, keepdims=True)
        return self

    def save(self, name):
        save(name + '-color', shown(self.color))
        save(name + '-normal', self.normal / 2 + 0.5)
        save(name + '-rough', self.rough)


def noise(seed, cells):
    """Soft noise that meets itself at the picture's ends, from 0 to 1."""
    rng = np.random.default_rng(seed)
    out, weight = np.zeros((SIZE, SIZE), np.float32), 0
    for k in range(5):
        n = cells * 2**k
        g = rng.uniform(0, 1, (n, n)).astype(np.float32)
        t = np.arange(SIZE) / SIZE * n
        i, f = t.astype(int), (t % 1).astype(np.float32)
        f = f * f * (3 - 2 * f)
        a, b = i % n, (i + 1) % n
        fy, fx = f[:, None], f[None]
        out += 0.55**k * ((g[np.ix_(a, a)] * (1 - fx) + g[np.ix_(a, b)] * fx) * (1 - fy) + (g[np.ix_(b, a)] * (1 - fx) + g[np.ix_(b, b)] * fx) * fy)
        weight += 0.55**k
    out /= weight
    return np.clip((out - 0.5) * 1.9 + 0.5, 0, 1)


def step(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def lay(under, over, share):
    s = share[..., None]
    out = object.__new__(Ground)
    out.color = under.color * (1 - s) + over.color * s
    v = under.normal * (1 - s) + over.normal * s
    out.normal = v / np.linalg.norm(v, axis=-1, keepdims=True)
    out.rough = under.rough * (1 - share) + over.rough * share
    return out


def turf():
    return Ground('forrest_ground_01', 0.3, keep=0.9, tint=(0.95, 1.0, 0.72), contrast=1.0, flat=3, rough=(0.25, 0.75))


def road(name, bed, track, middle, edge, ruts, ragged=1.0, light_track=-0.22):
    """Across: the field's grass, a ragged edge, the bed, two tracks worn by wheels, and what grows between them."""
    grass = turf().tiled(WIDE / 5.2, LONG / 6)
    off = np.abs(np.arange(SIZE) / SIZE * WIDE - WIDE / 2)[None] * np.ones((SIZE, 1), np.float32)
    a, b, c = noise(1, 6), noise(2, 14), noise(3, 4)
    bent = off + ((a - 0.5) * 1.1 + (b - 0.5) * 0.7 + (noise(4, 40) - 0.5) * 0.5) * ragged
    out = lay(bed, track, step(0.42 - np.abs(off - 0.98) + (b - 0.5) * 0.3, 0, 0.22) * ruts)
    between = step(0.45 - off + (c - 0.5) * 0.9 + (b - 0.5) * 0.5, 0, 0.18) * middle
    out = lay(out, grass, between)
    out = lay(out, grass, step(bent, edge, edge + 0.45))
    near = np.exp(-(((np.abs(off - 0.98)) / 0.3) ** 2)) * ruts
    out.color = out.color * (1 + light_track * near)[..., None]
    out.save(name)
    return out


# The light grey limestone of the country, as the farm's house is built of it, and how much of each there is.
LIME = np.float32([[0.55, 0.53, 0.48], [0.58, 0.55, 0.48], [0.49, 0.48, 0.45], [0.60, 0.57, 0.52], [0.44, 0.44, 0.42], [0.55, 0.50, 0.42]])
SHARE = [0.32, 0.2, 0.2, 0.12, 0.1, 0.06]


def cut(rng, whole, least, most):
    """Lengths that fill the whole."""
    out = []
    while sum(out) < whole:
        out.append(rng.uniform(least, most))
    return np.array(out) * whole / sum(out)


def coursed(metres=4.0):
    """A wall laid stone by stone in rough courses: some stones as high as their course, some two to it."""
    rng = np.random.default_rng(12)
    grain = Ground('rock_08', 0.5, keep=0.25, contrast=0.8, flat=8, bump=0.8)
    out = object.__new__(Ground)
    dot = metres / SIZE
    tone, high = np.zeros((SIZE, SIZE, 3), np.float32), np.zeros((SIZE, SIZE), np.float32)
    rag = (noise(21, 48) - 0.5) * 0.03 + (noise(22, 14) - 0.5) * 0.03
    top = 0.0
    for tall in cut(rng, metres, 0.24, 0.44):
        x = rng.uniform(0, metres)
        for wide in cut(rng, metres, 0.26, 0.66):
            split = [(0.0, tall)] if tall < 0.29 or rng.random() < 0.6 else [(0.0, tall * 0.5), (tall * 0.5, tall)]
            for a, b in split:
                i = np.arange(int((top + a) / dot), int((top + b) / dot) + 1)
                j = np.arange(int(x / dot), int((x + wide) / dot) + 1)
                at = np.ix_(i % SIZE, j % SIZE)
                y, z = i[:, None] * dot - top - a, j[None] * dot - x
                edge = np.minimum(np.minimum(y, b - a - y), np.minimum(z, wide - z)) + rag[at] * 0.7
                up = step(edge, 0.002, 0.035)
                color = light(LIME[rng.choice(6, p=SHARE)]) * rng.uniform(0.78, 1.14)
                tone[at] = color * (0.22 + 0.78 * step(edge, 0.0, 0.022))[..., None]
                high[at] = up * rng.uniform(0.7, 1.0) + (y / (b - a) - 0.5) * rng.uniform(-0.2, 0.2)
            x += wide
        top += tall
    color = tone * (grain.color / grain.color.mean())
    # Grey on the whole: the shape's own colour says which stone it is.
    color = 0.42 * color / color.mean((0, 1))
    out.color = color
    out.high = high
    k = 0.022 / dot
    v = np.stack([(np.roll(high, 1, 1) - np.roll(high, -1, 1)) * k / 2, (np.roll(high, -1, 0) - np.roll(high, 1, 0)) * k / 2, np.ones_like(high)], -1)
    v[..., :2] += grain.normal[..., :2]
    out.normal = v / np.linalg.norm(v, axis=-1, keepdims=True)
    out.rough = np.clip(0.94 - 0.12 * high, 0, 1)
    return out


def limed(wall):
    """The same wall under many coats of whitewash: its stones show as soft bumps, and it is grey where rain runs."""
    out = object.__new__(Ground)
    stain = noise(31, 5) * 0.6 + noise(32, 30) * 0.4
    white = np.float32([0.80, 0.79, 0.75]) * (1.04 - 0.2 * step(stain, 0.5, 0.95))[..., None]
    out.color = white * (0.86 + 0.14 * np.clip(wall.high, 0, 1))[..., None]
    out.color = out.color * 0.74 / (out.color @ GREY).mean()
    v = wall.normal.copy()
    v[..., :2] *= 0.4
    out.normal = v / np.linalg.norm(v, axis=-1, keepdims=True)
    out.rough = np.full((SIZE, SIZE), 0.9, np.float32)
    return out


if __name__ == '__main__':
    wall = coursed()
    wall.save('wall')
    limed(wall).save('lime')
    if 'walls' in sys.argv:
        sys.exit()
    turf().save('turf')
    Ground('withered_grass', 0.48, keep=0.6, tint=(1.0, 0.95, 0.76), contrast=1.3, flat=3, bump=1.4, rough=(0.3, 0.7)).save('stubble')
    Ground('brown_mud_03', 0.27, keep=0.6, tint=(1.04, 0.97, 0.84), contrast=0.8, flat=4, bump=1.2, rough=(0.5, 0.45)).tiled(2, 2).ploughed(12).save('soil')
    Ground('grass_path_3', 0.33, keep=0.5, tint=(1.08, 0.98, 0.8), contrast=0.8, bump=0.8, rough=(0.3, 0.7)).save('yard')
    Ground('forest_leaves_03', 0.3, keep=0.8, contrast=0.8, rough=(0.4, 0.6)).save('litter')
    Ground('broken_wall', 0.42, keep=0.35, contrast=0.9, flat=3, rough=(0.5, 0.5)).save('rubble')
    Ground('grey_roof_01', 0.4, keep=0.3, contrast=0.8, flat=8, rough=(0.6, 0.35)).save('slate')
    Ground('weathered_planks', 0.42, keep=0.35, contrast=0.8, flat=4, rough=(0.5, 0.5)).save('planks')
    Ground('jolcham_oak_bark_01', 0.4, keep=0.4, contrast=0.8, flat=2, rough=(0.4, 0.6), size=512).save('bark')

    Ground('corrugated_iron_02', 0.42, keep=0.3, contrast=0.8, flat=4, rough=(0.5, 0.35), size=512).save('iron')
    Ground('hessian_230', 0.45, keep=0.3, contrast=0.6, flat=4, rough=(0.2, 0.8), size=512).save('cloth')

    gravel = Ground('river_small_rocks', 0.3, keep=0.12, tint=(1.16, 0.99, 0.72), contrast=0.75, bump=0.45, rough=(0.2, 0.8)).tiled(4, 5)
    worn = Ground('grass_path_3', 0.42, keep=0.3, tint=(1.12, 0.98, 0.76), contrast=0.75, bump=0.6, rough=(0.2, 0.8)).tiled(5, 6)
    road('gravel', gravel, worn, 0.95, 2.5, 1.0, light_track=0.18)
    earth = Ground('brown_mud_02', 0.2, keep=0.8, tint=(1.15, 0.98, 0.78), contrast=0.8, rough=(0.4, 0.4)).tiled(5, 6)
    wet = Ground('brown_mud_03', 0.12, keep=0.8, tint=(1.12, 0.98, 0.8), contrast=0.7, bump=1.3, rough=(0.3, 0.12)).tiled(5, 6)
    road('mud', earth, wet, 0.35, 2.5, 1.0)
    tar = Ground('worn_asphalt', 0.17, keep=0.3, contrast=0.8, rough=(0.4, 0.55)).tiled(4, 5)
    road('paved', tar, tar, 0.0, 2.9, 0.3, ragged=0.35)
