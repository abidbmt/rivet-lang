"""clouds.py <art folder>: heaps of cloud with the sun's light already in them (clouds.glb, clouds.png, wisps.png), and beside
the folder the balls they grew from (heaps.rivet), by which the game knows how deep in one the eye is.

Each is a cloud in numbers first: how dense it is at every place. Its skin comes from that, and so does the light: how much
of the sun's and the sky's gets to each place of the skin. Over the skin stand some thousand soft wisps, so that no rim is
hard. The sun stands still in the game, so none of this is worked out there."""
import sys, os
import numpy as np
from PIL import Image
from scipy.ndimage import distance_transform_edt, gaussian_filter, map_coordinates, zoom

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from solid import STUD, write_glb

SUN = np.array([.8387, .4461, .3124]); SUN /= np.linalg.norm(SUN)
CELL = 9.0
TONES, WISPS = 32, 2            # how many tones and shapes the wisps' picture has
SMALLER = 10                    # the file has all that much smaller, since Roblox takes no mesh over 573 m
# What an eye shall see on the screen, from shade to sun. The bright ones lie far apart, so that a cloud keeps its shape with
# the sun behind the eye: photographs have as much between the knobs of a sunny side and its creases.
LEVELS = [0, .25, .5, .72, .88, .95, 1]
SEEN = np.array([[122, 137, 165.], [146, 159, 183.], [171, 182, 200.], [193, 201, 214.], [214, 219, 226.], [229, 231, 234.], [242, 241, 238.]])


def painted(seen):
    """The paint that Roblox shows as `seen`. Of light x, 0 to 1, it shows 1 - exp(-2.3 x) in this game's sun: measured in a
    film, where paint of 161, 218 and 255 came out as 198, 231 and 242."""
    s = seen / 255
    light = np.where(s < .04, s / 12.92, ((s + .055) / 1.055) ** 2.4)
    x = np.clip(-np.log(1 - light) / 2.3, 0, 1)
    return (1.055 * x ** (1 / 2.4) - .055) * 255


SHADES = painted(SEEN)


def noise(shape, cells, dice, octaves=4, rough=.5):
    """Smooth noise of about -1 to 1. `cells`: the largest lumps, in cells of the field."""
    total, much = np.zeros(shape, np.float32), 0
    for o in range(octaves):
        c = max(cells / 2 ** o, 2)
        g = dice.standard_normal([int(n / c) + 4 for n in shape]).astype(np.float32)
        big = zoom(g, [c] * 3, order=3 if c < 6 else 1, grid_mode=False)
        if c >= 6:
            big = gaussian_filter(big, c * .3)
        total += big[:shape[0], :shape[1], :shape[2]] * rough ** o
        much += rough ** (2 * o)
    return total / total.std() * .5


def heap(dice, wide, deep, tall):
    """Balls on balls on balls: (middle, radius) of each, y up from the foot."""
    balls = []
    n = max(4, int(wide * deep / 110000))
    for _ in range(n):
        a, r = dice.uniform(0, 2 * np.pi), np.sqrt(dice.uniform(0, 1)) * .8
        x, z = np.cos(a) * r * wide / 2, np.sin(a) * r * deep / 2
        middle = 1 - r ** 1.5
        size = min(wide, deep) * dice.uniform(.13, .25) * (.45 + .75 * middle)
        top = tall * middle * dice.uniform(.2, 1) ** .8
        y = size * .35
        # A tower: each ball sits on the last, smaller and a little aside.
        while True:
            balls.append((x, y, z, size, 0))
            y += size * .75
            if y + size * .6 > top:
                break
            x += dice.normal() * size * .28; z += dice.normal() * size * .28
            size *= dice.uniform(.80, .95)
    out = list(balls)
    for level, (many, share) in enumerate([(13, .46), (8, .45)]):
        grown = []
        for x, y, z, s, _ in balls:
            for _ in range(many):
                u, a = dice.uniform(-.25, 1), dice.uniform(0, 2 * np.pi)
                c = np.sqrt(1 - u * u)
                t = s * share * dice.uniform(.7, 1.25)
                if t > CELL * 1.6:
                    grown.append((x + np.cos(a) * c * s * .9, y + u * s * .9, z + np.sin(a) * c * s * .9, t, level + 1))
        out += grown; balls = grown
    return np.array(out)


