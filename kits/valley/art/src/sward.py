"""What a field's grass looks like along the ground from a stone's throw on: a row for each kind, thick enough at its foot to
hide what is behind it.   python3 sward.py <folder of the pictures>   draws it from the weeds and the corn."""

import sys
import numpy as np
from PIL import Image

WIDE, HIGH, ROW = 1024, 512, 128
EMPTY = 16          # above each row: from far off Roblox takes a small copy, in which the row above would hang over it

# Of the turf's picture and of the stubble's, the middle colour; and what the road's fields lay over it.
TURF, STRAW = np.float32([155, 149, 93]), np.float32([199, 177, 144])

# What it is drawn from: the picture, its box there, how many metres wide and high it is here, and how many lie behind one another.
STRIP = ('weeds', (0, 768, 1024, 1024))
TALL, DRY = ('weeds', (0, 0, 512, 384)), ('weeds', (512, 0, 1024, 384))
STUBBLE = ('corn', (0, 256, 512, 512))
ROWS = [
    ('Meadow', TURF * [0.93, 1.0, 0.89], [(STRIP, 3.0, 0.36, 9), (TALL, 0.7, 0.36, 5)]),
    ('Rough', TURF * [1.0, 0.94, 0.75], [(STRIP, 3.0, 0.36, 7), (DRY, 0.9, 0.42, 9)]),
    ('Verge', TURF * [0.96, 1.0, 0.88], [(STRIP, 3.0, 0.38, 7), (TALL, 0.9, 0.42, 5), (DRY, 0.8, 0.4, 4)]),
    ('Stubble', STRAW * [1.0, 0.91, 0.71], [(STUBBLE, 1.6, 0.26, 9)]),
]
METRE = 256         # points of the picture


def draw(folder):
    rng = np.random.default_rng(3)
    pictures = {name: Image.open(f'{folder}/{name}.png').convert('RGBA') for name in ('weeds', 'corn')}
    out = np.zeros((HIGH, WIDE, 4), np.float32)
    for r, (_, tone, parts) in enumerate(ROWS):
        row = Image.new('RGBA', (WIDE, ROW - EMPTY))
        layers = [(part, wide, high) for part, wide, high, count in parts for _ in range(count)]
        rng.shuffle(layers)
        for i, ((name, box), wide, high) in enumerate(layers):
            k = rng.uniform(0.8, 1.05)
            size = (int(wide * METRE), int(high * METRE * k))
            piece = np.asarray(pictures[name].crop(box).resize(size, Image.LANCZOS)).astype(np.float32)
            # What is further back is darker.
            piece[..., :3] *= 0.72 + 0.4 * i / len(layers)
            piece = Image.fromarray(np.clip(piece, 0, 255).astype(np.uint8), 'RGBA')
            x = int(rng.integers(WIDE))
            for at in (x - WIDE, x):          # it goes on where it ends
                layer = Image.new('RGBA', row.size)
                layer.paste(piece, (at, row.size[1] - size[1]))
                row.alpha_composite(layer)
        a = np.asarray(row).astype(np.float32)
        full = a[..., 3:] / 255
        # As light and as green on the whole as the ground it stands on: darker at its foot, lighter at its tips.
        up = np.linspace(1.14, 0.8, len(a))[:, None, None]
        middle = (a[..., :3] * full).sum((0, 1)) / full.sum()
        color = tone + (a[..., :3] * tone / middle - tone) * 0.75
        # Where nothing is, the row's own colour, or its blades have a dark rim.
        a[..., :3] = np.clip((color * full + tone * (1 - full)) * up, 0, 255)
        out[r * ROW + EMPTY:(r + 1) * ROW] = a
        out[r * ROW:r * ROW + EMPTY, :, :3] = a[0, :, :3]
        print(_, 'cover from the tips down', [round(float((full[i * 14:(i + 1) * 14] > 0.5).mean()), 2) for i in range(8)])
    Image.fromarray(out.astype(np.uint8), 'RGBA').save(f'{folder}/sward.png')


if __name__ == '__main__':
    draw(sys.argv[1])
