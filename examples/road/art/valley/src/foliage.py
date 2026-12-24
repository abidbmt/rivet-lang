"""The pictures leaves and grass are cut from: thick clumps laid from a few sprigs, so that a tree of some 150 cards
looks full.   python3 foliage.py <the corner's tex folder> <folder>"""

import sys, json, numpy as np
from PIL import Image, ImageDraw

rng = np.random.default_rng(7)


def cells(folder, name):
    sheet = Image.open(f'{folder}/{name}.png').convert('RGBA')
    at = json.load(open(f'{folder}/{name}.json'))
    return {k: sheet.crop((c['at'][0], c['at'][1], c['at'][0] + c['at'][2], c['at'][1] + c['at'][3])) for k, c in at.items()}


def shade(im, k, warm=0.0):
    a = np.asarray(im).astype(np.float32)
    a[..., :3] *= np.float32([1 + warm, 1, 1 - warm]) * k
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA')


def over(sheet, im, x, y):
    layer = Image.new('RGBA', sheet.size)
    layer.paste(im, (int(x), int(y)))
    return Image.alpha_composite(sheet, layer)


def clump(sprigs, side, count, wide, high, hang=False, low=0.5, size=(0.34, 0.5)):
    """Sprigs pointing outward from a middle, dark at the back and light in front and above."""
    out = Image.new('RGBA', (side, side))
    for i in range(count):
        t = i / count
        turn = rng.uniform(0, 2 * np.pi)
        r = np.sqrt(rng.uniform(0, 1)) * (1 - 0.35 * t)
        x, y = np.sin(turn) * r * wide, -np.cos(turn) * r * high
        k = rng.uniform(*size) * side * (1 - 0.25 * t)
        s = sprigs[rng.integers(len(sprigs))].resize((int(k), int(k)), Image.LANCZOS)
        if rng.random() < 0.5:
            s = s.transpose(Image.FLIP_LEFT_RIGHT)
        way = 180 + rng.normal(0, 14) if hang else -np.degrees(turn) * 0.8 + rng.normal(0, 25)
        s = s.rotate(way, Image.BICUBIC, expand=True)
        s = shade(s, low + (1.12 - low) * t + 0.12 * -y / high, warm=rng.uniform(-0.05, 0.07))
        out = over(out, s, side / 2 + x * side / 2 - s.width / 2, side / 2 + y * side / 2 - s.height / 2)
    return out


def bleed(im):
    """The colour goes on under the empty parts, so that no dark rim shows when the picture is small."""
    a = np.asarray(im).astype(np.float32)
    alpha = a[..., 3:] / 255
    acc, wt = a[..., :3] * alpha, alpha.copy()
    col, w = acc.copy(), wt.copy()
    n = im.width
    size = n
    for k in range(1, 8):
        size //= 2
        f = n // size
        small = acc.reshape(size, f, size, f, 3).mean((1, 3))
        sw = wt.reshape(size, f, size, f, 1).mean((1, 3))
        g = 0.02**k
        col += small.repeat(f, 0).repeat(f, 1) * g
        w += sw.repeat(f, 0).repeat(f, 1) * g
    rgb = np.where(alpha > 0.6, a[..., :3], col / np.maximum(w, 1e-20))
    return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), a[..., 3]]).astype(np.uint8), 'RGBA')


def blades(wide, high, count, tall, color, ears=0.0, lean=0.12):
    k = 3
    im = Image.new('RGBA', (wide * k, high * k))
    d = ImageDraw.Draw(im)
    for i in range(count):
        x = rng.uniform(0.02, 0.98) * wide * k
        h = rng.uniform(0.72, 1) * tall * high * k
        tip = x + rng.normal(0, lean) * h
        c = tuple(int(v) for v in np.clip(np.array(color) * rng.uniform(0.62, 1.12), 0, 255)) + (255,)
        d.line([(x, high * k), ((x + tip) / 2 + rng.normal(0, 2), high * k - h * 0.55), (tip, high * k - h)], fill=c, width=int(1.7 * k))
        if rng.random() < ears:
            e = tuple(int(v * 1.08) for v in c[:3]) + (255,)
            d.line([(tip, high * k - h), (tip + (tip - x) * 0.14, high * k - h - 0.09 * high * k)], fill=e, width=int(2.6 * k))
    return im.resize((wide, high), Image.LANCZOS)


if __name__ == '__main__':
    TEX, OUT = sys.argv[1:3]
    leaves, weeds = cells(TEX, 'leaves'), cells(TEX, 'weeds')
    sprigs = [leaves[f'leaf{k}'] for k in range(4)]
    sheet = Image.new('RGBA', (1024, 1024))
    sheet.paste(clump(sprigs, 512, 34, 0.62, 0.55), (0, 0))
    sheet.paste(clump(sprigs, 512, 26, 0.6, 0.5, low=0.62), (512, 0))
    sheet.paste(clump(sprigs, 512, 34, 0.42, 0.62, hang=True, size=(0.3, 0.42)), (0, 512))
    sheet.paste(clump(sprigs, 512, 14, 0.62, 0.55, low=0.7), (512, 512))
    bleed(sheet).save(f'{OUT}/leaves.png')

    # Grass: the corner's weeds, and ears of corn and stubble drawn blade by blade.


    grass = shade(Image.open(f'{TEX}/weeds.png').convert('RGBA'), 1.55, warm=0.05)
    big = Image.new('RGBA', (1024, 1024))
    big.paste(grass, (0, 0))


    # In place of the dandelion and the dock: reeds; of the nettles nothing changes.
    big.paste(Image.new('RGBA', (320, 384)), (384, 384))
    big.paste(blades(320, 384, 74, 0.86, (128, 142, 66), ears=0.25), (384, 384))
    bleed(big).save(f'{OUT}/weeds.png')
    corn = Image.new('RGBA', (512, 512))
    corn.paste(blades(512, 256, 230, 0.8, (206, 172, 96), ears=0.9), (0, 0))
    corn.paste(blades(512, 256, 170, 0.42, (198, 168, 100), lean=0.2), (0, 256))
    bleed(corn).save(f'{OUT}/corn.png')
