"""The F-16C's shape. Lengths along it (s) count in metres from the tip of the nose, heights from the wing's plane.
Measured from the three-view in NASA TP-1538, figure 2 (15.09 m long, 9.45 m wide over the rails); the wing is table I's
27.87 m2, 9.144 m of span and 3.45 m of mean chord. How round it is between those views is ours, from looking at photographs."""
import math
import numpy as np
from solid import Sheet, Solid, hinge, monotone

CG = 8.9
SPAN, ROOT, TIP, LEAD = 4.572, 4.966, 1.130, 6.274          # half the span, the chords, and where the wing begins in the middle
SWEEP = math.tan(math.radians(40))

# ---------------------------------------------------------------- the body, by station
# s: half width, bottom, top, height of the widest place
CORE = [(0.0, .006, -.476, -.464, -.470), (.3, .105, -.525, -.345, -.440), (.8, .225, -.548, -.135, -.36), (1.4, .360, -.560, .055, -.27),
        (2.02, .475, -.565, .225, -.19), (2.61, .555, -.565, .400, -.14), (3.4, .625, -.560, .620, -.10), (4.2, .675, -.545, .740, -.06),
        (5.0, .705, -.530, .720, -.03), (5.95, .730, -.60, .610, .0), (7.2, .755, -.70, .52, .0), (9.0, .765, -.72, .50, .0),
        (11.0, .735, -.68, .53, .02), (12.5, .670, -.60, .57, .04), (13.76, .600, -.52, .62, .05), (14.25, .545, -.49, .585, .05)]
# The hump behind the glass and the long fairing over the back.
SPINE = [(0, .01, -1.0), (4.6, .30, .55), (5.0, .42, .70), (5.6, .445, .775), (5.95, .44, .79), (7.0, .42, .70), (8.2, .39, .61), (10, .34, .645), (12, .33, .67), (13.76, .33, .66), (14.25, .30, .56)]
# The tunnel of the engine's air underneath: half width, bottom.
TRUNK = [(4.2, .690, -.985), (5.0, .700, -1.0), (6.2, .735, -.995), (8.0, .745, -.955), (9.5, .735, -.88), (10.7, .690, -.815), (12.19, .60, -.735), (13.76, .50, -.55), (14.25, .45, -.47)]
# The sharp edge at the sides (strake, then where the wing joins, then the shelf that carries the tail): out to, height, thickness there, and inwards.
EDGE = [(0, .001, -.470, .001, .01), (.3, .06, -.44, .001, .01), (2.02, .40, -.19, .001, .02), (2.7, .53, -.13, .002, .05), (3.04, .610, -.115, .004, .08), (4.0, .720, -.10, .006, .10), (5.04, .850, -.08, .008, .11),
        (5.54, .955, -.06, .009, .115), (6.0, 1.085, -.04, .010, .12), (6.4, 1.21, -.025, .012, .12), (6.85, 1.315, -.012, .014, .12), (7.18, 1.365, -.005, .016, .12), (7.42, 1.372, .004, .026, .12),
        (7.60, 1.350, .008, .040, .11), (8.2, 1.31, .014, .062, .10), (9.0, 1.28, .018, .068, .10), (10.2, 1.27, .012, .046, .11), (11.10, 1.27, 0, .02, .12), (11.32, 1.10, -.005, .05, .10), (11.6, 1.07, -.01, .062, .09), (12.62, 1.07, -.01, .085, .06), (13.76, 1.07, -.01, .080, .05)]
SILL = [(2.55, .392), (3.0, .385), (3.4, .395), (4.2, .455), (5.0, .585), (5.6, .715), (5.95, .79)]

TOP = [0, .006, .013, .024, .04, .06, .085, .115, .15, .20, .26, .34, .44, .56, .69, .83, .98, 1.13, 1.28, 1.43, math.pi / 2]
LOW = [0, .006, .013, .024, .04, .06, .085, .115, .15, .20, .27, .36, .47, .60, .74, .90, 1.06, 1.23, 1.40, math.pi / 2]
AROUND = np.array(TOP + [math.pi - a for a in TOP[-2::-1]] + [math.pi + a for a in LOW[1:]] + [2 * math.pi - a for a in LOW[-2:0:-1]])
HALF = 2 * (len(TOP) - 1)

STATIONS = sorted(set([0, .04, .12, .3, .55, .8, 1.1, 1.4, 1.7, 2.02, 2.3, 2.61, 2.8, 3.04, 3.3, 3.6, 3.9, 4.2, 4.5, 4.8, 5.04, 5.3, 5.54, 5.75, 5.95, 6.0, 6.2, 6.4,
                       6.62, 6.85, 7.02, 7.18, 7.30, 7.42, 7.5, 7.6, 7.9, 8.3, 8.8, 9.3, 9.8, 10.3, 10.7, 11.1, 11.21, 11.32, 11.45, 11.6, 11.95, 12.3, 12.62, 13.0, 13.4, 13.758, 13.762, 14.0, 14.25]))


def oval(y, z, wide, high, low, mid, up=2.0, down=2.0):
    """Below nothing inside, about how far off outside: an oval squarer the larger its powers."""
    over = z >= mid
    p = np.where(over, up, down)
    b = np.where(over, high - mid, mid - low)
    r = (np.abs(y / wide) ** p + np.abs((z - mid) / b) ** p) ** (1 / p)
    return (r - 1) * np.minimum(wide, b)


def blend(a, b, k):
    h = np.clip(.5 + .5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)


def body_field(s, y, z, shelf=True):
    s, y, z = np.broadcast_arrays(np.asarray(s, float), y, z)
    at, back = np.unique(s, return_inverse=True)
    back = back.reshape(s.shape)
    get = lambda rows: [c[back] for c in monotone(rows, at).T]
    w, lo, hi, mid = get(CORE)
    f = oval(y, z, w, hi, lo, mid, 2.15, 2.2)
    sw, st = get(SPINE)
    f = np.where(s > 4.6, blend(f, oval(y, z, sw, st, -.4, .15, 2.1, 2), .16), f)
    tw, tb = get(TRUNK)
    f = np.where(s >= 6.199, blend(f, oval(y, z, tw, .35, tb, -.22, 2.0, 2.5), .07), f)
    ew, eh, t0, slope = get(EDGE)
    ew = np.where(s > 13.76, .3, ew)
    flat = np.maximum(np.abs(z - eh) - (t0 + slope * np.maximum(ew - np.abs(y), 0)), np.abs(y) - ew)
    soft = np.where(z > eh, np.where(s < 6, .10, .20), .10) * np.clip((s - 2.0) / 2.0, .02, 1)
    f = blend(f, flat, soft)
    f = np.maximum(f, np.abs(y) - np.maximum(ew, np.interp(s, [0, 2.9, 3.1, 13.76, 13.761], [9, 9, 9, 9, 9])))
    sill, = get(SILL)
    return np.where((s > 2.55) & (s < 5.42), np.maximum(f, z - sill), f)


