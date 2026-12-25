"""How a game's soldier moves apart from walking and running ahead, beside real people: `senses.py --play others` asks it.

One soldier does each move before another player's eyes, `tools/watch/farm-others.rivet`. PEOPLE holds what real people do
in the same move, measured by the same functions here, so a new recording is measured with `measured(move, joints)`.
"""
import numpy as np

JOINTS = ["Hips", "Neck", "Head", "LArm", "LHand", "RArm", "RHand", "LThigh", "LShin", "LFoot", "LToe", "RThigh", "RShin", "RFoot", "RToe"]
FRAME = 1 / 60
LONG = 78  # frames of a stretch that is judged: two steps of who goes slowly


# What 94 of 100 stretches of real people hold, by their speed in metres a second, and after the name the least one can see:
# - 100STYLE (Ian Mason and others 2022, zenodo.org/records/8127870, CC BY 4.0): 12 of its ways to walk, by one man, among
#   them "Swat", as if holding a rifle and raiding a building.
# - The Open Motion Project (ACCAD, Ohio State University, CC BY 3.0): two men and a woman, who step aside, walk and run
#   back, stand and crawl on the belly. Nobody else crawls or goes back faster than 1.5.
# - Who stands: 49 people who stood as still as they could for a minute give the least (dos Santos and others 2017,
#   doi 10.7717/peerj.3626), and those above, who only waited, the most.
# At 1.9 aside seven stretches were found, and back too: there the numbers are thin. The rifle was a pretended one.
SPEEDS = {"aside": [0.7, 1.2, 1.9, 2.8], "back": [0.7, 1.2, 2.0, 2.8]}
PEOPLE = {
    # Degrees between the thighs at their widest; metres; metres one foot goes over to the other's side; degrees.
    "aside": {"legs apart": (8, [(30, 48), (34, 65), (43, 70), (52, 75)]),
              "heels lifted": (0.03, [(0.05, 0.11), (0.07, 0.16), (0.10, 0.20), (0.12, 0.23)]),
              "feet crossing": (0.05, [(-0.22, 0.31), (-0.33, 0.31), (-0.33, 0.38), (-0.33, 0.45)]),
              "hips turned off the shoulders": (8, [(0, 9), (0, 15), (0, 19), (0, 23)])},
    "back": {"legs apart": (8, [(14, 37), (16, 42), (27, 51), (34, 54)]),
             "heels lifted": (0.03, [(0.02, 0.20), (0.08, 0.19), (0.12, 0.22), (0.19, 0.33)]),
             "feet crossing": (0.05, [(-0.22, -0.04), (-0.21, -0.04), (-0.18, -0.04), (-0.18, -0.04)]),
             "hips turned off the shoulders": (8, [(0, 13), (0, 15), (0, 11), (0, 7)]),
             "thighs reach behind": (8, [(-17, 11), (-16, 13), (-14, 22), (-13, 22)])},
    # Millimetres a second.
    "stand": {"head sways": (3, [(4.0, 25)]), "hips sway": (2, [(2.0, 13)])},
    "crawl": {"hips rise and fall": (0.03, [(0.04, 0.15)]), "hips roll": (8, [(7, 81)]),
              "legs apart": (8, [(82, 119)]), "legs close up": (8, [(26, 83)])},
    "turn": {"degrees to a step": (8, [(13, 51)]), "hips behind the shoulders": (8, [(2, 14)])},
}
MOST = 2.0  # differences one can see, together. A guess: nobody has judged a game by it yet. People get 0.1 to 0.3


