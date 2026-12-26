"""Whole strides of people who were recorded, as loops: gaits.rivet. A row is laid out as strokes.py says.

Many strides of a recording are laid over each other, from one landing of the left foot to the next, with the way and the
turning of the whole body taken out. Those that end as they began count, and their middle is the loop."""
import os
import sys

import numpy as np
from scipy.spatial.transform import Rotation as Turn

from bvh import load

WORK = os.environ.get("WORK", "work")
ROWS = 24
LEG = 0.83
ARM = 0.52

ACCAD = dict(
    pel="Hips", mid="Spine1", neck="Neck", lh="LeftUpLeg", rh="RightUpLeg", ls="LeftArm", rs="RightArm", le="LeftForeArm",
    re="RightForeArm", lw="LeftHand", rw="RightHand", lk="LeftLeg", rk="RightLeg", la="LeftFoot", ra="RightFoot",
    lt="LeftToeBase", rt="RightToeBase",
)
STYLE = dict(
    pel="Hips", mid="Chest2", neck="Neck", lh="LeftHip", rh="RightHip", ls="LeftShoulder", rs="RightShoulder", le="LeftElbow",
    re="RightElbow", lw="LeftWrist", rw="RightWrist", lk="LeftKnee", rk="RightKnee", la="LeftAnkle", ra="RightAnkle",
    lt="LeftToe", rt="RightToe",
)
KEYS = list(ACCAD)
AT = {key: i for i, key in enumerate(KEYS)}
OTHER = [AT.get({"l": "r", "r": "l"}.get(key[0], " ") + key[1:], i) for i, key in enumerate(KEYS)]
FLAT = np.array([1, 0, 1])


def unit(v):
    return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


def frame(x, y):
    y = unit(y)
    x = unit(x - y * (x * y).sum(-1, keepdims=True))
    return np.stack([x, y, np.cross(x, y)], -1)


def turned(v, angle):
    """Each of `v` turned about the upright, to the left for more than 0."""
    c, s = np.cos(angle), np.sin(angle)
    more = (1,) * (v.ndim - 1 - np.ndim(c))
    c, s = np.reshape(c, np.shape(c) + more), np.reshape(s, np.shape(s) + more)
    return np.stack([v[..., 0] * c + v[..., 2] * s, v[..., 1], -v[..., 0] * s + v[..., 2] * c], -1)


def looks(body):
    side = body[:, AT["rh"]] - body[:, AT["lh"]]
    return np.unwrap(np.arctan2(-side[:, 2], side[:, 0]))


def middle(body):
    return (body[:, AT["lh"]] + body[:, AT["rh"]]) / 2


def recording(name, cut=None, mirrored=False):
    """Where each joint is, 60 times a second, for legs of our length. The first frames are the pose that a file begins with."""
    names, _, places, _, fps = load(f"{WORK}/{name}.bvh")
    places = places[5:]
    of = STYLE if name.startswith("style") else ACCAD
    a, b = cut or (0, len(places) / fps - 1 / fps)
    at = np.arange(a, b, 1 / 60) * fps
    low = np.clip(at.astype(int), 0, len(places) - 2)
    share = (at - low)[:, None, None]
    body = places[:, [names.index(of[key]) for key in KEYS]]
    body = body[low] * (1 - share) + body[low + 1] * share
    leg = sum(np.linalg.norm(body[0, AT[p]] - body[0, AT[q]]) for p, q in (("lh", "lk"), ("lk", "la")))
    body = body * (LEG / leg)
    body[..., 1] -= np.percentile(np.minimum(body[:, AT["lt"], 1], body[:, AT["rt"], 1]), 5) - 0.03
    if mirrored:
        body = body[:, OTHER] * [-1, 1, 1]
    return body


def cuts(style, move):
    """The seconds between which a recording of 100STYLE is of its move."""
    lines = [line.strip().split(",") for line in open(f"{WORK}/style/Frame_Cuts.csv")]
    row = dict(zip(lines[0], next(line for line in lines if line[0] == style)))
    return int(row[move + "_START"]) / 60, int(row[move + "_STOP"]) / 60


def down(body, side):
    def slow(key, high):
        at = body[:, AT[side + key]]
        return (at[:, 1] < high) & (np.linalg.norm(np.gradient(at, axis=0), axis=1) * 60 < 0.9)

    return np.convolve(slow("t", 0.075) | slow("a", 0.13), np.ones(5) / 5, "same") > 0.5