class Field:
    def __init__(self, seed, wide, deep, tall):
        dice = np.random.default_rng(seed)
        balls = heap(dice, wide, deep, tall)
        far = balls[:, 3].max() * .5 + 90
        self.low = np.array([(balls[:, k] - balls[:, 3]).min() - far * .6 for k in range(3)]); self.low[1] = -90
        high = np.array([(balls[:, k] + balls[:, 3]).max() + far * .6 for k in range(3)])
        shape = tuple(np.ceil((high - self.low) / CELL).astype(int))
        d = np.full(shape, 120, np.float32)             # metres to the skin, less than none within
        for x, y, z, s, _ in balls:
            lo = np.maximum(((np.array([x, y, z]) - s - 60 - self.low) / CELL).astype(int), 0)
            hi = np.minimum(((np.array([x, y, z]) + s + 60 - self.low) / CELL).astype(int) + 2, shape)
            g = [np.arange(lo[k], hi[k], dtype=np.float32) * CELL + self.low[k] - (x, y, z)[k] for k in range(3)]
            r = np.sqrt(g[0][:, None, None] ** 2 + g[1][None, :, None] ** 2 + g[2][None, None, :] ** 2) - s
            box = d[lo[0]:hi[0], lo[1]:hi[1], lo[2]:hi[2]]
            np.minimum(box, r, out=box)
        up = (np.arange(shape[1]) * CELL + self.low[1])[None, :, None]
        big, fine = noise(shape, 22, dice, 3), noise(shape, 7, dice, 3, .7)
        # Billows: round knobs with sharp creases between them, as warm air boils up. Fewer below, where it is torn.
        knobs = sum(a * (.4 - np.abs(noise(shape, c, dice, 1))) for a, c in ((26, 13), (15, 6.5)))
        d = d + big * 24 + fine * 7 + knobs * np.clip(up / 160, .3, 1)
        # The foot is flat: there the air was cooled to its dew point. It hangs down a little here and there.
        foot = (up * -1) + 12 + big * 14 + fine * 7
        # Round where the foot meets the sides: a sharp edge there would show as a fold.
        d = np.maximum(d, foot) + np.maximum(45 - np.abs(d - foot), 0) ** 2 / 180
        d[[0, -1]] = 60; d[:, [0, -1]] = 60; d[:, :, [0, -1]] = 60
        self.d = gaussian_filter(d, .7)
        # Small pits are filled: they would show as dark holes.
        self.d = np.minimum(self.d, gaussian_filter(self.d, 2.2) + 3)
        self.thick = np.clip(-self.d / 30, 0, 1)
        self.near, self.wide = (gaussian_filter((self.d < 0).astype(np.float32), s) for s in (1.7, 5))
        self.dice = dice
        self.balls = self.filled()

    def filled(self):
        """As few balls as fill it up to its skin, by which the game knows how deep in it the eye is."""
        room = distance_transform_edt(self.d < 0) * CELL
        left, g, balls = room > 0, [np.arange(n) * CELL + self.low[k] for k, n in enumerate(room.shape)], []
        whole = left.sum()
        while left.sum() > whole * .03 and len(balls) < 70:
            i = np.unravel_index(np.argmax(np.where(left, room, 0)), room.shape)
            x, y, z, s = *(g[k][i[k]] for k in range(3)), room[i]
            if s < 25:
                break
            balls.append((x, y, z, s))
            left &= (g[0][:, None, None] - x) ** 2 + (g[1][None, :, None] - y) ** 2 + (g[2][None, None, :] - z) ** 2 > (s * 1.12) ** 2
        print('balls', len(balls), 'leave', round(left.sum() / whole, 3))
        return np.array(balls)

    def at(self, what, places, order=1):
        return map_coordinates(what, ((places - self.low) / CELL).T, order=order, mode='nearest')

    def through(self, places, way, far, steps):
        """How much cloud lies from each place on, that way, in metres of full thickness."""
        ends = np.linspace(0, 1, steps + 1) ** 1.6 * far
        total = np.zeros(len(places), np.float32)
        for a, b in zip(ends, ends[1:]):
            total += self.at(self.thick, places + way * (a + b) / 2) * (b - a)
        return total

    def light(self, places, out, deep=1):
        """0 to 1, how light the skin is there. `out`: the way out of the skin. `deep`: how dark its folds."""
        p = places + out * 12
        t = self.through(p, SUN, 1100, 34)
        # Light goes through a cloud by bouncing: most is lost soon, a rest gets far.
        sun = .60 * np.exp(-t / 28) + .26 * np.exp(-t / 130) + .14 * np.exp(-t / 600)
        faces = np.clip(out @ SUN * .6 + .4, 0, 1)
        sky = np.zeros(len(p), np.float32)
        ways = [(0, 1, 0, 2.), (.8, .6, 0, 1.), (-.8, .6, 0, 1.), (0, .6, .8, 1.), (0, .6, -.8, 1.), (.7, 0, .7, .4), (-.7, 0, .7, .4), (.7, 0, -.7, .4), (-.7, 0, -.7, .4)]
        for x, y, z, w in ways:
            s = self.through(p, np.array([x, y, z]), 420, 12)
            sky += w * (.55 * np.exp(-s / 40) + .45 * np.exp(-s / 220))
        sky /= sum(w[3] for w in ways)
        # Its folds are darker than its bulges, on the bright side too.
        folds = sum(w * (self.at(b, places) - .5) for w, b in ((1.3, self.near), (2.3, self.wide)))
        return np.clip((.58 * sun * (.25 + .75 * faces) + .33 * sky) * np.clip(1 - folds * deep, .45, 1.12), 0, 1)


