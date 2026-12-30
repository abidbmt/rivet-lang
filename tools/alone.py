#!/usr/bin/env python3
"""One thing of a game alone, moving and from its hard sides, in about half a minute.

    python3 tools/alone.py examples/farm                    what there is: each name, how many, how large the largest is
    python3 tools/alone.py examples/farm hedgea /tmp/hedge  `/tmp/hedge.jpg`, a sheet of eight views, and `/tmp/hedge.mp4`,
                                                            the thing as it moves while one walks once around it
    python3 tools/alone.py examples/farm '^man$' /tmp/lies --which 2 --play tools/watch/farm-lies.rivet --from 13
    python3 tools/alone.py examples/farm flies /tmp/smoke --play tools/watch/farm-lies.rivet --from 13 --seconds 2

The name is that of an Instance on a player's side, or a piece of it, small or large letters. Of several the one nearest to the
player is taken; `--which 2` takes the next one, `--count 5` five of them. What is there only after something happened needs a
play that lets it happen: a file like those in `watch/`, and `--from`, the second at which to look. `flies` is the first puff
from then on, of smoke, dust or sparks, wherever the game keeps what makes it, filmed at
a third of its speed, and `--studs` says how large it gets.

The game runs on Rivet's stand-in server and the thing is drawn by `look/`, in the game's own light and on its ground, or on a
grey floor where a game has none. A post as tall as a man (1.80 m) stands beside it. The views are those in which our things
failed most often: against a low sun, from behind, far away, in a dark room. Look at each of them before you show a new thing
to anybody.

What it doesn't tell: how the thing looks beside the others, and what a game leaves out of it far away. That goes by where the
player stands, and here they stay where the game puts them.
"""
import argparse, json, math, os, re, shutil, subprocess, sys

TOOLS = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [TOOLS, os.path.join(TOOLS, "watch")]

from PIL import Image, ImageDraw, ImageFont  # noqa: E402

import look, watch  # noqa: E402

RATE = 20  # looks a second in the record, and pictures a second in the film
WIDE, HIGH = 800, 450
MAN = 1.8 / 0.28
FLOOR = "0.52 0.52 0.50"


def recorded(ask, name):
    """What the player's side held of the thing, from the start of the play until its end."""
    os.environ["WATCH_ALONE"] = json.dumps({"name": name, "which": ask.which, "count": ask.count, "from": ask.start})
    watch.CACHE = os.path.join(watch.CACHE, f"alone-{os.getpid()}")
    os.makedirs(watch.CACHE)
    game = os.path.abspath(ask.game)
    # A puff may come some seconds after the one asked for.
    folder = watch.copy_of(game, ask.play, math.ceil(ask.start + ask.seconds) + (6 if name == "flies" else 1))
    said = watch.play_it(folder, folder + ".seen")
    if not os.path.exists(folder + ".seen") or os.path.getsize(folder + ".seen") == 0:
        sys.exit("the player's side didn't run:\n" + "\n".join(line for line in said.splitlines() if "warning" not in line)[-3000:])
    return folder


def listed(record, start):
    """The things that show at that second. Those whose names differ in a number alone are one line."""
    now, rows, kept = 0.0, [], []
    for line in open(record, errors="replace"):
        kind, *rest = line.rstrip("\n").split("\t")
        if kind == "T":
            now = float(rest[0])
        elif kind == "N" and now > start:
            break
        elif kind == "N":
            rows = []
        elif kind == "n":
            rows.append(rest)
    alike = {}
    for count, size, path, name, kind in rows:
        size = [float(v) for v in size.split()]
        if max(size):
            path, name = (re.sub(r"\.?\d+$", "", one) for one in (path, name))
            one = alike.setdefault((path, name, kind), [0, size])
            one[0] += int(count)
            one[1] = max(one[1], size, key=max)
    for (path, name, kind), (count, size) in sorted(alike.items(), key=lambda one: (one[0][0], -one[1][0], one[0][1])):
        print(f"{count:>5}  {name:24} {'  x '.join(f'{v:.1f}' for v in size):>24} studs  {kind:16} {path}")


