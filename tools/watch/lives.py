"""What each thing in a game did over a while, looked for in the record of `seen.luau`. `watch.py` asks it of every game it
plays. No rule is broken in any single moment of these, and yet nobody would do so:

- **To and fro:** something drives or walks there and back, again and again, and gets nowhere.
- **Up and down:** somebody lies down and gets up again faster than one can look.
- **A light without its fire:** what flew from it has stopped, and it still shines.

Found in the versions of 26 December that the owner had played: the road's truck that drove into two wrecks for 41
seconds, a light that burned 73 seconds longer than its fire, the depot's truck that turned round 26 times in 24 seconds,
and 298 of its soldiers who lay down and got up six times in six seconds. The road since then has none of it.

It knows a body by its skeleton, a thing by its largest part, and a figure whose picture changes with each step by who
takes whose place. It doesn't know where anybody wanted to go.
"""
import collections

import numpy as np

METRE = 1 / 0.28        # studs
GAP = 0.35              # seconds somebody may be unseen and still be the same
AWAY = 1.5 * METRE      # how far anybody gets from one look to the next at most, on foot
NEW = 5 * METRE         # and a thing: what goes farther is another one with the same part

# How far back is a turn, how many of them in how many seconds, and how small the place. Somebody in a fight goes from
# cover to cover, six turns in 20 seconds, and that is right. A car seldom has a reason to.
WALKS = 0.5 * METRE, 6, 8.0, 10 * METRE
DRIVES = 1.0 * METRE, 5, 25.0, 15 * METRE

LOW, HIGH = 0.6, 0.8    # shares of its own height: below the one it lies, above the other it stands
WHOLE = 1.2 * METRE     # of the player's own body one often sees only the arms
CHANGES, SOON = 6, 6.0  # a man in cover ducks and shoots every four seconds, and that is right

BURNS = 5.0             # seconds a light may outlast its fire


def read(record):
    """Every part and its way, every skeleton, and every light without its fire, each with the time."""
    t, about, ways, gone = 0.0, {}, collections.defaultdict(list), collections.defaultdict(list)
    bodies, lights, eyes = collections.defaultdict(list), collections.defaultdict(list), []
    for line in open(record, errors="replace"):
        kind = line[:2]
        if kind == "@\t":
            _, one, at = line.rstrip("\n").split("\t")
            if ways[one]:
                ways[one].append((t, *map(float, at.split()), ways[one][-1][10]))
        elif kind == "+\t":
            f = line.rstrip("\n").split("\t")
            about[f[1]] = f[9], np.array(f[3].split(), float)
            ways[f[1]].append((t, *map(float, f[2].split()), float(f[5])))
        elif kind == "-\t":
            gone[line[2:].strip()].append(t)
        elif kind == "T\t":
            t = float(line.split("\t")[1])
        elif kind == "K\t":
            f = line.rstrip("\n").split("\t")
            limbs = np.array([limb.split() for limb in f[2].split(",") if limb], float)
            if len(limbs) > 10 and len(f) > 4:
                at = limbs[:, 3:6]
                bodies[f[4]].append((t, *np.median(at, axis=0), np.ptp(at[:, 1])))
        elif kind == "Y\t":
            f = line.rstrip("\n").split("\t")
            at = [float(v) for v in f[2].split()]
            if at[7] > 0.05 and f[5:] == ["1"]:
                lights[t].append(at[:3])
        elif kind == "C\t":
            eyes.append((t, *map(float, line[2:].split()[:3])))
    return about, {one: np.array(way) for one, way in ways.items() if way}, gone, bodies, lights, np.array(eyes)


def steps(way):
    return np.linalg.norm(np.diff(way[:, 1:4], axis=0), axis=1)


def cut(way, far, least=20):
    """A way, cut where it leaps."""
    return [piece for piece in np.split(way, np.flatnonzero(steps(way) > far) + 1) if len(piece) >= least]


def stretches(times, count, within):
    """[from, to, how many] where that many of them lie within so many seconds."""
    out = []
    for i in range(len(times) - count + 1):
        first, last = times[i], times[i + count - 1]
        if last - first <= within:
            if out and first <= out[-1][1]:
                out[-1][1], out[-1][2] = last, out[-1][2] + 1
            else:
                out.append([first, last, count])
    return out


def turns(way, least):
    """When it turned back by so much, on the ground."""
    t, at, out = way[:, 0], way[:, [1, 3]], []
    anchor, top, best = at[0], 0, 0.0
    for i in range(1, len(at)):
        far = np.linalg.norm(at[i] - anchor)
        back = at[i] - at[top]
        if far > best:
            best, top = far, i
        elif best >= least and np.linalg.norm(back) >= least and back @ (at[top] - anchor) < 0:
            out.append(t[top])
            anchor, best, top = at[top], np.linalg.norm(back), i
    return out


