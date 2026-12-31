"""Where each piece of Roblox's own concrete and slate begins, read off Roblox's pictures: `look/begins/<game>-<studio or app>.tsv`.

python3 tools/watch/begins.py <game> <record.seen> <views> <folder of Roblox's 1.png, 2.png ...> <out.tsv>

Roblox throws two numbers for each piece anew at each start, so whoever takes new pictures reads them anew. Our drawer lays the same pieces
out with two numbers of 0 and paints where on the material each dot lies, instead of its color. What the real picture is brighter or
darker there than ours without any grain is the grain. Small windows of it vote for where in the material's tile the piece begins, and
then each of the 100 x 100 tiles is tried, since the bands come again only after 100. A piece counts as read when nothing else
comes near: 1.3 times as much alike as the next. The depot's floor came out at 0.75 against 0.44, and the racer's track at 0.87 against 0.52.
"""
import ctypes, os, shutil, subprocess, sys, tempfile
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as soft

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [HERE, os.path.dirname(HERE)]
import look, watch

GREY = np.array([0.3, 0.59, 0.11])
BINS = 32  # so many to a tile of 8 studs
WIDE = 0.6  # tiles: what changes more slowly than this is light and no grain
S3, S7 = np.sin(3 * np.arange(9)), np.sin(7 * np.arange(9))
SIZE = (2560, 1440)


def grey(path):
    return np.asarray(Image.open(path).convert("RGB"), float) @ GREY


def tiles():
    """The grain of both pictures, 128 dots to a tile."""
    both = {}
    for name in ("Concrete", "Slate"):
        t = grey(os.path.join(look.THEIRS, f"materials/{name.lower()}-color.png"))
        k = len(t) // 128
        t = soft(t.reshape(128, k, 128, k).mean((1, 3)), 128 / BINS / 2, mode="wrap")
        t = t / t.mean() - 1
        both[name] = (t - soft(t, WIDE * 128, mode="wrap")).astype(np.float32)
    return both


def pieces(record):
    """The middle of each part of plain concrete or slate, and which of the two."""
    found = {}
    with open(record, errors="replace") as lines:
        for line in lines:
            f = line.rstrip("\n").split("\t")
            if f[0] == "+" and f[8] in ("Concrete", "Slate") and not f[11]:
                found[tuple(f[2].split()[:3])] = f[8]
    return found


def painted(folder, files, record, views, what):
    """Our drawing with a number of 16 bits in place of the color: `what` of the material's place, or of the part's."""
    shaders = os.path.join(folder, "shaders-" + what[0])
    shutil.copytree(os.path.join(HERE, "../look/src"), shaders)

    def put(name, old, new):
        path = os.path.join(shaders, name)
        with open(path) as f:
            text = f.read()
        if text.count(old) != 1:
            sys.exit(f"{name} has changed: `{old.strip()}` isn't there once")
        with open(path, "w") as f:
            f.write(text.replace(old, new))
    put("scene.wgsl", "    var g: Grain;\n    if (kind == 9)", f"""    if (kind == 9) {{
      let e = floor({what[1]} * 65536.0);
      let side = select(select(2.0, 1.0, a.y >= a.z), 0.0, a.x >= a.y && a.x >= a.z);
      return vec4f(floor(e / 256.0) / 255.0, (e % 256.0) / 255.0, (100.0 + 40.0 * side) / 255.0, 1.0);
    }}
    var g: Grain;
    if (kind == 9)""")
    put("scene.wgsl", "  return vec4f(kept(through_air(c, far, -v)), there);", "  return vec4f(0.0, 0.0, 0.0, there);")
    put("last.wgsl", "  var c = at(p.xy);", "  if (G.size.z > -1.0) { return vec4f(textureLoad(made, clamp(vec2i(p.xy), vec2i(0), vec2i(G.size.xy) - 1), 0).rgb, 1.0); }\n  var c = at(p.xy);")
    return draw(os.path.join(folder, what[0]), files, record, views, LOOK_SHADERS=shaders, LOOK_MEASURED=os.path.join(folder, "zero.tsv"))


def draw(out, files, record, views, **more):
    os.makedirs(out)
    env = {k: v for k, v in os.environ.items() if k != "LOOK_MEASURED"}
    subprocess.run([look.program(), files, record, out, *map(str, SIZE), views], env={**env, "LOOK_EXACT": "1", **more}, stdout=subprocess.DEVNULL, check=True)
    return out