def body_ring(s):
    """The outline at each station, from the right edge over the top to the left and back underneath."""
    s = np.asarray(s, float)
    mid = monotone(EDGE, s)[:, 1][:, None]
    c, d = np.cos(AROUND)[None], np.sin(AROUND)[None]
    ss = np.repeat(s[:, None], len(AROUND), 1)
    lo, hi = np.zeros_like(ss), np.full_like(ss, 1.9)
    # The first way out along each ray: the outline has no overhang seen from the edge's height.
    steps = np.linspace(0.002, 1.6, 420)
    out = np.full_like(ss, np.nan)
    for a, b in zip(steps[:-1], steps[1:]):
        gone = np.isnan(out) & (body_field(ss, c * b, mid + d * b) > 0)
        out[gone] = b
        lo[gone] = a
    hi = np.where(np.isnan(out), .004, out)
    lo = np.where(np.isnan(out), 0, lo)
    for _ in range(18):
        m = (lo + hi) / 2
        inside = body_field(ss, c * m, mid + d * m) <= 0
        lo, hi = np.where(inside, m, lo), np.where(inside, hi, m)
    # The edge itself is drawn sharp.
    y, z = c * lo, mid + d * lo
    return y, z


def fuselage(sheet, solid, sharp_from=2.8):
    s = np.array(STATIONS)
    y, z = body_ring(s)
    n = len(AROUND)
    top_mid, low_mid = HALF // 2, HALF + (n - HALF) // 2
    step = np.hypot(np.diff(np.c_[y, y[:, :1]], axis=1), np.diff(np.c_[z, z[:, :1]], axis=1))
    arc = np.c_[np.zeros(len(s)), np.cumsum(step, axis=1)]
    up = -(arc[:, :HALF + 1] - arc[:, top_mid:top_mid + 1])
    down = arc[:, HALF:] - arc[:, low_mid:low_mid + 1]
    reach_up, reach_down = np.abs(up).max() + .01, np.abs(down).max() + .01
    sheet.chart('up', 0, 14.26, -reach_up, reach_up)
    sheet.chart('down', 0, 14.26, -reach_down, reach_down)
    verts = [(y[i, k], z[i, k], s[i] - CG) for i in range(len(s)) for k in range(n)]
    faces, spots = [], []
    sill = monotone(SILL, s)[:, 0]
    for i in range(len(s) - 1):
        for k in range(n):
            j = (k + 1) % n
            ys, zs = (y[i, k] + y[i, j] + y[i + 1, k] + y[i + 1, j]) / 4, (z[i, k] + z[i, j] + z[i + 1, k] + z[i + 1, j]) / 4
            mid = (s[i] + s[i + 1]) / 2
            # The hole one sits in.
            if 2.8 < mid < 5.04 and zs > (sill[i] + sill[i + 1]) / 2 - .012 and abs(ys) < room(mid):
                continue
            faces.append((i * n + k, i * n + j, (i + 1) * n + j, (i + 1) * n + k))
            if k < HALF:
                spots.append([('up', s[i], up[i, k]), ('up', s[i], up[i, k + 1]), ('up', s[i + 1], up[i + 1, k + 1]), ('up', s[i + 1], up[i + 1, k])])
            else:
                q = k - HALF
                spots.append([('down', s[i], down[i, q]), ('down', s[i], down[i, q + 1]), ('down', s[i + 1], down[i + 1, q + 1]), ('down', s[i + 1], down[i + 1, q])])
    start = len(solid.f)
    solid.add(verts, faces, spots)
    solid.outward(start)
    return s, y, z


def room(s):
    """Half as wide as the hole in the cockpit's sill."""
    return float(np.interp(s, [2.8, 3.3, 4.2, 5.0, 5.05], [.30, .37, .42, .40, .38]))


# ---------------------------------------------------------------- the intake
def intake(sheet, solid):
    """The mouth under the belly: a smile that follows the body above it, and a dark tunnel."""
    s = np.array([4.27, 4.29, 4.33, 4.42, 4.6, 4.9, 5.3, 5.8, 6.2, 6.5])
    n = 40
    rows, inner = [], []
    for k, at in enumerate(s):
        w, b = monotone(TRUNK, at)[0]
        thin = [.045, .018, .005, 0, 0, 0, 0, 0, 0, .012][k]
        rows.append(mouth(at, w - thin, b + thin, thin, n))
    for at, thin in [(4.29, .072), (4.36, .088), (4.6, .10), (5.2, .13), (5.9, .19), (6.05, .24)]:
        w, b = monotone(TRUNK, at)[0]
        inner.append((at, mouth(at, w - thin, b + thin, thin, n)))
    m = len(rows[0])
    arc = np.array([np.r_[0, np.cumsum(np.hypot(*np.diff(np.array(r + r[:1]).T, axis=1)))] for r in rows])
    whole = arc.max()
    sheet.chart('intake', 4.1, 6.55, 0, whole)
    lean = lambda at, z: at + .28 * (-.2 - z) * max(0, 1 - (at - 4.27) / 1.6)
    verts = [(y, z, lean(at, z) - CG) for at, r in zip(s, rows) for y, z in r]
    faces, spots = [], []
    for i in range(len(s) - 1):
        for k in range(m):
            j = (k + 1) % m
            faces.append((i * m + k, i * m + j, (i + 1) * m + j, (i + 1) * m + k))
            spots.append([('intake', s[i], arc[i][k]), ('intake', s[i], arc[i][k + 1]), ('intake', s[i + 1], arc[i + 1][k + 1]), ('intake', s[i + 1], arc[i + 1][k])])
    start = len(solid.f)
    solid.add(verts, faces, spots)
    solid.outward(start)
    # Inside: from the lip into the dark.
    all_in = [(s[0], rows[0])] + inner
    verts = [(y, z, lean(at, z) - CG) for at, r in all_in for y, z in r]
    start = len(solid.f)
    faces = [(i * m + k, i * m + (k + 1) % m, (i + 1) * m + (k + 1) % m, (i + 1) * m + k) for i in range(len(all_in) - 1) for k in range(m)]
    shade = lambda i: ['paint_light', 'white_duct', 'white_duct', 'duct_dark', 'black', 'black'][min(i, 5)]
    spots = [[(shade(i), .5, .5)] * 4 for i in range(len(all_in) - 1) for _ in range(m)]
    faces.append(tuple((len(all_in) - 1) * m + k for k in range(m)))
    spots.append([('black', .5, .5)] * m)
    solid.add(verts, faces, spots)
    v = np.array(solid.v)
    f = solid.f[start]
    look = np.cross(v[f[1]] - v[f[0]], v[f[2]] - v[f[0]])
    middle = v[list(f)].mean(0)
    if np.dot(look, np.array([0, -.6, middle[2]]) - middle) < 0:
        solid.flip(start)
    # The strut in the middle of the mouth.
    w, b = monotone(TRUNK, 4.6)[0]
    plate(solid, [(0, -.62, 4.62), (0, -.62, 5.1), (0, b + .07, 5.2), (0, b + .07, 4.72)], .035, 'white_duct')


