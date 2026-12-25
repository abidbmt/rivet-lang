"""Pressed straw, drawn stalk by stalk: a tile of 0.84 m that repeats.   python3 art/place/src/straw.py art/place/grain"""
import sys, numpy as np; from PIL import Image, ImageDraw, ImageFilter
S, K = 512, 4; N = S * K; rng = np.random.default_rng(41)
col = Image.new('RGB', (N, N), (52, 46, 36)); high = Image.new('L', (N, N), 0); dc, dh = ImageDraw.Draw(col), ImageDraw.Draw(high)
px = N / .84                                   # pixels a metre
def stalk(x, y, a, long, wide, c, z):
    """A bent stalk: dark at its lower edge, light on its back, split along its middle when it is broad."""
    bend = rng.normal(0, .10); t = np.linspace(-.5, .5, 5); p = np.stack([x + long * t * np.cos(a) - bend * long * t * t * np.sin(a), y + long * t * np.sin(a) + bend * long * t * t * np.cos(a)], 1); n = np.array([-np.sin(a), np.cos(a)]); n = n if n[1] > 0 else -n
    lo, hi = p.min(0) - wide, p.max(0) + wide
    for ox in (-N, 0, N):
        for oy in (-N, 0, N):
            if hi[0] + ox < 0 or lo[0] + ox > N or hi[1] + oy < 0 or lo[1] + oy > N: continue
            o = np.array([ox, oy])
            for off, w, k in ((.42, 1.25, .42), (0, 1, 1), (-.18, .45, 1.16)):
                dc.line([tuple(q) for q in p + o + n * wide * off], fill=tuple(int(min(255, v * k)) for v in c), width=max(1, int(wide * w)))
            dh.line([tuple(q) for q in p + o], fill=int(z), width=max(1, int(wide)))
many = 12000
for i in range(many):
    q = i / many; a = rng.normal(0, .42) if rng.random() < .82 else rng.uniform(0, np.pi); k = rng.uniform(.62, 1.0) * (.62 + .38 * q); warm = rng.normal(0, .02)
    c = np.array([1 + warm, .985, .93 - warm * 1.5]) * k * 212; c = c * (.72 if rng.random() < .06 else 1)          # a few are dark with rain
    stalk(rng.uniform(0, N), rng.uniform(0, N), a, rng.uniform(.05, .22) * px, rng.uniform(.0018, .0046) * px, c, 60 + 190 * q * rng.uniform(.8, 1))
lin = lambda x: np.where(x <= .04045, x / 12.92, ((x + .055) / 1.055) ** 2.4); srgb = lambda x: np.where(x <= .0031308, x * 12.92, 1.055 * np.clip(x, 0, None) ** (1 / 2.4) - .055)
c = lin(np.asarray(col.resize((S, S), Image.BOX)).astype(np.float32) / 255); g = c @ np.float32([.21, .72, .07])
big = np.asarray(Image.fromarray((g * 255).astype(np.uint8)).resize((4, 4), Image.BOX), np.float32) / 255; print('large patches', big.min().round(3), big.max().round(3))
m = c.mean((0, 1)); c = m * (np.clip(c, 1e-4, None) / m) ** .85; c = c * .5 / (c @ np.float32([.21, .72, .07])).mean(); out = sys.argv[1]; save = lambda n, x: Image.fromarray((np.clip(x, 0, 1) * 255 + .5).astype(np.uint8)).save(f'{out}/straw-{n}.jpg', quality=90); save('color', srgb(c))
z = np.asarray(high.resize((S, S), Image.BOX)).astype(np.float32) / 255; dx = (np.roll(z, -1, 1) - np.roll(z, 1, 1)) * 1.1; dy = (np.roll(z, -1, 0) - np.roll(z, 1, 0)) * 1.1; v = np.dstack([-dx, dy, np.ones_like(z)]); v /= np.linalg.norm(v, axis=-1, keepdims=True); save('normal', v / 2 + .5)
save('rough', .93 - .1 * z)