def dots(folder, files, record, views, real):
    """Each piece's sides in each view: where on the material a dot lies, and how much brighter it is than without grain."""
    parts = pieces(record)
    with open(os.path.join(folder, "zero.tsv"), "w") as f:
        f.writelines(f"{' '.join(at)}\t0.0 0.0\n" for at in parts)
    plain = draw(os.path.join(folder, "plain"), files, record, views)
    whats = [("across", "(uv.x + 256.0) / 512.0"), ("down", "(uv.y + 256.0) / 512.0"), ("x", "(q.p.x + 4096.0) / 8192.0"), ("z", "(q.p.z + 4096.0) / 8192.0")]
    out = [painted(folder, files, record, views, what) for what in whats]
    known, found = list(parts), {}
    places = np.array(known, float).reshape(-1, 3)
    for view in (line.split()[0] for line in open(views) if line.strip()):
        four = [np.asarray(Image.open(os.path.join(path, f"{view}.png")).convert("RGB"), np.int32) for path in out]
        number = [f[..., 0] * 256 + f[..., 1] for f in four]
        u, v = (n / 128 - 256 + 1 / 256 for n in number[:2])
        x, z = (n / 8 - 4096 + 1 / 16 for n in number[2:])
        side = (four[0][..., 2] - 100) // 40
        theirs, ours = grey(os.path.join(real, f"{view}.png")), grey(os.path.join(plain, f"{view}.png"))
        # Where a dot covers more than an eighth of a tile there is no grain left to see.
        step = np.max([abs(np.gradient(n, axis=axis)) for n in (u, v) for axis in (0, 1)], axis=0)
        good = (four[0][..., 2] > 90) & (step < 0.12) & (ours > 12) & (ours < 248)
        good[:75, :200] = False  # the app's own buttons
        j, i = np.nonzero(good)
        each = (number[2][j, i].astype(np.int64) * 65536 + number[3][j, i]) * 4 + side[j, i]
        kinds, which, many = np.unique(each, return_inverse=True, return_counts=True)
        order, starts = np.argsort(which, kind="stable"), np.concatenate([[0], np.cumsum(many)])
        for k in np.nonzero(many > 1500)[0]:
            a, b = (n[order[starts[k] : starts[k + 1]]] for n in (j, i))
            off = np.hypot(places[:, 0] - x[a[0], b[0]], places[:, 2] - z[a[0], b[0]])
            at = known[off.argmin()]
            if (off < off.min() + 0.2).sum() > 1:
                print(f"{' '.join(at)}: another piece stands at the same x and z")
            found.setdefault((parts[at], at), []).append((np.stack([u[a, b], v[a, b]], 1), theirs[a, b] / ours[a, b] - 1))
    return found


