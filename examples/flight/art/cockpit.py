"""cockpit.py <out.glb> [pixels]: what an F-16's pilot has around, seen from the seat only.

Laid out by the pilot's own angles: 15 degrees down over the nose, 40 over the side, the seat leaned back 30, the stick at
the right and the throttle at the left. Places are in metres: x to the right, y up, s from the tip of the nose, as in
jet_shape.py. The model's middle is the eye."""
import io, math, sys
import numpy as np
from PIL import Image, ImageDraw
import jet_shape as J
import jet as P
from solid import Sheet, Solid, monotone, write_glb

EYE = np.array([0, .80, 4.28])
GREY, SOFT, BLACK = np.array([122, 128, 132.]), np.array([98, 103, 106.]), np.array([40, 41, 43.])
WORDS = (196, 202, 200, 235)
dice = np.random.default_rng(79)


def place(x, y, s):
    return (x - EYE[0], y - EYE[1], s - EYE[2])


class Room:
    def __init__(self, pixels):
        self.sheet = Sheet(pixels)
        self.coats = {}
        for name in SWATCHES:
            self.sheet.chart(name, 0, 1, 0, 1, .012)

    def skin(self, solid, name, at, na, nb, a, b, scale=1.0, to=(0, 0, 0), paint=None):
        """A curved face: `at(a, b)` gives a place. a and b are metres on the sheet. It looks towards `to`."""
        self.sheet.chart(name, *a, *b, scale)
        self.coats[name] = paint or plain(GREY)
        As, Bs = np.linspace(*a, na + 1), np.linspace(*b, nb + 1)
        verts = [place(*at(x, y)) for x in As for y in Bs]
        n = nb + 1
        faces, spots = [], []
        for i in range(na):
            for j in range(nb):
                f = [i * n + j, (i + 1) * n + j, (i + 1) * n + j + 1, i * n + j + 1]
                t = [(name, As[i], Bs[j]), (name, As[i + 1], Bs[j]), (name, As[i + 1], Bs[j + 1]), (name, As[i], Bs[j + 1])]
                p = np.array([verts[k] for k in f])
                way = np.cross(p[2] - p[0], p[3] - p[1])
                if way @ (np.array(to) - p.mean(0)) < 0:
                    f, t = f[::-1], t[::-1]
                faces.append(tuple(f)); spots.append(t)
        solid.add(verts, faces, spots)

    def block(self, solid, x0, x1, y0, y1, s0, s1, chart, turn=0.0, about=None):
        corners = [(x, y, s) for x in (x0, x1) for y in (y0, y1) for s in (s0, s1)]
        if turn:
            ay, as_ = about or ((y0 + y1) / 2, (s0 + s1) / 2)
            c, d = math.cos(turn), math.sin(turn)
            corners = [(x, ay + (y - ay) * c - (s - as_) * d, as_ + (y - ay) * d + (s - as_) * c) for x, y, s in corners]
        start = len(solid.f)
        solid.flat([place(*p) for p in corners], [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)], chart)
        self.out(solid, start)

    @staticmethod
    def out(solid, start):
        """Each face looks away from the middle of what was added."""
        v = np.array(solid.v)
        ids = sorted({i for f in solid.f[start:] for i in f})
        mid = v[ids].mean(0)
        for i in range(start, len(solid.f)):
            p = v[list(solid.f[i])]
            if np.cross(p[1] - p[0], p[2] - p[0]) @ (p.mean(0) - mid) < 0:
                solid.f[i], solid.t[i] = solid.f[i][::-1], solid.t[i][::-1]

    def pipe(self, solid, rows, chart, n=10, caps=True):
        """Rings along a line: (x, y, s), half width and half depth, the frame's two directions."""
        verts = []
        for at, (ra, rb), (u, v) in rows:
            for k in range(n):
                t = 2 * math.pi * k / n
                q = np.array(at) + np.array(u) * ra * math.cos(t) + np.array(v) * rb * math.sin(t)
                verts.append(place(*q))
        start = len(solid.f)
        faces = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(rows) - 1) for k in range(n)]
        solid.flat(verts, faces, chart)
        if caps:
            solid.flat([verts[k] for k in range(n)], [tuple(range(n))], chart)
            solid.flat([verts[-n + k] for k in range(n)], [tuple(range(n))], chart)
        self.out(solid, start)

    def knob(self, solid, at, up, r, high, chart='knob', n=12):
        up = np.array(up, float); up /= np.linalg.norm(up)
        u = np.cross(up, (1, 0, .01)); u /= np.linalg.norm(u)
        v = np.cross(up, u)
        at = np.array(at)
        self.pipe(solid, [(at, (r, r), (u, v)), (at + up * high * .8, (r * .92, r * .92), (u, v)), (at + up * high, (r * .75, r * .75), (u, v))], chart, n)
        # Its white line.
        a = at + up * (high + .0006)
        w = r * .10
        self.lay(solid, [a - v * w, a - v * w + u * r * .7, a + v * w + u * r * .7, a + v * w], up, 'white')

    def lay(self, solid, quad, up, chart):
        p = np.array(quad)
        if np.cross(p[1] - p[0], p[2] - p[0]) @ np.array(up) < 0:
            quad = quad[::-1]
        solid.flat([place(*q) for q in quad], [(0, 1, 2, 3)], chart)


