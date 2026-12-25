"""sea.py <out folder>: the sea's waves, what they are painted with and how rough they are (sea-normal.jpg, sea-color.jpg,
sea-rough.jpg).

Roblox lights such waves only some 900 m out, so the sun's road is laid over them (sea-flash.png, sea-gleam.png, and far away sea-flash-far.png, sea-gleam-far.png). One
picture of waves lies over 287 m."""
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

# Rough, so that Roblox puts no gleam of its own on them: it would end in a hard line where Roblox stops lighting them.
Image.fromarray(np.full((64, 64), 235, np.uint8)).save(os.path.join(out, 'sea-rough.jpg'), quality=95)
print('sea', col.mean((0, 1)).round())

# The sun's road. Which spots of water throw the sun into an eye is worked out in the game (glint.rivet), for each piece of
# sea; how it breaks up there is in these two: the few steep faces that flash far off to the side, and the many that gleam
# together in the middle. Up is towards the sun. Each lies over the half of the next one, so it is soft to both sides.
def waves(n, seed, fine, count=220):
    dice = np.random.default_rng(seed)
    yy, xx = (np.mgrid[0:n, 0:n] / n * 2 * np.pi).astype(np.float32)
    gx, gy = np.zeros((n, n), np.float32), np.zeros((n, n), np.float32)
    for _ in range(count):
        f, a = 2.0 ** (dice.uniform(2.0, 6.3) + fine), dice.normal(np.pi / 2, .8)
        i, j = int(round(f * np.cos(a))), int(round(f * np.sin(a)))
        k = np.hypot(i, j)
        if k >= 1:
            c = np.cos(i * xx + j * yy + dice.uniform(0, 6.28)) * k ** -.15
            gx += i / k * c; gy += j / k * c
    s = np.sqrt((gx ** 2 + gy ** 2).mean() / 2)
    return gx / s, gy / s


n = 512
hat = 1 - np.abs((np.arange(n) + .5) / n * 2 - 1)[None, :]
# The far ones lie over 3 km, where an eye sees no single wave any more: theirs are finer, and more even.
for far, fine in (('', 0), ('-far', 1.4)):
    gx, gy = waves(n, 7, fine)
    gusts = gaussian_filter(np.random.default_rng(3).standard_normal((n, n)).astype(np.float32), 26, mode='wrap')
    gusts /= gusts.std()
    flash = np.exp(-((gy - 1.5) ** 2 + (gx * .9) ** 2) / .30) * np.clip(1 + gusts * .45, .1, 2)
    gleam = np.exp(-((gy - .35) ** 2 + (gx * .7) ** 2) / 1.1) * .9 + .12
    if far:
        flash = flash * .6 + flash.mean() * np.clip(1 + gusts * .3, 0, 2) * .4
        gleam = gleam * .5 + gleam.mean() * np.clip(1 + gusts * .12, 0, 2) * .5
    for name, a in (('flash', flash), ('gleam', gleam)):
        im = np.full((n, n, 4), 255, np.uint8)
        im[..., 3] = (np.clip(a, 0, 1) * hat * 255).round()
        Image.fromarray(im).save(os.path.join(out, f'sea-{name}{far}.png'))
        print(name + far, 'covers', a.mean().round(3))
