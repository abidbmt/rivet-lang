"""jet.py <out.glb> [pixels]: the F-16C, its shape from jet_shape.py and its paint from the numbers below.

The greys are the US Air Force's two-tone scheme: dark over the back and the wings, lighter below, at the nose and the
fin. No unit's and no maker's mark is on it."""
import io, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
import jet_shape as J
from solid import write_glb

DARK, MID, LIGHT = np.array([77, 84, 91.]), np.array([134, 141, 146.]), np.array([158, 166, 172.])
dice = np.random.default_rng(16)


def noise(h, w, cells_y, cells_x, octaves=4):
    out, much = np.zeros((h, w), np.float32), 0
    for o in range(octaves):
        a = 2.0 ** -o
        grid = dice.random((max(2, int(cells_y * 2 ** o)) + 3, max(2, int(cells_x * 2 ** o)) + 3)).astype(np.float32)
        out += a * np.asarray(Image.fromarray(grid).resize((w, h), Image.BICUBIC))
        much += a
    return out / much - .5


def smooth(x, a, b):
    t = np.clip((x - a) / (b - a), 0, 1)
    return t * t * (3 - 2 * t)


class Coat:
    """The paint of one chart. `a` runs across the picture and `b` down it, both in metres."""

    def __init__(self, sheet, name):
        c = sheet.charts[name]
        self.name, self.c, self.k = name, c, sheet.k * c['scale']
        self.x, self.y, self.w, self.h = c['rect']
        g = sheet.gap
        self.a = (c['a0'] + (np.arange(self.w, dtype=np.float32) + .5 - g) / self.k)[None, :]
        self.b = (c['b0'] + (np.arange(self.h, dtype=np.float32) + .5 - g) / self.k)[:, None]
        self.g = g
        self.color = np.zeros((self.h, self.w, 3), np.float32)
        self.cut = Image.new('L', (self.w, self.h), 0)          # panel lines, cut in
        self.dots = Image.new('L', (self.w, self.h), 0)         # screws
        self.ink = Image.new('RGBA', (self.w, self.h), (0, 0, 0, 0))
        self.pen, self.dot, self.ink_pen = ImageDraw.Draw(self.cut), ImageDraw.Draw(self.dots), ImageDraw.Draw(self.ink)
        self.rough = np.full((self.h, self.w), .52, np.float32)
        self.metal = np.zeros((self.h, self.w), np.float32)
        self.tone = np.zeros((self.h, self.w), np.float32)      # panels a little lighter or darker

    def px(self, a, b):
        return (self.g + (a - self.c['a0']) * self.k, self.g + (b - self.c['b0']) * self.k)

    def line(self, pts, deep=200, wide=.007, screws=True):
        p = [self.px(*q) for q in pts]
        self.pen.line(p, fill=deep, width=max(1, round(wide * self.k)), joint='curve')
        if screws:
            for (a0, b0), (a1, b1) in zip(pts[:-1], pts[1:]):
                long = math.hypot(a1 - a0, b1 - b0)
                if long < .1:
                    continue
                n = int(long / .075)
                na, nb = -(b1 - b0) / long * .022, (a1 - a0) / long * .022
                for i in range(n):
                    t = (i + .5) / n
                    for s in (1, -1):
                        x, y = self.px(a0 + (a1 - a0) * t + s * na, b0 + (b1 - b0) * t + s * nb)
                        r = .0032 * self.k
                        self.dot.ellipse((x - r, y - r, x + r, y + r), fill=150)

    def panel(self, a0, b0, a1, b1, deep=190, tone=None, screws=True, r=.03):
        p, q = self.px(min(a0, a1), min(b0, b1)), self.px(max(a0, a1), max(b0, b1))
        self.pen.rounded_rectangle((*p, *q), radius=r * self.k, outline=deep, width=max(1, round(.006 * self.k)))
        if screws:
            n, m = max(2, int(abs(a1 - a0) / .07)), max(2, int(abs(b1 - b0) / .07))
            for i in range(n + 1):
                for b in (min(b0, b1) + .018, max(b0, b1) - .018):
                    self.screw(min(a0, a1) + .018 + (abs(a1 - a0) - .036) * i / n, b)
            for i in range(m + 1):
                for a in (min(a0, a1) + .018, max(a0, a1) - .018):
                    self.screw(a, min(b0, b1) + .018 + (abs(b1 - b0) - .036) * i / m)
        t = tone if tone is not None else dice.uniform(-.05, .05)
        i0, j0, i1, j1 = [int(max(0, v)) for v in (p[1], p[0], q[1], q[0])]
        self.tone[i0:i1, j0:j1] += t

    def screw(self, a, b):
        x, y = self.px(a, b)
        r = .0032 * self.k
        self.dot.ellipse((x - r, y - r, x + r, y + r), fill=150)

    def patch(self, pts, tone):
        """A panel of a slightly other shade, as one that was painted another year."""
        im = Image.new('L', (self.w, self.h), 0)
        ImageDraw.Draw(im).polygon([self.px(*p) for p in pts], fill=255)
        self.tone += np.asarray(im, np.float32) / 255 * tone

    def write(self, text, a, b, high, color, turn=0, flip=False):
        size = max(6, round(high * self.k * 1.35))
        font = ImageFont.truetype(FONT, size) if FONT else ImageFont.load_default(size)
        x0, y0, x1, y1 = font.getbbox(text)
        im = Image.new('RGBA', (x1 - x0 + 4, y1 - y0 + 4), (0, 0, 0, 0))
        ImageDraw.Draw(im).text((2 - x0, 2 - y0), text, font=font, fill=color)
        if flip:
            im = im.transpose(Image.FLIP_LEFT_RIGHT)
        im = im.rotate(turn, expand=True, resample=Image.BICUBIC)
        x, y = self.px(a, b)
        self.ink.alpha_composite(im, (max(0, int(x - im.width / 2)), max(0, int(y - im.height / 2))))

    def shape(self, pts, color):
        self.ink_pen.polygon([self.px(*p) for p in pts], fill=color)

    def finish(self, wear, along='a'):
        """Colour, normal and roughness of the whole chart. `along` is which way the air runs over it."""
        h, w = self.h, self.w
        cut = np.asarray(self.cut, np.float32) / 255
        dots = np.asarray(self.dots, np.float32) / 255
        soft = lambda im, r: np.asarray(im.filter(ImageFilter.GaussianBlur(r)), np.float32) / 255
        near = soft(self.cut, .02 * self.k)
        span_a, span_b = w / self.k, h / self.k
        big = noise(h, w, span_b * .9, span_a * .9)
        fine = noise(h, w, span_b * 9, span_a * 9, 3)
        run = noise(h, w, span_b * (14 if along == 'a' else .5), span_a * (.5 if along == 'a' else 14), 3)
        # Dirt creeps back from the lines with the air.
        k = max(2, int(.30 * self.k))
        small = np.asarray(self.cut.resize((max(1, w // 4), max(1, h // 4)), Image.BOX), np.float32) / 255
        trail = np.zeros_like(small)
        steps = max(1, k // 4)
        keep = np.zeros(small.shape[0] if along == 'a' else small.shape[1], np.float32)
        fall = math.exp(-1 / (steps * .4))
        for i in range(small.shape[1] if along == 'a' else small.shape[0]):
            now = small[:, i] if along == 'a' else small[i]
            keep = np.maximum(keep * fall, now)
            if along == 'a': trail[:, i] = keep
            else: trail[i] = keep
        trail = np.asarray(Image.fromarray(trail).resize((w, h), Image.BILINEAR))
        c = self.color * (1 + self.tone[..., None])
        c = c * (1 + (big * .16 + fine * .07 + run * .12)[..., None] * wear)
        c = c * (1 - (trail * np.clip(.35 + run * 1.5, 0, 1) * .22 * wear)[..., None])
        c = c * (1 - .10 * near[..., None]) * (1 - .52 * cut[..., None]) * (1 - .28 * dots[..., None])
        ink = np.asarray(self.ink, np.float32)
        part = ink[..., 3:] / 255 * np.clip(.86 + fine[..., None] * .5, 0, 1)
        c = c * (1 - part) + ink[..., :3] * part
        deep = -(soft(self.cut, .8) * 1.0 + soft(self.dots, .7) * .6) + big * .10 + fine * .05
        gy, gx = np.gradient(deep)
        self.gx, self.gy = gx * 1.5, gy * 1.5
        self.rough = np.clip(self.rough + big * .22 + run * .12 + trail * .1 * wear + cut * .2, .05, 1)
        self.out = np.clip(c, 0, 255)


FONT = next((f for f in ('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', '/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf') if __import__('os').path.exists(f)), None)
INK = (52, 57, 62, 235)
PALE = (150, 158, 164, 235)


def body_up(c):
    s, q = c.a, np.abs(c.b)
    way = noise(c.h, c.w, 5, 9, 2)
    dark = smooth(s + way * 1.0, 2.35, 2.50) * (1 - smooth(s + q * .35 + way * 1.4, 11.7, 11.95))
    c.color[:] = MID + (DARK - MID) * dark[..., None]
    nose = 1 - smooth(s, 2.015, 2.022)
    c.color[:] = c.color * (1 - nose[..., None]) + (MID * .90 + np.array([2, 1, -1])) * nose[..., None]
    c.rough[:] = .55 - .10 * nose
    c.line([(2.02, -2), (2.02, 2)], 255, .010)
    for at in (2.52, 5.98, 6.75, 7.22, 8.12, 9.05, 9.95, 10.85, 11.62, 12.50, 13.22, 13.95):
        c.line([(at, -2), (at, 2)])
    for side in (1, -1):
        S = lambda pts: [(a, side * b) for a, b in pts]
        c.line(S([(5.98, .46), (8.12, .42), (10.0, .37), (13.95, .37)]))
        c.line(S([(2.02, .30), (2.52, .36)]))
        c.line(S([(6.75, .95), (9.05, 1.0), (11.62, .86), (13.95, .72)]))
        c.line(S([(7.22, 1.42), (11.3, 1.36)]), 220, .008, False)
        c.line(S([(3.0, .74), (5.98, .86)]))
        for a0, a1, b0, b1 in ((2.62, 2.95, .42, .56), (3.35, 3.95, .80, .98), (4.05, 4.28, .82, 1.0), (5.25, 5.8, .92, 1.12), (6.05, 6.32, .58, .82), (6.4, 6.68, .60, .86), (7.35, 7.95, .52, .74),
                               (7.5, 7.72, .84, .96), (8.25, 8.98, .50, .92), (9.2, 9.55, .48, .70), (9.62, 9.88, .52, .72), (9.3, 9.8, .80, .93), (10.1, 10.75, .45, .62), (10.15, 10.4, .70, .82), (11.0, 11.5, .45, .75), (12.0, 12.4, .45, .68), (12.65, 12.85, .45, .58), (12.95, 13.12, .45, .66)):
            c.panel(a0, side * b0, a1, side * b1)
        # The walkway's edge, and where not to step.
        c.shape(S([(6.35, 1.02), (7.1, 1.06), (7.1, 1.075), (6.35, 1.035)]), PALE)
        c.write('NO STEP', 8.55, side * 1.16, .045, PALE, 0 if side > 0 else 180, flip=True)
        c.write('NO STEP', 11.9, side * .88, .045, INK, 0 if side > 0 else 180, flip=True)
    # The gun's port in the left shoulder: a slot, and the soot behind it.
    c.shape([(4.42, -.905), (4.50, -.93), (5.10, -.935), (5.16, -.91), (5.10, -.875), (4.50, -.875)], (22, 23, 25, 255))
    c.shape([(4.38, -.86), (5.22, -.86), (5.22, -.95), (4.38, -.95), (4.38, -.94), (5.2, -.94), (5.2, -.87), (4.38, -.87)], (108, 104, 98, 255))
    soot = np.exp(-((c.b + .91) / .07) ** 2) * smooth(s, 4.3, 4.5) * (1 - smooth(s, 5.1, 6.4))
    c.color *= (1 - .45 * soot)[..., None]
    # Where the tanker's boom goes in.
    c.panel(7.0, -.12, 7.42, .12, 255, -.05)
    c.shape([(6.62, -.02), (6.97, -.02), (6.97, .02), (6.62, .02)], PALE)
    c.shape([(6.97, -.15), (7.0, -.15), (7.0, .15), (6.97, .15)], PALE)
    # Soot and heat before the nozzle.
    heat = smooth(s + way * .5, 12.9, 14.25)
    c.color *= (1 - .22 * heat)[..., None]


def body_down(c):
    s, q = c.a, np.abs(c.b)
    way = noise(c.h, c.w, 5, 9, 2)
    reach = np.interp(s[0], [0, 2, 3, 5, 6.2, 9, 12, 14.3], [.03, .45, .55, .62, .95, 1.0, .75, .55])[None]
    low = 1 - smooth(q + way * .12, reach, reach + .05)
    c.color[:] = MID + (LIGHT - MID) * low[..., None]
    nose = 1 - smooth(s, 2.015, 2.022)
    c.color[:] = c.color * (1 - nose[..., None]) + (MID * .90 + np.array([2, 1, -1])) * nose[..., None]
    c.line([(2.02, -2), (2.02, 2)], 255, .010)
    for at in (2.75, 3.45, 6.6, 7.22, 8.0, 8.85, 9.75, 10.62, 11.4, 12.3, 13.1, 13.95):
        c.line([(at, -2), (at, 2)])
    for side in (1, -1):
        S = lambda pts: [(a, side * b) for a, b in pts]
        c.line(S([(6.3, .55), (9.75, .55), (13.95, .38)]))
        c.line(S([(6.3, 1.1), (9.0, 1.12), (13.95, .78)]))
        # The main wheels' doors.
        c.panel(8.0, side * .06, 9.7, side * .52, 255, .02)
        for a0, a1, b0, b1 in ((2.2, 2.62, .15, .45), (2.85, 3.35, .2, .6), (3.6, 4.1, .55, .85), (6.7, 7.15, .6, 1.0), (7.3, 7.9, .65, 1.05), (8.1, 8.7, .62, 1.05), (9.0, 9.6, .62, 1.05), (9.9, 10.5, .45, .85), (10.8, 11.3, .1, .4), (10.8, 11.3, .5, .8), (11.6, 12.1, .1, .4), (12.45, 13.0, .1, .42)):
            c.panel(a0, side * b0, a1, side * b1)
        c.shape(S([(3.05, .93), (3.55, .93), (3.55, .915), (3.05, .915)]), INK)
        c.write('RESCUE', 3.3, side * .87, .05, (170, 140, 60, 235), 180 if side > 0 else 0)
    # Oil that ran back along the belly.
    run = np.clip(noise(c.h, c.w, 40, 2, 3) * 2.2, 0, 1) * smooth(s, 8.5, 10.5) * np.exp(-(q / .75) ** 4)
    c.color *= (1 - .30 * run)[..., None]
    c.color *= (1 - .25 * smooth(s + way * .5, 12.9, 14.25))[..., None]


def intake(c):
    c.color[:] = LIGHT
    whole = c.c['b1']
    top = smooth(np.abs(c.b - whole * .32), whole * .20, whole * .24)
    c.color[:] = LIGHT + (MID - LIGHT) * (top * .8)[..., None]
    lip = 1 - smooth(c.a, 4.30, 4.36)
    c.color[:] = c.color * (1 - lip[..., None]) + np.array([112, 116, 118.]) * lip[..., None]
    for at in (4.62, 5.4, 6.18):
        c.line([(at, 0), (at, whole)], 200)
    for f in (.12, .22, .32, .42, .52):
        c.line([(4.62, whole * f), (6.5, whole * f)], 150)
    c.panel(5.5, whole * .06, 6.0, whole * .11); c.panel(5.5, whole * .53, 6.0, whole * .58)
    # A warning on both cheeks: a triangle, as on every jet's mouth.
    for f in (.075, .565):
        m = whole * f
        c.shape([(4.72, m), (5.0, m - .13), (5.0, m + .13)], (150, 60, 48, 255))
        c.shape([(4.79, m), (4.975, m - .085), (4.975, m + .085)], (176, 178, 176, 255))


def wing(c, up, side):
    b, s = c.a, c.b
    if up:
        c.color[:] = DARK
        edge = smooth(b + noise(c.h, c.w, 6, 5, 2) * .5, 4.15, 4.35)
        c.color[:] = DARK + (MID - DARK) * edge[..., None]
    else:
        c.color[:] = LIGHT
    F, B = J.wing_front, J.wing_back
    x = lambda y, share: F(y) + (B(y) - F(y)) * share
    lead, back = (lambda y: x(y, J.lead_share(y))), (lambda y: x(y, J.back_share(y)))
    c.line([(1.0, lead(1.0) - .0), (4.6, lead(4.6))], 255, .009)
    c.line([(1.28, back(1.28)), (3.79, back(3.79)), (3.79, 11.3)], 255, .009)
    for t in (.36, .52):
        c.line([(1.3, x(1.3, t)), (4.55, x(4.55, t + .02))])
    for y in (1.62, 2.35, 3.02, 3.79, 4.30):
        c.line([(y, lead(y)), (y, back(y) if y < 3.79 else B(y))])
    for y0, y1, t0, t1 in ((1.75, 2.2, .38, .50), (2.45, 2.9, .39, .50), (3.1, 3.6, .40, .50), (1.75, 2.2, .56, .70), (2.45, 2.9, .57, .70), (3.15, 3.6, .56, .68), (3.9, 4.2, .42, .55)):
        c.panel(y0, x((y0 + y1) / 2, t0), y1, x((y0 + y1) / 2, t1))
    for y in (1.9, 2.55, 3.2, 3.9):
        c.line([(y, F(y) + .05), (y, lead(y))], 130, .005, False)
    for y in (1.95, 2.6, 3.25):
        c.line([(y, back(y)), (y, 11.3)], 130, .005, False)
    if not up:
        # Where the pylons are bolted on: three hard points.
        for y in (1.81, 3.05, 3.99):
            c.panel(y - .05, x(y, .30), y + .05, x(y, .62), 220, -.06)
    front = np.vectorize(F)(b[0])[None]
    worn = (1 - smooth(s - front + noise(c.h, c.w, 30, 30, 2) * .05, .012, .035))
    c.color[:] = c.color * (1 - worn[..., None] * .5) + np.array([138, 140, 140.]) * worn[..., None] * .5
    if up:
        c.write('NO STEP', 2.6, x(2.6, .93), .05, PALE, 0 if side > 0 else 180, flip=side < 0)
        c.write('NO STEP', 2.6, F(2.6) + .22, .045, PALE, -40, flip=side < 0)


def tail(c, up, side):
    b, s = c.a, c.b
    c.color[:] = MID if up else LIGHT * .97
    front = lambda y: 12.62 + (y - 1.07) * .8439
    c.line([(1.0, front(1.0) + .20), (2.72, front(2.72) + .14), (2.72, 14.8)], 210)
    c.line([(1.0, 14.45), (2.72, 14.50)], 210)
    c.line([(1.0, 13.55), (2.72, 14.18)], 170)
    c.line([(1.75, front(1.75)), (1.75, 14.8)], 170)
    c.panel(1.15, 13.4, 1.38, 13.75)
    worn = 1 - smooth(s - np.vectorize(front)(b[0])[None] + noise(c.h, c.w, 30, 30, 2) * .05, .012, .035)
    c.color[:] = c.color * (1 - worn[..., None] * .5) + np.array([146, 146, 144.]) * worn[..., None] * .5


def fin(c, side):
    z, s = c.a, c.b
    c.color[:] = MID
    base = 1 - smooth(z + noise(c.h, c.w, 6, 6, 2) * .4 + (s - 10) * .02, .74, .82)
    c.color[:] = MID + (DARK - MID) * (base * (1 - smooth(s, 11.7, 12.3)))[..., None]
    F = lambda h: float(np.interp(h, [1.13, 3.38], [11.66, 14.09]))
    R = lambda h: float(np.interp(h, [1.13, 3.38], [14.27, 15.40]))
    H = lambda h: float(np.interp(h, [1.23, 3.18], [13.56, 14.88]))
    c.line([(1.23, H(1.23)), (3.18, H(3.18))], 255, .009)
    c.line([(3.18, F(3.18)), (3.18, R(3.18))], 230)
    c.line([(1.215, 11.7), (1.215, 14.4)], 230)
    c.line([(1.3, F(1.3) + .22), (3.18, F(3.18) + .16)], 210)
    for h in (1.62, 2.1, 2.62):
        c.line([(h, F(h) + .2), (h, H(h))], 190)
    c.line([(1.215, 12.75), (3.18, 14.55)], 170)
    c.panel(.80, 12.0, 1.10, 12.5); c.panel(.80, 12.7, 1.10, 13.15); c.panel(.80, 13.35, 1.10, 13.75)
    for h in (1.7, 2.25, 2.8):
        c.line([(h, H(h)), (h, R(h))], 130, .005, False)
    # Letters and a number of its own, in the dark tone; `a` is height here, so they are turned.
    right = side > 0
    c.write('RV', 2.36, 13.95, .36, INK, -90, flip=right)
    c.write('79', 1.88, 13.80 if right else 13.14, .13, INK, -90, flip=right)
    c.write('016', 1.88, 13.34 if right else 13.62, .20, INK, -90, flip=right)


def nozzle(c):
    s, r = c.a, c.b
    share = (r / 3.5 * 15) % 1.0
    tone = np.array([112, 106, 99.])
    c.color[:] = tone
    burnt = smooth(s, .08, .8)
    blue = np.exp(-((s - .42) / .16) ** 2)
    c.color[:] = c.color * (1 - .42 * burnt[..., None]) + np.array([-6, 2, 16.]) * blue[..., None]
    c.color *= (1 + .10 * np.cos(share * 2 * math.pi))[..., None]
    c.color *= (1 + noise(c.h, c.w, 60, 1.5, 3) * .5)[..., None]
    c.color *= np.where((share < .05) | (share > .95), .45, 1.0)[..., None]
    ring = (s < .1)
    c.color[np.broadcast_to(ring, c.color.shape[:2])] = MID * .72
    c.metal[:] = np.where(s < .1, 0, .75)
    c.rough[:] = .46


def brake(c):
    c.color[:] = MID * .96
    c.line([(.62, 13.77), (.62, 14.7)], 170)
    c.panel(.68, 13.9, 1.0, 14.5, screws=True)
    c.color *= (1 - .18 * smooth(c.b, 13.8, 14.7))[..., None]


def shade(sheet, solids):
    """How much of the sky each corner sees, laid into the paint: the corners between wing and body come out darker."""
    import bpy  # its mathutils comes with it
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    keep = [s for s in solids if s.name not in ('Glass', 'Marks', 'NozzleHalf', 'NozzleOpen') and s.kind not in ('Glow', 'Cloud')]
    v, f = [], []
    for s in keep:
        n = len(v)
        v += [Vector(p) for p in s.v]
        f += [[n + i for i in q] for q in s.f]
    tree = BVHTree.FromPolygons(v, f)
    k = 48
    i = np.arange(k) + .5
    p, a = np.arccos(np.sqrt(1 - i / k)), math.pi * (1 + 5 ** .5) * i
    hemi = np.c_[np.cos(a) * np.sin(p), np.sin(a) * np.sin(p), np.cos(p)]
    seen, spots = {}, {}
    for s in keep:
        places, normals, marks, _ = s.triangles()
        for q, n, m in zip(places, normals, marks):
            if m[0] not in ('up', 'down', 'intake'):
                continue
            key = tuple(np.round(q, 3)) + tuple(np.round(n, 1))
            if key not in seen:
                t = np.cross(n, [0, 1, 0] if abs(n[1]) < .9 else [1, 0, 0]); t /= np.linalg.norm(t)
                b = np.cross(n, t)
                hits = 0.0
                for h in hemi:
                    d = h[0] * t + h[1] * b + h[2] * n
                    _, _, _, far = tree.ray_cast(Vector(q + n * .012), Vector(d), 1.6)
                    if far is not None:
                        hits += 1 - far / 1.6
                seen[key] = 1 - hits / k
            spots.setdefault(m[0], []).append((m[1], m[2], seen[key]))
    return spots


def main(out, pixels):
    from scipy.interpolate import griddata
    sheet, solids, points = J.build(pixels)
    occluded = shade(sheet, solids)
    color = np.zeros((pixels, pixels, 3), np.uint8); normal = np.zeros_like(color); normal[:] = (128, 128, 255); rough = np.zeros_like(color)
    for n, chart in sheet.charts.items():
        x, y, w, h = chart['rect']
        if n in J.SWATCHES:
            c, r, m = J.SWATCHES[n]
            color[y:y + h, x:x + w] = c; rough[y:y + h, x:x + w] = (0, int(r * 255), int(m * 255))
            continue
        c = Coat(sheet, n)
        side = 1 if 'R' in n else -1
        if n == 'up': body_up(c)
        elif n == 'down': body_down(c)
        elif n == 'intake': intake(c)
        elif n.startswith('wing'): wing(c, n.endswith('up'), side)
        elif n.startswith('tail'): tail(c, n.endswith('up'), side)
        elif n.startswith('fin'): fin(c, side)
        elif n == 'nozzle': nozzle(c)
        else: brake(c)
        along = 'a' if n in ('up', 'down', 'intake', 'nozzle') else 'b'
        c.finish(1.0, along)
        if n[:4] in ('wing', 'tail'):
            root = 1.28 if n[0] == 'w' else 1.07
            c.out *= (1 - .30 * np.exp(-np.maximum(c.a - root, 0) / .10))[..., None]
        if n.startswith('fin'):
            c.out *= (1 - .30 * np.exp(-np.maximum(c.a - .64, 0) / .10) - .25 * np.exp(-((c.a - 1.215) / .03) ** 2))[..., None]
        if n in occluded:
            p = np.array(occluded[n])
            p = p[p[:, 2] > .12]        # the others are inside something
            gx, gy = np.meshgrid(np.linspace(c.a.min(), c.a.max(), 220), np.linspace(c.b.min(), c.b.max(), 220))
            p[:, :2] += dice.normal(0, 1e-5, (len(p), 2))
            see = griddata(p[:, :2], p[:, 2], (gx, gy), 'linear')
            see = np.where(np.isnan(see), griddata(p[:, :2], p[:, 2], (gx, gy), 'nearest'), see)
            see = np.asarray(Image.fromarray(see.astype(np.float32)).resize((w, h), Image.BILINEAR))
            c.out *= (.45 + .55 * np.clip(see * 1.15, 0, 1))[..., None]
        color[y:y + h, x:x + w] = c.out
        nz = 1 / np.sqrt(c.gx ** 2 + c.gy ** 2 + 1)
        normal[y:y + h, x:x + w] = np.stack([(-c.gx * nz * .5 + .5) * 255, (c.gy * nz * .5 + .5) * 255, (nz * .5 + .5) * 255], -1)
        rough[y:y + h, x:x + w, 1] = c.rough * 255; rough[y:y + h, x:x + w, 2] = c.metal * 255

    def png(a):
        b = io.BytesIO(); Image.fromarray(a).save(b, 'PNG'); return b.getvalue()

    def jpeg(a):
        # Half as fine as it is drawn: 36 pixels a stud, and the nearest view from outside shows about 20 on a 1080p screen.
        # A device finishes a new skin by itself the first time: 12 s for 4,096 pixels, 3 s for 2,048, measured on a PC.
        half = Image.fromarray(a).resize((pixels // 2, pixels // 2), Image.BOX)
        b = io.BytesIO(); half.save(b, 'JPEG', quality=92, subsampling=0); return b.getvalue()
    # The cloud: two halves, each soft at all its edges and torn along the wind.
    h, w = 512, 512
    both = []
    for _ in range(2):
        v, u = np.mgrid[0:h, 0:w // 2] / np.array([h, w // 2])[:, None, None]
        torn = noise(h, w // 2, 2.2, 7, 4)
        edge = smooth(u, 0, .16) * (1 - smooth(u, .72, 1)) * smooth(v, 0, .14) * (1 - smooth(v + torn * .5, .35, 1))
        both.append(np.clip(edge * (.86 + torn * 1.1), 0, 1))
    fog = np.full((h, w, 4), 255, np.uint8); fog[..., 3] = np.concatenate(both, 1) * 255
    fog[:, (0, w // 2 - 1, w // 2, w - 1), 3] = 0
    told = write_glb(out, solids, sheet, dict(Skin=dict(pictures=dict(color=jpeg(color), rough=jpeg(rough), normal=jpeg(normal))),
                     Glass=dict(color=(.035, .040, .034, .40), rough=.04), Marks=dict(color=(1, .19, .015, 1), rough=.5), Glow=dict(color=(1, .8, .6, 1), rough=.5), Cloud=dict(picture=png(fog), rough=1)), points)
    # The burner's light: round, and soft to its edge.
    y, x = np.mgrid[-1:1:256j, -1:1:256j]
    low = math.exp(-(1 / .38) ** 2)
    light = np.full((256, 256, 4), 255, np.uint8)
    light[..., 3] = np.clip((np.exp(-(x * x + y * y) / .38 ** 2) - low) / (1 - low), 0, 1) * 255
    Image.fromarray(light).save(os.path.join(os.path.dirname(out) or '.', 'glow.png'))
    Image.fromarray(color).resize((1600, 1600), Image.BOX).save(out.replace('.glb', '-sheet.jpg'), quality=88)
    print(sum(t for _, t in told), 'triangles,', round(sheet.k), 'pixels a metre')


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 4096)