def skin(d):
    """The surface where d is 0 (surface nets): corners in cells, and triangles."""
    inside = d < 0
    c = [slice(None, -1), slice(1, None)]
    corner = np.stack([inside[c[i], :, :][:, c[j], :][:, :, c[k]] for i in (0, 1) for j in (0, 1) for k in (0, 1)])
    n = corner.sum(0); mixed = (n > 0) & (n < 8); del corner
    cells = np.argwhere(mixed)
    number = np.full(mixed.shape, -1, np.int32); number[mixed] = np.arange(len(cells))
    total, much = np.zeros((len(cells), 3), np.float32), np.zeros(len(cells), np.float32)
    offs = [np.array([i, j, k]) for i in (0, 1) for j in (0, 1) for k in (0, 1)]
    val = [d[tuple((cells + o).T)] for o in offs]
    for a in range(8):
        for axis in range(3):
            b = a | (4 >> axis)
            if b == a:
                continue
            cross = (val[a] < 0) != (val[b] < 0)
            t = np.where(cross, val[a] / np.where(cross, val[a] - val[b], 1), 0)
            p = offs[a] + (offs[b] - offs[a]) * t[:, None]
            total += p * cross[:, None]; much += cross
    v = cells + total / much[:, None]
    tris = []
    for axis in range(3):
        e = [slice(None)] * 3; f = [slice(None)] * 3
        e[axis], f[axis] = slice(None, -1), slice(1, None)
        cross = inside[tuple(e)] != inside[tuple(f)]
        at = np.argwhere(cross); u, w = [(1, 2), (2, 0), (0, 1)][axis]
        ok = (at[:, u] > 0) & (at[:, w] > 0) & (at[:, u] < d.shape[u] - 1) & (at[:, w] < d.shape[w] - 1); at = at[ok]
        out = inside[tuple(at.T)]
        q = []
        for du, dw in ((1, 1), (0, 1), (0, 0), (1, 0)):
            c2 = at.copy(); c2[:, u] -= du; c2[:, w] -= dw
            q.append(number[tuple(c2.T)])
        q = np.stack(q, 1); q[~out] = q[~out][:, ::-1]
        tris += [q[:, [0, 1, 2]], q[:, [0, 2, 3]]]
    return v, np.concatenate(tris)