def strides(body):
    """From where to where each stride goes, where in it the right foot lands, and for how much of it each foot is down."""
    left, right = down(body, "l"), down(body, "r")
    lands = np.flatnonzero(left[1:] & ~left[:-1]) + 1
    for a, b in zip(lands, lands[1:]):
        others = [i for i in range(a + 3, b - 3) if right[i] and not right[i - 1]]
        if 20 < b - a < 90 and others:
            lands_too = min(others, key=lambda i: abs(i - (a + b) / 2))
            yield a, b, (lands_too - a) / (b - a), (left[a:b].mean(), right[a:b].mean())


def seen_by_itself(body, a, b):
    """A stride with the way and the turning of the whole body taken out, and how that body goes, as its hips see it."""
    long = b - a
    share = np.ones(long) / long

    def even(v):
        return np.convolve(np.pad(v, long, "edge"), share, "same")[long:-long]

    yaw = even(looks(body))
    way = np.stack([even(v) for v in (middle(body) * FLAT).T], 1)
    speed = turned(np.gradient(way, axis=0) * 60, -yaw)
    return turned(body - way[:, None], -yaw)[a : b + 1], speed[a : b + 1]


def straight(body, a, b):
    """The same for a recording that is only a few steps long, and straight."""
    mid = middle(body) * FLAT
    step = (mid[b] - mid[a]) / (b - a)
    yaw = np.arctan2(-step[0], -step[2])
    way = mid[a] + step * np.arange(b - a + 1)[:, None]
    way += (mid[a : b + 1] - way).mean(0)
    each = np.full(b - a + 1, -yaw)
    return turned(body[a : b + 1] - way[:, None], each), turned(np.tile(step * 60, (b - a + 1, 1)), each)


def best(name, cut, least, most, wanted, count):
    """The strides that go the `wanted` way, in degrees to the left, at such a speed, as even and as closed as there are."""
    found = []
    for mirrored in (False, True):
        body = recording(name, cut, mirrored)
        for a, b, other, downs in strides(body):
            if a < b - a or 2 * b - a > len(body):
                continue
            poses, speed = seen_by_itself(body, a, b)
            goes = speed.mean(0)
            fast = np.hypot(goes[0], goes[2])
            off = abs((np.degrees(np.arctan2(-goes[0], -goes[2])) - wanted + 180) % 360 - 180)
            if least < fast < most and off < 30:
                gap = np.linalg.norm(poses[0] - poses[-1], axis=1).mean()
                uneven = np.std(np.hypot(speed[:, 0], speed[:, 2])) / fast
                worth = gap / 0.05 + off / 20 + uneven * 3 + (most - fast) / (most - least)
                found.append((worth, poses, goes, other, downs))
    found.sort(key=lambda one: one[0])
    return [one[1:] for one in found[:count]]


def rest(name, at):
    """How the hips and the chest of somebody who stands are turned, and how high the ankles are, looking straight ahead."""
    body = recording(name, None)[at : at + 20].mean(0)[None]

    def level(m):
        yaw = np.arctan2(-m[2, 0], m[0, 0])
        return Turn.from_euler("y", -yaw).as_matrix() @ m

    hips, chest = trunk(body)
    foot = [body[0, AT[s + "a"]] - body[0, AT[s + "t"]] for s in "lr"]
    return level(hips[0]), level(chest[0]), np.mean([np.arctan2(f[1], np.hypot(f[0], f[2])) for f in foot])


def trunk(body):
    def way(a, b):
        return body[:, AT[b]] - body[:, AT[a]]

    return frame(way("lh", "rh"), way("pel", "mid")), frame(way("ls", "rs"), way("mid", "neck"))


def rows(poses, other, stands):
    """One stride as rows, its end drawn to its beginning, and the right foot's landing at the middle."""
    long = len(poses) - 1
    poses = poses - (poses[-1] - poses[0]) * (np.arange(long + 1) / long)[:, None, None]
    t = np.arange(ROWS) / ROWS
    at = np.where(t < 0.5, t / 0.5 * other, other + (t - 0.5) / 0.5 * (1 - other)) * long
    low = np.minimum(at.astype(int), long - 1)
    share = (at - low)[:, None, None]
    body = poses[low] * (1 - share) + poses[low + 1] * share
    hips, chest = trunk(body)
    place = middle(body) - [0, 0.93, 0]
    shoulders = (body[:, AT["ls"]] + body[:, AT["rs"]]) / 2
    arm = sum(np.linalg.norm(body[0, AT[p]] - body[0, AT[q]]) for p, q in (("rs", "re"), ("re", "rw")))
    parts = [place, Turn.from_matrix(hips @ stands[0].T).as_rotvec(), Turn.from_matrix(chest @ stands[1].T).as_rotvec()]
    parts += [(body[:, AT[key]] - shoulders) * (ARM / arm) for key in ("lw", "rw")]
    for side in "lr":
        ball = body[:, AT[side + "t"]]
        foot = ball - body[:, AT[side + "a"]]
        # Which way it points while it is flat. Its pitch along that way may go over a right angle.
        flat = np.hypot(foot[:, 0], foot[:, 2]) > 0.75 * np.linalg.norm(foot, axis=1)
        yaw = np.arctan2(-foot[flat, 0].mean(), -foot[flat, 2].mean())
        ahead = -(foot[:, 0] * np.sin(yaw) + foot[:, 2] * np.cos(yaw))
        on = ball - [0, 0.03, 0]
        on[:, 1] = np.maximum(on[:, 1], 0)
        parts += [on, np.full((ROWS, 1), yaw), (np.arctan2(-foot[:, 1], ahead) - stands[2])[:, None]]
    return np.concatenate(parts, 1)


