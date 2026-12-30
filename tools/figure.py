#!/usr/bin/env python3
"""Film how another player's soldier moves, alone and from any side, to lay it beside films of real people.

    python3 tools/figure.py examples/farm /tmp/crawl --play others --move crawl --side 90 --side 20
    python3 tools/figure.py examples/farm /tmp/crawl --record /tmp/farm.seen --move crawl     # one recorded before, at once

The game runs on Rivet's stand-in server, as in `senses.py`, and the soldier's joints are written down sixty times a second.
This draws them as a figure with a rifle: /tmp/crawl-90.mp4 and /tmp/crawl-20.mp4, sixty pictures a second. Marks on the
ground lie 25 cm apart. `--side 90` looks at his left side, 0 at his face, -90 at his right side and 180 at his back.
`--move` is what the play names the world while he does it, and `--long` keeps the first seconds of it.

It isn't how he looks in Roblox: no clothes, no face, no light. It shows only where his body is, and that exactly, which a
film from the game can't: there grass, a wall or your own arms stand before him.
"""
import argparse, math, os, shutil, subprocess, sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import senses
import watch

STUD, RATE = senses.STUD, 60
HAS = ["Hips", "Belly", "Chest", "Neck", "Head", *(s + part for s in "LR" for part in ("Arm", "Fore", "Hand", "Thigh", "Shin", "Foot", "Toe"))]
HAS += ["Gun", "Muzzle"]
AT = {name: k for k, name in enumerate(HAS)}
# From joint to joint, and how thick in metres.
LIMBS = [("Hips", "Belly", .14), ("Belly", "Chest", .14), ("Chest", "Neck", .11)]
LIMBS += [(s + a, s + b, thick) for s in "LR" for a, b, thick in (
    ("Arm", "Fore", .055), ("Fore", "Hand", .042), ("Thigh", "Shin", .08), ("Shin", "Foot", .055), ("Foot", "Toe", .045))]
LIMBS += [("Neck", "Head", .06), ("LArm", "RArm", .07), ("LThigh", "RThigh", .10)]
WIDE, HIGHEST, FINE = 640, 720, 2


def recorded(game, play, seconds):
    """The file of a new recording of the game."""
    watch.CACHE = os.path.join(watch.CACHE, f"figure-{os.getpid()}")
    os.makedirs(watch.CACHE, exist_ok=True)
    os.environ["WATCH_BY"] = "senses.luau"
    folder = watch.copy_of(game, play, seconds)
    said = watch.play_it(folder, folder + ".seen")
    if not os.path.exists(folder + ".seen") or os.path.getsize(folder + ".seen") == 0:
        sys.exit("the player's side didn't run:\n" + "\n".join(line for line in said.splitlines() if "warning" not in line)[-3000:])
    return folder + ".seen"


def moved(record, move):
    """The joints of the one who was seen longest, in every frame of the first time he does the move. Who looks on may see
    their own body too: its head is where their eye is, so it isn't meant."""
    names, called, bodies, eyes, frame = {}, {}, {}, {}, 0
    for line in open(record, errors="replace"):
        kind, *rest = line.rstrip("\n").split("\t")
        if kind == "T":
            frame = int(rest[0])
        elif kind == "E":
            called[frame] = rest[3]
            eyes[frame] = np.array(rest[0].split(), float) * STUD
        elif kind == "N":
            names[rest[0]] = rest[1].split(" ")
        elif kind == "J" and "LFoot" in names[rest[0]]:
            has, at = names[rest[0]], np.array(rest[1].split(), float).reshape(-1, 3) * STUD
            bodies.setdefault(rest[0], []).append((frame, at[[has.index(name) for name in HAS]]))
    for who, seen in list(bodies.items()):
        # Nor is one who never moves: a game keeps a body ready that nobody sees.
        still = np.ptp([joints[AT["Head"]] for _, joints in seen], axis=0).max() < 0.01
        if still or np.median([np.linalg.norm(joints[AT["Head"]] - eyes[frame]) for frame, joints in seen if frame in eyes] or [9]) < 0.6:
            del bodies[who]
    if not bodies:
        sys.exit("nobody was seen")
    his = max(bodies.values(), key=len)
    frames = [frame for frame, _ in his if called.get(frame) == move]
    if not frames:
        sys.exit(f"he never does {move!r}, only: {', '.join(dict.fromkeys(called.values()))}")
    last = next((frame for frame in frames if frame + 1 not in frames), frames[-1])
    return np.array([joints for frame, joints in his if frames[0] <= frame <= last])


def shade(colour, by):
    return tuple(round(max(0, min(255, part * by))) for part in colour)


