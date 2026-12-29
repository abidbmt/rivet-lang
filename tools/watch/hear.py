"""What `seen.luau` wrote down of the sounds, mixed under the film: each as loud and as fast as the game played it, from
the side it came from. Left out: how a wall dulls, how a room rings and what a head does to two ears."""
import glob, json, os, re, subprocess, tomllib

import numpy as np

RATE = 44100
BLOCK = 256


def files_of(folders):
    """Where the file behind each uploaded id lies: by Rivet's assets.lock beside it, or a trial's assets.lock.json."""
    out = {}
    for folder in folders:
        lock = os.path.join(folder, "assets.lock")
        if os.path.exists(lock):
            for one in tomllib.load(open(lock, "rb")).get("asset", []):
                out[str(one["id"])] = os.path.join(folder, one["file"])
        for lock in glob.glob(os.path.join(folder, "assets.lock.json")):
            for name, one in json.load(open(lock)).items():
                out[str(one["id"])] = os.path.join(folder, name)
    return out


def recording(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32)


class Played:
    def __init__(self, asset, first, last, speed, loud, loops, at, place, into, back):
        self.asset, self.first, self.last, self.loops, self.at, self.end = asset, first, last, loops, at, None
        self.into, self.back = into, back  # where in it that one began, and where it goes round to
        self.marks = [(at, loud, speed, place)]


def read(record):
    """The sounds, where the ears were and when, and how long the film is."""
    going, sounds, ears, now = {}, [], [], 0.0
    place_of = lambda text: None if text == "-" else tuple(map(float, text.split()))
    for line in open(record, errors="replace"):
        if line[1:2] != "\t" or line[0] not in "TSVXE":
            continue
        kind, *rest = line.rstrip("\n").split("\t")
        if kind == "T":
            now = float(rest[0])
        elif kind == "E":
            ears.append((now, np.array(list(map(float, rest[0].split())))))
        elif kind == "S":
            if rest[0] in going:
                going[rest[0]].end = min(going[rest[0]].end or 1e9, float(rest[7]))
            one = Played(rest[1], *map(float, rest[2:6]), rest[6] == "1", float(rest[7]), place_of(rest[8]), *map(float, rest[9:11]))
            going[rest[0]] = one
            sounds.append(one)
        elif kind == "X" and rest[0] in going:
            going.pop(rest[0]).end = float(rest[1])
        elif kind == "V" and rest[0] in going:
            going[rest[0]].marks.append((now, float(rest[1]), float(rest[2]), place_of(rest[3])))
    return sounds, ears, now


def side_of(place, ears, t):
    """From -1, all left, to 1."""
    if place is None or not ears:
        return 0.0
    i = max(0, np.searchsorted([e[0] for e in ears], t, "right") - 1)
    ear = ears[i][1]
    way = np.array(place) - ear[:3]
    far = np.linalg.norm(way)
    return 0.0 if far < 0.01 else float(way @ ear[3:6] / far)


def mix(record, folders, out):
    """Writes `out`, and says what it found: seconds of silence, and what has no file here."""
    sounds, ears, long = read(record)
    where, loaded, missing = files_of(folders), {}, {}
    whole = np.zeros((int(long * RATE) + RATE, 2), np.float32)
    for one in sounds:
        asset = re.sub(r"\D", "", one.asset)
        if asset not in where:
            missing[one.asset] = missing.get(one.asset, 0) + 1
            continue
        if asset not in loaded:
            loaded[asset] = recording(where[asset])
        cut = loaded[asset][int(one.first * RATE):int(one.last * RATE)]
        if len(cut) < 2:
            continue
        start = max(one.at, 0)
        lasts = long - start if one.loops else (len(cut) / RATE - one.into) / max(one.marks[0][2], 0.05)
        end = min(start + lasts, long, one.end if one.end is not None else long)
        count = int((end - start) * RATE)
        if count <= 0 or max(mark[1] for mark in one.marks) < 0.001:
            continue
        t = start + np.arange(count) / RATE
        marks = [mark for mark in one.marks if mark[0] <= end]
        at = [mark[0] for mark in marks]
        loud = np.interp(t, at, [mark[1] for mark in marks])
        place = one.into * RATE + np.cumsum(np.interp(t, at, [mark[2] for mark in marks]))
        if one.loops:
            back = min(one.back * RATE, len(cut) - 2)
            place = np.where(place < len(cut) - 1, place, back + (place - back) % (len(cut) - 1 - back))
        else:
            place = np.minimum(place, len(cut) - 1)
        sound = np.interp(place, np.arange(len(cut)), cut) * loud
        # A cut end clicks.
        fade = min(count, 400)
        sound[-fade:] *= np.linspace(1, 0, fade)
        turn = (np.interp(t, at, [side_of(mark[3], ears, mark[0]) for mark in marks]) * 0.8 + 1) * np.pi / 4
        i = int(start * RATE)
        whole[i:i + count, 0] += sound * np.cos(turn) * 1.414
        whole[i:i + count, 1] += sound * np.sin(turn) * 1.414
    whole = whole[:int(long * RATE)]
    # Roblox's limiter, more or less: never louder than 1 decibel below the most, and back within a tenth of a second.
    blocks = np.abs(whole).max(axis=1)
    blocks = np.pad(blocks, (0, -len(blocks) % BLOCK)).reshape(-1, BLOCK).max(axis=1)
    held, gain = 1.0, np.ones(len(blocks))
    for i, most in enumerate(blocks):
        held = min(0.89 / max(most, 1e-9), held + (1 - held) * 0.06, 1.0)
        gain[i] = held
    whole *= np.interp(np.arange(len(whole)), np.arange(len(gain)) * BLOCK, gain)[:, None]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-c:a", "aac", "-b:a", "160k", out],
                   input=whole.astype(np.float32).tobytes(), check=True)
    tenth = RATE // 10
    level = np.sqrt((whole[:len(whole) // tenth * tenth].reshape(-1, tenth * 2) ** 2).mean(axis=1))
    return dict(sounds=len(sounds), level=[float(v) for v in level], limited=float((gain < 0.7).mean()), missing=missing)