def mouth(at, w, b, thin, n):
    """A ring: along the bottom from the right corner to the left, and back along the top, under the body's belly."""
    cw, lo, hi, mid = monotone(CORE, at)[0]
    gap = .075 * max(0, 1 - (at - 4.27) / 1.2) - .05 * min(1, max(0, (at - 5.0) / .8)) + thin
    lo = min(lo, -.53)
    corner = w * .93
    belly = lambda y: mid - (mid - lo) * max(0, 1 - abs(y / cw) ** 2.2) ** (1 / 2.2) - gap
    high = belly(corner * .86)
    ring = []
    for k in range(n):
        a = math.pi * k / (n - 1)
        c, d = math.cos(a), math.sin(a)
        y = w * math.copysign(abs(c) ** (2 / 2.5), c)
        ring.append((y, high + (b - high) * abs(d) ** (2 / 2.5)))
    for k in range(1, 16):
        y = -w + 2 * w * k / 16
        edge = min(1, (w - abs(y)) / (.16 * w))
        ring.append((y, high + (belly(y) - high) * math.sin(edge * math.pi / 2)))
    return ring


def plate(solid, outline, thick, chart, axis=0):
    """A flat piece `thick` through along an axis, from its outline (x, y, s)."""
    o = [(x, y, s - CG) for x, y, s in outline]
    n = len(o)
    d = np.zeros(3); d[axis] = thick / 2
    v = [tuple(np.array(p) + d) for p in o] + [tuple(np.array(p) - d) for p in o]
    f = [tuple(range(n)), tuple(range(2 * n - 1, n - 1, -1))] + [(k, k + n, (k + 1) % n + n, (k + 1) % n) for k in range(n)]
    start = len(solid.f)
    solid.flat(v, f, chart)
    solid.outward(start)


# ---------------------------------------------------------------- thin surfaces: wings, tail, fin
def camber(x, much):
    return much * 4 * x * (1 - x)


def half_thick(x, t):
    """Half the thickness at a share of the chord, for a thin 6-series shape: thickest at 0.4, a small round nose, a sharp back."""
    x = np.clip(x, 0, 1)
    return t / .2 * (.2969 * np.sqrt(x) - .1015 * x - .3516 * x ** 2 + .2843 * x ** 3 - .1030 * x ** 4)


class Panel:
    """A thin surface that spans from one place to another. `line(b)` gives the front and back edge at a span b."""

    def __init__(self, sheet, name, front, back, b0, b1, thick, bend=0.0, place=None):
        self.sheet, self.name, self.front, self.back = sheet, name, front, back
        self.thick, self.bend, self.place = thick, bend, place
        self.b0, self.b1 = b0, b1

    def at(self, b, x, side):
        """A corner at span b, share x of the chord; side 1 above, -1 below, 0 in the middle."""
        f, r = self.front(b), self.back(b)
        c = r - f
        h = (camber(x, self.bend) + side * half_thick(x, self.thick(b))) * c
        return self.place(b, h, f + x * c)

    def piece(self, solid, x0, x1, b0, b1, charts, rounded=False, spans=6, across=9, square=False):
        """From the share x0 to x1 (functions of b) of the chord. `rounded`: its front is a half round about its hinge."""
        sheet = self.sheet
        bs = np.linspace(b0, b1, spans) if isinstance(spans, int) else np.array(spans)
        start = len(solid.f)
        rings, marks = [], []
        for b in bs:
            a0, a1 = x0(b), x1(b)
            f, r = self.front(b), self.back(b)
            c = r - f
            u = (1 - np.cos(np.linspace(0, math.pi, across))) / 2 if a0 == 0 else np.linspace(0, 1, across)
            if a0 == 0:
                u = np.linspace(0, 1, across) ** 1.9
            xs = a0 + (a1 - a0) * u
            ring, mark = [], []
            for x in xs[::-1]:
                ring.append(self.at(b, x, 1)); mark.append((charts[0], b, f + x * c))
            if rounded:
                h = half_thick(a0, self.thick(b)) * c
                mid = camber(a0, self.bend) * c
                for a in np.linspace(0, math.pi, 7)[1:-1]:
                    ring.append(self.place(b, mid + h * math.cos(a), f + a0 * c - h * math.sin(a)))
                    mark.append((charts[0] if a < math.pi / 2 else charts[1], b, f + a0 * c))
            for x in (xs[1:] if a0 == 0 else xs):
                ring.append(self.at(b, x, -1)); mark.append((charts[1], b, f + x * c))
            rings.append(ring); marks.append(mark)
        n = len(rings[0])
        verts = [p for ring in rings for p in ring]
        faces, spots = [], []
        for i in range(len(rings) - 1):
            for k in range(n):
                j = (k + 1) % n
                faces.append((i * n + k, i * n + j, (i + 1) * n + j, (i + 1) * n + k))
                m = [marks[i][k], marks[i][j], marks[i + 1][j], marks[i + 1][k]]
                same = m[1][0] if m[0][0] != m[1][0] else m[0][0]
                spots.append([(same, q[1], q[2]) for q in m])
        for i in (0, len(rings) - 1):
            faces.append(tuple(i * n + k for k in range(n)) if i == 0 else tuple(i * n + k for k in range(n))[::-1])
            row = marks[i] if i == 0 else marks[i][::-1]
            spots.append([(charts[0], q[1], q[2]) for q in row])
        solid.add(verts, faces, spots)
        solid.outward(start)


def wing_front(b):
    return LEAD + b * SWEEP


def wing_back(b):
    return LEAD + ROOT


def lead_share(b):
    """Where the front flap ends: 0.76 m deep at the body, 0.37 at the tip."""
    return np.interp(b, [1.3, 4.572], [.76, .37]) / (wing_back(b) - wing_front(b))


def back_share(b):
    """Where the aileron begins: 0.86 m deep at the body, 0.52 at its end."""
    return 1 - np.interp(b, [1.28, 3.80], [.86, .52]) / (wing_back(b) - wing_front(b))


