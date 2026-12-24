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


if __name__ == '__main__':
    turf().save('turf')
    Ground('withered_grass', 0.48, keep=0.6, tint=(1.0, 0.95, 0.76), contrast=1.3, flat=3, bump=1.4, rough=(0.3, 0.7)).save('stubble')
    Ground('brown_mud_03', 0.27, keep=0.6, tint=(1.04, 0.97, 0.84), contrast=0.8, flat=4, bump=1.2, rough=(0.5, 0.45)).save('soil')
    Ground('grass_path_3', 0.33, keep=0.5, tint=(1.08, 0.98, 0.8), contrast=0.8, bump=0.8, rough=(0.3, 0.7)).save('yard')
    Ground('forest_leaves_03', 0.3, keep=0.8, contrast=0.8, rough=(0.4, 0.6)).save('litter')
    Ground('castle_wall_slates', 0.42, keep=0.55, contrast=0.85, flat=3, rough=(0.5, 0.5)).save('wall')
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