SWATCHES = dict(knob=((44, 45, 48), .45, 0), black=((26, 26, 28), .8, 0), dark=((40, 41, 44), .55, 0), key=((74, 78, 80), .6, 0), white=((205, 208, 205), .6, 0), grey=((86, 91, 95), .55, 0),
                steel=((120, 124, 128), .35, .8), olive=((74, 78, 62), .9, 0), strap=((58, 62, 50), .95, 0), red=((168, 32, 24), .6, 0), yellow=((205, 160, 30), .6, 0), cloth=((42, 45, 42), .95, 0))


def plain(tone, rough=.62):
    def paint(c):
        c.color[:] = tone
        c.rough[:] = rough
    return paint


def hood_paint(c):
    c.color[:] = BLACK
    c.rough[:] = .93
    for b in (-.17, .17):
        c.line([(c.c['a0'], b), (c.c['a1'], b)], 90, .003, False)


KEYS = (('1', 'ILS'), ('2', 'ALT'), ('3', 'DLNK'), ('4', 'STPT'), ('5', 'CRUS'), ('6', 'TIME'), ('7', 'MARK'), ('8', 'FIX'), ('9', 'A-CAL'), ('RCL', ''), ('0', 'M-SEL'), ('ENTR', ''))
PALE, DARK = (188, 190, 182, 255), (26, 27, 28, 255)


def key_paint(name, small):
    def paint(c):
        c.color[:] = PALE[:3]
        c.rough[:] = .55
        c.write(name, .0100 if not small else .0078, .0115, .0075 if len(name) == 1 else .0050, DARK, 90, True)
        if small:
            c.write(small, .0162, .0115, .0032, DARK, 90, True)
    return paint


