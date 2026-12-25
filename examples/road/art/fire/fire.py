"""Flames and a puff of smoke, each a film of 64 frames, 8 by 8, blown on a small grid of air.

    python3 art/fire/fire.py flames art/fire/flames.png
    python3 art/fire/fire.py smoke art/fire/smoke.png

Needs numpy, scipy and Pillow. Each takes about two minutes.
"""
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter, map_coordinates, zoom

FRAMES = 64
WIDE = 128              # pixels of a frame
ROOM = 6                # of them left empty at its edge, so that no frame shows in the next

luck = np.random.default_rng(5)


class Air:
    """Air that carries what is in it, on a grid of (up, across, deep). Its edges meet."""

    def __init__(self, shape):
        self.shape = shape
        self.at = np.stack(np.meshgrid(*[np.arange(n, dtype=np.float32) for n in shape], indexing="ij"))
        self.speed = np.zeros((3, *shape), np.float32)
        k = np.stack(np.meshgrid(*[np.fft.fftfreq(n) for n in shape[:2]], np.fft.rfftfreq(shape[2]), indexing="ij"))
        self.k = k.astype(np.float32)
        self.k2 = np.maximum((k**2).sum(0), 1e-9).astype(np.float32)

    def carried(self, what, dt):
        back = self.at - self.speed * dt
        return map_coordinates(what, back, order=1, mode="grid-wrap", prefilter=False)

    def step(self, push, dt, curl):
        """Moves the air itself on, with `push` on it. `curl` gives back the small whirls that the grid swallows."""
        self.speed = np.stack([self.carried(v, dt) for v in self.speed])
        v = self.speed
        d = lambda f, axis: (np.roll(f, -1, axis) - np.roll(f, 1, axis)) / 2
        w = np.stack([d(v[2], 1) - d(v[1], 2), d(v[0], 2) - d(v[2], 0), d(v[1], 0) - d(v[0], 1)])
        size = np.sqrt((w**2).sum(0))
        n = np.stack([d(size, axis) for axis in range(3)])
        n /= np.sqrt((n**2).sum(0)) + 1e-5
        v += dt * (push + curl * np.cross(n, w, axis=0))

        # No more air comes to a place than leaves it.
        f = np.fft.rfftn(v, axes=(1, 2, 3))
        f -= self.k * ((self.k * f).sum(0) / self.k2)
        self.speed = np.fft.irfftn(f, s=self.shape, axes=(1, 2, 3)).astype(np.float32)


def noise(shape, soft):
    n = gaussian_filter(luck.standard_normal(shape), soft, mode="wrap")
    return (n / n.std()).astype(np.float32)