def fewer(v, f, share):
    import bpy
    mesh = bpy.data.meshes.new('c'); mesh.from_pydata(v.tolist(), [], f.tolist()); mesh.update()
    one = bpy.data.objects.new('c', mesh); bpy.context.collection.objects.link(one)
    m = one.modifiers.new('d', 'DECIMATE'); m.ratio = share
    got = one.evaluated_get(bpy.context.evaluated_depsgraph_get()).to_mesh()
    V = np.array([p.co[:] for p in got.vertices], np.float32)
    got.calc_loop_triangles()
    F = np.array([t.vertices[:] for t in got.loop_triangles])
    bpy.data.objects.remove(one)
    return V, F


class Piece:
    """What write_glb wants of a part, from arrays."""
    hinge = np.eye(4)

    def __init__(self, name, kind, v, uv, index):
        self.name, self.kind, self.v, self.uv, self.index = name, kind, v, uv, index

    def triangles(self):
        # All look to the sun: the light is in the picture, and Roblox shall not add its own shade to it.
        return self.v, np.tile(SUN, (len(self.v), 1)), [(None, a, b) for a, b in self.uv], self.index


def tint(t):
    return np.stack([np.interp(t, LEVELS, SHADES[:, k]) for k in range(3)], -1)


def picture(dice, n=1024):
    """Soft wisps: a dense and a faint one in each of the TONES. A row holds four tones, eight tones lie under one another."""
    tile = n // 8
    y, x = np.mgrid[-1:1:tile * 2 * 1j, -1:1:tile * 2 * 1j].astype(np.float32)
    im = np.zeros((n, n, 4), np.float32)
    for k in range(WISPS):
        a = np.zeros_like(x)
        for _ in range(30):
            r, t, s = np.sqrt(dice.uniform(0, 1)) * .55, dice.uniform(0, 6.28), dice.uniform(.10, .32)
            a += np.exp(-((x - r * np.cos(t)) ** 2 + (y - r * np.sin(t)) ** 2) / s ** 2 / .7) * dice.uniform(.3, .8)
        g = sum(np.asarray(Image.fromarray(dice.standard_normal((c, c)).astype(np.float32)).resize(x.shape[::-1], Image.BICUBIC)) * .62 ** i for i, c in enumerate((6, 12, 24, 48)))
        a = np.clip(a * .5 - .10 + g * (.15 if k == 0 else .2), 0, 1) * np.clip((1 - np.hypot(x, y)) * 2.2, 0, 1) ** 1.3
        small = np.asarray(Image.fromarray(np.clip(a, 0, .62) if k == 0 else a * .3).resize((tile, tile), Image.BOX))
        for tone in range(TONES):
            u, v = place_of(tone, k)
            box = im[v * tile:(v + 1) * tile, u * tile:(u + 1) * tile]
            box[..., :3] = tint(np.array([tone / (TONES - 1)]))[0]
            box[..., 3] = small * 255
    return im.clip(0, 255).astype(np.uint8)