def film(joints, side, out):
    """One film of him from one side. He stays in the middle, and the marks on the ground show how far he gets."""
    hips = joints[:, 0]
    across = np.median(joints[:, AT["RArm"]] - joints[:, AT["LArm"]], axis=0) * [1, 0, 1]
    across /= np.linalg.norm(across)
    ahead = np.array([across[2], 0, -across[0]])
    turned = math.radians(side)
    # From where one looks, and what lies to the right of the picture then.
    eye = ahead * math.cos(turned) - across * math.sin(turned)
    right = np.array([eye[2], 0, -eye[0]])
    floor = np.percentile(np.minimum(joints[:, AT["LToe"], 1], joints[:, AT["RToe"], 1]), 5) - 0.04
    middle = np.stack([np.convolve(np.pad(line, 45, "edge"), np.ones(91) / 91, "valid") for line in (joints[:, :-2].mean(axis=1) @ right, joints[:, :-2].mean(axis=1) @ eye)])
    tall = joints[:, :, 1].max() - floor + 0.55
    reach = max(np.abs(joints @ right - middle[0][:, None]).max() * 2 + 0.5, tall * WIDE / HIGHEST)
    high = round(WIDE * max(tall / reach, 0.35) / 2) * 2
    big = WIDE * FINE / reach
    ground = high * FINE - 0.13 * big - 20 * FINE
    down = 0.18  # one looks a little from above, so that near and far things on the ground lie apart

    ran = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{WIDE}x{high}", "-r", str(RATE),
                            "-i", "-", "-c:v", "libx264", "-preset", "veryfast", "-crf", "18", "-pix_fmt", "yuv420p", "-movflags", "+faststart", out],
                           stdin=subprocess.PIPE)
    for k, body in enumerate(joints):
        picture = Image.new("RGB", (WIDE * FINE, high * FINE), (226, 228, 226))
        pen = ImageDraw.Draw(picture)

        def at(point):
            near = point @ eye - middle[1][k]
            return (WIDE * FINE / 2 + (point @ right - middle[0][k]) * big, ground - (point[1] - floor) * big + near * down * big), near

        pen.rectangle([0, ground - 0.9 * down * big, WIDE * FINE, high * FINE], fill=(196, 194, 182))
        for mark in range(math.floor((middle[0][k] - reach / 2) * 4), math.ceil((middle[0][k] + reach / 2) * 4) + 1):
            x = WIDE * FINE / 2 + (mark / 4 - middle[0][k]) * big
            pen.line([x, ground - 0.9 * down * big, x, ground + (0.6 if mark % 4 == 0 else 0.3) * down * big], fill=(150, 147, 134), width=FINE)
        for name in HAS[:-2]:  # his shadow
            (x, y), _ = at(np.array([body[AT[name]][0], floor, body[AT[name]][2]]))
            pen.ellipse([x - 0.10 * big, y - 0.10 * down * big, x + 0.10 * big, y + 0.10 * down * big], fill=(176, 173, 160))

        pieces = [(body[AT[a]], body[AT[b]], thick, (96, 112, 92) if a[0] != "R" or a == "RThigh" and b == "LThigh" else (70, 84, 110))
                  for a, b, thick in LIMBS]
        gun = body[AT["Gun"]]
        points = (body[AT["Muzzle"]] - gun) / STUD
        pieces.append((gun - points * 0.36, gun + points * 0.2, .032, (52, 48, 46)))
        pieces.append((gun + points * 0.2, gun + points * 0.48, .014, (40, 40, 42)))
        up = body[AT["Head"]] - body[AT["Neck"]]
        skull = body[AT["Head"]] + up / (np.linalg.norm(up) + 1e-9) * 0.09
        pieces.append((skull, skull, .115, (150, 128, 108)))
        drawn = sorted(((*at(a), *at(b), thick, colour) for a, b, thick, colour in pieces), key=lambda one: one[1] + one[3])
        for (x, y), near, (u, v), far, thick, colour in drawn:
            colour = shade(colour, 1 + 0.5 * (near + far) / 2)
            for grow, tone in ((FINE * 1.5, shade(colour, 0.45)), (0, colour)):
                w = thick * big + grow
                pen.line([x, y, u, v], fill=tone, width=round(2 * w))
                for p, q in ((x, y), (u, v)):
                    pen.ellipse([p - w, q - w, p + w, q + w], fill=tone)
        ran.stdin.write(picture.resize((WIDE, high), Image.BILINEAR).tobytes())
    ran.stdin.close()
    if ran.wait() != 0:
        sys.exit("ffmpeg couldn't write " + out)


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("game")
    ask.add_argument("out", help="where to write, without an ending")
    ask.add_argument("--play", default="others", help="tools/watch/<game>-<name>.rivet, or a file")
    ask.add_argument("--move", required=True)
    ask.add_argument("--side", type=float, action="append")
    ask.add_argument("--long", type=float, default=8, help="seconds, 8 at most by default")
    ask.add_argument("--seconds", type=int, default=125, help="how long the play is")
    ask.add_argument("--record", help="use this recording if it is there, else keep the new one there")
    ask = ask.parse_args()
    game = os.path.abspath(ask.game)
    play = ask.play if os.path.exists(ask.play) else os.path.join(watch.HERE, f"{os.path.basename(game)}-{ask.play}.rivet")
    if not os.path.exists(play):
        sys.exit(f"no {os.path.relpath(play, watch.ROOT)}: write one, or name a file")
    record = ask.record
    if not record or not os.path.exists(record):
        made = recorded(game, play, ask.seconds)
        record = shutil.copy(made, record) if record else made
    joints = moved(record, ask.move)[: round(ask.long * RATE)]
    for side in ask.side or [90, 20]:
        out = f"{ask.out}-{side:g}.mp4"
        film(joints, side, out)
        print(f"{out}, {len(joints) / RATE:.1f} s")


if __name__ == "__main__":
    main()
