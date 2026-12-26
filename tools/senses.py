#!/usr/bin/env python3
"""What is unnatural in how a game moves and sounds, measured in the game itself, beside real people.

    python3 tools/senses.py examples/farm                everybody round a player who stands there, and the sound
    python3 tools/senses.py examples/farm --play moves   the player's own hands and eye, move by move
    python3 tools/senses.py examples/farm --play others  another player: aside, back, standing, crawling, turning round
    python3 tools/senses.py examples/crypt --play first  the same, played by tools/watch/crypt-first.rivet

The game runs on Rivet's stand-in server as `watch.py` plays it, and everything is written down in every frame. Then:

- `walk` and `run`: how far the steps of whoever is near lie outside of what real people do at that speed, in the length and
  number of steps, the angle between the legs, the knees, feet that slide, cross or both leave the ground. Real people get 0.3.
  They walk and run upright with empty hands: somebody who fights on foot steps otherwise, and gets more. Only who goes
  straight ahead, upright and at one speed is judged: a bad step to the side, crouched or lying it doesn't find.
- `gun`: how near the gun hand is to the head of somebody who stands.
- `bob`: how often the player's own eye goes up and down. A runner takes 2.5 to 3.6 steps a second.
- `cut`: how many sounds a minute are stopped while one still hears them.
- With `--play moves`, of each move: whether it goes at one even speed from end to end, whether the left hand stands
  still during a reload, and with how much force the gun is thrown about.

- With `--play others`, of each move another player does before your eyes: how far his body lies outside of what real people
  do in it (`sideways.py`). Without it only steps straight ahead are judged.

Each bound of the others lies between a build the owner called wrong and one they praised or passed, both beside it below. It says
nothing of the look: for that, see `strips.py`. What is wrong comes first, says NO, and fails; `--` wasn't judged.

It is meant for games in which people with bones walk: the farm, the crypt, and the evening once its people have some. A race
or a flight has only `cut`, and an eye that goes up and down with a car or a jet isn't `bob`.
"""
import argparse, os, re, subprocess, sys, time

import numpy as np

import sideways
import watch
from sideways import JOINTS
sys.path.append(watch.HERE)
from hear import files_of

STUD = 0.28  # metres
FRAME = 1 / 60

# What 94 of 100 real people do at each speed in metres a second, forward and upright. From 28 runners at 2.5, 3.5 and
# 4.5 m/s (Fukuchi and others 2017, doi 10.6084/m9.figshare.4543435), 100STYLE's walks (Mason and others 2022, CC BY 4.0)
# and 56 people of CMU's motion capture (mocap.cs.cmu.edu), measured as `steps_of` measures a game's.
SPEEDS = [2.0, 2.5, 3.0, 3.5, 4.0, 4.5]
PEOPLE = {
    # Metres a second a foot moves while it stands.
    "feet that slide": (0.12, [(0.0, 0.28), (0.0, 0.26), (0.0, 0.66), (0.0, 0.44), (0.0, 0.58), (0.0, 0.58)]),
    # In leg lengths, from the hip to the ankle.
    "long or short steps": (0.12, [(0.76, 1.12), (1.01, 1.34), (0.99, 1.70), (1.33, 1.74), (1.54, 2.14), (1.62, 2.14)]),
    "quick or slow steps": (0.15, [(2.49, 3.24), (2.50, 3.00), (2.55, 3.16), (2.59, 3.19), (2.73, 3.55), (2.73, 3.55)]),
    # The share of the time that no foot is down.
    "time in the air": (0.12, [(0.0, 0.13), (0.0, 0.25), (0.02, 0.49), (0.0, 0.28), (0.09, 0.41), (0.09, 0.36)]),
    # Degrees between the thighs, at their widest.
    "legs apart": (8, [(30, 73), (39, 58), (48, 79), (51, 71), (61, 84), (62, 85)]),
    # How far one foot goes over to the other's side, in metres; below nought they stay apart.
    "feet crossing or wide apart": (0.05, [(-0.14, -0.01), (-0.08, 0.05), (-0.08, 0.08), (-0.05, 0.08), (-0.03, 0.13), (-0.03, 0.14)]),
    "bent knees": (8, [(63, 94), (76, 108), (86, 126), (90, 124), (95, 126), (95, 126)]),
}

