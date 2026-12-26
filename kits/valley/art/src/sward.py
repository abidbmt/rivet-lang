"""What a field's grass looks like along the ground from a stone's throw on: a row of tufts for each kind, thick enough to be
seen from far off, where single blades are gone.   python3 sward.py <folder of the pictures>   draws it from the weeds and the corn."""

import sys
import numpy as np
from PIL import Image, ImageFilter

WIDE, HIGH = 1024, 128      # one row, which runs out to nothing at both ends. The picture holds four
EMPTY = 16          # above each: from far off Roblox takes a small copy, in which the row above would hang over it

# The middle colour of the turf's picture and of the stubble's, and what the road's fields lay over it. A tuft is a little
# darker than its ground, for it stands more upright than the light falls.
TURF, STRAW = np.float32([155, 149, 93]) * 0.97, np.float32([199, 177, 144]) * 0.95

STRIP = ('weeds', (0, 768, 1024, 1024))
TALL, DRY = ('weeds', (0, 0, 512, 384)), ('weeds', (512, 0, 1024, 384))
STUBBLE = ('corn', (0, 256, 512, 512))
# What it is drawn from, how wide and high that is here, in points, and how often it lies there.
KINDS = [
    ('Meadow', TURF * [0.92, 1.0, 0.85], [(TALL, 170, 0.9, 40), (DRY, 170, 0.85, 7)]),
    ('Rough', TURF * [1.0, 0.94, 0.75], [(DRY, 190, 1.0, 34), (TALL, 170, 0.9, 12)]),
    ('Verge', TURF * [0.95, 1.0, 0.82], [(TALL, 180, 1.0, 34), (DRY, 170, 0.95, 12)]),
    ('Stubble', STRAW * [1.0, 0.91, 0.71], [(STUBBLE, 260, 0.42, 26)]),
]


def waves(rng):
    """How high the grass stands along the row, 0 to 1: tufts of all widths, low between them, and nothing at its ends."""
    x = np.arange(WIDE) / WIDE
    out = sum(np.sin(x * k * 2 * np.pi + rng.uniform(0, 6.3)) / k**0.35 for k in (2, 3, 5, 7, 9, 13))
    out = (out - out.min()) / (out.max() - out.min())
    return (0.25 + 0.75 * out) * np.clip(np.sin(x * np.pi) * 2.2, 0, 1)


def row_of(rng, pictures, parts, tone):
    high = HIGH - EMPTY
    out, hill = Image.new('RGBA', (WIDE, high)), waves(rng)
    layers = [(part, wide, tall) for part, wide, tall, count in parts for _ in range(count)]
    rng.shuffle(layers)
    for i, ((name, box), wide, tall) in enumerate(layers):
        middle = int(rng.integers(WIDE))
        size = (int(wide * rng.uniform(0.7, 1.2)), max(int(high * tall * (0.12 + 0.88 * hill[middle]) * rng.uniform(0.75, 1.0)), 8))
        piece = pictures[name].crop(box).resize(size, Image.LANCZOS)
        if rng.random() < 0.5:
            piece = piece.transpose(Image.FLIP_LEFT_RIGHT)
        a = np.asarray(piece).astype(np.float32)
        a[..., :3] *= 0.66 + 0.5 * i / len(layers)      # what is further back is darker
        # Blades thinner than a point of the small copy would be gone in it.
        a[..., 3] = np.asarray(Image.fromarray(a[..., 3].astype(np.uint8)).filter(ImageFilter.MaxFilter(3)))
        piece = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')
        layer = Image.new('RGBA', out.size)
        layer.paste(piece, (min(max(middle - size[0] // 2, 2), WIDE - 2 - size[0]), high - size[1]))
        out.alpha_composite(layer)
    a = np.asarray(out).astype(np.float32)
    full = a[..., 3:] / 255
    up = np.linspace(1.08, 0.8, high)[:, None, None]
    middle = (a[..., :3] * full).sum((0, 1)) / full.sum()
    # Its light and dark, in the ground's own colour, and that where nothing is: or its blades have a dark rim.
    a[..., :3] = np.clip(((tone + (a[..., :3] * tone / middle - tone) * 0.8) * full + tone * (1 - full)) * up, 0, 255)
    return a


def draw(folder):
    rng = np.random.default_rng(8)
    pictures = {name: Image.open(f'{folder}/{name}.png').convert('RGBA') for name in ('weeds', 'corn')}
    out = np.zeros((HIGH * len(KINDS), WIDE, 4), np.float32)
    for row, (_, tone, parts) in enumerate(KINDS):
        out[row * HIGH:(row + 1) * HIGH, :, :3] = tone
        out[row * HIGH + EMPTY:(row + 1) * HIGH] = row_of(rng, pictures, parts, tone)
    Image.fromarray(out.astype(np.uint8), 'RGBA').save(f'{folder}/sward.png')


if __name__ == '__main__':
    draw(sys.argv[1])