def dial_paint(c, a, b, r, marks, name):
    """A round dial, its middle `a` down and `b` across. marks: what is written round it, over how many degrees, how many
    strokes between two. Its hand is the game's (dialed in screens.rivet)."""
    x, y = c.px(a, b)
    k = c.k
    for size, tone in ((r * 1.13, (72, 75, 78, 255)), (r * 1.06, (14, 14, 15, 255)), (r, (24, 25, 26, 255))):
        c.ink_pen.ellipse((x - size * k, y - size * k, x + size * k, y + size * k), fill=tone)
    words, over, between = marks
    for i in range((len(words) - 1) * between + 1):
        # Round from the top, to the right: down is the sheet's x, across its y.
        t = math.radians(over * i / ((len(words) - 1) * between))
        way = np.array([-math.cos(t), math.sin(t)])
        long = i % between == 0
        p, q = np.array([x, y]) + way * r * .95 * k, np.array([x, y]) + way * r * (.78 if long else .86) * k
        c.ink_pen.line((*p, *q), fill=(222, 224, 216, 255), width=max(1, round((.0014 if long else .0007) * k)))
        if long and words[i // between]:
            c.write(words[i // between], a - math.cos(t) * r * .60, b + math.sin(t) * r * .60, r * .20, (222, 224, 216, 255), 90, True)
    c.write(name, a + r * .32, b, r * .13, (170, 172, 166, 255), 90, True)


def boxes(c, a0, b0, a1, b1, name, turn=None, flip=True):
    """One panel of switches: black, a thin edge, its name and the words beside what it holds."""
    x0, y0 = c.px(a0, b0); x1, y1 = c.px(a1, b1)
    c.ink_pen.rounded_rectangle((x0, y0, x1, y1), radius=.004 * c.k, fill=(46, 48, 50, 255), outline=(84, 88, 90, 255), width=max(1, int(.0012 * c.k)))
    for a in (a0 + .007, a1 - .007):
        for b in (b0 + .007, b1 - .007):
            x, y = c.px(a, b); r = .0028 * c.k
            c.ink_pen.ellipse((x - r, y - r, x + r, y + r), fill=(120, 122, 122, 255))
            c.ink_pen.line((x - r * .7, y, x + r * .7, y), fill=(20, 20, 20, 255), width=max(1, int(.0008 * c.k)))
    if name:
        c.write(name, a0 + .008, (b0 + b1) / 2, .0062, WORDS, turn or 0, flip)


# ------------------------------------------------------------------ where things are
HOOD = [(2.76, .30, .395), (2.95, .315, .425), (3.15, .33, .452), (3.35, .345, .470), (3.52, .355, .476), (3.60, .36, .470)]     # s, half width, height in the middle
PANEL_TOP, PANEL_LOW = (3.500, .455), (3.655, .095)             # s, y: it leans away at the top
SCREEN = .148                                                   # a screen's side
CONSOLE = .205


def panel_at(x, down):
    """A place on the front panel, so many metres down it."""
    (s0, y0), (s1, y1) = PANEL_TOP, PANEL_LOW
    long = math.hypot(s1 - s0, y1 - y0)
    return (x, y0 + (y1 - y0) * down / long, s0 + (s1 - s0) * down / long)


PANEL_UP = np.array([0, PANEL_LOW[0] - PANEL_TOP[0], PANEL_TOP[1] - PANEL_LOW[1]]) / math.hypot(PANEL_LOW[0] - PANEL_TOP[0], PANEL_TOP[1] - PANEL_LOW[1])
PANEL_LONG = math.hypot(PANEL_LOW[0] - PANEL_TOP[0], PANEL_TOP[1] - PANEL_LOW[1])
DIALS, DIAL = [(.200, -.047), (.200, .047)], .038                 # how far down the panel and across, and half as wide
SCREENS = [(-.214, .146), (.214, .146)]                          # x, how far down the panel
GLASS = dict(at=(0, .735, 3.73), wide=.250, high=.280, lean=math.radians(27))


def wide_at(s):
    return J.room(s) + .012


def build(pixels):
    r = Room(pixels)
    tub = Solid('Tub', crease=40)

    # The hood over the panel, a soft arch, and its lip towards the pilot.
    def hood(s, q):
        w, top = np.interp(s, [h[0] for h in HOOD], [h[1] for h in HOOD]), np.interp(s, [h[0] for h in HOOD], [h[2] for h in HOOD])
        t = q / .40
        return (w * math.sin(t * math.pi / 2) if abs(t) < 1 else math.copysign(w, t), top - .085 * abs(t) ** 2.6, s)
    r.skin(tub, 'hood', hood, 8, 22, (2.76, 3.60), (-.40, .40), 1, (0, 9, 0), hood_paint)
    def lip(d, q):
        x, y, s = hood(3.60, q)
        return (x * (1 - d * .4), y - d, s - max(0, d - .012) * .5)
    r.skin(tub, 'lip', lip, 3, 22, (0, .036), (-.40, .40), 1, (0, 0, 0), plain(BLACK, .8))
    def under(d, q):
        x, y, s = lip(.036, q)
        return (x, y - d * .05, s - d)
    r.skin(tub, 'under', under, 1, 22, (0, .14), (-.40, .40), .4, (0, -9, 0), plain(BLACK * .5, .9))

    # The front panel.
    def panel_paint(c):
        c.color[:] = SOFT * .62
        c.rough[:] = .6
        half = SCREEN / 2
        for x, down in SCREENS:
            a, b = c.px(down - half - .022, x - half - .022), c.px(down + half + .022, x + half + .022)
            c.ink_pen.rounded_rectangle((*a, *b), radius=.008 * c.k, fill=(44, 45, 48, 255), outline=(14, 14, 15, 255), width=max(1, int(.002 * c.k)))
            for i in range(5):
                for u, v in ((down - half - .011, x - half + SCREEN * (i + .5) / 5), (down + half + .011, x - half + SCREEN * (i + .5) / 5), (down - half + SCREEN * (i + .5) / 5, x - half - .011), (down - half + SCREEN * (i + .5) / 5, x + half + .011)):
                    p, q = c.px(u - .0055, v - .0075), c.px(u + .0055, v + .0075)
                    c.ink_pen.rounded_rectangle((*p, *q), radius=.002 * c.k, fill=PALE, outline=(18, 18, 19, 255), width=max(1, int(.001 * c.k)))
        for x0, x1, d0, d1, name in ((-.095, .095, .012, .145, ''), (-.095, .095, .152, .30, ''), (-.36, -.105, .250, .32, 'WHEELS'), (.105, .36, .250, .32, 'LIQUID OXYGEN'), (-.366, -.318, .05, .242, 'ARMS'), (.318, .366, .05, .242, 'FUEL')):
            boxes(c, d0, x0, d1, x1, name, 90)
        dial_paint(c, *DIALS[0], DIAL, (('0', '1', '2', '3', '4', '5', '6', '7', '8'), 320, 2), 'KNOTS')
        dial_paint(c, *DIALS[1], DIAL, (('0', '1', '2', '3', '4', '5', '6', '7', '8', '9', ''), 360, 5), 'FEET')
    r.skin(tub, 'panel', lambda d, x: panel_at(x, max(d, .012 + .085 * abs(x / .37) ** 2.6)), 12, 14, (0, PANEL_LONG), (-.37, .37), 1.5, (0, 0, 0), panel_paint)
    up = PANEL_UP

    def on_panel(x, down, off=0.0):
        return np.array(panel_at(x, down)) + up * off

    def button(x, down, w, h, off, chart, text=None):
        c = [on_panel(x + a * w / 2, down + b * h / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        t = [q + up * off for q in c]
        start = len(tub.f)
        tub.flat([place(*q) for q in c + t], [(4, 5, 6, 7), (0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], chart)
        r.out(tub, start)

    # A raised frame round each screen.
    for x, down in SCREENS:
        h = SCREEN / 2
        for (ax, ad, w, d) in ((0, -h - .003, SCREEN + .012, .006), (0, h + .003, SCREEN + .012, .006), (-h - .003, 0, .006, SCREEN), (h + .003, 0, .006, SCREEN)):
            button(x + ax, down + ad, w, d, .008, 'dark')
    for x, down, size in ((-.342, .09, .012), (-.342, .145, .012), (-.342, .20, .010), (.342, .09, .012), (.342, .145, .010), (.342, .20, .012), (-.31, .287, .013), (-.23, .287, .010), (-.16, .287, .010), (.16, .287, .010), (.23, .287, .013), (.30, .287, .010), (0, .264, .014), (-.07, .272, .009), (.07, .272, .009)):
        r.knob(tub, on_panel(x, down), up, size, .016)
    # The handle for the wheels, at the left.
    r.pipe(tub, [(on_panel(-.268, .302), (.006, .006), ((1, 0, 0), (0, 1, 0))), (on_panel(-.268, .302, .05), (.006, .006), ((1, 0, 0), (0, 1, 0)))], 'steel', 8)
    q = on_panel(-.268, .302, .055)
    r.pipe(tub, [(q + np.array([-.016, 0, 0]), (.017, .017), ((0, 1, 0), (0, 0, 1))), (q + np.array([.016, 0, 0]), (.017, .017), ((0, 1, 0), (0, 0, 1)))], 'red', 14)

    # Between the knees.
    def knees(c):
        c.color[:] = SOFT * .6
        for i in range(4):
            boxes(c, .012 + i * .088, -.098, .012 + i * .088 + .08, .098, ('COMPASS', 'TRIM', 'RADIO', 'LAMPS')[i], 90)
    (s0, y0) = PANEL_LOW
    r.skin(tub, 'knees', lambda d, x: (x, y0 - d, s0 + d * .28), 1, 1, (0, .37), (-.108, .108), 1.0, (0, 0, 0), knees)
    kn = np.array([0, .27, .96])
    for i in range(4):
        for x in (-.06, 0, .06):
            d = .052 + i * .088
            r.knob(tub, (x, y0 - d, s0 + d * .28), kn, .012 if (i + int(x * 100)) % 2 else .009, .013)
    for side in (1, -1):
        r.skin(tub, f'kneeside{side}', lambda a, d, side=side: (side * .108, y0 - d, s0 + d * .28 - a), 1, 1, (0, .3), (0, .37), .4, (side * 9, 0, 0), plain(SOFT * .45))
        # The dark beside it, where the feet go.
        r.skin(tub, f'feet{side}', lambda a, d, side=side: (side * (.108 + a), y0 - d, s0 - .02), 1, 1, (0, .3), (0, .45), .2, (0, 0, 0), plain(BLACK * .35, .95))

    # Each side: the wall from the sill down, the console, its inner face.
    sill = lambda s: float(monotone(J.SILL, s)[0, 0])
    for side, tag in ((1, 'R'), (-1, 'L')):
        def wall_paint(c):
            c.color[:] = GREY * .86
            for a in (3.75, 4.10, 4.50, 4.86):
                c.line([(a, -.1), (a, .5)], 170, .003, False)
            c.line([(3.3, .060), (5.1, .060)], 200, .004)
            for a in (3.80, 4.16, 4.56):
                c.panel(a, .080, a + .28, .175, 170, 0, True, .008)
        def wall(s, d, side=side):
            top, w = sill(s) + .002, wide_at(s)
            return (side * (w + .010 * math.sin(math.pi * min(1, d / .24))), top - d * (top - CONSOLE) / .24, s)
        r.skin(tub, f'wall{tag}', wall, 14, 5, (2.95, 5.08), (0, .24), .8, (0, .1, 0), wall_paint)
        def console_paint(c, side=side):
            c.color[:] = GREY * .55
            names = ('LIGHTS', 'AIR', 'NAV', 'SENSORS', 'OXYGEN', 'SPARE', 'STATIC') if side > 0 else ('TEST', 'THROTTLE', 'FLAPS', 'ENGINE', 'FUEL', 'RADIO', 'TRIM', 'G SUIT')
            at = 3.60
            k = 0
            while at < 4.85:
                deep = (.105, .14, .085, .165, .12)[(k + (side > 0)) % 5]
                boxes(c, at, .242, at + deep - .004, .400, names[k % len(names)], 90, side > 0)
                at += deep; k += 1
        r.skin(tub, f'console{tag}', lambda s, x, side=side: (side * x, CONSOLE + (x - .24) * .10, s), 1, 1, (3.52, 5.05), (.232, .425), 1.4, (0, 9, 0), console_paint)
        r.skin(tub, f'inner{tag}', lambda s, d, side=side: (side * (.232 - d * .06), CONSOLE - d, s), 1, 1, (3.52, 5.05), (0, .52), .5, (0, -.3, 0), plain(GREY * .42))
        at, k = 3.60, 0
        cy = lambda x: CONSOLE + (x - .24) * .10
        while at < 4.85:
            deep = (.105, .14, .085, .165, .12)[(k + (side > 0)) % 5]
            busy = (side > 0 and 3.80 < at + deep / 2 < 4.06) or (side < 0 and 3.74 < at + deep / 2 < 4.16)
            if not busy:
                rows = max(1, int(deep / .05))
                for i in range(rows):
                    for j in range(4):
                        x, s = .265 + j * .037, at + deep * (i + .5) / rows
                        kind = dice.random()
                        if kind < .45:
                            r.knob(tub, (side * x, cy(x), s), (0, 1, 0), dice.choice([.008, .010, .013]), .014)
                        elif kind < .85:
                            # A switch: a ring and its small lever.
                            r.pipe(tub, [((side * x, cy(x), s), (.007, .007), ((1, 0, 0), (0, 0, 1))), ((side * x, cy(x) + .004, s), (.006, .006), ((1, 0, 0), (0, 0, 1)))], 'steel', 8)
                            tilt = dice.choice([-.007, .007])
                            r.pipe(tub, [((side * x, cy(x) + .003, s), (.0022, .0022), ((1, 0, 0), (0, 0, 1))), ((side * x, cy(x) + .022, s + tilt), (.0036, .0036), ((1, 0, 0), (0, 0, 1)))], 'steel', 6)
            at += deep; k += 1
        # The rail the canopy closes on, and the canopy's own frame along it.
        steps = np.linspace(2.80, 5.08, 18)
        r.pipe(tub, [((side * (wide_at(s) + .004), sill(s) + .004, s), (.016, .012), ((1, 0, 0), (0, 1, 0))) for s in steps], 'dark', 8)
        r.pipe(tub, [((side * (wide_at(s) + .020), sill(s) + .026, s), (.010, .014), ((1, 0, 0), (0, 1, 0))) for s in steps], 'grey', 8)
        # The handle on the rail to hold on by.
        r.pipe(tub, [((side * (wide_at(s) - .02), sill(s) + h, s), (.007, .007), ((1, 0, 0), (0, 1, 0))) for s, h in ((3.34, -.01), (3.36, .035), (3.40, .048), (3.52, .048), (3.56, .035), (3.58, -.01))], 'steel', 8)

    # Floor, and the wall behind the seat.
    r.skin(tub, 'floor', lambda s, x: (x, -.32, s), 1, 1, (3.3, 5.05), (-.3, .3), .2, (0, 9, 0), plain(BLACK * .5, .95))
    r.skin(tub, 'behind', lambda y, x: (x * (1 if y < .5 else .8), y, 5.04 + max(0, y - .3) * .12), 6, 1, (-.32, .74), (-.42, .42), .6, (0, 0, -9), plain(GREY * .5))

    # The seat, leaned back 30 degrees: the back, the box over it, the belts.
    lean = math.radians(30)
    about = (-.1, 4.62)
    r.block(tub, -.235, .235, -.30, .60, 4.70, 4.80, 'cloth', lean, about)
    r.block(tub, -.255, .255, -.30, .56, 4.79, 4.90, 'dark', lean, about)
    r.block(tub, -.15, .15, .60, .86, 4.72, 4.86, 'dark', lean, about)
    r.block(tub, -.115, .115, .63, .83, 4.705, 4.73, 'olive', lean, about)
    for side in (1, -1):
        r.block(tub, side * .09 - .02, side * .09 + .02, .02, .60, 4.692, 4.70, 'strap', lean, about)
        r.block(tub, side * .20 - .014, side * .20 + .014, .52, .92, 4.72, 4.90, 'grey', lean, about)
    r.block(tub, -.225, .225, -.27, -.14, 4.08, 4.70, 'cloth')
    r.block(tub, -.245, .245, -.30, -.16, 4.06, 4.72, 'dark')
    # What one pulls to get out, between the legs.
    r.pipe(tub, [((x, y, 4.06), (.007, .007), ((1, 0, 0), (0, 0, 1))) for x, y in ((-.035, -.17), (-.035, -.10), (-.02, -.082), (.02, -.082), (.035, -.10), (.035, -.17))], 'yellow', 8)

    # The hoop behind the head that the canopy ends in.
    ring = J.canopy_ring(5.02, 0.0, 25)
    ring = np.array(ring)
    mid = np.array([0, .45])
    for inner, outer, s0, s1, chart in ((.90, 1.0, 5.00, 5.05, 'dark'),):
        for i in range(len(ring) - 1):
            a, b = ring[i][:2], ring[i + 1][:2]
            pts = []
            for p in (a, b):
                for k in (inner, outer):
                    q = mid + (np.array(p) - mid) * k
                    pts += [(q[0], q[1], s0), (q[0], q[1], s1)]
            start = len(tub.f)
            tub.flat([place(*p) for p in pts], [(0, 2, 6, 4), (0, 4, 5, 1)], chart)
            v = np.array(tub.v)
            for j in range(start, len(tub.f)):
                p = v[list(tub.f[j])]
                if np.cross(p[1] - p[0], p[2] - p[0]) @ -p.mean(0) < 0:
                    tub.f[j], tub.t[j] = tub.f[j][::-1], tub.t[j][::-1]

    # The box that throws the numbers up, and the two arms that hold the glass.
    gx, gy, gs = GLASS['at']
    r.block(tub, -.105, .105, .44, .585, 3.44, 3.690, 'black')

    def face(c):
        c.color[:] = (44, 46, 48)
        c.rough[:] = .6
        x0, y0 = c.px(.010, .020); x1, y1 = c.px(.040, .096)
        c.ink_pen.rounded_rectangle((x0, y0, x1, y1), radius=.002 * c.k, fill=(12, 22, 16, 255), outline=(14, 14, 14, 255), width=max(1, int(.0015 * c.k)))
    r.skin(tub, 'face', lambda d, x: (x, .582 - d * .985, 3.692 + d * .10), 1, 1, (0, .150), (-.104, .104), 1.5, (0, 0, 0), face)
    tilt = np.array([0, .10, .985])
    for i in range(4):
        for j in range(3):
            x, d = -.066 + .031 * j, .024 + .031 * i
            q = np.array([x, .582 - d * .985, 3.692 + d * .10])
            e1, e2 = np.array([1, 0, 0]), np.array([0, -.985, .10])
            c4 = [q + e1 * a * .0115 + e2 * b * .0100 for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
            start = len(tub.f)
            tub.flat([place(*v) for v in c4 + [v + tilt * .006 for v in c4]], [(0, 1, 5, 4), (1, 2, 6, 5), (2, 3, 7, 6), (3, 0, 4, 7)], 'key')
            r.out(tub, start)
            r.skin(tub, f'key{i}{j}', lambda a, b, q=q: tuple(q + e1 * (b - .0115) + e2 * (a - .0100) + tilt * .006), 1, 1, (0, .020), (0, .023), 1.6, (0, 0, 0), key_paint(*KEYS[i * 3 + j]))
    for d, x in ((.062, .040), (.062, .078), (.108, .040), (.108, .078)):
        r.knob(tub, (x, .582 - d * .985, 3.692 + d * .10), tilt, .011, .014)
    r.block(tub, -.088, .088, .582, .592, 3.47, 3.68, 'dark')
    r.lay(tub, [(-.070, .593, 3.49), (.070, .593, 3.49), (.070, .593, 3.66), (-.070, .593, 3.66)], (0, 1, 0), 'knob')
    lean = GLASS['lean']
    up_glass = np.array([0, math.cos(lean), math.sin(lean)])
    for side in (1, -1):
        x = side * (GLASS['wide'] / 2 + .003)
        a = np.array([x, gy, gs]) - up_glass * (GLASS['high'] / 2 + .02)
        b = np.array([x, gy, gs]) + up_glass * (GLASS['high'] / 2 - .06)
        f = np.array([0, -math.sin(lean), math.cos(lean)])
        r.pipe(tub, [(a, (.004, .016), ((1, 0, 0), f)), (b, (.003, .007), ((1, 0, 0), f))], 'black', 8)
        # Over the top of the glass, as thin as it can be.
        r.pipe(tub, [(np.array([x * k, gy, gs]) + up_glass * h, (.0024, .0045), ((1, 0, 0), f)) for k, h in ((1, GLASS['high'] / 2 - .06), (1, GLASS['high'] / 2 - .028), (.90, GLASS['high'] / 2 - .008))], 'black', 8)
        r.pipe(tub, [(np.array([x * k, gy, gs]) + up_glass * h, (.0024, .0045), (up_glass, f)) for k, h in ((.90, GLASS['high'] / 2 - .008), (.74, GLASS['high'] / 2 + .003), (0, GLASS['high'] / 2 + .005))], 'black', 8)
        r.block(tub, min(side * .078, side * .129), max(side * .078, side * .129), .56, .60, 3.62, 3.70, 'black')

    # The glass itself, a hair thick, square to its own lean.
    glass = Solid('Combiner', kind='Glass', crease=30)
    w, h = GLASS['wide'] / 2, GLASS['high'] / 2
    f = np.array([0, -math.sin(lean), math.cos(lean)])
    outline = [(-w, -h), (w, -h), (w, h - .03), (w - .03, h), (-w + .03, h), (-w, h - .03)]
    front = [np.array([gx + x, gy, gs]) + up_glass * y + f * -.004 for x, y in outline]
    r.sheet.chart('pane', 0, 1, 0, 1, .012)
    glass.flat([place(*p) for p in front], [tuple(range(6))], 'pane')
    p = np.array(glass.v)
    if np.cross(p[1] - p[0], p[2] - p[0]) @ -p.mean(0) < 0:
        glass.flip()

    # The stick and the throttle, each about the place it moves from.
    def moving(name, at):
        m = np.eye(4); m[:3, 3] = place(*at)
        return Solid(name, crease=50, hinge=m)
    x, y, s = .325, CONSOLE + .006, 3.94
    stick = moving('Stick', (x, y, s))
    r.pipe(tub, [((x, CONSOLE, s), (.040, .040), ((1, 0, 0), (0, 0, 1))), ((x, y + .010, s), (.032, .032), ((1, 0, 0), (0, 0, 1)))], 'dark', 18)
    e = ((1, 0, 0), (0, 0, 1))
    r.pipe(stick, [((x, y, s), (.022, .022), e), ((x, y + .022, s), (.016, .016), e), ((x, y + .040, s - .001), (.022, .028), e), ((x, y + .070, s - .003), (.0185, .025), e), ((x, y + .100, s - .008), (.0195, .026), e),
                   ((x - .001, y + .125, s - .014), (.023, .029), e), ((x - .002, y + .145, s - .018), (.025, .030), e), ((x - .003, y + .158, s - .021), (.020, .024), e)], 'dark', 16)
    r.pipe(stick, [((x + .012, y + .154, s - .020), (.007, .007), e), ((x + .012, y + .167, s - .021), (.0055, .0055), e)], 'grey', 10)
    r.pipe(stick, [((x - .015, y + .154, s - .026), (.006, .006), e), ((x - .015, y + .164, s - .027), (.005, .005), e)], 'red', 10)
    r.pipe(stick, [((x, y + .108, s - .032), (.006, .011), ((1, 0, 0), (0, 1, 0))), ((x, y + .108, s - .044), (.005, .009), ((1, 0, 0), (0, 1, 0)))], 'grey', 10)
    x, y, s = -.325, CONSOLE + .012, 4.02
    throttle = moving('Throttle', (x, y, s))
    r.block(tub, x - .012, x + .012, CONSOLE, CONSOLE + .011, 3.78, 4.12, 'black')
    r.block(throttle, x - .009, x + .009, y - .01, y + .070, s - .013, s + .013, 'steel')
    e = ((0, 1, 0), (0, 0, 1))
    r.pipe(throttle, [((x - .036, y + .088, s), (.018, .022), e), ((x - .026, y + .092, s), (.025, .030), e), ((x + .010, y + .092, s), (.027, .034), e), ((x + .040, y + .090, s), (.025, .031), e), ((x + .054, y + .086, s), (.016, .020), e)], 'dark', 16)
    for dy, ds, c in ((.02, -.012, 'grey'), (-.004, -.024, 'grey'), (.022, .012, 'red')):
        r.pipe(throttle, [((x + .046, y + .090 + dy, s + ds), (.006, .006), e), ((x + .062, y + .090 + dy, s + ds), (.005, .005), e)], c, 10)

    r.sheet.pack()
    return r, [tub, stick, throttle, glass]


def main(out, pixels):
    r, solids = build(pixels)
    sheet = r.sheet
    color = np.zeros((pixels, pixels, 3), np.uint8); normal = np.zeros_like(color); normal[:] = (128, 128, 255); rough = np.zeros_like(color)
    for n, chart in sheet.charts.items():
        x, y, w, h = chart['rect']
        if n not in r.coats:
            c, q, m = SWATCHES.get(n, ((255, 255, 255), .1, 0))
            color[y:y + h, x:x + w] = c; rough[y:y + h, x:x + w] = (0, int(q * 255), int(m * 255))
            continue
        c = P.Coat(sheet, n)
        r.coats[n](c)
        c.finish(.55)
        # Down where the light doesn't reach it is darker.
        if n.startswith('wall'):
            c.out *= (1.06 - .5 * np.clip(c.b / .24, 0, 1) ** 1.6)[..., None]
        elif n.startswith('console'):
            c.out *= (1 - .45 * np.clip((c.b - .30) / .125, 0, 1) ** 2)[..., None]
        elif n.startswith('inner'):
            c.out *= (1 - .75 * np.clip(c.b / .3, 0, 1))[..., None]
        elif n == 'panel':
            c.out *= (.55 + .45 * np.clip(c.a / .07, 0, 1))[..., None]
        elif n == 'knees':
            c.out *= (1 - .6 * np.clip(c.a / .37, 0, 1))[..., None]
        color[y:y + h, x:x + w] = c.out
        nz = 1 / np.sqrt(c.gx ** 2 + c.gy ** 2 + 1)
        normal[y:y + h, x:x + w] = np.stack([(-c.gx * nz * .5 + .5) * 255, (c.gy * nz * .5 + .5) * 255, (nz * .5 + .5) * 255], -1)
        rough[y:y + h, x:x + w, 1] = c.rough * 255

    def jpeg(a):
        b = io.BytesIO(); Image.fromarray(a).save(b, 'JPEG', quality=92, subsampling=0); return b.getvalue()
    told = write_glb(out, solids, sheet, dict(Skin=dict(pictures=dict(color=jpeg(color), rough=jpeg(rough), normal=jpeg(normal))), Glass=dict(color=(.05, .12, .09, .20), rough=.03)), [])
    Image.fromarray(color).resize((1400, 1400), Image.BOX).save(out.replace('.glb', '-sheet.jpg'), quality=88)
    print(told, sum(t for _, t in told), 'triangles,', round(sheet.k), 'pixels a metre')
    half = SCREEN / 2
    print('screens at', [tuple(round(float(v), 4) for v in np.array(place(*panel_at(x, d)))) for x, d in SCREENS], 'lean', math.degrees(math.atan2(PANEL_UP[1], PANEL_UP[2])))


if __name__ == '__main__':
    main(sys.argv[1], int(sys.argv[2]) if len(sys.argv) > 2 else 2048)