class Seen:
    """The record of one thing: its lines, the light it stood in, where its middle was in each look, and how large it was."""

    def __init__(self, record, start, seconds):
        self.lines = [line.rstrip("\n") for line in open(record, errors="replace")]
        now, self.name, self.light, self.ground, self.boxes, self.faces = 0.0, None, "", False, [], None
        for line in self.lines:
            kind, *rest = line.split("\t")
            if kind == "T":
                now = float(rest[0])
            elif kind == "Z":
                self.light = rest[0]
            elif kind == "H":
                self.ground = True
            elif kind == "b":
                self.name = self.name or rest[1]
                if self.name == "flies" and not self.boxes:
                    start = now
                if start - 0.01 <= now <= start + seconds + 0.01:
                    self.faces = self.faces or [float(v) for v in rest[2].split()]
                    n = [float(v) for v in rest[0].split()]
                    self.boxes.append((now, [(a + b) / 2 for a, b in zip(n[:3], n[3:])], [b - a for a, b in zip(n[:3], n[3:])]))
        self.end = now

    def size(self):
        return [max(size[k] for _, _, size in self.boxes) for k in range(3)]

    def lowest(self):
        return min(at[1] - size[1] / 2 for _, at, size in self.boxes)

    def middle(self, second):
        """Where it is then, evened over half a second, so that whoever films it has a calm hand."""
        # What is drawn is the first look from that second on.
        shown = next((now for now, _, _ in self.boxes if now >= second), self.boxes[-1][0])
        near = [at for now, at, _ in self.boxes if abs(now - shown) <= 0.26]
        return [sum(at[k] for at in near) / len(near) for k in range(3)]

    def lit(self, light, more):
        """The same with another light, and with more things around it."""
        out = []
        for line in self.lines:
            kind = line.split("\t", 1)[0]
            if kind in "Znb!":
                continue
            out.append(line)
            if kind == "T":
                if len(out) == 1 or not any(one.startswith("Z") for one in out[:4]):
                    out.append("Z\t" + light)
                    out += [one for one in more if one[0] == "+"]
                out += [one for one in more if one[0] == "Y"]
        return "\n".join(out) + "\n"


def with_light(light, **new):
    said = [one.split("=", 1) for one in light.split(";")]
    said = [[name, new.get(name.replace(".", "_"), value)] for name, value in said]
    return ";".join("=".join(one) for one in said)


def block(id, at, size, color, material="SmoothPlastic"):
    where = "{:.3f} {:.3f} {:.3f} 1 0 0 0 1 0".format(*at)
    return "\t".join(["+", str(id), where, "{:.3f} {:.3f} {:.3f}".format(*size), color, "0.00", "Block", material, "", "1", "", "", "0.00"])


def turned(sun, up):
    """The sun's direction, brought down to so many degrees over the ground."""
    flat = math.hypot(sun[0], sun[2]) or 1
    return [sun[0] / flat * math.cos(math.radians(up)), math.sin(math.radians(up)), sun[2] / flat * math.cos(math.radians(up))]


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("name", nargs="?")
    ask.add_argument("out", nargs="?", help="where to write, without an ending")
    ask.add_argument("--which", type=int, default=1)
    ask.add_argument("--count", type=int, default=1)
    ask.add_argument("--play", help="a file like those in tools/watch")
    ask.add_argument("--from", type=float, default=1, dest="start", help="the second of the play at which to look")
    ask.add_argument("--seconds", type=float, default=4, help="how long the film is")
    ask.add_argument("--turn", type=float, default=0, help="begin so many degrees further round")
    ask.add_argument("--studs", type=float, default=0, help="how large the thing is, where it has no size")
    ask = ask.parse_args()
    if ask.name and not ask.out:
        ask.error("where to write? name a file after the thing, without an ending")
    folder = recorded(ask, ask.name)
    record = folder + ".seen"
    try:
        if not ask.name:
            return listed(record, ask.start)
        draw(ask, Seen(record, ask.start, ask.seconds), folder)
    finally:
        shutil.rmtree(watch.CACHE, ignore_errors=True)


