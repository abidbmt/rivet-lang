#!/usr/bin/env python3
"""One soldier in a movement, drawn from every side, so that nobody shows a movement that they have seen from one side only.

    python3 tools/sides.py run@0.6                         one moment of the run: from the front, the right, behind, the left, above
    python3 tools/sides.py run@0.4,0.5,0.6 dive@0.2,0.4    several moments, in seconds after the movement began, a row for each
    python3 tools/sides.py --sides right,above dies@0.3    from these sides only
    python3 tools/sides.py --near 1.6 aim@0.5              the eye so many metres away, 3 without it
    python3 tools/sides.py --again kneel@1                 other pictures of the play before, without playing it anew

The movements are in `tools/watch/farm-sides.rivet`, in which one player does each of them and another looks on. The pictures
are in `--out`, /tmp/sides without it, and `sheet.jpg` there shows all of them. It says NO for what the drawer didn't find.

A side is his own: `right` looks at his right side, wherever he looks then. While he turns it goes by where he is going to look.
Look at every picture at full size, and at each for these: does the rifle or an arm go through a body, are the feet where the
weight is, could a person stand so. A picture shows a tenth of a second, so a jump between two of them can be their distance.
"""
import argparse, math, os, re, subprocess, sys

from PIL import Image, ImageDraw, ImageFont

import watch
sys.path.append(watch.HERE)
import look

STUD = 0.28  # metres
SIDES = {"front": (0, 0.35), "right": (-90, 0.35), "behind": (180, 0.35), "left": (90, 0.35), "above": (180, 1.1)}  # round him, up
AIMS = 0.95  # metres over the ground: where the eye looks
WIDE, HIGH = 480, 480


def does(play):
    """Each movement of the play: its name, and where he looks, in degrees."""
    return [(name, float((re.search(r"yaw: (-?[\d.]+)", rest) or [0, 0])[1]))
            for name, rest in re.findall(r'^\s*Does\(name: "([^"]+)"(.*)\),$', open(play).read(), re.M)]


def read(record, names):
    """When each movement begins, and where he is at each moment."""
    begins, places, now, last = {}, [], 0, None
    for line in open(record, errors="replace"):
        if line[0] == "T":
            now = float(line.split("\t")[1])
        elif line[0] in "+@":
            at = line.split("\t")[2].split()
            if len(at) < 3:
                continue
            x, y, z = map(float, at[:3])
            if abs(y + 400) < 0.01:
                places.append((now, x * STUD, z * STUD))
            elif abs(y + 300) < 0.01 and 1 <= round(x) <= len(names) and round(x) != last:
                last = round(x)
                begins[names[last - 1]] = now
    return begins, places


def draw(files, record, views, out):
    """Three drawers side by side, and what they didn't find."""
    program, runs = look.program(), []
    for k in range(3):
        if some := views[k::3]:
            asked = f"{record}.views{k}"
            with open(asked, "w") as f:
                f.write("\n".join(some) + "\n")
            runs.append(subprocess.Popen([program, files, record, out, str(WIDE), str(HIGH), asked], stdout=subprocess.PIPE,
                                         stderr=subprocess.STDOUT, text=True))
    missing = set()
    for run in runs:
        said = run.communicate()[0]
        if run.returncode:
            sys.exit(said[-2000:])
        missing |= {line for line in said.splitlines() if line.startswith("missing")}
    return sorted(missing)


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("moments", nargs="+", help="run@0.4,0.6")
    ask.add_argument("--sides", default=",".join(SIDES))
    ask.add_argument("--near", type=float, default=3)
    ask.add_argument("--out", default="/tmp/sides")
    ask.add_argument("--again", action="store_true")
    ask = ask.parse_args()
    game, play = os.path.join(watch.ROOT, "examples/farm"), os.path.join(watch.HERE, "farm-sides.rivet")
    known, sides = dict(does(play)), ask.sides.split(",")
    wanted = [(name, float(after)) for one in ask.moments for name, _, at in [one.partition("@")] for after in (at or "0.5").split(",")]
    for name in {name for name, _ in wanted} - set(known):
        sys.exit(f"no movement {name}: there are {', '.join(known)}")
    for side in set(sides) - set(SIDES):
        sys.exit(f"no side {side}: there are {', '.join(SIDES)}")

    os.makedirs(ask.out, exist_ok=True)
    watch.CACHE = os.path.join(watch.CACHE, "sides")
    os.makedirs(watch.CACHE, exist_ok=True)
    folder = os.path.join(watch.CACHE, "farm")
    record, bare = folder + ".seen", folder + ".bare"
    if not ask.again:
        said = watch.play_it(watch.copy_of(game, play, 42), record)
        if not os.path.exists(record) or not os.path.getsize(record):
            sys.exit("the play didn't run:\n" + said[-3000:])
        # From outside, whose record it is has no head, but a white shell for their shadow. They only look on: they aren't drawn.
        with open(bare, "w") as f:
            f.writelines(line for line in open(record, errors="replace")
                         if not (line[0] == "J" and re.search(r"MeshMine|MeshShell|Kit/hands", line[:90])))

    begins, places = read(record, list(known))
    views = []
    for name, after in wanted:
        if name not in begins:
            sys.exit(f"{name} didn't begin in the play")
        now = begins[name] + after
        x, z = [place for place in places if place[0] <= now][-1][1:]
        for side in sides:
            round_him, up = SIDES[side]
            way, flat = math.radians(known[name] + round_him), ask.near * math.cos(up)
            eye = (x - math.sin(way) * flat, AIMS + ask.near * math.sin(up), z - math.cos(way) * flat)
            views.append(f"{name}{after:g}-{side} {now + 0.001:.3f} " + " ".join(f"{a / STUD:.3f}" for a in (*eye, x, AIMS, z)) + " 48")

    files = folder + ".files"
    with open(files, "w") as f:
        f.write(look.files(watch.homes(folder), watch.models(folder)))
    missing = draw(files, bare, views, ask.out)

    sheet = Image.new("RGB", (WIDE * len(sides), (HIGH + 28) * len(wanted)), (20, 20, 20))
    pen, letters = ImageDraw.Draw(sheet), ImageFont.load_default(18)
    for row, (name, after) in enumerate(wanted):
        for column, side in enumerate(sides):
            x, y = column * WIDE, row * (HIGH + 28)
            pen.text((x + 8, y + 3), f"{name} {after:g} s, {side}", fill="white", font=letters)
            sheet.paste(Image.open(f"{ask.out}/{name}{after:g}-{side}.jpg").resize((WIDE, HIGH)), (x, y + 28))
    sheet.save(ask.out + "/sheet.jpg", quality=88)
    for line in missing:
        print("  NO  " + line)
    print(f"{len(views)} pictures: {ask.out}/sheet.jpg")
    sys.exit(bool(missing))


if __name__ == "__main__":
    main()