def smooth(x, wide):
    shape = np.hanning(wide + 2)[1:-1]
    shape /= shape.sum()
    padded = np.pad(x, [(wide // 2, wide - 1 - wide // 2)] + [(0, 0)] * (x.ndim - 1), "edge")
    return np.apply_along_axis(lambda v: np.convolve(v, shape, "valid"), 0, padded)


def between(a, b):
    """The angle between two directions, in degrees."""
    long = np.linalg.norm(a, axis=-1) * np.linalg.norm(b, axis=-1) + 1e-9
    return np.degrees(np.arccos(np.clip((a * b).sum(-1) / long, -1, 1)))


def flat(way):
    way = way * [1, 0, 1]
    return way / (np.linalg.norm(way, axis=-1)[..., None] + 1e-9)


def round_(a, b):
    """How far `b` is turned from `a`, seen from above, in degrees to the left."""
    return np.degrees(np.arctan2(a[..., 2] * b[..., 0] - a[..., 0] * b[..., 2], a[..., 0] * b[..., 0] + a[..., 2] * b[..., 2]))


class Body:
    def __init__(self, joints):
        self.at = {name: joints[:, i] for i, name in enumerate(JOINTS)}
        at = self.at
        self.hips = at["Hips"]
        self.leg = np.median([np.linalg.norm(at[s + "Thigh"] - at[s + "Shin"], axis=1) + np.linalg.norm(at[s + "Shin"] - at[s + "Foot"], axis=1)
                              for s in "LR"])
        self.right = flat(at["RThigh"] - at["LThigh"])
        self.ahead = np.stack([self.right[:, 2], 0 * self.right[:, 0], -self.right[:, 0]], axis=1)
        across = flat(at["RArm"] - at["LArm"])
        self.looks = np.stack([across[:, 2], 0 * across[:, 0], -across[:, 0]], axis=1)
        self.thigh = [at[s + "Shin"] - at[s + "Thigh"] for s in "LR"]
        self.shin = [at[s + "Foot"] - at[s + "Shin"] for s in "LR"]
        self.floor = [np.percentile(at[s + "Foot"][:, 1], 4) for s in "LR"]

    def speed(self, name, wide):
        return np.linalg.norm(np.gradient(smooth(self.at[name], wide), FRAME, axis=0)[:, [0, 2]], axis=1)


def steps_to(joints, back):
    """Each stretch in which a body goes at one speed to the side, or back, upright: that speed, and how the legs go."""
    body = Body(joints)
    goes = np.gradient(smooth(body.hips, 61), FRAME, axis=0) * [1, 0, 1]
    fast = np.linalg.norm(goes, axis=1)
    looks = flat(smooth(body.looks, 25))
    for start in range(0, len(joints) - LONG, 12):
        q = slice(start, start + LONG)
        mean = goes[q].mean(axis=0)
        speed = np.linalg.norm(mean)
        if speed < 0.4 or np.ptp(fast[q]) > 0.5 * speed + 0.15 or between(goes[q], mean[None]).max() > 35:
            continue
        way = abs(round_(looks[q].mean(axis=0), mean))
        if not (way > 135 if back else 50 < way < 130):
            continue
        ahead = body.ahead[q]
        thighs = [np.degrees(np.arctan2((t[q] * ahead).sum(axis=1), -t[q][:, 1])) for t in body.thigh]
        apart = ((body.at["RFoot"] - body.at["LFoot"])[q] * body.right[q]).sum(axis=1)
        out = {"legs apart": np.percentile(between(body.thigh[0][q], body.thigh[1][q]), 97),
               "heels lifted": max(np.percentile(body.at[s + "Foot"][q, 1], 97) - low for s, low in zip("LR", body.floor)),
               "feet crossing": np.percentile(-apart, 97),
               "hips turned off the shoulders": abs(np.mean(round_(body.looks[q], body.ahead[q])))}
        if back:
            out["thighs reach behind"] = max(np.percentile(-t, 97) for t in thighs)
        yield speed, out


def stands(joints):
    """Ten seconds or less of standing: how much the head and the hips go about, in millimetres."""
    body = Body(joints)
    if len(joints) < 170:
        return
    sways = lambda name: 1000 * np.median(body.speed(name, 9)[5:-5])
    yield 0, {"head sways": sways("Head"), "hips sway": sways("Hips")}


def crawls(joints):
    """Each stretch of a crawl on the belly."""
    body = Body(joints)
    fast = body.speed("Hips", 61)
    for start in range(0, len(joints) - 90, 15):
        q = slice(start, start + 90)
        if fast[q].mean() < 0.2:
            continue
        high = body.hips[q, 1] - np.linspace(*np.polyval(np.polyfit(np.arange(90), body.hips[q, 1], 1), [0, 89]), 90)
        rolls = np.degrees(np.arcsin(np.clip((body.at["RThigh"] - body.at["LThigh"])[q, 1]
                                             / np.linalg.norm((body.at["RThigh"] - body.at["LThigh"])[q], axis=1), -1, 1)))
        legs = between(body.thigh[0][q], body.thigh[1][q])
        yield fast[q].mean(), {"hips rise and fall": np.ptp(np.percentile(high, [5, 95])), "hips roll": np.ptp(np.percentile(rolls, [5, 95])),
                               "legs apart": np.percentile(legs, 97), "legs close up": np.percentile(legs, 3)}


def lifted(body, side):
    """When a foot is off its place: (first frame, last frame)."""
    up = np.minimum(np.linalg.norm(np.gradient(smooth(body.at[side + "Foot"], 5), FRAME, axis=0), axis=1),
                    np.linalg.norm(np.gradient(smooth(body.at[side + "Toe"], 5), FRAME, axis=0), axis=1)) > 0.25
    ends = np.flatnonzero(np.diff(np.r_[0, up, 0]))
    return [(a, b) for a, b in zip(ends[::2], ends[1::2]) if b - a >= 6]


def turns(joints):
    """Each turn on the spot."""
    body = Body(joints)
    way = lambda v: np.degrees(np.unwrap(np.arctan2(v[:, 0], v[:, 2])))
    looks, hips = way(smooth(body.looks, 9)), way(smooth(body.ahead, 9))
    fast = np.abs(np.gradient(smooth(looks[:, None], 15)[:, 0], FRAME))
    ends = np.flatnonzero(np.diff(np.r_[0, (fast > 25) & (body.speed("Hips", 31) < 0.8), 0]))
    for a, b in zip(ends[::2], ends[1::2]):
        far = abs(looks[min(b, len(looks) - 1)] - looks[a])
        q = slice(max(a - 12, 0), min(b + 30, len(joints) - 1))
        if far < 50 or b - a < 15:
            continue
        part = Body(joints[q])
        steps = sum(len(lifted(part, s)) for s in "LR")
        behind = looks[q] - hips[q]
        yield fast[a:b].max(), {"degrees to a step": far / max(steps, 1), "hips behind the shoulders": np.abs(behind - np.median(behind)).max()}


MOVES = {"aside": lambda joints: steps_to(joints, False), "back": lambda joints: steps_to(joints, True), "stand": stands,
         "crawl": crawls, "turn": turns}


def measured(move, joints):
    return list(MOVES[move](joints))


def short(x):
    return f"{x:.0f}" if abs(x) >= 10 else f"{x:.2f}"


def outside(move, speed, one):
    """How far each measure lies outside of what people do, in differences one can see."""
    out = {}
    for name, (least, bounds) in PEOPLE[move].items():
        low, high = (np.interp(speed, SPEEDS[move], [b[i] for b in bounds]) if move in SPEEDS else bounds[0][i] for i in (0, 1))
        out[name] = min(max(one[name] - high, low - one[name], 0) / least, 6)
    return out


def one_who_does_them(bodies, eyes):
    """The moves of the body that was seen for longest: the name of each, as the world was called then, and its joints."""
    kept = max(bodies.values(), key=len)
    parts = []
    before = (None, None)
    for frame, joints, _ in kept:
        move = eyes[frame][1]
        if (frame - 1, move) != before:
            parts.append((move, []))
        parts[-1][1].append(joints)
        before = (frame, move)
    return [(move, np.array(joints)) for move, joints in parts]


def judged(called):
    """A line for each move that was seen. `called` has stretches of one body: the name of the move, and its joints."""
    for move in MOVES:
        # Each way he does it is judged by itself: with the rifle low and at the eye he goes otherwise.
        ways = {}
        for name, joints in called:
            if name.split(" ")[0] == move:
                # What he did before is still in his legs.
                part = joints if move == "turn" else joints[60:]
                way = "turn" if move == "turn" else name
                ways.setdefault(way, []).extend(measured(move, part) if len(part) > 20 else [])
        for way, found in ways.items():
            if not found:
                yield None, way, "no stretch of it long enough to judge", ""
                continue
            off = [outside(move, speed, one) for speed, one in found]
            total = float(np.mean([sum(one.values()) for one in off]))
            worst = sorted(off[0], key=lambda name: -np.mean([one[name] for one in off]))
            says = []
            for name in worst[:3]:
                if np.mean([one[name] for one in off]) >= 0.05:
                    least, bounds = PEOPLE[move][name]
                    ends = [np.interp(np.median([s for s, _ in found]), SPEEDS[move], [b[i] for b in bounds]) if move in SPEEDS else bounds[0][i]
                            for i in (0, 1)]
                    says.append(f"{name} {short(np.median([one[name] for _, one in found]))}, people {short(ends[0])} to {short(ends[1])}")
            yield total > MOST, way, f"{total:.1f} from real people" + (": " + "; ".join(says) if says else ""), f"wrong from {MOST:g}"
