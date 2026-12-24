"""Poly Haven's pictures as the crypt's grains: grey, evenly bright, so that a shape's own colours show through.   python3 pictures.py <Poly Haven's files> <folder>"""

import sys, numpy as np
from PIL import Image

PH, OUT = sys.argv[1:3]
lin = lambda x: np.where(x <= 0.04045, x / 12.92, ((x + 0.055) / 1.055) ** 2.4)
srgb = lambda x: np.where(x <= 0.0031308, x * 12.92, 1.055 * np.clip(x, 1e-9, None) ** (1 / 2.4) - 0.055)


def read(n, k, size):
    return np.asarray(Image.open(f'{PH}/{n}/{k}.jpg').convert('RGB').resize((size, size), Image.LANCZOS)).astype(np.float32) / 255


def save(n, x):
    Image.fromarray((np.clip(x, 0, 1) * 255 + 0.5).astype(np.uint8).squeeze()).save(f'{OUT}/{n}.jpg', quality=90)


def make(name, src, size=1024, keep=0.25, contrast=0.9, flat=4, bump=1.2, rough=(0.8, 0.2)):
    c = lin(read(src, 'Diffuse', size))
    g = (c @ np.float32([0.21, 0.72, 0.07]))[..., None]
    c = g + (c - g) * keep
    big = (
        np.asarray(
            Image.fromarray((np.clip(g[..., 0], 0, 1) * 255).astype(np.uint8))
            .resize((flat, flat), Image.BOX)
            .resize((size, size), Image.BICUBIC)
        ).astype(np.float32)[..., None]
        / 255
        + 1e-3
    )
    c = c / big * g.mean()
    m = c.mean((0, 1))
    c = m * (np.clip(c, 1e-4, None) / m) ** contrast
    c = c * 0.5 / (c @ np.float32([0.21, 0.72, 0.07])).mean()
    save(name + '-color', srgb(c))
    v = (read(src, 'nor_gl', size) - 0.5) * 2
    v[..., :2] *= bump
    v /= np.linalg.norm(v, axis=-1, keepdims=True)
    save(name + '-normal', v / 2 + 0.5)
    r = read(src, 'Rough', size)[..., 0]
    save(name + '-rough', r * rough[0] + rough[1])


make('stone', 'rock_08', rough=(0.8, 0.18), bump=1.4)
make('floor', 'rock_08', rough=(0.75, 0.0), bump=1.0)
make('earth', 'sandstone_cracks', keep=0.4, rough=(0.8, 0.2), bump=1.3, contrast=1.1)
make('bone', 'plastered_stone_wall', 512, keep=0.1, contrast=0.6, bump=0.6, rough=(0.4, 0.35))