def wings(sheet, body):
    out = []
    for side, tag in ((1, 'R'), (-1, 'L')):
        charts = [sheet.chart(f'wing{tag}up', 1.0, 4.60, 7.0, 11.26), sheet.chart(f'wing{tag}down', 1.0, 4.60, 7.0, 11.26)]
        place = lambda b, h, s, side=side: (side * b, h, s - CG)
        p = Panel(sheet, tag, wing_front, wing_back, 1.1, SPAN, lambda b: .042 * np.interp(b, [1.0, 1.28, 1.6], [.30, .74, 1]), .006, place)
        fixed = lambda b: 1.0
        # The middle, and the corner behind it outside of the aileron.
        p.piece(body, lead_share, back_share, 1.0, 3.80, charts, rounded=True, spans=[1.0, 1.14, 1.28, 1.6, 2.15, 2.7, 3.25, 3.8], across=8)
        p.piece(body, lead_share, fixed, 3.80, SPAN, charts, rounded=True, spans=3, across=10)
        y0, y1 = 1.33, SPAN - .012
        a, b = p.at(y0, lead_share(y0), 0), p.at(y1, lead_share(y1), 0)
        flap = Solid(f'Lead{tag}', hinge=hinge(a, side * (np.array(b) - a)))
        p.piece(flap, lambda b: 0.0, lead_share, y0, y1, charts, spans=5, across=9)
        y0, y1 = 1.285, 3.79
        a, b = p.at(y0, back_share(y0), 0), p.at(y1, back_share(y1), 0)
        ail = Solid(f'Aileron{tag}', hinge=hinge(a, side * (np.array(b) - a)))
        p.piece(ail, back_share, fixed, y0, y1, charts, rounded=True, spans=4, across=7)
        out += [flap, ail]
        rail(sheet, body, side)
        out.append(missile(sheet, side, tag))
    return out


def tube(solid, profile, at, n, chart, axis='z', fins=()):
    """A profile of (radius, s) turned round a line that runs along the aircraft."""
    x, y = at
    verts = [(x + r * math.cos(2 * math.pi * k / n), y + r * math.sin(2 * math.pi * k / n), s - CG) for r, s in profile for k in range(n)]
    faces = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(profile) - 1) for k in range(n)]
    start = len(solid.f)
    pick = (lambda i: chart) if isinstance(chart, str) else (lambda i: chart[i])
    solid.add(verts, faces, [[(pick(i), .5, .5)] * 4 for i in range(len(profile) - 1) for _ in range(n)])
    solid.outward(start)


def rail(sheet, solid, side):
    x = side * 4.625
    v, f = box(x - .055, x + .055, -.055, .055, 9.05, 11.55)
    start = len(solid.f)
    v = [(a, b * (1 if 9.1 < c + CG else .3), c) for a, b, c in v]
    solid.flat(v, f, 'paint_mid')
    solid.outward(start)


def box(x0, x1, y0, y1, s0, s1):
    v = [(x, y, s - CG) for x in (x0, x1) for y in (y0, y1) for s in (s0, s1)]
    return v, [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]


def missile(sheet, side, tag):
    """An AIM-9L at the wing's tip, 2.85 m long and 0.127 m thick, its fins 0.63 m across (designation-systems.net): a glass
    eye, the grey steering part with its four pointed fins, windows of the fuse, the warhead's yellow band, the motor's
    brown one, and four large fins behind with a small wheel at each tip."""
    x = side * 4.775
    s0 = 8.62
    at = hinge((x, 0, 10.05 - CG), (1, 0, 0))
    m = Solid(f'Missile{tag}', hinge=at, crease=40)
    r = .0635
    line = [(.001, 0, 'black'), (.017, .004, 'black'), (.029, .016, 'black'), (.034, .034, 'steel'), (.037, .036, 'missile_head'), (.049, .11, 'missile_head'),
            (.058, .20, 'missile_head'), (r, .30, 'missile_head'), (r, .655, 'dark'), (r, .665, 'missile_nose'), (r, .70, 'dark'), (r, .745, 'missile_nose'), (r, .79, 'band_yellow'),
            (r, .84, 'missile_nose'), (r, 1.09, 'dark'), (r, 1.10, 'missile_nose'), (r, 1.20, 'band_brown'), (r, 1.25, 'missile_nose'), (r, 2.835, 'dark'),
            (.055, 2.85, 'dark'), (.042, 2.85, 'black'), (.028, 2.78, 'black'), (.001, 2.78, 'black')]
    tube(m, [(a, s0 + b) for a, b, _ in line], (x, 0), 16, [c for _, _, c in line[:-1]])

    def blade(shape, thick, chart, c, d):
        n = np.array([-d, c, 0]) * thick / 2
        o = [np.array((x + b * c, b * d, s0 + s - CG)) for b, s in shape]
        k = len(o)
        start = len(m.f)
        sides = [(0, i, i + 1) for i in range(1, k - 1)]
        m.flat([tuple(p + n) for p in o] + [tuple(p - n) for p in o],
               sides + [tuple(k + i for i in f[::-1]) for f in sides] + [(i, i + k, (i + 1) % k + k, (i + 1) % k) for i in range(k)], chart)
        m.outward(start)

    for a in (45, 135, 225, 315):
        c, d = math.cos(math.radians(a)), math.sin(math.radians(a))
        blade([(.05, .33), (.12, .435), (.279, .545), (.279, .575), (.05, .60)], .009, 'missile_head', c, d)
        blade([(.05, 2.27), (.315, 2.60), (.315, 2.83), (.05, 2.83)], .008, 'missile_nose', c, d)
        blade([(.262, 2.755), (.300, 2.755), (.300, 2.835), (.262, 2.835)], .026, 'steel', c, d)
    return m


def tails(sheet):
    out = []
    drop = math.radians(10)
    front = lambda b: 12.62 + (b - 1.07) * (14.08 - 12.62) / 1.73
    back = lambda b: 14.72 - (b - 1.07) * .012
    for side, tag in ((1, 'R'), (-1, 'L')):
        place = lambda b, h, s, side=side: (side * (1.07 + (b - 1.07) * math.cos(drop) + h * math.sin(drop)), -.01 - (b - 1.07) * math.sin(drop) + h * math.cos(drop), s - CG)
        charts = [sheet.chart(f'tail{tag}up', 1.05, 2.86, 12.5, 14.76), sheet.chart(f'tail{tag}down', 1.05, 2.86, 12.5, 14.76)]
        p = Panel(sheet, tag, front, back, 1.09, 2.80, lambda b: np.interp(b, [1.07, 2.8], [.050, .034]), 0, place)
        a, b = p.place(1.07, 0, 13.55), p.place(2.8, 0, 13.55)
        t = Solid(f'Tail{tag}', hinge=hinge(a, side * (np.array(b) - a)))
        p.piece(t, lambda b: 0.0, lambda b: 1.0, 1.09, 2.80, charts, spans=5, across=12)
        out.append(t)
    return out


