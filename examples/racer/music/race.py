"""The race's music: "Elevate" by Fupi (CC0), whose six tracks are put together anew as one loop of 64 bars, four times: each file has one part more.
python3 race.py <folder of elevate.zip> <out>"""

import sys, os, numpy as np, soundfile as sf, pyloudnorm as pl
from scipy.ndimage import maximum_filter1d, uniform_filter1d

src, out = sys.argv[1:]
os.makedirs(out, exist_ok=True)
R = 44100
BEAT = 60 / 174
TAIL = int(0.35 * R)
T = {n: sf.read(f"{src}/tracks/{n}.ogg", dtype="float32")[0] for n in ("chords", "bass", "drums", "melody", "bell", "sfx")}
first = np.argmax(np.abs(T["drums"]).max(1) > 0.05) / R
print("the first drum at beat", first / BEAT)
at = lambda beat: int(round(beat * BEAT * R))
LONG = at(64)


def cut(name, beat):
    x = T[name][at(beat) : at(beat) + LONG + TAIL].copy()
    x[:200] *= np.linspace(0, 1, 200)[:, None]
    x[LONG:] *= (np.cos(np.linspace(0, np.pi / 2, len(x) - LONG)) ** 2)[:, None]
    return x


# Every section has the same four chords, so the drums of one fit the tune of another.
ROWS = dict(
    pads=[("chords", 152), ("chords", 84), ("chords", 216), ("chords", 360)],
    bass=[("bass", 152), ("bass", 152), ("bass", 152), ("bass", 360)],
    drums=[("drums", 152), ("drums", 152), ("drums", 216), ("drums", 360)],
    lead=[("melody", 152), ("melody", 84), ("bell", 216), ("melody", 360)],
)


def limit(x, most=0.8):
    p = np.abs(x).max(1)
    g = np.minimum(1, most / np.maximum(maximum_filter1d(p, 441), 1e-6))
    return x * uniform_filter1d(g, 441)[:, None]


N = at(256)


# Silence first: Roblox leaves out the first 24 to 50 ms of every sound.
def put(name, x):
    x = np.vstack([np.zeros((int(0.15 * R), 2), "float32"), x])
    sf.write(f"{out}/{name}.wav", x, R)
    os.system(f"ffmpeg -v error -y -i {out}/{name}.wav -c:a libvorbis -q:a 5 {out}/{name}.ogg")
    print(
        name,
        round(len(x) / R, 3),
        "s",
        round(pl.Meter(R).integrated_loudness(x), 1),
        "LUFS",
        "peak",
        round(float(np.abs(x).max()), 2),
    )


mix = 0
for name, gain in dict(pads=0.75, bass=0.6, drums=0.33, lead=0.55).items():
    x = np.zeros((N + TAIL, 2), "float32")
    for i, (track, beat) in enumerate(ROWS[name]):
        y = cut(track, beat) * (1.6 if track == "bell" else 1)
        x[at(64 * i) : at(64 * i) + len(y)] += y
    # The track itself is silent in the last bar of its first and last part. As long as the car is slow only the pads play, so they go on.
    if name == "pads":
        for i in (0, 3):
            k = at(64 * i + 60)
            y = cut("chords", 84 + 60)[: at(4)] * 1.6
            y[-600:] *= np.linspace(1, 0, 600)[:, None]
            x[k : k + len(y)] = y
    x[:TAIL] += x[N : N + TAIL]
    mix = mix + limit(x[:N] * gain)
    x = limit(mix, 0.85)
    put(name, np.vstack([x, x[: R // 4]]))
e, _ = sf.read(f"{src}/elevate.flac", dtype="float32")
y = e[at(424) : at(424 + 40)].copy() * 0.5
y[:200] *= np.linspace(0, 1, 200)[:, None]
y[-R:] *= np.linspace(1, 0, R)[:, None] ** 2
put("finish", y)
