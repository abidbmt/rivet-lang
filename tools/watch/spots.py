"""Where two pictures of one moment differ most, cut out at full size, so that somebody looks at each and names its cause.

A mean hides a man: of 2560 x 1440 dots he has 200. So each pair is searched in windows of four sizes, small ones first. A
larger window doesn't count again what a smaller one found, and what is found is far enough apart to be something else.
Each spot says whose dots they are, if ours was drawn with `LOOK_WHOSE=1`, and whether ours is too light, too dark, of
another color, or of another shape there."""
import collections, os, re
import numpy as np
import look
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
# How wide a window is, how many are kept of it, and from how many hundredths of a difference on.
SMALL = 32
SIZES = ((SMALL, 8, 7.0), (64, 4, 4.0), (160, 4, 2.5), (384, 3, 1.2), (640, 4, 0.7))
# Of one thing that is wrong in one way, so many are kept: the ground would take every place, and nobody would see the sky.
ALIKE = 2
Q = 4
CUT = 320


class Spot:
    """`x` and `y` are its middle. `off` is in hundredths, `drift` how much lighter ours is, red, green and blue."""

    def __init__(self, x, y, wide, off, drift, whose):
        self.x, self.y, self.wide, self.off, self.drift, self.whose = x, y, wide, off, drift, whose

    @property
    def way(self):
        """In a word, what is wrong there. A light that is off drifts one way; a shape that lies elsewhere goes both."""
        mean = float(np.mean(self.drift))
        if max(map(abs, self.drift)) < 0.45 * self.off:
            return "shape"
        if abs(mean) < 0.5 * max(map(abs, self.drift)):
            return "color"
        return "light" if mean > 0 else "dark"

    def said(self):
        way = {"shape": "another shape", "color": "another color", "light": "ours too light", "dark": "ours too dark"}[self.way]
        return f"{self.x} {self.y}, {self.wide} wide: {self.off:.1f} % off, {way} ({' '.join(f'{d:+.1f}' for d in self.drift)}), {self.whose}"


def boxed(a, wide):
    """The mean of each window of `wide` squares."""
    sums = np.pad(a, ((1, 0), (1, 0))).cumsum(0, np.float64).cumsum(1)
    return (sums[wide:, wide:] - sums[:-wide, wide:] - sums[wide:, :-wide] + sums[:-wide, :-wide]) / wide ** 2


def owners(ours):
    """Whose each dot of a picture of ours is, and the names; the cuts of one shape are one."""
    stem = os.path.splitext(ours)[0]
    if not os.path.exists(stem + ".whose"):
        return None, []
    names = ["the sky"] + [re.sub(r"\|\d+(?= |$)", "", line.rstrip("\n")) for line in open(stem + ".whose.txt")]
    one = {name: n for n, name in reversed(list(enumerate(names)))}
    same = np.array([one[name] for name in names], np.uint32)
    whose = np.fromfile(stem + ".whose", "<u4")
    return same[np.minimum(whose, len(names) - 1)], names