def fin(sheet, body):
    front = lambda z: np.interp(z, [1.13, 3.38], [11.66, 14.09])
    back = lambda z: np.interp(z, [1.13, 3.38], [14.27, 15.40])
    hinge_at = lambda z: (np.interp(z, [1.23, 3.18], [13.56, 14.88]) - front(z)) / (back(z) - front(z))
    charts = [sheet.chart('finR', .55, 3.42, 9.9, 15.45), sheet.chart('finL', .55, 3.42, 9.9, 15.45)]
    place = lambda b, h, s: (h, b, s - CG)
    p = Panel(sheet, 'fin', front, back, .9, 3.38, lambda z: np.interp(z, [1.1, 3.38], [.050, .030]), 0, place)
    p.piece(body, lambda z: 0.0, hinge_at, 1.20, 3.185, charts, spans=5, across=10)
    p.piece(body, lambda z: 0.0, lambda z: 1.0, 3.185, 3.38, charts, spans=2, across=12)
    a, b = p.at(1.24, hinge_at(1.24), 0), p.at(3.175, hinge_at(3.175), 0)
    r = Solid('Rudder', hinge=hinge(a, np.array(b) - a, up=(0, 0, 1)))
    p.piece(r, hinge_at, lambda z: 1.0, 1.24, 3.175, charts, rounded=True, spans=4, across=6)
    # The foot of the fin: a long rising root, then a box behind it down to over the nozzle.
    foot = [(10.0, .62, .012), (10.6, .80, .055), (11.2, .985, .085), (11.66, 1.13, .105), (12.2, 1.20, .118), (13.0, 1.215, .125), (13.9, 1.215, .118), (14.28, 1.205, .10), (14.36, 1.16, .07)]
    rings, marks = [], []
    for s, top, w in foot:
        base = .50
        ring = [(w * 1.5, base), (w * 1.08, base + (top - base) * .45), (w, base + (top - base) * .75), (w * .75, base + (top - base) * .94), (0, top)]
        ring += [(-x, y) for x, y in ring[-2::-1]]
        rings.append([(x, y, s - CG) for x, y in ring])
        marks.append([('finR' if k < 4 else 'finL', y, s) for k, (x, y) in enumerate(ring)])
    n = 9
    verts = [q for r_ in rings for q in r_]
    faces, spots = [], []
    for i in range(len(rings) - 1):
        for k in range(n - 1):
            faces.append((i * n + k, i * n + k + 1, (i + 1) * n + k + 1, (i + 1) * n + k))
            c = 'finR' if k < 4 else 'finL'
            spots.append([(c, *marks[i][k][1:]), (c, *marks[i][k + 1][1:]), (c, *marks[i + 1][k + 1][1:]), (c, *marks[i + 1][k][1:])])
    last = (len(rings) - 1) * n
    faces.append(tuple(last + k for k in range(n))); spots.append([('finR', y, s) for _, y, s in marks[-1]])
    start = len(body.f)
    body.add(verts, faces, spots)
    # Its faces look away from the middle.
    v = np.array(body.v)
    for i in range(start, len(body.f)):
        q = v[list(body.f[i])]
        look = np.cross(q[1] - q[0], q[2] - q[0])
        m = q.mean(0)
        want = np.array([m[0], .3 * abs(m[0]), 0]) if i < len(body.f) - 1 else np.array([0, 0, 1])
        if np.dot(look, want) < 0:
            body.f[i], body.t[i] = body.f[i][::-1], body.t[i][::-1]
    return [r]


def belly_fins(sheet, body):
    for side in (1, -1):
        root = np.array([side * .47, -.70]); way = np.array([side * math.sin(math.radians(15)), -math.cos(math.radians(15))])
        pts = [(0, 10.62), (0, 12.19), (.60, 12.19), (.66, 11.33)]
        n = np.array([way[1], -way[0]])
        v = []
        for off in (.017, -.017):
            for d, s in pts:
                q = root + way * d + n * off * (1 - .5 * d / .66)
                v.append((q[0], q[1], s - CG))
        start = len(body.f)
        body.flat(v, [(0, 1, 2, 3), (7, 6, 5, 4)] + [(k, k + 4, (k + 1) % 4 + 4, (k + 1) % 4) for k in range(4)], 'paint_mid')
        body.outward(start)


def brakes(sheet):
    """Two halves on each side of the nozzle, which open like a mouth."""
    out = []
    for side, tag in ((1, 'R'), (-1, 'L')):
        for up, word in ((1, 'Up'), (-1, 'Down')):
            c = sheet.chart(f'brake{tag}{word}', .55, 1.10, 13.70, 14.80)
            s = Solid(f'Brake{word}{tag}', hinge=hinge((0, -.01, 13.77 - CG), (1, 0, 0)))
            rows = []
            for at, w0, w1, h in ((13.77, .60, 1.07, .080), (14.2, .575, 1.065, .066), (14.72, .50, 1.05, .034)):
                rows.append([(side * w0, h * 1.35), (side * (w0 + w1) / 2, h * 1.15), (side * w1, h * .92), (side * w1, 0), (side * w0, 0)])
            v = [(x, -.01 + up * y, at - CG) for r, at in zip(rows, (13.77, 14.2, 14.72)) for x, y in r]
            f = [(i * 5 + k, i * 5 + (k + 1) % 5, (i + 1) * 5 + (k + 1) % 5, (i + 1) * 5 + k) for i in range(2) for k in range(5)] + [(0, 1, 2, 3, 4), (14, 13, 12, 11, 10)]
            t = [[(c if fc in (0, 1, 5, 6) else 'brake_red', abs(v[i][0]) if fc in (0, 1, 5, 6) else .5, v[i][2] + CG if fc in (0, 1, 5, 6) else .5) for i in q] for fc, q in enumerate(f)]
            s.add(v, f, t)
            s.outward()

            # Its inner face, which one sees when it opens: ribs and a rim.
            def rib(x0, x1, s0, s1):
                x0, x1 = sorted((side * x0, side * x1))
                b, g = box(x0, x1, -.022, .004, s0, s1)
                n = len(s.f)
                s.flat([(x, -.01 + up * y, z) for x, y, z in b], g, 'brake_rib')
                r = np.array(s.v)
                mid = r[sorted({i for q in s.f[n:] for i in q})].mean(0)
                for i in range(n, len(s.f)):
                    q = r[list(s.f[i])]
                    if np.cross(q[1] - q[0], q[2] - q[0]) @ (q.mean(0) - mid) < 0:
                        s.f[i], s.t[i] = s.f[i][::-1], s.t[i][::-1]
            for at in (13.84, 14.05, 14.26, 14.47, 14.66):
                k = (at - 13.77) / .95
                rib(.60 - .10 * k + .012, 1.05, at, at + .022)
            rib(.62, .645, 13.84, 14.68); rib(.82, .845, 13.84, 14.68); rib(1.03, 1.055, 13.84, 14.68)
            out.append(s)
    return out