def mirrored(rows):
    seen = rows.copy()
    seen[:, [0, 4, 5, 7, 8]] *= -1
    seen[:, 9:12], seen[:, 12:15] = rows[:, 12:15] * [-1, 1, 1], rows[:, 9:12] * [-1, 1, 1]
    seen[:, 15:20], seen[:, 20:25] = rows[:, 20:25] * [-1, 1, 1, -1, 1], rows[:, 15:20] * [-1, 1, 1, -1, 1]
    return seen


def loop(name, says, found, stands, aside=False, flies=False):
    all_rows = np.mean([rows(poses, other, stands) for poses, _, other, _ in found], 0)
    goes = np.abs(np.mean([one[1] for one in found], 0))
    seconds = np.mean([len(one[0]) - 1 for one in found]) / 60
    downs = np.mean([one[3] for one in found], 0)
    if aside:
        # Straight to the side: what they went ahead by is taken out.
        for k in (17, 22):
            all_rows[:, k] = all_rows[:, k].mean() + (all_rows[:, k] - all_rows[:, k].mean()) * 0.3
    else:
        # Nobody limps.
        all_rows = (all_rows + np.roll(mirrored(all_rows), ROWS // 2, 0)) / 2
        downs = [np.mean(downs)] * 2
    if not flies:
        # Who walks has one foot on the ground at any time.
        downs = np.maximum(downs, 0.52)
    text = [f"-- {says}", f"pub let {name} = Loop(", f"    speed: {max(goes[0] if aside else 0, 0 if aside else goes[2]):.2f},"]
    text += [f"    seconds: {seconds:.2f},", f"    left: {downs[0]:.2f},", f"    right: {downs[1]:.2f},", "    rows: ["]
    text += ["        " + ", ".join(f"{x:g}" for x in row) + "," for row in np.round(all_rows * 100, 1) + 0.0]
    return "\n".join([*text, "    ],", ")", ""])


HEAD = """-- Whole strides of people who were recorded, as loops: how the hips, the chest, the hands and the feet go together from
-- the left foot's landing to its next one. credits.toml says whose. art/make/gaits.py writes this file.
--
-- A loop is 24 rows, evenly apart, and the right foot lands at the middle. A row is the 25 numbers of strokes.rivet, off
-- somebody who stands upright.

pub struct Loop {
    rows: [number]

    -- Metres a second that they went, and seconds that a stride took.
    speed: number
    seconds: number

    -- For what share of the stride each foot is down.
    left: number
    right: number
}
"""


def main(path):
    def hurried(move, least, wanted, count):
        return best(f"style/Rushed_{move}", cuts("Rushed", move), least, 2.5, wanted, count)

    stands = rest("style/Rushed_ID", 200 + round(cuts("Rushed", "ID")[0] * 60))
    runner = recording("accad/Male2_C3_Run")
    ran = [(*straight(runner, a, b), other, downs) for a, b, other, downs in strides(runner)]
    ran = [(poses, speed.mean(0), other, downs) for poses, speed, other, downs in ran]
    text = [
        HEAD,
        loop("AHEAD", "In a hurry, but at a walk.", hurried("FW", 1.7, 0, 8), stands),
        loop("BACK", "Backwards.", hurried("BW", 1.3, 180, 6), stands),
        loop("ASIDE", "To the left. To the right it is seen in a mirror.", hurried("SW", 1.1, 90, 5), stands, aside=True),
        loop("RUN", "At a run.", ran, rest("accad/Male2_B1_StandToWalk", 3), flies=True),
    ]
    open(path, "w").write("\n".join(text))


main(sys.argv[1] if len(sys.argv) > 1 else "gaits.rivet")