WALK = 3.0     # wrong: the farm of #730, 5.9 at a walk, and the crypt of #765, 5.4; passed: the first farm, 1.6, and that of #658, 1.5
GUN = 0.20     # metres: wrong in the first farm, 0.15; passed since, 0.31
BOB = 3.9      # a second: wrong in the evening of #558, 6.2; passed in the farm, 3.1
CUT = 40       # a minute: wrong in the farm of #730, 97; passed in the crypt, 0
EVEN = 0.5     # the share of a lean at one speed: wrong in the farm of #588, 0.8; passed in #707, 0.1
STILL = 0.4    # seconds the left hand stands still in a reload: wrong in #588, 0.63; passed in #707, 0.07
THROWN = 18.0  # newtons on a gun of 3.6 kg in a reload: wrong in #658, 24; passed in #707, 7

LONG, EVERY = 54, 12  # frames of a stretch that is judged, and how far the next begins after it
SIGHT = 50  # degrees from the middle of the picture to its side


def seen(eye, hips):
    """Whether somebody stands before the eye."""
    to = hips - eye[:3] * STUD
    return np.dot(to, np.cross(eye[6:9], eye[3:6])) > np.cos(np.radians(SIGHT)) * np.linalg.norm(to)


def read(record):
    """The eye in each frame, the move it belongs to, the joints of each body, the player's own hands, and the sounds."""
    frame, eyes, names, bodies, hands, sounds, wrong = 0, {}, {}, {}, {}, [], []
    playing = {}
    for line in open(record, errors="replace"):
        kind, *rest = line.rstrip("\n").split("\t")
        if kind == "T":
            frame = int(rest[0])
        elif kind == "E":
            eyes[frame] = (np.array(" ".join(rest[:3]).split(), float), rest[3])
        elif kind == "N":
            names[rest[0]] = rest[1].split(" ")
        elif kind == "J":
            has, at = names[rest[0]], np.array(rest[1].split(), float).reshape(-1, 3) * STUD
            if "LFoot" in has and "Head" in has:
                before = seen(eyes[frame][0], at[has.index("Hips")])
                bodies.setdefault(rest[0], []).append((frame, at[[has.index(j) if j in has else 0 for j in JOINTS]], before))
            elif "gun" in has and "L_wrist" in has:
                hands[frame] = (at[has.index("gun")], at[has.index("L_wrist")])
        elif kind == "S":
            first, last, speed, volume = map(float, rest[3].split())
            playing[rest[0]] = dict(at=float(rest[1]), asset=re.sub(r"\D", "", rest[2]), first=first, last=last,
                                    speed=speed or 1, loops=rest[4] == "loops", marks=[(frame * FRAME, volume)], end=None)
            sounds.append(playing[rest[0]])
        elif kind == "V" and rest[0] in playing:
            playing[rest[0]]["marks"].append((frame * FRAME, float(rest[1])))
        elif kind == "X" and rest[0] in playing:
            one = playing[rest[0]]
            one["end"] = frame * FRAME if one["end"] is None else one["end"]
        elif kind == "!":
            wrong.append(rest[0])
    return eyes, {who: kept for who, kept in bodies.items() if not own(kept, eyes)}, hands, sounds, wrong


def own(kept, eyes):
    """Whether it is the player's own body, which hangs from their eye: nobody else sees it as it is there."""
    away = [np.linalg.norm(joints[JOINTS.index("Head")] - eyes[frame][0][:3] * STUD) for frame, joints, _ in kept]
    return np.median(away) < 0.4


