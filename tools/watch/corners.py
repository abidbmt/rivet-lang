"""Where the picture of the ground's material begins at each of the ground's corners, and how it is turned there.

`still.py cards` lays a material whose picture is made here, 8 x 8 numbered squares, each of a color of its own. In Studio each
corner of the ground shows its own part of it. This finds which part, by laying what lies round a corner over the whole
picture in every place and turn: `python3 tools/watch/corners.py <104.png> <cards.txt>`."""
import re, sys
import numpy as np
from PIL import Image

STUDS = 8  # A tile's width on the ground, as the farm's grass has it.


def digit(n):
    """A figure, five rows of three dots."""
    rows = {0: "111101101101111", 1: "010110010010111", 2: "111001111100111", 3: "111001111001111", 4: "101101111001001",
            5: "111100111001111", 6: "111100111101111", 7: "111001010010010"}[n]
    return np.array([int(c) for c in rows]).reshape(5, 3)


def marks(size=1024):
    """The picture: square 25 is the sixth of the third row. Red grows to the right and green downwards, blue takes turns."""
    one = size // 8
    out = np.zeros((size, size, 3), np.uint8)
    for row in range(8):
        for column in range(8):
            square = np.empty((one, one, 3), np.uint8)
            square[:] = (30 + 28 * column, 30 + 28 * row, 200 if (row + column) % 2 else 40)
            ink = 0 if row + column > 7 else 255
            dot = one // 9
            for k, n in enumerate((row, column)):
                for y, x in zip(*np.nonzero(digit(n))):
                    top, left = (y + 2) * dot, (x + 1 + 4 * k) * dot
                    square[top:top + dot, left:left + dot] = ink
            out[row * one:(row + 1) * one, column * one:(column + 1) * one] = square
    return out


def places(said, n):
    """The corners of card `n`: where on the ground, and at which dot of the picture."""
    for line in open(said, errors="replace"):
        if f"STILL ASK {n} " in line:
            for one in line.split(f"STILL ASK {n} ")[1].strip().split("|"):
                x, y, _, what = one.split(" ", 3)
                if hit := re.match(r"corner (\S+),(\S+),(\S+)$", what):
                    yield tuple(float(v) for v in hit.groups()), float(x), float(y)


def find(seen, x, y, dots, picture, turns=range(0, 360, 15), reach=1.1):
    """What lies round the dot (x, y), of which `dots` are a stud, on `picture` (128 dots a side): where the corner itself lies on
    it, in tiles from its upper left corner, how many degrees it is turned against the clock, whether it is mirrored, how alike
    the two are (1 is the same), and how alike the next best place is."""
    n = len(picture)
    step = STUDS / n
    k = int(reach / step)
    b, a = np.mgrid[-k:k + 1, -k:k + 1]
    round_ = (a * a + b * b) * step * step <= reach * reach
    whole = np.fft.rfft2(picture, axes=(0, 1))
    whole2 = np.fft.rfft2(picture ** 2, axes=(0, 1))
    best = []
    for mirrored in (False, True):
        for turn in turns:
            t = np.radians(turn)
            # The step (a, b) on the picture lies there on the screen.
            u = a * np.cos(t) + b * np.sin(t)
            v = -a * np.sin(t) + b * np.cos(t)
            if mirrored:
                u = -u
            at_x, at_y = np.rint(x + u * step * dots).astype(int), np.rint(y + v * step * dots).astype(int)
            here = round_ & (at_x >= 0) & (at_y >= 0) & (at_x < seen.shape[1]) & (at_y < seen.shape[0])
            if here.sum() < round_.sum() * 0.6:
                return None
            got = seen[np.clip(at_y, 0, seen.shape[0] - 1), np.clip(at_x, 0, seen.shape[1] - 1)] * here[..., None]
            many = here.sum()
            got = (got - got.sum((0, 1)) / many) * here[..., None]
            field, mask = np.zeros((n, n, 3)), np.zeros((n, n, 1))
            np.add.at(field, (b % n, a % n), got)
            np.add.at(mask, (b % n, a % n), here[..., None].astype(float))
            f, m = np.fft.rfft2(field, axes=(0, 1)).conj(), np.fft.rfft2(mask, axes=(0, 1)).conj()
            both = np.fft.irfft2(whole * f, (n, n), axes=(0, 1)).sum(2)
            mean = np.fft.irfft2(whole * m, (n, n), axes=(0, 1)) / many
            spread = (np.fft.irfft2(whole2 * m, (n, n), axes=(0, 1)) - many * mean ** 2).sum(2)
            alike = both / np.sqrt(np.maximum(spread, 1e-6) * max((got ** 2).sum(), 1e-6))
            down, right = np.unravel_index(alike.argmax(), alike.shape)
            best.append((float(alike[down, right]), right / n, down / n, turn, mirrored))
    best.sort(reverse=True)
    first = best[0]
    apart = lambda one: abs((one[3] - first[3] + 180) % 360 - 180) > 20 or one[4] != first[4]
    return (*first, next((one[0] for one in best if apart(one)), 0.0))


def small(picture, n=128):
    return np.asarray(Image.fromarray(picture).resize((n, n), Image.BOX), float)


def read(picture, said, n, material=None):
    """All corners of a card: a line each."""
    seen = np.asarray(Image.open(picture).convert("RGB"), float)
    of = small(marks()) if material is None else small(np.asarray(Image.open(material).convert("RGB")))
    all_ = list(places(said, n))
    # A stud, in dots: from two corners of one row.
    dots = abs(all_[1][1] - all_[0][1]) / abs(all_[1][0][0] - all_[0][0][0])
    for where, x, y in all_:
        if got := find(seen, x, y, dots, of):
            yield where, got


if __name__ == "__main__":
    if len(sys.argv) not in (3, 4):
        sys.exit(__doc__)
    number = int(re.findall(r"\d+", sys.argv[1])[-1])
    print("x\ty\tz\tacross\tdown\tturned\tmirrored\talike\tnext best")
    for (x, y, z), (alike, across, down, turn, mirrored, other) in read(sys.argv[1], sys.argv[2], number, *sys.argv[3:]):
        print(f"{x:g}\t{y:g}\t{z:g}\t{across:.3f}\t{down:.3f}\t{turn}\t{int(mirrored)}\t{alike:.2f}\t{other:.2f}")