def place_of(tone, shape):
    """The column and the row of a wisp's picture."""
    return shape + WISPS * (tone // 8), tone % 8


def make(seed, wide, deep, tall, faces, cards, size):
    f = Field(seed, wide, deep, tall)
    raw, all_tris = skin(f.d)
    slope = np.gradient(gaussian_filter(f.d, 1.2))

    def told(share):
        v, tri = fewer(raw, all_tris, min(1, share / len(all_tris)))
        v = v * CELL + f.low
        out = np.stack([f.at(s, v) for s in slope], 1)
        return v, tri, out / (np.linalg.norm(out, axis=1)[:, None] + 1e-6)

    v, tri, out = told(faces)
    # From far away: a few faces, a little within the skin, so that the skin can come over it.
    w, few, way = told(max(faces / 7, 700))
    # The skin lies a little within the wisps, so that they stand before every edge of it.
    c = dict(v=v - out * 11, tri=tri, tone=f.light(v, out), far=(w - way * 24, few, f.light(w, way, .4)), dice=f.dice, balls=f.balls)
    # Wisps, many a place as it has room.
    a, b, d = v[tri[:, 0]], v[tri[:, 1]], v[tri[:, 2]]
    area = np.linalg.norm(np.cross(b - a, d - a), axis=1)
    pick = f.dice.choice(len(tri), cards, p=area / area.sum())
    r, s = np.sqrt(f.dice.uniform(0, 1, cards)), f.dice.uniform(0, 1, cards)
    w = np.stack([1 - r, r * (1 - s), r * s], 1)
    p = (v[tri[pick]] * w[..., None]).sum(1); n = (out[tri[pick]] * w[..., None]).sum(1); n /= np.linalg.norm(n, axis=1)[:, None] + 1e-6
    # Where the sun shines a cloud is crisp, and torn and soft in its shade: small wisps there, large ones here.
    # They have the tone of the skin they stand on: one seen from its edge would show as a hair otherwise.
    tone = (c['tone'][tri[pick]] * w).sum(1)
    c.update(p=p, n=n, ptone=tone, size=size * f.dice.uniform(.55, 1.45, cards) * np.interp(tone, [.35, .8], [1.2, .62]))
    return c


def halves(tri, v, most):
    """Roblox takes 20,000 faces a mesh."""
    if len(tri) <= most:
        return [tri]
    m = v[tri].mean(1); axis = np.ptp(m, 0).argmax(); left = m[:, axis] < np.median(m[:, axis])
    return halves(tri[left], v, most) + halves(tri[~left], v, most)


def parts(name, c):
    out = []
    for kind, v, tri, tone in (('Skin', c['v'], c['tri'], c['tone']), ('Far', *c['far'])):
        uv = np.stack([np.full(len(v), .5), np.clip(tone, .004, .996)], 1)
        for t in halves(tri, v, 19000):
            used, index = np.unique(t, return_inverse=True)
            out.append(Piece(name, kind, v[used] / SMALLER, uv[used], index.reshape(-1)))
    p, n, s, dice = c['p'], c['n'], c['size'], c['dice']
    m = len(p)
    # One of six is larger and faint: the haze round the rims.
    faint = dice.uniform(0, 1, m) < .16
    s = np.minimum(np.where(faint, s * 1.9, s), 150)
    # Most lie on the skin like scales, a little turned up. The others stand in it, for the rims, and are faint: a dense one
    # seen from its edge would stand out of the rim like a hair.
    lies = ~faint & (dice.uniform(0, 1, m) < .72)
    any_way = dice.standard_normal((m, 3))
    flat = np.cross(n, any_way); flat /= np.linalg.norm(flat, axis=1)[:, None]
    lean = np.where(lies[:, None], flat + n * dice.uniform(-.1, .45, m)[:, None], n * np.where(faint, .2, .7)[:, None] + any_way * .8)
    lean /= np.linalg.norm(lean, axis=1)[:, None]
    side = np.cross(lean, np.where(lies[:, None], n, dice.standard_normal((m, 3)))); side /= np.linalg.norm(side, axis=1)[:, None]
    # Wider than it is tall, and half sunk in.
    foot = p - n * (s * np.where(faint, .06, np.where(lies, -.02, .16)))[:, None]
    a, b = side * (s * .62)[:, None], lean * (s * np.where(faint | lies, .5, .33))[:, None]
    q = np.stack([foot - a - b, foot + a - b, foot + a + b, foot - a + b], 1)
    row = np.clip(np.round(c['ptone'] * (TONES - 1) + dice.uniform(-.3, .3, m)), 0, TONES - 1)
    kind = (~lies).astype(int); flip = dice.integers(0, 2, m)
    e, w = 1.5 / 1024, 1 / 8
    column, row = place_of(row.astype(int), kind)
    u0, u1 = column * w + e, (column + 1) * w - e
    u0, u1 = np.where(flip, u1, u0), np.where(flip, u0, u1)
    v0, v1 = row * w + e, (row + 1) * w - e
    quv = np.stack([np.stack([u0, v1], 1), np.stack([u1, v1], 1), np.stack([u1, v0], 1), np.stack([u0, v0], 1)], 1)
    # Both sides show. In pieces of 4,800 wisps, which are 19,200 faces.
    spots = np.arange(m)[:, None].repeat(3, 1)
    for at in halves(spots, p, 4800):
        at = at[:, 0]
        k = (np.arange(len(at)) * 4)[:, None]
        index = (k + np.array([[0, 1, 2, 0, 2, 3, 2, 1, 0, 3, 2, 0]])).reshape(-1)
        out.append(Piece(name, 'Wisps', q[at].reshape(-1, 3) / SMALLER, quv[at].reshape(-1, 2), index))
    return out


KINDS = [                        # seed, wide, deep, tall, faces of its skin, wisps, how large those are
    ('A', 3, 1500, 1100, 900, 19000, 9500, 82),
    ('B', 5, 900, 700, 420, 10000, 4800, 66),
    ('C', 8, 2300, 1400, 1300, 36000, 16000, 98),
    ('D', 13, 520, 420, 200, 4500, 2000, 50),
    ('E', 21, 1250, 800, 520, 15000, 7000, 73),
    ('F', 34, 700, 460, 300, 7000, 3200, 57),
]

if __name__ == '__main__':
    import time
    out = sys.argv[1]
    Image.fromarray(picture(np.random.default_rng(1))).save(os.path.join(out, 'wisps.png'))
    # The skins' picture: all tones, dark at the top.
    Image.fromarray(np.repeat(tint(np.arange(1024) / 1023)[:, None], 16, 1).round().astype(np.uint8)).save(os.path.join(out, 'clouds.png'))
    pieces, lines = [], []
    for name, *how in KINDS:
        t = time.time(); c = make(*how); got = parts(name, c)
        count = {}
        for one in got:
            count[one.kind] = count.get(one.kind, 0) + 1
            one.name = f'{name}_{one.kind}_{count[one.kind]}'
        pieces += got
        balls = c['balls']
        lines.append((name, balls, np.ptp(c['v'], 0)))
        print(name, count, len(balls), 'balls', np.ptp(c['v'], 0).round(), np.percentile(c['tone'], [5, 25, 50, 75, 95]).round(2), round(time.time() - t, 1), 's')
    # A ball seen from within, for the eye that is in a cloud: 150 m round it nothing but white.
    v, f = [np.array([0, 150., 0]), np.array([0, -150., 0])], []
    for i in range(1, 12):
        for j in range(24):
            a, b = np.pi * i / 12, 2 * np.pi * j / 24
            v.append(150 * np.array([np.sin(a) * np.cos(b), np.cos(a), np.sin(a) * np.sin(b)]))
    at = lambda i, j: 0 if i == 0 else 1 if i == 12 else 2 + (i - 1) * 24 + j % 24
    for i in range(12):
        for j in range(24):
            f += [q for q in ((at(i, j), at(i + 1, j), at(i, j + 1)), (at(i, j + 1), at(i + 1, j), at(i + 1, j + 1))) if len(set(q)) == 3]
    v = np.array(v); f = np.array(f)
    way = np.einsum('ij,ij->i', np.cross(v[f[:, 1]] - v[f[:, 0]], v[f[:, 2]] - v[f[:, 0]]), v[f].mean(1))
    f = np.where((way > 0)[:, None], f[:, ::-1], f)
    up = v[:, 1] / 150
    pieces.append(Piece('Inside', 'Far', v / SMALLER, np.stack([np.full(len(v), .5), .84 + .10 * up], 1), f.reshape(-1)))
    for one in pieces:
        one.kind = 'Cloud'
    write_glb(os.path.join(out, 'clouds.glb'), pieces, None, dict(Cloud=dict(color=(1, 1, 1, 1), rough=1.0)))
    with open(os.path.join(out, '..', 'heaps.rivet'), 'w') as f:
        f.write('-- What the clouds grew from: art/clouds.py writes this, so nobody changes it by hand. Of each cloud the balls that\n-- fill it, in metres from its foot.\n\npub struct Ball {\n    at: Vector3\n    wide: number\n}\n\npub let HEAPS: [string: [Ball]] = [\n')
        for name, balls, _ in lines:
            f.write(f'    "{name}": [\n' + ''.join(f'        Ball(at: Vector3({x:.0f}, {y:.0f}, {z:.0f}), wide: {s:.0f}),\n' for x, y, z, s in balls) + '    ],\n')
        f.write(']\n')