def smooth(x, wide):
    shape = np.hanning(wide + 2)[1:-1]
    shape /= shape.sum()
    padded = np.pad(x, [(wide // 2, wide - 1 - wide // 2)] + [(0, 0)] * (x.ndim - 1), "edge")
    return np.apply_along_axis(lambda v: np.convolve(v, shape, "valid"), 0, padded)


def between(a, b):
    """The angle between two directions, in degrees."""
    long = np.linalg.norm(a, axis=-1) * np.linalg.norm(b, axis=-1) + 1e-9
    return np.degrees(np.arccos(np.clip((a * b).sum(-1) / long, -1, 1)))


def whole(kept):
    """A body's stretches without a gap or a leap. One far off gets a new pose in every second or third frame only,
    while its place goes on: the poses between are filled in. One nobody sees gets fewer still, and isn't judged then."""
    if len(kept) < LONG + 2:
        return
    frames, joints, before = (np.array(one) for one in zip(*kept))
    pose = (joints - joints[:, :1]).reshape(len(joints), -1)
    new = np.r_[True, np.abs(np.diff(pose, axis=0)).max(axis=1) > 1.5e-3]
    judged = before | (np.convolve(new, np.ones(41) / 41, "same") > 0.6)
    leaps = np.linalg.norm(np.diff(joints[:, 0], axis=0), axis=1) > 0.6
    for part in np.split(np.arange(len(frames)), np.flatnonzero((np.diff(frames) != 1) | leaps | np.diff(judged)) + 1):
        if len(part) < LONG + 2 or not judged[part[0]]:
            continue
        at, fresh = np.arange(len(part)), np.flatnonzero(np.r_[True, new[part][1:]])
        filled = np.stack([np.interp(at, fresh, one[fresh]) for one in pose[part].T], axis=1)
        long = np.diff(np.r_[fresh, len(part)])
        held = long.repeat(long) > 5
        filled[held] = pose[part][held]
        yield filled.reshape(len(part), -1, 3) + joints[part][:, :1]


def steps_of(joints):
    """Each stretch in which a body goes on forward, upright and at one speed: that speed, and its steps as PEOPLE has them."""
    of = lambda name: joints[:, JOINTS.index(name)]
    hips = of("Hips")
    goes = np.gradient(smooth(hips, 21), FRAME, axis=0)
    goes[:, 1] = 0
    speed = np.linalg.norm(goes, axis=1)
    leg = np.median([np.linalg.norm(of(s + "Thigh") - of(s + "Shin"), axis=1) + np.linalg.norm(of(s + "Shin") - of(s + "Foot"), axis=1)
                     for s in "LR"])
    side = of("RThigh") - of("LThigh")
    side[:, 1] = 0
    side /= np.linalg.norm(side, axis=1)[:, None] + 1e-9
    ahead = np.stack([side[:, 2], 0 * side[:, 0], -side[:, 0]], axis=1)
    feet = [of(n) for n in ("LFoot", "LToe", "RFoot", "RToe")]
    slides = [np.linalg.norm(np.gradient(smooth(f, 3), FRAME, axis=0)[:, [0, 2]], axis=1) for f in feet]
    lowest = np.minimum(of("LFoot")[:, 1], of("RFoot")[:, 1])
    for start in range(0, len(joints) - LONG, EVERY):
        q = slice(start, start + LONG)
        mean = goes[q].mean(axis=0)
        fast = np.linalg.norm(mean)
        turn = np.unwrap(np.arctan2(goes[q, 0], goes[q, 2]))
        off = between(mean[None], ahead[q].mean(axis=0)[None])[0]
        if not 2 <= fast < 5.6 or off > 45 or np.ptp(speed[q]) > 0.35 * fast + 0.15 or np.ptp(turn) > 0.7 \
                or np.median(hips[q, 1] - lowest[q]) < 0.86 * leg:
            continue
        down = np.stack([f[q, 1] < np.percentile(f[q, 1], 4) + high for f, high in zip(feet, (0.048, 0.03, 0.048, 0.03))])
        slide = np.where(down, np.stack([s[q] for s in slides]), np.inf).min(axis=0)
        stands = np.isfinite(slide)
        gap = ((feet[0] - feet[2])[q] @ (mean / fast))
        gap = smooth(gap - gap.mean(), 7)
        turns = np.flatnonzero((gap[:-1] < 0) != (gap[1:] < 0))
        turns = turns[np.r_[True, np.diff(turns) > 5]] if len(turns) else turns
        # Two whole steps have to be in it to say how long and how quick they are.
        often = (len(turns) - 1) / ((turns[-1] - turns[0]) * FRAME) if len(turns) > 2 else np.nan
        thighs = [of(s + "Shin")[q] - of(s + "Thigh")[q] for s in "LR"]
        shins = [of(s + "Foot")[q] - of(s + "Shin")[q] for s in "LR"]
        yield fast, {
            "feet that slide": np.median(slide[stands]) if stands.sum() > 6 else 0,
            "long or short steps": fast / often / leg,
            "quick or slow steps": often,
            "time in the air": 1 - stands.mean(),
            "legs apart": np.percentile(between(*thighs), 97),
            "feet crossing or wide apart": np.percentile(-((feet[2] - feet[0])[q] * side[q]).sum(axis=1), 97),
            "bent knees": max(np.percentile(between(t, s), 99) for t, s in zip(thighs, shins)),
        }


def outside(fast, steps):
    """How far each measure lies outside of what people do at that speed, in differences one can see."""
    out = {}
    for name, (least, bounds) in PEOPLE.items():
        low, high = (np.interp(fast, SPEEDS, [b[i] for b in bounds]) for i in (0, 1))
        out[name] = 0 if np.isnan(steps[name]) else min(max(steps[name] - high, low - steps[name], 0) / least, 6)
    return out


def walk(bodies):
    found = {"walk": [], "run": []}
    for kept in bodies.values():
        for joints in whole(kept):
            for fast, steps in steps_of(joints):
                found["walk" if fast < 3.5 else "run"].append(outside(fast, steps))
    for how, all_ in found.items():
        if len(all_) < 8:
            yield None, how, f"{len(all_)} stretches of it near the player, too few to judge", ""
            continue
        off = float(np.mean([sum(one.values()) for one in all_]))
        worst = sorted(PEOPLE, key=lambda name: -np.mean([one[name] for one in all_]))[:3]
        why = ", ".join(f"{name} {np.mean([one[name] for one in all_]):.1f}" for name in worst)
        yield off > WALK, how, f"{off:.1f} from real people, over {len(all_)} stretches: {why}", f"people 0.3, wrong from {WALK:g}"


def gun(bodies):
    near = []
    for kept in bodies.values():
        for joints in whole(kept):
            hips = joints[:, 0]
            slow = np.linalg.norm(np.gradient(smooth(hips, 21), FRAME, axis=0)[:, [0, 2]], axis=1) < 0.25
            if slow.sum() > 60:
                near.append(np.median(np.linalg.norm(joints[:, JOINTS.index("Head")] - joints[:, JOINTS.index("RHand")], axis=1)[slow]))
    if near:
        yield (np.median(near) < GUN, "gun", f"the right hand {100 * np.median(near):.0f} cm from the head, of {len(near)} who stand",
               f"wrong below {100 * GUN:.0f}")


def bob(eyes):
    frames = np.array(sorted(eyes))
    at = np.array([eyes[f][0][:3] for f in frames]) * STUD
    often = []
    for start in range(0, len(frames) - 60, 30):
        part = at[start:start + 60]
        fast = np.linalg.norm((part[-1] - part[0])[[0, 2]]) / (59 * FRAME)
        high = part[:, 1] - np.linspace(part[0, 1], part[-1, 1], 60)
        if 1.5 < fast < 7 and np.ptp(high) > 0.01 and frames[start + 59] - frames[start] == 59:
            waves = np.abs(np.fft.rfft((high - high.mean()) * np.hanning(60), 2048))
            tones = np.fft.rfftfreq(2048, FRAME)
            waves[(tones < 1.2) | (tones > 9)] = 0
            often.append(tones[waves.argmax()])
    if len(often) >= 3:
        most = np.percentile(often, 80)
        yield most > BOB, "bob", f"the player's eye goes up and down {most:.1f} times a second at its fastest", f"runners 2.5 to 3.6, wrong from {BOB}"


def cut(sounds, folders, long):
    where, loud = files_of(folders), {}
    steps = int((long + 5) * 100)
    whole_, each, missing = np.full(steps, 1e-9), [], set()
    for one in sounds:
        if one["asset"] not in where:
            missing.add(one["asset"])
            continue
        if one["asset"] not in loud:
            raw = subprocess.run(["ffmpeg", "-v", "error", "-i", where[one["asset"]], "-af", "highpass=150", "-ac", "1", "-ar", "24000",
                                  "-f", "f32le", "-"], capture_output=True, check=True).stdout
            wave = np.frombuffer(raw, np.float32)
            loud[one["asset"]] = (wave[:len(wave) // 240 * 240].reshape(-1, 240) ** 2).mean(axis=1)
        lasts = (long - one["at"]) if one["loops"] else (one["last"] - one["first"]) / one["speed"]
        many, start = int(min(lasts, long - one["at"]) * 100), int(one["at"] * 100)
        if many < 7 or start < 0:
            continue
        ticks = np.arange(many) / 100
        place = one["first"] + (ticks * one["speed"]) % (one["last"] - one["first"])
        level = loud[one["asset"]][np.minimum((place * 100).astype(int), len(loud[one["asset"]]) - 1)]
        times, volumes = zip(*one["marks"])
        level = level * np.array(volumes)[np.maximum(np.searchsorted(times, one["at"] + ticks, "right") - 1, 0)] ** 2
        stop = many if one["end"] is None else max(int((one["end"] - one["at"]) * 100), 0)
        level[stop:] = 0
        whole_[start:start + many] += level
        each.append((start, level, stop, many))
    for asset in sorted(missing):
        yield None, "cut", f"no file here for the sound {asset}, so it isn't counted", ""
    if not each:
        yield None, "cut", "no sound was played whose file is here", ""
        return
    # One is heard to stop where it was within 12 decibels of all that goes on, and went on in its recording.
    heard = 0
    for start, level, stop, many in each:
        if 6 < stop < many - 5:
            was, rest = level[max(stop - 5, 0):stop - 3].mean(), whole_[start + stop:start + stop + 8].mean()
            heard += was > max(rest * 10 ** -1.2, 1e-7)
    yield (heard * 60 / long > CUT, "cut", f"{heard * 60 / long:.0f} sounds a minute stop while one still hears them, of "
           f"{len(each) * 60 / long:.0f}", f"wrong from {CUT}")


def moves(eyes, hands):
    frames = np.array(sorted(set(eyes) & set(hands)))
    if len(frames) < 60:
        return
    called = np.array([eyes[f][1] for f in frames])
    eye = np.array([eyes[f][0] for f in frames])
    right, up = eye[:, 3:6], eye[:, 6:9]
    axes = np.stack([right, up, np.cross(right, up)], axis=1)
    held = lambda i: np.einsum("nij,nj->ni", axes, np.array([hands[f][i] for f in frames]) - eye[:, :3] * STUD)
    gun_, left = held(0), held(1)
    speed = lambda x: np.linalg.norm(np.gradient(x, FRAME, axis=0), axis=1)
    if (called == "lean").sum() > 20:
        v = speed(eye[:, :3] * STUD)[called == "lean"]
        going = v[v > 0.03]
        if len(going) > 5:
            even = (np.abs(going - np.median(going)) < 0.07 * np.median(going)).mean()
            yield even > EVEN, "lean", f"{100 * even:.0f}% of it at one even speed", f"people start and end slow, wrong from {100 * EVEN:.0f}%"
    for move in ("magazine", "reload"):
        # Without its first and last frames, in which the move beside it still goes on.
        i = np.flatnonzero(called == move)[3:-3]
        if len(i) < 60:
            continue
        v = speed(np.concatenate([gun_, left], axis=1))[i]
        busy = np.flatnonzero(v > 0.03)
        if len(busy) == 0:
            continue
        still = np.r_[False, speed(left)[i][busy[0]:busy[-1]] < 0.02, False]
        ends = np.flatnonzero(np.diff(still.astype(int)))
        longest = max([b - a for a, b in zip(ends[::2], ends[1::2])], default=0) * FRAME
        yield longest > STILL, move, f"the left hand stands still for {longest:.2f} s in the middle of it", f"wrong from {STILL}"
        thrown = np.linalg.norm(np.gradient(np.gradient(smooth(gun_[i], 3), FRAME, axis=0), FRAME, axis=0), axis=1)
        force = 3.6 * np.percentile(thrown, 95)
        yield force > THROWN, move, f"the gun is thrown about with {force:.0f} newtons", f"calm is 7, wrong from {THROWN:.0f}"


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("--play", help="`moves`, `others`, or another of tools/watch/<game>-<name>.rivet, or a file")
    ask.add_argument("--seconds", type=int, help="45, and 125 for `others`")
    ask.add_argument("--sounds", nargs="*", default=watch.glob.glob(watch.SOUNDS), help="folders with the files of uploaded "
                     "sounds, each with its assets.lock.json: those of the project's trials by default")
    ask = ask.parse_args()
    game = os.path.abspath(ask.game)
    play = ask.play
    if play and not os.path.exists(play):
        play = os.path.join(watch.HERE, f"{os.path.basename(game)}-{play}.rivet")
        if not os.path.exists(play):
            sys.exit(f"no {os.path.relpath(play, watch.ROOT)}: write one, or name a file")
    watch.CACHE = os.path.join(watch.CACHE, f"senses-{os.getpid()}")
    os.makedirs(watch.CACHE, exist_ok=True)
    os.environ["WATCH_BY"] = "senses.luau"
    folder = watch.copy_of(game, play, ask.seconds or (125 if ask.play == "others" else 45))
    record = folder + ".seen"
    began = time.time()
    said = watch.play_it(folder, record)
    if not os.path.exists(record) or os.path.getsize(record) == 0:
        sys.exit("the player's side didn't run:\n" + "\n".join(
            line for line in said.splitlines() if "warning" not in line)[-3000:])
    eyes, bodies, hands, sounds, wrong = read(record)
    if not eyes:
        sys.exit("nothing was seen: " + "; ".join(wrong[:3]))
    if ask.play == "others":
        if not bodies:
            sys.exit("nobody was seen: " + "; ".join(wrong[:3]))
        found = [*sideways.judged(sideways.one_who_does_them(bodies, eyes))]
    else:
        found = [*moves(eyes, hands)] if ask.play == "moves" else [*walk(bodies), *gun(bodies), *cut(sounds, ask.sounds, max(eyes) * FRAME)]
        found += bob(eyes)
    for bad, what, how, normal in sorted(found, key=lambda one: not one[0]):
        print(f"  {'--' if bad is None else 'NO' if bad else 'OK':3} {what:12} {how}{f' ({normal})' if normal else ''}")
    print(f"  {os.path.basename(game)}, {max(eyes) * FRAME:.0f} s of it, in {time.time() - began:.0f} s")
    sys.exit(any(bad for bad, *_ in found))


if __name__ == "__main__":
    main()
