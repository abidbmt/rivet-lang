"""The farm's music: one theme of eight bars in D minor, and what each moment of the fight has of it.
python3 farm.py out/        writes before, after, death, won, lost, and low, middle, high (one loop with ever more in it)"""

import sys

sys.path.insert(0, __file__.rsplit("/", 1)[0])
from play import *

np.random.seed(7)
BPM = 63
B = 60 / BPM
BAR = 4 * B
D2, F2, G2, A2, Bb2, C3, D3, E3, F3, G3, A3, Bb3, C4, D4, E4, F4, G4, A4, Bb4, C5, D5, E5, F5 = (
    38,
    41,
    43,
    45,
    46,
    48,
    50,
    52,
    53,
    55,
    57,
    58,
    60,
    62,
    64,
    65,
    67,
    69,
    70,
    72,
    74,
    76,
    77,
)
# (beat, key, beats)
THEME = [
    (0, D4, 2),
    (2, A4, 2),
    (4, G4, 1),
    (5, F4, 1),
    (6, D4, 2),
    (8, F4, 2),
    (10, C5, 2),
    (12, Bb4, 1),
    (13, A4, 1),
    (14, G4, 2),
    (16, Bb4, 2),
    (18, D5, 2),
    (20, C5, 1),
    (21, A4, 1),
    (22, F4, 2),
    (24, G4, 1.5),
    (25.5, F4, 0.5),
    (26, E4, 2),
    (28, D4, 4),
]
CHORDS = [
    (D2, D3, A3, F4),
    (Bb2 - 12, D3, F3, Bb3),
    (F2, C3, A3, F4),
    (C3 - 12, C3, G3, E4),
    (G2, D3, Bb3, D4),
    (F2, C3, A3, C4),
    (A2, E3, G3, C4),
    (D2, D3, A3, D4),
]


def strings(t, chords, start, soft=1.0, top=True, swell=(0.75, 1, 0.8), hold=1.0):
    """Four parts, bowed so that no note is struck: they begin before the bar and leave after it."""
    for i, c in enumerate(chords):
        at = start + i * BAR * hold
        d = BAR * hold + 0.35
        s = np.interp(i / max(len(chords) - 1, 1), (0, 0.6, 1), swell) * soft
        for part, key in enumerate(c if top else c[:3]):
            inst = ("CelloEnsSusVib", "CelloEnsSusVib", "ViolaEnsSusVib", "ViolaEnsSusVib")[part]
            inst = "CelloEnsSusVib" if key < 48 else inst
            key = max(key, 36)
            pan = (0.35, 0.2, -0.1, -0.35)[part]
            t.add(
                note(inst, key, 52, d, attack=0.55, release=1.1),
                at - 0.2 + np.random.uniform(-0.03, 0.03),
                s * (0.55, 0.42, 0.4, 0.36)[part],
                pan,
            )


def piano(t, tune, start, vel=48, up=0, gain=1.0, slow=1.0, low=None):
    for b, k, d in tune:
        v = vel + (6 if b % 4 == 0 else 0) + np.random.uniform(-4, 4)
        t.add(
            note("UprightPiano", k + up, int(v), d * B * slow + 1.2, release=1.6, tune=False),
            start + b * B * slow + np.random.uniform(0, 0.025),
            gain,
            -0.08,
        )
    for b, k in low or []:
        t.add(
            note("UprightPiano", k, int(vel - 6), 3.6 * B * slow, release=2.0, tune=False),
            start + b * B * slow + 0.012,
            gain * 0.7,
            -0.15,
        )


def sings(t, inst, tune, start, gain=1.0, up=0, vel=60, pan=0.15, slow=1.0):
    for b, k, d in tune:
        t.add(note(inst, k + up, vel, d * B * slow + 0.12, attack=0.16, release=0.5), start + b * B * slow - 0.05, gain, pan)


def level(x, loud):
    import pyloudnorm as pl

    x = x * 10 ** ((loud - pl.Meter(R).integrated_loudness(x.astype("float64"))) / 20)
    p = np.abs(x).max()
    return x * min(1, 0.89 / p)


def ends(x, fade=2.0):
    n = int(fade * R)
    x = x.copy()
    x[-n:] *= (np.cos(np.linspace(0, np.pi / 2, n)) ** 2)[:, None]
    return x


OPEN = [(0, D3), (4, Bb2), (8, F3), (12, C3), (16, G3), (20, F3), (24, A2), (28, D3)]


def before():
    t = Track(18 * BAR + 6)
    strings(t, [(D2, D3, A3)] * 2, 0.4, 0.5, swell=(0.4, 0.8, 0.8))
    piano(t, THEME, 0.4 + 2 * BAR, 46, low=OPEN)
    strings(t, CHORDS, 0.4 + 2 * BAR, 0.62, top=False)
    sings(t, "ClarinetSus", THEME, 0.4 + 10 * BAR, 0.42, 0, 55, 0.25)
    sings(t, "CelloEnsSusVib", THEME, 0.4 + 10 * BAR, 0.5, -12, 60, 0.3)
    strings(t, CHORDS, 0.4 + 10 * BAR, 0.85, swell=(0.7, 1, 0.55))
    piano(t, [(b, k + 12, 4) for b, k in OPEN[:7]] + [(28, A4, 4)], 0.4 + 10 * BAR, 34, gain=0.55)
    return ends(wet(t.x, 0.8), 3)