def nozzle(sheet):
    """Its petals, three times: closed as at full dry power, half open, and open as with the burner."""
    out = []
    c = sheet.chart('nozzle', 0, 1.0, 0, 3.6)
    n, petals = 90, 15
    for name, end in (('Closed', .335), ('Half', .41), ('Open', .505)):
        s = Solid(f'Nozzle{name}', hinge=hinge((0, .05, 14.25 - CG), (1, 0, 0)), crease=32)
        prof = [(14.22, .545, 0), (14.30, .548, 0), (14.32, .535, .3), (14.60, .535 + (end - .535) * .33, 1), (14.86, .535 + (end - .535) * .68, 1), (15.09, end, 1)]
        verts, marks = [], []
        for at, r, deep in prof:
            for k in range(n):
                a = 2 * math.pi * k / n
                share = (k % (n // petals)) / (n // petals)
                low = .016 * deep if share in (0,) else .0
                rr = r - low
                verts.append((rr * math.cos(a), .05 + rr * math.sin(a), at - CG)); marks.append((at - 14.22, 3.5 * k / n))
        faces = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(prof) - 1) for k in range(n)]
        spots = []
        for i in range(len(prof) - 1):
            for k in range(n):
                a, b = marks[i * n + k], marks[(i + 1) * n + k]
                spots.append([('nozzle', a[0], a[1]), ('nozzle', a[0], a[1] + 3.5 / n), ('nozzle', b[0], b[1] + 3.5 / n), ('nozzle', b[0], b[1])])
        s.add(verts, faces, spots)
        s.outward()
        # Inside, down to the turbine.
        start = len(s.f)
        inn = [(15.09, end), (15.06, end - .022), (14.7, end * .55 + .40 * .45), (14.4, .37), (13.9, .42), (13.2, .42)]
        v = [(r * math.cos(2 * math.pi * k / 45), .05 + r * math.sin(2 * math.pi * k / 45), at - CG) for at, r in inn for k in range(45)]
        f = [(i * 45 + k, i * 45 + (k + 1) % 45, (i + 1) * 45 + (k + 1) % 45, (i + 1) * 45 + k) for i in range(len(inn) - 1) for k in range(45)]
        ch = ['steel', 'nozzle_in', 'nozzle_in', 'duct_soot', 'duct_soot']
        s.add(v, f, [[(ch[i], .5, .5)] * 4 for i in range(len(inn) - 1) for _ in range(45)])
        s.add([(0, .05, 13.2 - CG)] + v[-45:], [(0, k + 1, (k + 1) % 45 + 1) for k in range(45)], [[('black', .5, .5)] * 3 for _ in range(45)])
        vv = np.array(s.v)
        for i in range(start, len(s.f)):
            q = vv[list(s.f[i])]
            look = np.cross(q[1] - q[0], q[2] - q[0]); m = q.mean(0)
            want = np.array([-m[0], .05 - m[1], .02 if len(q) == 4 else 1])
            if np.dot(look, want) < 0:
                s.f[i], s.t[i] = s.f[i][::-1], s.t[i][::-1]
        out.append(s)
    return out


# ---------------------------------------------------------------- the bubble and who sits in it
CANOPY = [(2.60, .02, .405), (2.72, .165, .485), (2.95, .285, .635), (3.25, .372, .800), (3.6, .428, .945), (3.95, .452, 1.035), (4.25, .458, 1.065), (4.6, .448, 1.055), (5.0, .418, 1.012), (5.35, .365, .955), (5.7, .285, .885), (6.0, .185, .825), (6.3, .05, .765)]


def canopy_ring(s, grow=0.0, n=25):
    w, top = monotone(CANOPY, s)[0]
    sill = float(monotone(SILL, s)[0, 0])
    mid = max(sill + .03, sill + (top - sill) * .22)
    ring = []
    low = -math.asin(min(.95, (mid - sill + .02) / max(top - mid, .02) * .9)) * .55
    for k in range(n):
        a = low + (math.pi - 2 * low) * k / (n - 1)
        x, y = (w + grow) * math.cos(a), mid + (top + grow - mid) * math.sin(a)
        if a < 0 or a > math.pi:
            y = mid + (mid - sill + .02) * math.sin(a) / math.sin(-low) if low else mid
        ring.append((x, y))
    return ring


def bubble(sheet, body):
    glass = Solid('Glass', 'Glass', crease=60)
    s = np.concatenate([[2.60, 2.66, 2.72, 2.82], np.linspace(2.95, 5.45, 16)])
    rings = [[(x, y, at - CG) for x, y in canopy_ring(at)] for at in s]
    n = len(rings[0])
    v = [p for r in rings for p in r]
    f = [(i * n + k, i * n + k + 1, (i + 1) * n + k + 1, (i + 1) * n + k) for i in range(len(rings) - 1) for k in range(n - 1)]
    glass.add(v, f, [[(None, 0, 0)] * 4 for _ in f])
    glass.outward()
    # What holds it: a band along the sill and the hoop behind the seat.
    for i0, i1, ks in ((0, len(s) - 1, (0, 1)), (0, len(s) - 1, (n - 2, n - 1)), (0, 1, (0, n - 1))):
        rows = [canopy_ring(at, .006) for at in s]
        for i in range(i0, i1):
            for k in range(ks[0], ks[1]):
                q = [(*rows[i][k], s[i] - CG), (*rows[i][k + 1], s[i] - CG), (*rows[i + 1][k + 1], s[i + 1] - CG), (*rows[i + 1][k], s[i + 1] - CG)]
                add_facing(body, q, 'frame', (0, .6, s[i] - CG))
    # Behind the hoop the shape goes on in metal, and runs out to a point in the back.
    sb = [5.42, 5.45, 5.47, 5.6, 5.75, 5.95, 6.15, 6.3]
    rows = []
    for i, at in enumerate(sb):
        w, top = monotone(CANOPY, at)[0]
        w, top = w + (.007, .008, .002)[min(i, 2)], top + (.007, .008, .002)[min(i, 2)]
        mid = float(np.interp(at, [5.42, 6.3], [.66, .70]))
        rows.append([(w * math.cos(a), mid + (top - mid) * math.sin(a) if math.sin(a) > 0 else mid + .30 * math.sin(a)) for a in np.linspace(-1.0, math.pi + 1.0, n)])
    for i in range(len(sb) - 1):
        for k in range(n - 1):
            q = [(*rows[i][k], sb[i] - CG), (*rows[i][k + 1], sb[i] - CG), (*rows[i + 1][k + 1], sb[i + 1] - CG), (*rows[i + 1][k], sb[i + 1] - CG)]
            add_facing(body, q, 'frame' if i < 2 else 'paint_dark', (0, .5, sb[i] - CG))
    return [glass]


def add_facing(solid, quad, chart, away_from):
    v = np.array(quad, float)
    look = np.cross(v[1] - v[0], v[2] - v[0]) + np.cross(v[2] - v[0], v[3] - v[0])
    if np.dot(look, v.mean(0) - np.array(away_from)) < 0:
        quad = quad[::-1]
    solid.flat(quad, [(0, 1, 2, 3)], chart)


