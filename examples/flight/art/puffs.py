"""puffs.py <out folder>: four lumps of cloud lit from above and the left (puffs.png), the sun's glitter on the sea
(glitter.png) and the sea's small waves (sea-normal.jpg)."""
import sys, os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, zoom

dice = np.random.default_rng(1700)
out = sys.argv[1]


def noise3(n, cells, octaves=5, rough=.55):
    total, much = np.zeros((n, n, n), np.float32), 0
    for o in range(octaves):
        c = cells * 2 ** o
        if c >= n:
            break
        g = dice.random((c + 2,) * 3).astype(np.float32)
        big = zoom(g, (n * (c + 2) / c / (c + 2)) , order=1)[:n, :n, :n] if False else zoom(g[:c + 1, :c + 1, :c + 1], n / (c + 1), order=1)[:n, :n, :n]
        total += big * rough ** o; much += rough ** o
    return total / much


N = 128
y, x, z = np.mgrid[1:-1:N * 1j, -1:1:N * 1j, -1:1:N * 1j].astype(np.float32)
sheet = Image.new('RGBA', (1024, 1024))
for k in range(4):
    # Balls heaped on a flat foot, their skin torn by noise.
    d = np.full((N, N, N), -1, np.float32)
    # A few large ones low, many small ones over their backs, so that it is a heap and not a string of balls.
    spots = [(dice.uniform(-.42, .42), dice.uniform(-.30, -.12), dice.uniform(-.3, .3), dice.uniform(.24, .36)) for _ in range(9)]
    for _ in range(60):
        px, py, pz, ps = spots[dice.integers(9)]
        a, u = dice.uniform(0, 6.28), dice.uniform(.05, 1)
        c = np.sqrt(1 - u * u)
        spots.append((px + np.cos(a) * c * ps * .8, py + u * ps * .95, pz + np.sin(a) * c * ps * .8, dice.uniform(.08, .19)))
    for cx, cy, cz, s in spots:
        d = np.maximum(d, (1 - np.sqrt((x - cx) ** 2 + ((y - cy) * 1.1) ** 2 + (z - cz) ** 2) / s) * min(1, s / .2 + .25))
    # Its rim is torn: finer noise bites deeper where the heap is thin.
    n, torn = noise3(N, 5, 5, .6) - .5, noise3(N, 14, 4, .7) - .5
    body = d + n * 1.6 + torn * 1.3 * np.clip(1.1 - d * 1.6, .2, 1) - np.clip((-.34 - y) * 6, 0, 2)
    edge = np.clip((1 - np.maximum(np.abs(x), np.maximum(np.abs(y), np.abs(z)))) * 7, 0, 1)
    dense = np.clip(body * 2.6, 0, 1) * edge * .15
    # The light that reaches each place: from above, and a little from the left and the front.
    down = np.cumsum(dense, axis=0)
    left = np.cumsum(dense, axis=1)
    sun = .72 * np.exp(-down * .42) + .28 * np.exp(-left * .42)
    lit = .30 + .66 * sun + .22 * np.clip(y + .1, -.5, 1)
    see = np.exp(-np.cumsum(dense, axis=2) * 1.6)
    see = np.concatenate([np.ones((N, N, 1), np.float32), see], 2)
    part = see[..., :-1] - see[..., 1:]
    alpha = 1 - see[..., -1]
    tone = (part * lit).sum(2) / np.maximum(alpha, 1e-3)
    up = lambda a: np.asarray(Image.fromarray(a).resize((512, 512), Image.BICUBIC))
    grain = np.asarray(Image.fromarray(dice.random((90, 90)).astype(np.float32)).resize((512, 512), Image.BICUBIC)) - .5
    A = np.clip(up(alpha) + grain * .16 * (up(alpha) > .03) * (1 - up(alpha)), 0, 1)
    T = np.clip(up(gaussian_filter(tone, .5)) * 1.10 + grain * .04, 0, 1)[..., None]
    shade, light = np.array([146, 164, 194.]), np.array([255, 254, 250.])
    rgb = shade + (light - shade) * np.clip((T - .36) / .44, 0, 1)
    im = np.dstack([rgb, A * 255]).clip(0, 255).astype(np.uint8)
    sheet.paste(Image.fromarray(im), ((k % 2) * 512, (k // 2) * 512))
sheet.save(os.path.join(out, 'puffs.png'))

# Glitter: short bright strokes across, soft at the picture's left and right edge; it goes on at its top and foot.
n = 512
g = np.zeros((n, n), np.float32)
for _ in range(1500):
    cx, cy, w = dice.normal(n / 2, n * .17), dice.integers(n), dice.uniform(2, 9)
    row = np.exp(-((np.arange(n) - cx) / w) ** 2) * dice.uniform(.3, 1)
    g[cy] = np.maximum(g[cy], row); g[(cy + 1) % n] = np.maximum(g[(cy + 1) % n], row * .6)
soft = np.exp(-((np.arange(n) - n / 2) / (n * .20)) ** 2)[None, :]
side = np.clip((1 - np.abs(np.arange(n) - n / 2) / (n / 2)) * 5, 0, 1)[None, :]
a = np.clip((g * .85 + gaussian_filter(g, 5, mode='wrap') * 1.3 * soft + .10 * soft) * side, 0, 1)
im = np.full((n, n, 4), 255, np.uint8); im[..., 3] = a * 255
Image.fromarray(im).save(os.path.join(out, 'glitter.png'))

# Waves that go on over every edge: sums of whole waves, more of them along the wind.
n = 1024
yy, xx = np.mgrid[0:n, 0:n] / n * 2 * np.pi
h = np.zeros((n, n), np.float32)
for _ in range(150):
    f = 2.0 ** dice.uniform(1.2, 6.4)
    a = dice.normal(.5, .75)
    i, j = int(round(f * np.cos(a))), int(round(f * np.sin(a)))
    p = np.sin(i * xx + j * yy + dice.uniform(0, 6.28))
    h += (1 - np.abs(p)) ** 1.3 * (np.hypot(i, j) + 1) ** -1.05
gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * n / 220
gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * n / 220
nz = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
Image.fromarray((np.dstack([-gx * nz, gy * nz, nz]) * 127 + 128).clip(0, 255).astype(np.uint8)).save(os.path.join(out, 'sea-normal.jpg'), quality=90)

# The sea's own colour close by: dark blue, a little lighter on the waves' backs, and a white cap here and there. Nothing in
# it is large, so that it doesn't show as squares from high up.
tall = (h - h.mean()) / h.std()
broken = gaussian_filter(dice.random((n, n)).astype(np.float32), 1.6, mode='wrap')
broken = (broken - broken.mean()) / broken.std()
caps = np.zeros((n, n), np.float32)
for _ in range(130):
    cx, cy, w = dice.integers(n), dice.integers(n), dice.uniform(3, 9)
    dx, dy = (np.arange(n) - cx + n / 2) % n - n / 2, (np.arange(n) - cy + n / 2) % n - n / 2
    caps = np.maximum(caps, np.exp(-(dx[None, :] / w) ** 2 - (dy[:, None] / w / .4) ** 2) * np.clip(broken * .7 + .5, 0, 1))
col = np.array([12, 46, 74.]) * (1 + np.clip(tall, -2, 2) * .10)[..., None]
col = col + (np.array([225, 232, 236.]) - col) * (caps * .8)[..., None]
Image.fromarray(col.clip(0, 255).astype(np.uint8)).save(os.path.join(out, 'sea-color.jpg'), quality=90)
Image.fromarray((150 + caps * 80).clip(0, 255).astype(np.uint8)).save(os.path.join(out, 'sea-rough.jpg'), quality=85)
print('sea', col.mean((0, 1)).round())