def after():
    t = Track(5 * BAR + 5)
    q = [(b - 16, k, d) for b, k, d in THEME if b >= 16]
    strings(t, CHORDS[4:], 0.4, 0.8, top=False, swell=(0.5, 1, 0.6))
    sings(t, "SViolinVib", q, 0.4, 0.4, 0, 50, -0.15)
    return ends(wet(t.x, 0.95, high=6500), 3)


def death():
    t = Track(3 * BAR + 3)
    q = [(b, k - 12, d) for b, k, d in THEME[:5]]
    strings(t, [(D2, D3, A2), (Bb2 - 12 + 12, D3, F3)], 0.3, 0.9, top=False, swell=(0.9, 1, 0.7))
    piano(t, q, 0.3, 52, low=[(0, D2), (4, Bb2 - 12)])
    return ends(wet(t.x, 0.95, high=5500), 3.5)


# The other side has it: the second half, slow, on the piano alone. Yours: the first half over major chords, with horns.
def lost():
    t = Track(5 * BAR * 1.12 + 4)
    q = [(b - 16, k, d) for b, k, d in THEME if b >= 16]
    piano(t, q, 0.3, 44, slow=1.12, low=[(0, G2), (4, F2), (8, A2), (12, D2)])
    strings(t, [CHORDS[4], CHORDS[5], CHORDS[6], CHORDS[7]], 0.3, 0.45, top=False, swell=(0.3, 0.8, 0.8), hold=1.12)
    return ends(wet(t.x, 0.9, high=7000), 3)


def won():
    t = Track(6 * BAR + 4)
    q = THEME[:10] + [(16, C5, 1), (17, D5, 1), (18, C5, 2), (20, A4, 1), (21, G4, 1), (22, F4, 6)]
    q = [n for n in q if n[0] < 16] + [n for n in q if n[0] >= 16]
    c = [CHORDS[0], CHORDS[1], CHORDS[2], CHORDS[3], (Bb2 - 12, F3, Bb3, D4), (F2, C3, A3, F4)]
    strings(t, c, 0.3, 1.1, swell=(0.8, 1.1, 1))
    sings(t, "FHornSus", q, 0.3, 0.62, -12, 90, -0.3)
    sings(t, "ViolinEnsSusVib", q, 0.3, 0.5, 0, 90, -0.35)
    sings(t, "CelloEnsSusVib", q, 0.3, 0.42, -12, 80, 0.3)
    for b, k in ((0, 50), (8, 48 + 5), (12, 48), (16, 46), (20, 53)):
        t.add(note("Timpani", max(42, min(54, k)), 80, 2.5, release=1.5, tune=False), 0.3 + b * B, 0.5, 0.1)
    return ends(wet(t.x, 0.85), 3)


# A loop of four bars whose end runs into its beginning: it is played twice round and the second time is kept. Nothing in it is
# struck: a beat could be taken for a step.
LOOP = 4


def loop(play):
    t = Track(3 * LOOP * BAR + 6)
    for k in range(3):
        play(t, 0.5 + k * LOOP * BAR)
    x = wet(t.x, 0.9, high=7000)
    i = int(round((0.5 + LOOP * BAR) * R))
    n = int(round(LOOP * BAR * R))
    return x[i : i + n]


def low(t, at):
    strings(t, [(D2, D3, A2), (D2, D3, A2), (Bb2, D3, F3), (A2, E3, A2)], at, 0.9, top=False, swell=(1, 1, 1))


def middle(t, at):
    for i, c in enumerate([(D3, A3), (D3, Bb3), (D3, G3), (E3, A3)]):
        for p, k in enumerate(c):
            t.add(note("CelloEnsTrem", k, 60, BAR + 0.3, attack=0.8, release=1.0), at + i * BAR - 0.2, 0.5, 0.3 - 0.5 * p)


def high(t, at):
    for i, (k, d) in enumerate([(D5, 1), (E5, 1), (F5, 1), (E5, 1)]):
        t.add(note("ViolinEnsSusVib", k, 60, BAR + 0.3, attack=1.4, release=1.2), at + i * BAR - 0.3, 0.42, -0.3)
        t.add(note("ViolaEnsSusVib", (A4, Bb4, A4, A4)[i], 60, BAR + 0.3, attack=1.4, release=1.2), at + i * BAR - 0.3, 0.36, 0.1)


def whole(x, bars):
    """So many bars long, and silent at its end."""
    n = int(round(bars * BAR * R))
    x = np.vstack([x, np.zeros((max(n - len(x), 0), 2), "float32")])[:n]
    return ends(x, 1.5)


if __name__ == "__main__":
    out = sys.argv[1]
    os.makedirs(out, exist_ok=True)

    def put(name, x):
        sf.write(f"{out}/{name}.wav", x, R)
        os.system(f"ffmpeg -v error -y -i {out}/{name}.wav -c:a libvorbis -q:a 5 {out}/{name}.ogg")
        print(name, round(len(x) / R, 3), "s")

    for name, loud, bars in (("before", -20, 19), ("after", -22, 5), ("death", -20, 3), ("won", -17, 7), ("lost", -20, 6)):
        put(name, whole(level(globals()[name](), loud), bars))
    # Silence first, since Roblox leaves out the first 24 to 50 ms of every sound, and a little of the beginning after the end, so that going round never meets the end of the file.
    x = 0
    for f, loud in ((low, -21), (middle, -24), (high, -24)):
        x = x + level(loop(f), loud)
        put(f.__name__, np.vstack([np.zeros((int(0.15 * R), 2), "float32"), x, x[: R // 4]]))
