"""sea.py <out folder>: the sea's waves, what they are painted with and how rough they are (sea-normal.jpg, sea-color.jpg,
sea-rough.jpg), and the same sea without a wave for where none can be told apart (sea-far.png, sea-far-rough.png).

The sun's road on the water is no picture: it is the light on these waves. One picture lies over 287 m."""
import sys, os
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter

dice = np.random.default_rng(1700)
out = sys.argv[1]
ACROSS = 287.0                  # m

# Waves that go on over every edge: sums of whole waves, more of them along the wind. Long ones are the higher, short ones
# the steeper, and all together lean about 10 degrees, as a sea does in a wind of 5 m/s (Cox and Munk, 1954).
n = 1024
yy, xx = (np.mgrid[0:n, 0:n] / n * 2 * np.pi).astype(np.float32)
h = np.zeros((n, n), np.float32)
for _ in range(260):
    f = 2.0 ** dice.uniform(2.2, 7.6)
    a = dice.normal(.5, .7)
    i, j = int(round(f * np.cos(a))), int(round(f * np.sin(a)))
    k = np.hypot(i, j)
    if k < 1:
        continue
    p = np.sin(i * xx + j * yy + dice.uniform(0, 6.28))
    # Crests are sharp and troughs are wide.
    h += ((1 - np.abs(p)) ** 1.3 if k > 24 else p) * k ** -1.12 * (1 if k > 24 else .55)
gx, gy = ((np.roll(h, -1, a) - np.roll(h, 1, a)) for a in (1, 0))
lean = np.sqrt((gx ** 2 + gy ** 2).mean())
gx, gy = gx / lean * .19, gy / lean * .19
nz = 1 / np.sqrt(gx ** 2 + gy ** 2 + 1)
Image.fromarray((np.dstack([-gx * nz, gy * nz, nz]) * 127 + 128).clip(0, 255).astype(np.uint8)).save(os.path.join(out, 'sea-normal.jpg'), quality=90)

# Dark blue, a little lighter on the waves' backs, and a white cap here and there. Nothing in it is large, so that it doesn't
# show as squares from high up.
tall = (h - h.mean()) / h.std()
caps = np.zeros((n, n), np.float32)
broken = gaussian_filter(dice.random((n, n)).astype(np.float32), 1.2, mode='wrap')
broken = (broken - broken.mean()) / broken.std()
for _ in range(170):
    cx, cy, w = dice.integers(n), dice.integers(n), dice.uniform(2, 6)
    dx, dy = (np.arange(n) - cx + n / 2) % n - n / 2, (np.arange(n) - cy + n / 2) % n - n / 2
    caps = np.maximum(caps, np.exp(-(dx[None, :] / w) ** 2 - (dy[:, None] / w / .4) ** 2) * np.clip(broken * .7 + .5, 0, 1))
col = np.array(SEA := [13, 48, 76.]) * (1 + np.clip(tall, -2, 2) * .07)[..., None]
col = col + (np.array([225, 232, 236.]) - col) * (caps * .8)[..., None]
Image.fromarray(col.clip(0, 255).astype(np.uint8)).save(os.path.join(out, 'sea-color.jpg'), quality=90)

# Puffs of wind roughen it in patches, which breaks the sun's road.
gusts = gaussian_filter(dice.standard_normal((n, n)).astype(np.float32), (22, 40), mode='wrap'); gusts /= gusts.std()
ROUGH = float(sys.argv[2]) if len(sys.argv) > 2 else 118
rough = ROUGH + gusts * 14 + caps * 80
Image.fromarray(rough.clip(0, 255).astype(np.uint8)).save(os.path.join(out, 'sea-rough.jpg'), quality=85)

flat = np.full((64, 64, 3), col.mean((0, 1)).round(), np.uint8)
Image.fromarray(flat).save(os.path.join(out, 'sea-far.png'))
Image.fromarray(np.full((64, 64), round(rough.mean()), np.uint8)).save(os.path.join(out, 'sea-far-rough.png'))
print('sea', col.mean((0, 1)).round(), 'rough', rough.mean().round())
