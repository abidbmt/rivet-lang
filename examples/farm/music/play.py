"""A small sampler: plays notes with the recordings of VSCO 2 Community Edition (CC0), and puts them in a hall."""

import json, os, numpy as np, soundfile as sf
from scipy.signal import resample_poly, fftconvolve, butter, sosfilt, sosfiltfilt

R = 44100
V = os.environ["VSCO"] + "/"  # the folder get.py filled
IDX = json.load(open(V + "idx.json"))
_wav, _tune = {}, {}


def wav(path):
    if path not in _wav:
        x, r = sf.read(V + path, dtype="float32", always_2d=True)
        if x.shape[1] == 1:
            x = np.repeat(x, 2, 1)
        if r != R:
            from math import gcd

            g = gcd(R, r)
            x = resample_poly(x, R // g, r // g, axis=0).astype("float32")
        # Its silence before the note goes, so that a note begins when it is written.
        e = np.abs(x).max(1)
        on = np.argmax(e > e.max() * 0.02)
        _wav[path] = x[max(on - int(0.004 * R), 0) :]
    return _wav[path]


def cents_off(path, key):
    """How far a recording is from its key, from the harmonics of its first two seconds."""
    if path not in _tune:
        x = wav(path).mean(1)[int(0.25 * R) : int(2.25 * R)]
        if len(x) < R // 2:
            _tune[path] = 0
            return 0
        n = 1 << 18
        s = np.abs(np.fft.rfft(x * np.hanning(len(x)), n))
        f0 = 440 * 2 ** ((key - 69) / 12)
        c = np.arange(-60, 61, 2)
        best = []
        for d in c:
            f = f0 * 2 ** (d / 1200) * np.arange(1, 7)
            best.append(np.log(s[np.minimum((f * n / R).round().astype(int), len(s) - 1)] + 1e-9).sum())
        _tune[path] = float(c[int(np.argmax(best))])
    return _tune[path]


def note(inst, key, vel, dur, attack=0.0, release=0.5, tune=True):
    regs = [d for d in IDX[inst] if int(d["lokey"]) <= key <= int(d["hikey"])]
    if not regs:
        raise SystemExit(f"{inst} has no {key}")
    reg = [d for d in regs if int(d.get("lovel", 0)) <= vel <= int(d.get("hivel", 127))] or regs
    d = reg[np.random.randint(len(reg))]
    root = int(d["pitch_keycenter"])
    x = wav(d["path"])
    off = cents_off(d["path"], root) if tune else 0
    step = 2 ** ((key - root - off / 100) / 12)
    n = int(min((dur + release) * R, (len(x) - 2) / step))
    at = np.arange(n) * step
    i = at.astype(int)
    f = (at - i)[:, None].astype("float32")
    y = x[i] * (1 - f) + x[i + 1] * f
    env = np.ones(n, "float32")
    a = int(attack * R)
    if a:
        env[:a] *= np.sin(np.linspace(0, np.pi / 2, a))[:n] ** 2
    q = int(dur * R)
    if n > q:
        env[q:] *= np.cos(np.linspace(0, np.pi / 2, n - q)) ** 2
    # What was recorded quietly is brought up by the pack's own numbers, and the hand is what `vel` says.
    y = y * env[:, None]
    rms = np.sqrt((y[: int(1.0 * R)] ** 2).mean()) + 1e-6
    return y * (0.1 / rms) * (vel / 100) ** 1.4


class Track:
    def __init__(self, seconds):
        self.x = np.zeros((int(seconds * R), 2), "float32")

    def add(self, y, at, gain=1.0, pan=0.0):
        i = int(at * R)
        y = y[: max(len(self.x) - i, 0)]
        l, r = np.cos((pan + 1) * np.pi / 4) * 1.414, np.sin((pan + 1) * np.pi / 4) * 1.414
        self.x[i : i + len(y)] += y * np.array([l, r], "float32") * gain


def hall(seconds=2.6, low=5200, seed=3):
    g = np.random.default_rng(seed)
    n = int(seconds * 1.3 * R)
    t = np.arange(n) / R
    out = []
    for ch in range(2):
        w = g.standard_normal(n)
        y = np.zeros(n)
        for lo, hi, k in ((90, 500, 1.15), (500, 2000, 1.0), (2000, low, 0.6)):
            y += sosfilt(butter(2, (lo, hi), "band", fs=R, output="sos"), w) * 10 ** (-3 * t / (seconds * k))
        y *= np.minimum(t / 0.03, 1)
        for _ in range(9):
            y[int(g.uniform(0.012, 0.07) * R)] += g.uniform(-1, 1) * 12 * y.std()
        out.append(y)
    h = np.stack(out, 1)
    return (h / np.sqrt((h**2).sum(0))).astype("float32")


HALL = hall()


def wet(x, share, high=9000, low=45):
    pre = np.zeros((int(0.022 * R), 2), "float32")
    y = np.stack([fftconvolve(np.vstack([pre, x])[:, c], HALL[:, c]) for c in range(2)], 1)[: len(x)]
    z = x * (1 - share * 0.35) + y * share * 1.1
    return sosfilt(
        butter(2, high, "low", fs=R, output="sos"), sosfilt(butter(2, low, "high", fs=R, output="sos"), z, axis=0), axis=0
    ).astype("float32")