def cells(sides, tile):
    """The dots of all sides in bins and cells: `begins.c`. What is no grain, a mark or a shadow, doesn't count."""
    rows, count = [], 0
    for uv, grain in sides:
        k = np.floor(uv * BINS).astype(int)
        low = k.min(0) - 1
        k -= low
        wide, high = k.max(0) + 2
        if wide * high > 4e6:
            continue
        flat = k[:, 1] * wide + k[:, 0]
        n = np.bincount(flat, minlength=high * wide).reshape(high, wide)
        a = np.bincount(flat, grain, high * wide).reshape(high, wide) / np.maximum(n, 1)
        there = n > 0
        a = np.where(there, a - np.median(a[there]), 0)
        level = lambda: soft(a * there, WIDE * BINS) / np.maximum(soft(there * 1.0, WIDE * BINS), 1e-3)
        for strict in (3, 2, 1, 1):
            off = abs(a - level()) * there
            most = max(3.2 * tile.std(), 4 * np.median(off[there])) if there.any() else 0
            there &= soft((off > strict * most) * 1.0, 1.5) <= 0.08
        if there.sum() < 300:
            continue
        a -= level()
        j, i = np.nonzero(there)
        _, cell = np.unique((j // 4) * (wide // 4 + 1) + i // 4, return_inverse=True)
        rows.append(((i + 0.5 + low[0]) / BINS, (j + 0.5 + low[1]) / BINS, a[j, i], np.minimum(n[j, i], 4), cell + count))
        count += cell.max() + 1
    return [np.concatenate(one) for one in zip(*rows)] if rows else None


def fewer(all_, most):
    """The same with at most so many cells, taken from the fuller half."""
    *rest, cell = all_
    full = np.bincount(cell, rest[3])
    if len(full) <= 2 * most + 2:
        return all_
    keep = np.zeros(len(full), bool)
    keep[np.random.default_rng(1).choice(np.nonzero(full >= np.median(full))[0], most, False)] = True
    in_ = keep[cell]
    return [*(one[in_] for one in rest), (np.cumsum(keep) - 1)[cell[in_]]]


def votes(all_, tile, most=500):
    """For 64 x 64 places in a tile, how well they agree with the shifts that small windows show, whichever band each lies in."""
    u, v, g, w, _ = all_
    small = tile.reshape(32, 4, 32, 4).mean((1, 3))
    one, two = np.fft.fft2(small), np.fft.fft2(small**2)
    i, j = np.floor(u * 2).astype(int), np.floor(v * 2).astype(int)
    _, which = np.unique((j - j.min()) * (np.ptp(i) + 1) + i - i.min(), return_inverse=True)
    size = np.bincount(which, np.minimum(w, 2))
    order, starts = np.argsort(which, kind="stable"), np.concatenate([[0], np.cumsum(np.bincount(which))])
    y, x = np.mgrid[:64, :64] / 64
    said = np.zeros((64, 64))
    for k in np.argsort(-size)[:most]:
        if size[k] <= 40:
            break
        s = order[starts[k] : starts[k + 1]]
        at = (np.floor(v[s] * 32).astype(int) % 32) * 32 + np.floor(u[s] * 32).astype(int) % 32
        with_, there = (np.fft.fft2(np.bincount(at, n, 1024).reshape(32, 32)) for n in (w[s] * g[s], w[s]))
        alike = np.maximum(np.fft.ifft2(np.conj(with_) * one).real, 0) / np.sqrt(np.maximum(np.fft.ifft2(np.conj(there) * two).real, 1e-9) * (w[s] * g[s] ** 2).sum() + 1e-12)
        best = np.max([alike[np.floor((y + b + 8) * 32 + 0.25).astype(int) % 32, np.floor((x + a + 8) * 32 + 0.25).astype(int) % 32] for a, b in zip(S3, S7)], axis=0)
        said += np.maximum(best, 0.3) ** 4 * min(size[k], 200)
    return said


def read(lib, dice, sides, tile, tries=48):
    """A piece's two numbers, how much it is alike there, and how much at the best of all other places."""
    all_ = cells(sides, tile)
    if all_ is None:
        return None

    def ask(some, at, whole):
        u, v, g, w = (one.astype(np.float32) for one in some[:4])
        cell = some[4].astype(np.int32)
        n = np.bincount(cell)
        middle = [(np.bincount(cell, one) / n).astype(np.float32) for one in (u, v)]
        at, out = np.asarray(at, np.float32).reshape(-1, 2), np.zeros((np.size(at) // 2, 4), np.float32)
        pointer = lambda one: one.ctypes.data_as(ctypes.c_void_p)
        lib.begins(ctypes.byref(Piece(pointer(tile), pointer(dice), len(u), len(n), *map(pointer, (u, v, g, w, cell, *middle)))), len(at), pointer(at), whole, pointer(out))
        return np.sqrt(out[:, [0, 3]] / (w * g * g).sum()), out[:, 1:3]
    top = np.argsort(-votes(all_, tile).ravel())[:tries]
    first = np.stack([top % 64, top // 64], 1) / 64
    alike, tiles_ = ask(fewer(all_, 900), first, 1)
    k, at = alike[:, 0].argmax(), first + tiles_
    other = max([alike[k, 1], *(alike[i, 0] for i in range(len(at)) if abs(at[i] - at[k]).max() > 0.2)])
    best, some = at[k], fewer(all_, 3000)
    for step in (64, 128, 256, 512):
        near = best + np.stack(np.meshgrid(*[np.arange(-3, 4) / step] * 2), -1).reshape(-1, 2)
        best = near[ask(some, near, 0)[0][:, 0].argmax()]
    return best % 100, alike[k, 0], other


class Piece(ctypes.Structure):
    _fields_ = [(n, t) for n, t in (("tile", ctypes.c_void_p), ("dice", ctypes.c_void_p), ("bins", ctypes.c_int), ("cells", ctypes.c_int))] + [(n, ctypes.c_void_p) for n in ("u", "v", "g", "w", "cell", "cu", "cv")]


def main(game, record, views, real, out):
    dice = (np.asarray(Image.open(os.path.join(look.THEIRS, "noise.png")).convert("L"), np.float32) / 255).copy()
    both = tiles()
    with tempfile.TemporaryDirectory() as folder:
        subprocess.run(["cc", "-O3", "-march=native", "-ffast-math", "-fopenmp", "-shared", "-fPIC", os.path.join(HERE, "begins.c"), "-o", os.path.join(folder, "begins.so"), "-lm"], check=True)
        lib = ctypes.CDLL(os.path.join(folder, "begins.so"))
        os.environ["LOOK_MEASURED"] = os.path.join(folder, "zero.tsv")
        files = os.path.join(folder, "files")
        with open(files, "w") as f:
            f.write(look.files(watch.homes(game), watch.models(game)))
        found, rows = dots(folder, files, record, views, real), []
        for (material, at), sides in sorted(found.items(), key=lambda one: -sum(len(g) for _, g in one[1])):
            if one := read(lib, dice, sides, both[material]):
                (across, down), alike, other = one
                sure = alike > 1.3 * other
                print(f"{material} {' '.join(at)}: {sum(len(g) for _, g in sides)} dots, {across:.3f} {down:.3f}, {alike:.2f} alike and elsewhere {other:.2f}{'' if sure else ', not sure'}", flush=True)
                if sure:
                    rows.append(f"{' '.join(f'{float(n):g}' for n in at)}\t{across:.3f} {down:.3f}\n")
    with open(out, "w") as f:
        f.writelines(rows)
    print(f"{len(rows)} pieces read: {out}")


if __name__ == "__main__":
    main(*sys.argv[1:])
