"""The glass one looks through: dark towards its rim, with the dust of years.   python3 art/sight/glass.py art/sight/glass.png"""
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

N = 1024
luck = np.random.default_rng(8)
y, x = np.mgrid[0:N, 0:N] / (N - 1) * 2 - 1
r = np.hypot(x, y)
step = lambda v, a, b: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))

# Where the eye is a little off the middle, the rim is darker on one side.
off = np.hypot(x + 0.02, y - 0.03)
dark = 0.62 * step(off, 0.70, 1.0) ** 1.6 + step(r, 0.955, 0.99)
dirt = Image.new("L", (N, N))
draw = ImageDraw.Draw(dirt)
for _ in range(70):
    a, b = luck.uniform(0.04, 0.96, 2) * N
    size = luck.uniform(0.6, 3.2)
    draw.ellipse((a - size, b - size, a + size, b + size), fill=int(luck.uniform(20, 70)))
for _ in range(5):
    a, b, turn, long = *(luck.uniform(0.2, 0.8, 2) * N), luck.uniform(0, 6.3), luck.uniform(20, 90)
    draw.line((a, b, a + np.cos(turn) * long, b + np.sin(turn) * long), fill=34, width=1)
dirt = np.asarray(dirt.filter(ImageFilter.GaussianBlur(1.6))) / 255
clear = np.clip(dark + dirt * (r < 0.95) + 0.025, 0, 1)

# A thin ring of the coating's color, just inside the rim.
ring = np.exp(-(((r - 0.925) / 0.016) ** 2))[..., None]
color = np.array([10, 13, 12]) * (1 - ring) + np.array([62, 74, 92]) * ring
out = np.dstack([color, np.where(r > 0.99, 1, clear) * 255]).clip(0, 255).astype(np.uint8)
Image.fromarray(out, "RGBA").save(sys.argv[1])