def find(real, ours, whose=None, names=(), skip=()):
    """The spots of a pair, those that differ most first. `skip` has boxes that aren't the game's, such as Roblox's button."""
    a, b = (np.asarray(p, np.float32) for p in (real, ours))
    off = (b - a) / 2.55
    for left, top, right, bottom in skip:
        off[top:bottom, left:right] = 0
    tall, wide = off.shape[0] // Q, off.shape[1] // Q
    small = off[:tall * Q, :wide * Q].reshape(tall, Q, wide, Q, 3).mean((1, 3))
    # Blades of grass that lie a dot apart cancel out here. A limb that lies ten dots apart doesn't.
    left_over = np.abs(small).mean(2)
    if whose is not None:
        whose = whose.reshape(off.shape[:2])
    out, alike = [], collections.Counter()
    for size, most, least in SIZES:
        n = size // Q
        means, kept = boxed(left_over, n), 0
        while kept < most:
            y, x = np.unravel_index(means.argmax(), means.shape)
            if means[y, x] < least:
                break
            there = off[y * Q:y * Q + size, x * Q:x * Q + size]
            name = "nobody knows whose"
            if whose is not None:
                ids, dots = np.unique(whose[y * Q:y * Q + size, x * Q:x * Q + size], return_inverse=True)
                adds = np.bincount(dots.ravel(), np.abs(there).mean(2).ravel())
                name = ", ".join(names[ids[k]] for k in adds.argsort()[::-1][:3] if adds[k] > 0.15 * adds.sum())
            spot = Spot(int(x * Q + size // 2), int(y * Q + size // 2), size, float(means[y, x]), [float(d) for d in there.mean((0, 1))], name)
            means[max(0, y - n):y + n, max(0, x - n):x + n] = 0
            thing = name.split(", ")[0]
            # The smallest are for what a man or a wheel does. One of each thing is enough.
            kind, enough = (thing, 1) if size == SMALL else ((thing, spot.way), ALIKE)
            if alike[kind] < enough:
                alike[kind] += 1
                kept += 1
                out.append(spot)
                left_over[y:y + n, x:x + n] = 0
    return out


CAUSES = os.path.join(os.path.dirname(HERE), "look/causes.tsv")


def causes():
    """Why spots differ, as somebody saw it who looked: which views (`evening 1`, `evening`, or `*`), whose dots, which way, why."""
    with open(CAUSES) as f:
        rows = [line.rstrip("\n").split("\t") for line in f if line.strip() and line[0] != "#"]
    if bad := [row for row in rows if len(row) != 4 or row[2] not in ("light", "dark", "color", "shape", "*")]:
        raise SystemExit(f"tools/look/causes.tsv: {bad[0]} has to be a view, whose dots, light, dark, color, shape or *, and why.")
    return rows


def cause(rows, view, spot):
    """The first that fits, or None."""
    for views, whose, way, why in rows:
        if views in ("*", view, view.split()[0]) and way in ("*", spot.way) and re.search(whose, spot.whose):
            return why
    return None


def cut(picture, x, y, wide):
    """A square of it, whole also at the rim."""
    left = min(max(0, x - wide // 2), max(0, picture.width - wide))
    top = min(max(0, y - wide // 2), max(0, picture.height - wide))
    return picture.crop((left, top, left + wide, top + wide)), left, top


def sheet(real, ours, spots, title, out):
    """The whole picture with the spots numbered in it, then each spot, Roblox's on the left and ours on the right: the
    smallest twice as large, those up to 320 dots wide dot for dot, larger ones made smaller, since there it is the light."""
    across, row, gap = 3, CUT + 30, 6
    whole = real.resize((real.width * 540 // real.height, 540))
    mine = ours.resize(whole.size)
    page = Image.new("RGB", (across * (2 * CUT + gap) - gap, 566 + -(-len(spots) // across) * (row + gap)), (22, 22, 24))
    pen = ImageDraw.Draw(page)
    pen.text((6, 4), title, (255, 255, 255))
    page.paste(whole, (0, 20))
    page.paste(mine, (whole.width + gap, 20))
    shrunk = 540 / real.height
    for n, s in enumerate(spots, 1):
        for left in (0, whole.width + gap):
            box = [left + (s.x - s.wide / 2) * shrunk, 20 + (s.y - s.wide / 2) * shrunk, left + (s.x + s.wide / 2) * shrunk, 20 + (s.y + s.wide / 2) * shrunk]
            pen.rectangle(box, outline=(255, 80, 50))
            pen.text((box[0] + 2, box[1] + 1), str(n), (255, 255, 0))
        left, top = (n - 1) % across * (2 * CUT + gap), 566 + (n - 1) // across * (row + gap)
        for k, picture in enumerate((real, ours)):
            piece, from_x, from_y = cut(picture, s.x, s.y, CUT // 2 if s.wide == SMALL else max(CUT, s.wide))
            many = CUT / piece.width
            page.paste(piece.resize((CUT, CUT), Image.NEAREST if piece.width < CUT else Image.BOX) if piece.width != CUT else piece, (left + k * CUT, top + 30))
            if s.wide < CUT:
                corner = left + k * CUT + (s.x - s.wide // 2 - from_x) * many, top + 30 + (s.y - s.wide // 2 - from_y) * many
                pen.rectangle([*corner, corner[0] + s.wide * many, corner[1] + s.wide * many], outline=(255, 80, 50))
        number, whose = f"{n}: {s.said()}".split("), ", 1)
        pen.text((left + 4, top + 2), number + ")", (255, 255, 255))
        pen.text((left + 4, top + 15), whose[:110], (170, 170, 175))
    page.save(out, quality=93, subsampling=0)


def pairs(real, ours):
    """The views that both folders have, with their files."""
    for name in sorted({f[:-4] for f in os.listdir(ours) if re.fullmatch(r"\w+\.(jpg|png)", f)}, key=lambda n: (len(n), n)):
        there = next((os.path.join(real, name + end) for end in (".png", ".jpg") if os.path.exists(os.path.join(real, name + end))), None)
        if there:
            yield name, there, next(os.path.join(ours, name + end) for end in (".png", ".jpg") if os.path.exists(os.path.join(ours, name + end)))


def folder(real, ours, out, skip=()):
    """A sheet for each view, `out/<view>.jpg`, and what the sheets say as lines, `out/spots.txt`."""
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "spots.txt"), "w") as said:
        for name, there, mine in pairs(real, ours):
            a, b = (Image.open(p).convert("RGB") for p in (there, mine))
            if a.size != b.size:
                raise SystemExit(f"{there} is {a.size}, {mine} is {b.size}")
            spots = find(a, b, *owners(mine), skip)
            sheet(a, b, spots, f"{name}: Roblox on the left, ours on the right", os.path.join(out, name + ".jpg"))
            said.writelines(f"{name}\t{n}\t{s.said()}\n" for n, s in enumerate(spots, 1))
            print(f"{name}: {len(spots)} spots", flush=True)


THEIRS = os.path.join(os.path.dirname(HERE), "look/theirs.tsv")


def theirs(game):
    """What of a game's pictures only Roblox can have: whose dots, and whether a square's mean counts there or the whole thing's."""
    rows = [line.rstrip("\n").split("\t") for line in open(THEIRS) if line.strip() and line[0] != "#"]
    if bad := [row for row in rows if len(row) != 4 or row[2] not in ("square", "whole")]:
        raise SystemExit(f"tools/look/theirs.tsv: {bad[0]} has to be a game, whose dots, square or whole, and why.")
    here = {"^the sky$"} if any("/sky/" in one for one in look.brought()) else set()  # with Roblox's own sky at hand, its clouds are ours to get right
    return [(whose, how) for which, whose, how, _ in rows if which in ("*", game) and whose not in here]


BUTTON = (0, 0, 190, 70)        # Roblox's own, at the top left of the app's pictures: how far it goes in 2560 x 1440


def without_button(off, folder):
    """The app's pictures have Roblox's own button, which is no part of the game. `off` counts nothing there."""
    if os.path.basename(folder.rstrip("/")).endswith("app"):
        left, top, right, bottom = (n * off.shape[1] // 2560 for n in BUTTON)
        off[top:bottom, left:right] = 0
    return off


def far(real, ours, whose, names, left, folder=""):
    """How far a pair is off, in hundredths of the way from black to white: dot by dot, and with only the mean of what is `left`."""
    off = without_button((np.asarray(ours, np.float32) - np.asarray(real, np.float32)) / 2.55, folder)
    each = np.abs(off).mean(2)
    fair = each.copy()
    tall, wide = each.shape
    whose = whose.reshape(tall, wide)
    squares = (np.arange(tall) // 64)[:, None] * (wide // 64 + 1) + np.arange(wide) // 64
    for pattern, how in left:
        here = np.isin(whose, [n for n, name in enumerate(names) if re.search(pattern, name)])
        if not here.any():
            continue
        part = squares[here] if how == "square" else np.zeros(int(here.sum()), int)
        many = np.maximum(np.bincount(part), 1)
        means = np.stack([np.bincount(part, off[here][:, k]) / many for k in range(3)], 1)
        fair[here] = np.abs(means).mean(1)[part]
    return float(each.mean()), float(fair.mean())


def off(game, real, ours):
    """Both numbers for each view of a game that both folders have."""
    left, all_ = theirs(game), []
    for name, there, mine in pairs(real, ours):
        whose, names = owners(mine)
        if whose is None:
            raise SystemExit(f"{mine} has no list of whose its dots are: draw it with LOOK_WHOSE=1.")
        all_.append((name, *far(*(Image.open(p).convert("RGB") for p in (there, mine)), whose, names, left, real)))
    return all_