def to_and_fro(way, how):
    (least, many, within, room), out = how, []
    for first, last, count in stretches(turns(way, least), many, within):
        there = way[(way[:, 0] >= first - 0.05) & (way[:, 0] <= last + 0.05)]
        if np.ptp(there[:, [1, 3]], axis=0).max() <= room:
            out.append((first, last, count, there[len(there) // 2, 1:4]))
    return out


def up_and_down(way, high):
    """`high` is how high it is at each look."""
    top, now, changes = np.percentile(high, 95), None, []
    if top < WHOLE:
        return []
    for t, share in zip(way[:, 0], high / top):
        new = "low" if share < LOW else "high" if share > HIGH else now
        if now and new != now:
            changes.append(t)
        now = new
    return [(first, last, count, way[np.searchsorted(way[:, 0], first), 1:4]) for first, last, count in stretches(changes, CHANGES, SOON)]


def things(about, ways):
    """What moves by itself: of parts that go together only the largest."""
    found = []
    for one, way in ways.items():
        name, size = about[one]
        if 1.2 * METRE <= size.max() <= 40 * METRE and len(way) >= 20:
            found += [(name, size, piece) for piece in cut(way, NEW) if piece[-1, 10] < 0.9 and piece[0, 2] > -200 and steps(piece).sum() >= 5 * METRE]
    kept = []
    for name, size, way in sorted(found, key=lambda f: -np.prod(f[1])):
        at = {round(row[0], 1): row[1:4] for row in way}
        for _, _, other in kept:
            both = [np.linalg.norm(at[round(row[0], 1)] - row[1:4]) for row in other if round(row[0], 1) in at]
            if len(both) >= len(at) / 2 and np.ptp(np.percentile(both, [5, 95])) < 0.6 * METRE and np.mean(both) < 8 * METRE:
                break
        else:
            kept.append((name, size, way))
    return kept


def figures_of(about, ways):
    """The names of parts that stand for a figure, one after the other: they come from a store, and walk."""
    seen = collections.defaultdict(lambda: [0, 0, 0.0])
    for one, way in ways.items():
        name, size = about[one]
        if 0.5 * METRE <= size.max() <= 3.5 * METRE and np.median(way[:, 10]) < 0.5:
            far = steps(way)
            seen[name][0] += len(far)
            seen[name][1] += (far > NEW).sum()
            seen[name][2] += far[far < METRE].sum()
    stored = {name for name, (looks, leaps, _) in seen.items() if looks >= 200 and leaps >= 0.3 * looks}
    walk = {name for name in stored if seen[name][2] >= 100 * METRE}
    return walk, stored


def standing(about, ways, gone, names):
    """At each look, which parts of those names stand somewhere: (time, places, heights, names)."""
    at = collections.defaultdict(list)
    for one, way in ways.items():
        if about[one][0] in names:
            for row in way:
                at[row[0]].append((one, row))
            for t in gone.get(one, ()):
                at[t].append((one, None))
    now = {}
    for t in sorted(at):
        for one, row in at[t]:
            if row is None:
                now.pop(one, None)
            else:
                now[one] = row
        here = [(one, row) for one, row in now.items() if row[2] > -50 and row[10] < 0.9 and np.abs(row[1:4]).max() < 5000]
        if here:
            rows = np.array([row for _, row in here])
            x, y = rows[:, 4:7], rows[:, 7:10]
            up = np.abs(np.stack([x[:, 1], y[:, 1], np.cross(x, y)[:, 1]], 1))
            yield t, rows[:, 1:4], (up * np.array([about[one][1] for one, _ in here])).sum(1), [about[one][0] for one, _ in here]


def nearest(a, b):
    """For each of `a` the nearest of `b` and how far it is."""
    far = np.linalg.norm(a[:, None, [0, 2]] - b[None, :, [0, 2]], axis=2)
    who = far.argmin(1)
    return who, far[np.arange(len(a)), who]


def figures(about, ways, gone):
    """Each figure's way, though its part is another one with each step: whoever stands nearest to where it stood."""
    walk, stored = figures_of(about, ways)
    if not walk:
        return []
    # What takes a walking figure's place is one, too: the same men kneeling or lying.
    took, before = collections.Counter(), None
    all_of = collections.Counter()
    for t, places, _, names in standing(about, ways, gone, stored):
        if before is not None:
            _, far = nearest(places, before)
            for name, d in zip(names, far):
                all_of[name] += 1
                took[name] += d <= AWAY
        before = places
    names = walk | {name for name in stored if took[name] >= 0.5 * all_of[name]}
    live, done = [], []
    for t, places, highs, _ in standing(about, ways, gone, names):
        free, keep = np.ones(len(places), bool), []
        if live:
            who, far = nearest(np.array([way[-1][1:4] for way in live]), places)
            for i in np.argsort(far):
                if far[i] <= AWAY and free[who[i]]:
                    free[who[i]] = False
                    live[i].append((t, *places[who[i]], highs[who[i]]))
                    keep.append(live[i])
                elif t - live[i][-1][0] <= GAP:
                    keep.append(live[i])
                else:
                    done.append(live[i])
        live = keep + [[(t, *places[i], highs[i])] for i in np.flatnonzero(free)]
    return [np.array(way) for way in done + live if len(way) >= 30]


def burns_on(lights):
    """(from, to, 0, where) of lights that shine on while what flies from their own part is off."""
    live, done = [], []
    for t in sorted(lights):
        free, keep = lights[t][:], []
        for way in live:
            near = min(free, key=lambda at: np.linalg.norm(np.subtract(at, way[-1][1])), default=None)
            if near is not None and np.linalg.norm(np.subtract(near, way[-1][1])) <= AWAY:
                free.remove(near)
                way.append((t, near))
                keep.append(way)
            else:
                (keep if t - way[-1][0] <= GAP else done).append(way)
        live = keep + [[(t, at)] for at in free]
    return [(way[0][0], way[-1][0], 0, np.array(way[0][1])) for way in done + live if way[-1][0] - way[0][0] >= BURNS]


def where(at):
    return "({:.0f}, {:.0f}, {:.0f}) m".format(*(at / METRE))


def told(kind, found, eyes):
    """Of each name the worst in words, and how many more there are. `found` holds (name, from, to, how often, where)."""
    lines, by = [], collections.defaultdict(list)
    for one in found:
        by[one[0]].append(one)
    for name, those in sorted(by.items(), key=lambda b: -len(b[1])):
        _, first, last, count, at = max(those, key=lambda f: (f[3], f[2] - f[1]))
        eye = eyes[np.abs(eyes[:, 0] - first).argmin(), 1:4] if len(eyes) else at + 1e6
        own = " (the camera is on it)" if np.linalg.norm(eye - at) < 4 * METRE else ""
        more = f", and {len(those) - 1} more like it" if len(those) > 1 else ""
        lines.append(f"{kind}: {name}{own}, {f'{count} times ' if count else ''}from {first:.1f} to {last:.1f} s, at {where(at)}{more}")
    return lines


def find(record):
    about, ways, gone, bodies, lights, eyes = read(record)
    fro, down = [], []
    for name, _, way in things(about, ways):
        fro += [(name, *one) for one in to_and_fro(way, DRIVES)]
    walkers = [("a body", np.array(way)) for way in bodies.values()]
    walkers += [("a figure", way) for way in figures(about, ways, gone)]
    for name, whole in walkers:
        for way in cut(whole, AWAY, 30):
            fro += [(name, *one) for one in to_and_fro(way, WALKS)]
            down += [(name, *one) for one in up_and_down(way, way[:, 4])]
    return (told("Goes to and fro", fro, eyes) + told("Lies down and gets up", down, eyes)
            + told("A light burns on without its fire", [("a light", *one) for one in burns_on(lights)], eyes))


def tries():
    """What it must find in a made-up record, and what it must leave alone. `watch.py --tries` asks."""
    import math, os, tempfile

    def at(x, y=0.0, z=0.0):
        return f"{x * METRE:.3f} {y * METRE:.3f} {z * METRE:.3f} 1 0 0 0 1 0"

    def body(one, x, high):
        limbs = ",".join(f"0 0 0 {x * METRE:.3f} {i / 11 * high * METRE:.3f} 0 0.2" for i in range(12))
        return f"K\t1 1 1\t{limbs}\t\t{one}\t"

    def car(one, name, x, z):
        return f"+\t{one}\t{at(x, 0, z)}\t14 5 7\t1 1 1\t0.00\tBlock\t\tSmoothPlastic\t{name}\t0"

    def lamp(x, off):
        return f"Y\tPointLight\t{x * METRE} 0 0 0 1 0 8 1.000 360.0\t1 1 1\t0\t{off}"

    lines = []
    for i in range(600):
        t = i / 10
        lines += [f"T\t{t:.2f}", f"C\t{at(-30)}"]
        # One backs away from a wall and drives into it again, one drives round a field, a third turns round twice.
        ways = [("1", "Stuck", 4 * math.sin(t * 0.8), 0), ("2", "Rounds", 40 * math.sin(t * 0.2), 100 + 40 * math.cos(t * 0.2)),
                ("3", "Twice", 30 * math.sin(t * 0.1), 50)]
        lines += [car(*way) if i == 0 else f"@\t{way[0]}\t{at(way[2], 0, way[3])}" for way in ways]
        # One lies down and gets up five times in two seconds, one ducks behind a wall and shoots over it, and of
        # one only the arms are seen.
        lines += [body("6", 240, 0.3 if i % 4 < 2 else 0.7)]
        lines += [body("4", 200, 0.4 if 100 <= i < 140 and i % 4 < 2 else 1.8), body("5", 220, 1.0 if i % 40 < 20 else 1.8)]
        # One lamp has lost its fire, one still has it, one goes out soon after.
        lines += [lamp(300, 1), lamp(320, 0)] + [lamp(340, 1)] * (i < 30)
    with tempfile.NamedTemporaryFile("w", suffix=".seen", delete=False) as f:
        f.write("\n".join(lines))
    said = find(f.name)
    os.remove(f.name)
    wants = ["Goes to and fro: Stuck", "Lies down and gets up: a body", "A light burns on without its fire: a light, from 0.0 to 59.9 s, at (300"]
    wrong = [f"a watch over a while: {want}? No." for want in wants if not any(line.startswith(want) for line in said)]
    return wrong + [f"a watch over a while cries: {line}" for line in said if not any(line.startswith(want) for want in wants) or "more like it" in line]