def cabin(sheet, body):
    """The tub, the leaned seat and a pilot, as one sees them through the glass from outside."""
    s = Solid('Cabin', crease=45)
    floor = -.35
    rows = [(at, room(at) + .035, float(monotone(SILL, at)[0, 0]) - .004) for at in (2.8, 3.1, 3.6, 4.2, 4.8, 5.05)]
    for (a, wa, ha), (b, wb, hb) in zip(rows[:-1], rows[1:]):
        for side in (1, -1):
            add_facing(s, [(side * wa, ha, a - CG), (side * wb, hb, b - CG), (side * wb * .9, floor, b - CG), (side * wa * .9, floor, a - CG)], 'cabin', (side * 9, 0, a - CG))
        add_facing(s, [(-wa, floor, a - CG), (wa, floor, a - CG), (wb, floor, b - CG), (-wb, floor, b - CG)], 'black', (0, -9, a - CG))
    for at, w, h in (rows[0], rows[-1]):
        add_facing(s, [(-w, floor, at - CG), (w, floor, at - CG), (w, h, at - CG), (-w, h, at - CG)], 'cabin', (0, 0, -90 if at < 4 else 90))
    # The panel's hood and the glass for the numbers.
    def slab(x0, x1, y0, y1, s0, s1, chart, tilt=0.0, about=(0, 0)):
        v, f = box(x0, x1, y0, y1, s0, s1)
        if tilt:
            c, d = math.cos(tilt), math.sin(tilt)
            v = [(x, about[0] + (y - about[0]) * c - (z + CG - about[1]) * d, about[1] - CG + (y - about[0]) * d + (z + CG - about[1]) * c) for x, y, z in v]
        start = len(s.f)
        s.flat(v, f, chart)
        s.outward(start)
    slab(-.27, .27, .36, .40, 2.98, 3.42, 'black', .06, (.38, 3.4))
    slab(-.105, .105, .38, .52, 3.05, 3.40, 'dark')
    slab(-.085, .085, .50, .74, 3.30, 3.305, 'glassy', .55, (.5, 3.3))
    # The seat leans back 30 degrees.
    lean = math.radians(30)
    slab(-.24, .24, -.2, .62, 4.72, 4.86, 'seat', lean, (-.1, 4.7))
    slab(-.17, .17, .55, .90, 4.66, 4.86, 'seat_red', lean, (-.1, 4.7))
    slab(-.23, .23, -.22, -.06, 4.15, 4.75, 'seat')
    # The pilot: hips to shoulders, arms to the two sticks, a helmet with a dark visor and the hose.
    def ball(at, r, chart, n=12, cut=None):
        v, f, t = [], [], []
        for i in range(n // 2 + 1):
            p = math.pi * i / (n // 2)
            for k in range(n):
                a = 2 * math.pi * k / n
                v.append((at[0] + r[0] * math.sin(p) * math.cos(a), at[1] + r[1] * math.cos(p), at[2] - CG + r[2] * math.sin(p) * math.sin(a)))
        for i in range(n // 2):
            for k in range(n):
                f.append((i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k))
        start = len(s.f)
        for q in f:
            m = np.mean([v[i] for i in q], axis=0)
            t.append([(cut(m) if cut else chart, .5, .5)] * 4)
        s.add(v, f, t)
        s.outward(start)
    head = (0, .765, 4.42)
    ball(head, (.135, .150, .165), None, 18, lambda m: 'visor' if m[2] < head[2] - CG - .045 and -.07 < m[1] - head[1] < .07 else 'helmet')
    ball((0, .665, 4.30), (.065, .070, .075), 'dark', 10)
    ball((0, .36, 4.60), (.225, .27, .16), 'suit', 12)
    ball((0, .12, 4.55), (.20, .25, .17), 'vest', 10)
    for side in (1, -1):
        ball((side * .235, .42, 4.55), (.085, .11, .10), 'suit', 8)
        ball((side * .30, .27, 4.42), (.062, .10, .16), 'suit', 8)
        ball((side * .325, .20, 4.18), (.052, .055, .17), 'suit', 8)
        ball((side * .33, .22, 4.00), (.05, .055, .06), 'dark', 8)
        ball((side * .13, .02, 4.15), (.085, .085, .32), 'suit', 8)
    return [s]


def glows(sheet):
    """What shines: the burner's flame, one unit long and as wide as the nozzle, and the lamps. The game sizes the flame."""
    out = []
    at = hinge((0, .05, 15.0 - CG), (1, 0, 0))
    def turned(name, prof, n=20):
        s = Solid(name, 'Glow', hinge=at, crease=60)
        v = [(r * math.cos(2 * math.pi * k / n), .05 + r * math.sin(2 * math.pi * k / n), 15.0 - CG + l) for l, r in prof for k in range(n)]
        f = [(i * n + k, i * n + (k + 1) % n, (i + 1) * n + (k + 1) % n, (i + 1) * n + k) for i in range(len(prof) - 1) for k in range(n)]
        s.add(v, f, [[(None, 0, 0)] * 4 for _ in f])
        s.outward()
        out.append(s)
    turned('Heat', [(-1.75, .005), (-1.74, .36), (-1.70, .40)], 24)
    for name, p, r in (('LampR', (.775, -.52, 5.62), .035), ('LampL', (-.775, -.52, 5.62), .035), ('TailLamp', (0, 1.12, 14.74), .035), ('Strobe', (0, 3.30, 15.40), .03)):
        s = Solid(name, 'Glow', hinge=hinge((p[0], p[1], p[2] - CG), (1, 0, 0)), crease=60)
        v = [(p[0] + r * math.sin(math.pi * i / 6) * math.cos(math.pi * k / 4), p[1] + r * math.cos(math.pi * i / 6), p[2] - CG + r * math.sin(math.pi * i / 6) * math.sin(math.pi * k / 4)) for i in range(7) for k in range(8)]
        f = [(i * 8 + k, i * 8 + (k + 1) % 8, (i + 1) * 8 + (k + 1) % 8, (i + 1) * 8 + k) for i in range(6) for k in range(8)]
        s.add(v, f, [[(None, 0, 0)] * 4 for _ in f])
        s.outward()
        out.append(s)
    return out


def clouds(sheet):
    """Two thin sheets over each wing, for the cloud a hard turn makes: seen from both sides, with a picture that fades to
    nothing at its edges. What is seen from below lies 2 cm under what is seen from above: in one place the two would
    flicker. The second lies higher and its picture elsewhere, so that no edge shows."""
    out = []
    for side, tag in ((1, 'R'), (-1, 'L')):
        s = Solid(f'Cloud{tag}', 'Cloud', crease=180)
        for layer, (lift, y0, y1, s0, s1, u0) in enumerate(((.10, .75, 4.75, .02, 1.45, 0.0), (.26, .55, 4.3, .10, 1.25, .5))):
            n, m = 9, 8
            for flip in (False, True):
                v, marks, f, spots = [], [], [], []
                for i in range(n):
                    y = y0 + (y1 - y0) * i / (n - 1)
                    front, back = wing_front(y), wing_back(y)
                    if y < 1.3:
                        front -= (1.3 - y) * 2.6
                    for k in range(m):
                        x = s0 + (s1 - s0) * k / (m - 1)
                        hump = math.sin(math.pi * min(1, (k + .6) / m)) * lift + .05
                        root = .34 * math.exp(-((y - .6) / .35) ** 2)
                        v.append((side * y, hump + root - (.02 if flip else 0), front + (back - front) * x - CG)); marks.append((None, u0 + .5 * i / (n - 1), k / (m - 1)))
                for i in range(n - 1):
                    for k in range(m - 1):
                        q = (i * m + k, (i + 1) * m + k, (i + 1) * m + k + 1, i * m + k + 1)
                        q = q[::-1] if flip else q
                        f.append(q); spots.append([marks[j] for j in q])
                s.add(v, f, spots)
        out.append(s)
    return out


def small_things(sheet, body):
    """The probe at the nose, the small cones, the gun's port, the aerials, the lamps' glasses."""
    tube(body, [(.001, -.72), (.008, -.70), (.012, -.45), (.020, -.15), (.034, .06), (.05, .14)], (0, -.468), 10, 'steel')
    for side in (1, -1):
        tube(body, [(.002, 2.12), (.010, 2.2), (.016, 2.34), (.02, 2.42)], (side * .50, -.14), 8, 'steel')
        # A fairing the lamps sit in, on each side of the tunnel of air.
        tube(body, [(.004, 5.4), (.03, 5.46), (.045, 5.6), (.04, 5.8), (.004, 6.05)], (side * .745, -.52), 8, 'paint_mid')
        # Thin wicks that lead the charge off the wing's back edge.
        for y in (2.2, 3.0, 3.6, 4.2):
            tube(body, [(.004, 11.2), (.004, 11.36), (.001, 11.37)], (side * y, 0), 4, 'black')
    # Aerials on the back and belly.
    for x, y0, y1, s0, s1, sweep in ((0, .60, .80, 7.55, 7.85, .16), (0, -.60, -.76, 3.55, 3.8, .12), (0, -1.0, -1.14, 7.4, 7.65, .10)):
        plate(body, [(x, y0, s0), (x, y0, s1), (x, y1, s1), (x, y1, s0 + sweep)], .018, 'paint_mid')
    # Four small blades in front of the glass: the box that asks who is there.
    for x in (-.09, -.03, .03, .09):
        plate(body, [(x, .20, 2.18), (x, .36, 2.36), (x, .40, 2.36), (x, .30, 2.20)], .008, 'black')
    # The rear end's two pods beside the nozzle hold the warning receivers.
    tube(body, [(.002, 14.2), (.035, 14.3), (.045, 14.5), (.045, 14.62), (.03, 14.7), (.002, 14.74)], (0, 1.12), 8, 'paint_mid')


def marks(sheet):
    """Bands in the colour of whose it is, a hair above the skin: the fin's cap and a bar across each wing, above and below."""
    s = Solid('Marks', 'Marks', crease=30)
    front = lambda z: np.interp(z, [1.13, 3.38], [11.66, 14.09])
    back = lambda z: np.interp(z, [1.13, 3.38], [14.27, 15.40])
    off = .006
    def strip(rows, up):
        for a, b in zip(rows[:-1], rows[1:]):
            for p, q, r, t in zip(a[:-1], a[1:], b[1:], b[:-1]):
                v = np.array([p, q, r, t])
                look = np.cross(v[1] - v[0], v[2] - v[0])
                s.add(v if np.dot(look, up) > 0 else v[::-1], [(0, 1, 2, 3)], [[(None, 0, 0)] * 4])
    for side in (1, -1):
        rows = []
        for z in (2.72, 3.0, 3.18):
            f, r = front(z), back(z)
            h = np.interp(z, [1.23, 3.18], [13.56, 14.88])
            t = np.interp(z, [1.1, 3.38], [.050, .030])
            xs = np.linspace(.03, (h - f) / (r - f) - .02, 7)
            rows.append([(side * (half_thick(x, t) * (r - f) + off), z, f + x * (r - f) - CG) for x in xs])
        strip(rows, np.array([side, 0, 0]))
        for up in (1, -1):
            rows = []
            for y in (3.30, 3.55, 3.78):
                f, r = wing_front(y), wing_back(y)
                c = r - f
                xs = np.linspace(lead_share(y) + .012, back_share(y) - .012, 6)
                rows.append([(side * y, (camber(x, .006) + up * half_thick(x, .042)) * c + up * off, f + x * c - CG) for x in xs])
            strip(rows, np.array([0, up, 0]))
    return [s]


SWATCHES = dict(paint_dark=((82, 89, 95), .55, 0), paint_mid=((134, 140, 144), .55, 0), paint_light=((160, 167, 172), .55, 0), white_duct=((196, 198, 196), .5, 0), duct_dark=((92, 94, 94), .7, 0),
                black=((14, 15, 17), .85, 0), dark=((38, 40, 44), .6, 0), steel=((128, 124, 118), .38, .9), frame=((62, 67, 72), .5, 0), nozzle_in=((96, 88, 80), .6, .5), duct_soot=((40, 37, 35), .8, .2),
                brake_red=((132, 62, 52), .7, 0), brake_rib=((176, 176, 168), .6, 0), missile_nose=((206, 208, 206), .45, 0), missile_head=((112, 118, 122), .4, .3), band_yellow=((196, 160, 40), .5, 0), band_brown=((104, 70, 44), .5, 0),
                cabin=((58, 64, 66), .8, 0), seat=((46, 50, 44), .85, 0), seat_red=((74, 66, 48), .85, 0), helmet=((168, 172, 172), .35, 0), visor=((16, 18, 22), .08, .6), suit=((78, 86, 66), .9, 0), vest=((52, 58, 46), .9, 0), glassy=((60, 92, 80), .1, .3))


def build(pixels=4096):
    sheet = Sheet(pixels)
    for n in SWATCHES:
        sheet.chart(n, 0, 1, 0, 1, .06)
    body = Solid('Body', crease=38)
    s, y, z = fuselage(sheet, body)
    intake(sheet, body)
    parts = wings(sheet, body) + tails(sheet) + fin(sheet, body) + brakes(sheet) + nozzle(sheet)
    belly_fins(sheet, body)
    parts += bubble(sheet, body) + cabin(sheet, body) + marks(sheet) + glows(sheet) + clouds(sheet)
    small_things(sheet, body)
    sheet.pack()
    points = []
    def point(name, x, y, s):
        m = np.eye(4); m[:3, 3] = (x, y, s - CG); points.append((name, m))
    point('Eye', 0, .80, 4.28)
    point('Jet', 0, .05, 15.05)
    for side, t in ((1, 'R'), (-1, 'L')):
        point('Tip' + t, side * 4.775, 0, 11.66)
        point('Strake' + t, side * 1.02, .06, 6.1)
    return sheet, [body] + parts, points


if __name__ == '__main__':
    sheet, solids, points = build()
    print('pixels a metre', round(sheet.k))
    total = 0
    for s in solids:
        p, n, m, i = s.triangles()
        total += len(i) // 3
        print(s.name, len(i) // 3, np.round(p.min(0), 2), np.round(p.max(0), 2))
    print(total)
