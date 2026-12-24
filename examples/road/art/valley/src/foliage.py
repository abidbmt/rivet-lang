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


def even(im, share=0.75):
    """The light and dark of a whole clump taken out, which would show it as one large leaf from far off."""
    a = np.asarray(im).astype(np.float32)
    alpha = a[..., 3] / 255
    grey = a[..., :3] @ np.float32([0.3, 0.6, 0.1])
    soft = lambda x: np.asarray(Image.fromarray((np.clip(x, 0, 1) * 255).astype(np.uint8)).resize((12, 12), Image.BOX).resize(im.size, Image.BICUBIC)).astype(np.float32) / 255
    low = soft(grey / 255 * alpha) / np.maximum(soft(alpha), 0.05)
    mean = (grey / 255 * alpha).sum() / alpha.sum()
    a[..., :3] *= (np.clip(mean / np.maximum(low, 0.05), 0.5, 2.2) ** share)[..., None]
    return Image.fromarray(np.clip(a * [1.22, 1.2, 1.12, 1], 0, 255).astype(np.uint8), 'RGBA')


def torn(im, holes=1.0):
    """Gaps between the leaves, more towards the edge: a clump with a smooth edge looks like one large leaf."""
    a = np.asarray(im).astype(np.float32)
    n = im.width
    soft = lambda k: np.asarray(Image.fromarray((rng.uniform(0, 1, (k, k)) * 255).astype(np.uint8)).resize((n, n), Image.BICUBIC)).astype(np.float32) / 255
    mixed = 0.55 * soft(22) + 0.45 * soft(48)
    y, x = np.mgrid[0:n, 0:n] / n * 2 - 1
    far = np.hypot(x / 0.8, y / 0.76)
    a[..., 3] *= mixed > (0.2 + 0.36 * np.clip(far, 0, 1.2) ** 2) * holes
    return Image.fromarray(a.astype(np.uint8), 'RGBA')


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


def blades(wide, high, count, tall, color, ears=0.0, lean=0.12, foot=0.62, dry=0.0, straw=(204, 188, 126), thick=1.7, spread=1.0):
    """Blade by blade: each bends, is darker at its foot, and some are dry."""
    k = 3
    im = Image.new('RGBA', (wide * k, high * k))
    d = ImageDraw.Draw(im)
    for i in range(count):
        middle = rng.uniform(-1, 1)
        x = (0.5 + 0.48 * spread * middle) * wide * k
        h = rng.uniform(0.45, 1) * tall * high * k
        bend = (rng.normal(0, lean) + middle * lean * (1.6 - spread)) * h
        c = np.array(straw if rng.random() < dry else color) * rng.uniform(0.78, 1.14) * (1 + rng.normal(0, 0.03, 3))
        ts = np.linspace(0, 1, 7)
        points = [(x + bend * t**2, high * k - h * t * (1 - 0.12 * abs(bend / h) * t)) for t in ts]
        for p, q, t in zip(points, points[1:], ts):
            e = tuple(int(v) for v in np.clip(c * (foot + (1.08 - foot) * min(1, t * 1.5)), 0, 255)) + (255,)
            d.line([p, q], fill=e, width=max(2, int(thick * k * (1.1 - 0.7 * t))))
        if rng.random() < ears:
            tip, last = points[-1], points[-2]
            e = tuple(int(v) for v in np.clip(c * 1.1, 0, 255)) + (255,)
            d.line([last, tip, (tip[0] + (tip[0] - last[0]) * 0.5, tip[1] - 0.05 * high * k)], fill=e, width=int(2.4 * k))
    return im.resize((wide, high), Image.LANCZOS)


if __name__ == '__main__':
    TEX, OUT = sys.argv[1:3]
    leaves, weeds = cells(TEX, 'leaves'), cells(TEX, 'weeds')
    sprigs = [leaves[f'leaf{k}'] for k in range(4)]
    sheet = Image.new('RGBA', (1024, 1024))
    sheet.paste(torn(even(clump(sprigs, 512, 24, 0.7, 0.66, size=(0.3, 0.44)))), (0, 0))
    sheet.paste(torn(even(clump(sprigs, 512, 19, 0.68, 0.62, low=0.62, size=(0.3, 0.44)))), (512, 0))
    sheet.paste(torn(even(clump(sprigs, 512, 28, 0.46, 0.66, hang=True, size=(0.28, 0.4))), 0.8), (0, 512))
    sheet.paste(torn(even(clump(sprigs, 512, 12, 0.7, 0.66, low=0.7, size=(0.3, 0.44)))), (512, 512))
    bleed(sheet).save(f'{OUT}/leaves.png')

    # Nettles and ferns are the corner's; grass, reeds, corn and stubble are drawn.
    big = Image.new('RGBA', (1024, 1024))
    big.paste(shade(Image.open(f'{TEX}/weeds.png').convert('RGBA'), 1.3, warm=0.02), (0, 0))
    GREEN = (142, 152, 74)
    for box, made in (
        ((0, 0, 512, 384), blades(512, 384, 120, 0.95, GREEN, ears=0.35, lean=0.3, dry=0.35, spread=0.45)),
        ((512, 0, 512, 384), blades(512, 384, 110, 0.9, GREEN, ears=0.5, lean=0.34, dry=0.75, spread=0.42)),
        ((384, 384, 320, 384), blades(320, 384, 74, 0.95, (132, 146, 76), ears=0.3, dry=0.1, thick=2.4)),
        ((0, 768, 1024, 256), blades(1024, 256, 330, 0.95, GREEN, ears=0.06, lean=0.3, dry=0.16)),
    ):
        big.paste(Image.new('RGBA', box[2:]), box[:2])
        big.paste(made, box[:2])
    bleed(big).save(f'{OUT}/weeds.png')
    corn = Image.new('RGBA', (512, 512))
    corn.paste(blades(512, 256, 230, 0.8, (206, 172, 96), ears=0.9), (0, 0))
    corn.paste(blades(512, 256, 190, 0.6, (214, 194, 138), lean=0.16), (0, 256))
    bleed(corn).save(f'{OUT}/corn.png')