def draw(ask, seen, folder):
    if not seen.boxes:
        sys.exit(f"nothing shows whose name has {ask.name!r} in it from second {ask.start:g} on: "
                 f"`python3 tools/alone.py {ask.game} --from {ask.start:g}` lists what does")
    flies = ask.name == "flies"
    if flies:
        # A puff begins when it is let go, and shows best a moment later.
        ask.start, ask.studs = seen.boxes[0][0], ask.studs or 4
    last = min(ask.start + ask.seconds, seen.end)
    shown_at = ask.start + (min(0.12, last - ask.start) if flies else (last - ask.start) / 2)
    middle, size = seen.middle(shown_at + 0.001), [max(v, ask.studs) for v in seen.size()]
    foot = middle[1] - size[1] / 2 if seen.ground else seen.lowest()
    # A ball around it, and how far one stands off so that it fills most of the picture.
    ball = max(math.hypot(*size) / 2, 0.3)
    off = ball / math.sin(math.radians(20)) * 0.82
    sun = [float(v) for v in re.search(r"(?:^|;)Sun=([^;]*)", seen.light)[1].split()]
    low = turned(sun, 9)
    # The side to begin with: the front of a body, or the sun over the shoulder. A thing that is flat shows its wide side.
    ahead = [low[0], low[2]]
    if max(size[0], size[2]) > 1.4 * min(size[0], size[2]):
        ahead = [math.copysign(1, sun[0] or 1), 0.0] if size[2] > size[0] else [0.0, math.copysign(1, sun[2] or 1)]
    ahead = seen.faces or ahead
    front = math.atan2(ahead[1], ahead[0]) + math.radians(ask.turn)
    floor = foot - 0.5
    wide = max(4000, ball * 60)
    post_at = front + math.radians(100)
    post = [middle[0] + math.cos(post_at) * (max(size[0], size[2]) / 2 + 1.5), foot + MAN / 2, middle[2] + math.sin(post_at) * (max(size[0], size[2]) / 2 + 1.5)]
    around, post = [], block("post", post, (0.35, MAN, 0.35), "0.75 0.30 0.10")
    if not seen.ground:
        around.append(block("floor", (middle[0], floor, middle[2]), (wide, 1, wide), FLOOR))

    room = max(ball * 5, 30)
    dark = "0.030 0.030 0.034"
    walls = [block(f"wall{k}", (middle[0] + x * room, foot + room / 2, middle[2] + z * room), (1 if x else 2 * room, room, 1 if z else 2 * room), "0.30 0.29 0.28")
             for k, (x, z) in enumerate(((1, 0), (-1, 0), (0, 1), (0, -1)))]
    walls.append(block("ceiling", (middle[0], foot + room, middle[2]), (2 * room, 1, 2 * room), "0.30 0.29 0.28"))
    lamp = [middle[0] + math.cos(front + 1) * ball * 2.4, foot + size[1] + ball * 1.2, middle[2] + math.sin(front + 1) * ball * 2.4]
    lamp = "Y\tPointLight\t{:.3f} {:.3f} {:.3f} 0 -1 0 {:.2f} 1.0 0\t1.000 0.860 0.700\t1".format(*lamp, max(ball * 6, 16))

    def view(turn, up=16, far=1.0, sees=40, second=shown_at):
        """A camera on a circle around it: how far from the front, how high, how many times as far."""
        middle = seen.middle(second + 0.001)
        at, high = front + math.radians(turn), math.radians(up)
        eye = [middle[0] + math.cos(at) * math.cos(high) * off * far, middle[1] + math.sin(high) * off * far, middle[2] + math.sin(at) * math.cos(high) * off * far]
        eye[1] = max(eye[1], middle[1] - size[1] / 2 + 0.4)
        return " ".join(f"{v:.3f}" for v in (*eye, *middle, sees))

    sun_at = math.degrees(math.atan2(low[2], low[0]) - front)
    # Far away, but not where the game's own fog hides everything.
    fog = re.search(r"(?:^|;)FogEnd=([^;]*)", seen.light)
    distance = min(700, round(float(fog[1]) * 0.6)) if fog else 700
    scope = math.degrees(2 * math.atan(ball * 1.3 / distance))
    lights = {
        "day": (seen.light, around),
        "low": (with_light(seen.light, Sun="{:.5f} {:.5f} {:.5f}".format(*low)), around),
        "dark": (with_light(seen.light, Sun="0 -1 0", Brightness="0", Ambient=dark, OutdoorAmbient=dark, EnvironmentDiffuseScale="0",
                            EnvironmentSpecularScale="0", Atmosphere_Density="0", Atmosphere_Haze="0", Atmosphere_Glare="0"), around + walls + [lamp]),
    }
    views = [("day", "in the game's own light", view(25)), ("day", "from behind", view(205)), ("day", "from above", view(25, 65)),
             ("day", "from the ground, close", view(-30, 3, 0.6)), ("low", "against a low sun", view(sun_at + 180, 5)),
             ("low", "with a low sun behind you", view(sun_at, 5)), ("day", f"{distance} studs away, through a scope", view(25, 4, distance / off, max(scope, 1))),
             ("dark", "in a dark room, one lamp", view(25))]

    files = folder + ".files"
    with open(files, "w") as f:
        f.write(look.files(watch.homes(folder), watch.models(folder)))
    program, running, out = look.program(), [], folder + ".out"
    os.makedirs(out)
    looks = 60 if flies else RATE
    frames = max(int((last - ask.start) * looks), 1)

    def drawn(name, light, more, wanted, wide, high):
        path = f"{folder}.{name}"
        with open(path, "w") as f:
            f.write(seen.lit(light, more))
        with open(path + ".views", "w") as f:
            f.write("\n".join(wanted) + "\n")
        running.append(subprocess.Popen([program, files, path, out, str(wide), str(high), path + ".views"], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True))

    for name, (light, more) in lights.items():
        drawn(name, light, [*more, post], [f"{k} {shown_at + 0.001:.3f} {at}" for k, (lit, _, at) in enumerate(views) if lit == name], WIDE, HIGH)
    # In the film the post would stand before it once a round.
    turn = [(ask.start + k / looks, 25 + 360 * k / frames) for k in range(frames)]
    turn = [f"f{k:05} {second + 0.001:.3f} {view(at, 12, second=second)}" for k, (second, at) in enumerate(turn)]
    for k in range(2):
        drawn(f"film{k}", seen.light, around, turn[k::2], 960, 540)
    missing = set()
    for one in running:
        said, _ = one.communicate()
        if one.returncode:
            sys.exit("tools/look stopped:\n" + said)
        missing |= {line.split("\t")[3] for line in said.splitlines() if line.startswith("missing")} - {"SmoothPlastic"}

    sheet = Image.new("RGB", (WIDE * 2, (HIGH + 34) * 4), (24, 24, 24))
    pen, letters = ImageDraw.Draw(sheet), ImageFont.load_default(22)
    for k, (_, name, _) in enumerate(views):
        x, y = k % 2 * WIDE, k // 2 * (HIGH + 34)
        pen.text((x + 10, y + 4), name, fill=(235, 235, 235), font=letters)
        sheet.paste(Image.open(f"{out}/{k}.jpg"), (x, y + 34))
    sheet.save(ask.out + ".jpg", quality=90)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(RATE), "-i", f"{out}/f%05d.jpg", "-c:v", "libx264", "-crf", "18", "-preset", "veryfast",
                    "-pix_fmt", "yuv420p", "-movflags", "+faststart", ask.out + ".mp4"], check=True)
    print(f"{seen.name}: {size[0]:.1f} x {size[1]:.1f} x {size[2]:.1f} studs. {ask.out}.jpg and {ask.out}.mp4, {frames / RATE:.1f} s"
          + (", at a third of its speed" if flies else ""))
    if missing:
        print("drawn without a picture that only Roblox has: " + ", ".join(sorted(missing)))


if __name__ == "__main__":
    main()