def smooth(v, a, b):
    t = np.clip((v - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


def flames():
    shape = (112, 104, 60)
    air = Air(shape)
    up, across, deep = air.at
    far = np.hypot((across - 52) / 33, (deep - 30) / 18)
    bed = smooth(far, 1, 0.55) * smooth(up, 3, 6) * smooth(up, 13, 8)
    heat = np.zeros(shape, np.float32)
    found = []

    for i in range(90 + 4 * (FRAMES + 16)):
        # Tongues come from where the bed burns harder for a while.
        if i % 5 == 0:
            gusts = 0.55 + 0.6 * noise(shape, (3, 6, 5))

        heat = np.maximum(air.carried(heat, 1), bed * np.clip(gusts, 0, 1.4))
        heat = np.maximum(heat - 0.006 - 0.010 * heat, 0)
        push = np.zeros((3, *shape), np.float32)
        push[0] = 0.125 * heat
        # Air that is drawn in from the sides makes the flames narrow upward.
        push[1] = -0.0011 * (across - 52) * smooth(up, 10, 50)
        push[2] = -0.0016 * (deep - 30) * smooth(up, 10, 50)
        air.step(push, 1, 0.22)
        air.speed *= 0.985 * (1 - 0.3 * smooth(up, 98, 110))
        heat *= 1 - smooth(up, 96, 110)

        if i >= 90 and i % 4 == 0:
            found.append(drawn_flame(heat))

    # The last frames pass into the first, so that it goes round.
    for i in range(16):
        share = (i + 0.5) / 16
        found[i] = found[i] * share + found[FRAMES + i] * (1 - share)

    return found[:FRAMES]


def drawn_flame(heat):
    fine = zoom(heat, (1.036, 1.0, 0.5), order=1)
    # What burns shines, thin at the edge, and hides what is behind it.
    burns = smooth(fine, 0.16, 0.55)
    thick = burns.sum(2) * 0.30
    hot = (fine * burns).sum(2) / (burns.sum(2) + 1e-3)
    clear = np.exp(-thick)
    white = smooth(hot + 0.035 * thick, 0.42, 1.0)
    color = np.stack([
        0.80 + 0.20 * smooth(white, 0, 0.3),
        0.20 + 0.66 * white**0.85,
        0.03 + 0.50 * white**2.2,
    ], -1)
    # It has no foot of its own: that is inside what burns.
    foot = smooth(np.arange(len(clear)), 3, 24)[:, None]
    return framed(color, (1 - clear) * foot, foot=True)


def smoke():
    shape = (80, 80, 80)
    air = Air(shape)
    up, across, deep = air.at
    far = np.sqrt((up - 30) ** 2 + (across - 40) ** 2 + (deep - 40) ** 2)
    blob = smooth(far + 3.2 * noise(shape, 3) + 1.4 * noise(shape, 1.5), 19, 12)
    thick, heat = blob.copy(), blob * (1 + 0.5 * noise(shape, 4))
    air.speed += 0.35 * np.stack([noise(shape, 4) for _ in range(3)]) * smooth(far, 24, 10)
    found = []

    for i in range(2 * FRAMES):
        push = np.zeros((3, *shape), np.float32)
        push[0] = 0.028 * heat
        air.step(push, 1, 0.16)
        thick, heat = air.carried(thick, 1), air.carried(heat, 1) * 0.985
        if i % 2 == 0:
            middle = float((thick * up).sum() / thick.sum())
            found.append(drawn_smoke(np.roll(thick, 40 - round(middle), 0)))

    return found


def drawn_smoke(thick):
    # The sun stands high and to the left; what lies under much smoke is dark.
    above = np.cumsum(thick[::-1], 0)[::-1] - thick
    beside = np.cumsum(thick, 1) - thick
    light = 0.30 + 0.70 * np.exp(-0.16 * above - 0.10 * beside)
    each = 1 - np.exp(-0.42 * thick)
    seen = np.cumprod(np.concatenate([np.ones_like(each[..., :1]), 1 - each[..., :-1]], -1), -1)
    clear = np.prod(1 - each, -1)
    shade = (seen * each * light).sum(-1) / np.maximum(1 - clear, 1e-3)
    size = (WIDE - 2 * ROOM) / len(thick)
    alpha = zoom(1 - clear, size, order=1)
    shade = np.clip(zoom(shade, size, order=1), 0, 1)
    return framed(np.repeat(shade[..., None], 3, -1), alpha, foot=False)


def framed(color, alpha, foot):
    """A frame, the right way up, with room round it. Its color goes on past its edge, or the edge would be dark."""
    out = np.zeros((WIDE, WIDE, 4), np.float32)
    high, wide = alpha.shape
    top = WIDE - ROOM - high if foot else (WIDE - high) // 2
    left = (WIDE - wide) // 2
    y, x = np.mgrid[0:high, 0:wide]
    edge = np.minimum(np.minimum(x, wide - 1 - x) / 8, np.minimum(y, high - 1 - y) / (4 if foot else 8)).clip(0, 1)
    alpha = alpha * edge
    solid = alpha[..., None] + 1e-4
    spread = gaussian_filter(color * solid, (3, 3, 0)) / gaussian_filter(solid, (3, 3, 0))
    share = smooth(alpha, 0.0, 0.15)[..., None]
    out[..., :3] = np.median(color.reshape(-1, 3), 0)
    out[top:top + high, left:left + wide, :3] = (color * share + spread * (1 - share))[::-1]
    out[top:top + high, left:left + wide, 3] = alpha[::-1]
    return out


def main():
    what, to = sys.argv[1:]
    frames = {"flames": flames, "smoke": smoke}[what]()
    sheet = np.concatenate([np.concatenate(frames[i:i + 8], 1) for i in range(0, FRAMES, 8)], 0)
    Image.fromarray((sheet.clip(0, 1) * 255 + 0.5).astype(np.uint8)).save(to)


main()
