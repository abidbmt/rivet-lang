"""What `seen.luau` wrote down of the sounds, mixed under the film: each as loud and as fast as the game played it, from
the side it came from. Left out: how a wall dulls, how a room rings and what a head does to two ears."""
import functools, glob, json, os, re, subprocess, tomllib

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
        # Some trials keep a later cut of their sounds one folder further in: the farm's shots lie in `short`.
        for lock in glob.glob(os.path.join(folder, "assets.lock.json")) + glob.glob(os.path.join(folder, "*/assets.lock.json")):
            for name, one in json.load(open(lock)).items():
                out[str(one["id"])] = os.path.join(os.path.dirname(lock), name)
    return out


@functools.lru_cache(4)
def recording(path):
    """Both ears of it. Ask ffmpeg for one and plain numbers, and it adds both up half as loud again: 3 decibels too much."""
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "2", "-ar", str(RATE), "-f", "f32le", "-"],
                         capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).reshape(-1, 2)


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
            marks = going[rest[0]].marks
            # It is written only when something changed, so until a tenth of a second ago all was as before. Without this a
            # bird that begins to sing after ten seconds of silence grew louder through all ten.
            if now - marks[-1][0] > 0.1:
                marks.append((now - 0.1, *marks[-1][1:]))
            marks.append((now, float(rest[1]), float(rest[2]), place_of(rest[3])))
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


def mixed(record, folders):
    """What both ears hear of a record, and what it found: how many sounds, how loud each tenth of a second is, how much of it
    the limiter held down, and what has no file here."""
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
        # A cut end clicks.
        fade = min(count, 400)
        loud[-fade:] *= np.linspace(1, 0, fade)
        both = np.stack([np.interp(place, np.arange(len(cut)), cut[:, ear]) * loud for ear in (0, 1)])
        # From a place comes one sound, which is taken to be the middle of both ears. In one's own head each ear has its own.
        placed = np.interp(t, at, [mark[3] is not None for mark in marks])
        turn = (np.interp(t, at, [side_of(mark[3], ears, mark[0]) for mark in marks]) * 0.8 + 1) * np.pi / 4
        i = int(start * RATE)
        whole[i:i + count, 0] += both[0] * (1 - placed) + both.mean(axis=0) * placed * np.cos(turn) * 1.414
        whole[i:i + count, 1] += both[1] * (1 - placed) + both.mean(axis=0) * placed * np.sin(turn) * 1.414
    whole = whole[:int(long * RATE)]
    # Roblox's limiter, more or less: never louder than 1 decibel below the most, and back within a tenth of a second.
    blocks = np.abs(whole).max(axis=1)
    blocks = np.pad(blocks, (0, -len(blocks) % BLOCK)).reshape(-1, BLOCK).max(axis=1)
    held, gain = 1.0, np.ones(len(blocks))
    for i, most in enumerate(blocks):
        held = min(0.89 / max(most, 1e-9), held + (1 - held) * 0.06, 1.0)
        gain[i] = held
    whole *= np.interp(np.arange(len(whole)), np.arange(len(gain)) * BLOCK, gain)[:, None]
    tenth = RATE // 10
    level = np.sqrt((whole[:len(whole) // tenth * tenth].reshape(-1, tenth * 2) ** 2).mean(axis=1))
    return whole, dict(sounds=len(sounds), level=[float(v) for v in level], limited=float((gain < 0.7).mean()), missing=missing)


def mix(record, folders, out):
    """Writes it, and says what it found."""
    whole, found = mixed(record, folders)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "-", "-c:a", "aac", "-b:a", "160k", out],
                   input=whole.astype(np.float32).tobytes(), check=True)
    return found


WAYS = ["ahead", "ahead to the right", "right", "behind to the right", "behind", "behind to the left", "left", "ahead to the left"]


def takes_of(folders):
    """What each stretch of a file with many sounds is, by where it begins: a game names them, `CRACK_AT = [(1.2, 1.5)]`."""
    out = {}
    for folder in folders:
        for path in glob.glob(os.path.join(folder, "*.rivet")):
            for name, pairs in re.findall(r"^(?:pub )?(?:client )?let (\w+)_AT\b[^=]*=\s*\[(.*?)\]", open(path).read(), re.M | re.S):
                for begins in re.findall(r"\(\s*([\d.]+),", pairs):
                    out[round(float(begins), 2)] = name.lower().replace("_", " ")
    return out


def heard(record, folders, since, until, metre=1 / 0.28):
    """What began to sound between two seconds, the loudest first: `crack, left, 40 m, -18 dB, 3 times`. How loud
    it is counts from the loudest that a file can be, as the player hears it."""
    sounds, ears, _ = read(record)
    where, takes, each = files_of(folders), takes_of(folders), {}
    for one in sounds:
        if not since < one.at <= until:
            continue
        file = where.get(re.sub(r"\D", "", one.asset))
        # A game may begin a breath early, so that the first of it isn't lost: up to 0.06 s.
        ahead_of = [begins for begins in takes if -0.01 < begins - one.first < 0.06]
        name = (takes[min(ahead_of)] if ahead_of else None) or ("/".join(file.split("/")[-2:]) if file else one.asset)
        t, _, _, place = max(one.marks, key=lambda mark: mark[1])
        if file and (file, one.first) not in LOUD:
            tenth, whole = RATE // 10, recording(file).mean(axis=1)
            whole = whole[int(one.first * RATE):int(one.last * RATE)]
            whole = whole[:max(len(whole) // tenth, 1) * tenth]
            whole = np.pad(whole, (0, -len(whole) % tenth))
            LOUD[file, one.first] = float(np.sqrt((whole.reshape(-1, tenth) ** 2).mean(axis=1)).max()) if len(whole) else 0
        loud = max(mark[1] for mark in one.marks) * LOUD.get((file, one.first), 0.2)
        way = ""
        if place is not None and ears:
            ear = ears[max(0, np.searchsorted([e[0] for e in ears], t, "right") - 1)][1]
            off = np.array(place) - ear[:3]
            far, right = float(np.linalg.norm(off)), ear[3:6]
            ahead = np.cross(ear[6:9], right)
            if far > 1:
                way = f"{WAYS[int(np.round(np.arctan2(off @ right, off @ ahead) / (np.pi / 4))) % 8]}, {far / metre:.0f} m, "
        was = each.setdefault((name, way.split(",")[0]), [0, 0, ""])
        was[0] += 1
        if loud >= was[1]:
            was[1:] = loud, way
    out = []
    for (name, _), (times, loud, way) in sorted(each.items(), key=lambda one: -one[1][1]):
        if loud > 0.0005:
            out.append(f"{name}, {way}{20 * np.log10(loud):.0f} dB" + (f", {times} times" if times > 1 else ""))
    return out


LOUD = {}
