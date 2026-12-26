#!/usr/bin/env python3
"""Ours laid beside a real example: one film of both, at full speed and then at a quarter, and one sheet of pictures.

    python3 tools/beside.py out/cut performer.mkv@92-97 our-cut.mp4@0-1.5 --body
    python3 tools/beside.py out/cut performer.mkv@92-97 our-cut.mp4@0-6 --body --meet 94.2 3.1 --shown 1 0.25
    python3 tools/beside.py out/grass real-meadow.webm@10-16 farm.mp4@40-46
    python3 tools/beside.py out/dale photo.jpg farm-1105.jpg

The real one always comes first and stands on the left, or above on the sheet. A piece is a film with its seconds, or a picture.
It writes out/cut.mp4 and out/cut.jpg, and with --body also out/cut.json, every joint of both.

  --meet 94.2 3.1    the same moment in both, in each film's own seconds: a hit, a foot that comes down. Without it both start together
  --shown 1 0.25     how fast each film shows what happened: ours was already filmed at a quarter of the speed
  --part - 480,56,480,504    only this part of a film: x,y,width,height in its own pixels, or - for all of it
  --mirror ours      turn one round, where the two look to different sides
  --moments 12       how many pictures of each stand on the sheet
  --follow           the picture goes along with the body, for an example whose camera moves

--body finds the person in both, makes them equally tall, draws the body's lines on them, right side red and left side blue, and
lists where ours is farthest from the example, the worst first. Each picture is read twice, once by itself and once knowing the
picture before. Where the two disagree, or a joint jumps as no joint can, a line is thin and grey and left out of the numbers: at the
fastest moments, where a hand is a blur, look at the picture instead. It sees no sword and no rifle, and how far away a hand is, it guesses. The numbers are taken in
the picture, so they mean something only when both are seen from the same side.

The first --body fetches its reader into ~/.cache/rivet-beside, about 700 MB: MediaPipe and its model, both under Apache 2.0. It needs no
graphics card and takes about 15 seconds for 5 seconds of film. Two people in the picture: name the one you mean with --part.

An example without a free license is looked at and measured here, and neither it nor what this writes goes into the repository.
"""
import argparse
import hashlib
import json
import math
import os
import subprocess
import sys
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

CACHE = Path(os.environ.get("BESIDE_CACHE", "~/.cache/rivet-beside")).expanduser()
READER = "mediapipe==1.5.0"
MODEL = "https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_heavy/float16/1/pose_landmarker_heavy.task"
MODEL_IS = "64437af838a65d18e5ba7a0d39b465540069bc8aae8308de3e318aad31fcbc7b"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

RATE, SLOW, LONGEST = 30, 4, 30  # pictures a second, how much slower the second time, seconds of a piece
BAR = 48  # the dark line above the two, in pixels
SURE = 0.15  # two readings of one joint agree within this share of the trunk's length
HARDEST = 300  # trunks a second, each second: about 150 m/s2, more than a hand is turned round with in a cut
STILLS = (".jpg", ".jpeg", ".png", ".webp")

# The reader's own numbers for the joints; odd ones are the left side.
SHOULDER, ELBOW, WRIST, HIP, KNEE, ANKLE, TOE = (12, 11), (14, 13), (16, 15), (24, 23), (26, 25), (28, 27), (32, 31)
LINES = [(a[side], b[side], side) for side in (0, 1)
         for a, b in ((SHOULDER, ELBOW), (ELBOW, WRIST), (SHOULDER, HIP), (HIP, KNEE), (KNEE, ANKLE), (ANKLE, TOE))]
LINES += [(12, 11, 1), (24, 23, 1)]
COLOURS = ((255, 70, 60), (70, 190, 255))


class Piece:
    """One side: a film's seconds or a picture, and what is known of it."""

    def __init__(self, name, text, part, shown, mirrored):
        path, _, seconds = text.rpartition("@")
        if not path:
            path, seconds = text, ""
        if not os.path.isfile(path):
            sys.exit(f"There is no file {path}")
        self.name, self.path, self.shown, self.mirrored = name, path, shown, mirrored
        self.still = path.lower().endswith(STILLS)
        looked = json.loads(output("ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries",
                                   "stream=width,height,avg_frame_rate:format=duration", "-of", "json", path))
        stream = looked["streams"][0]
        self.part = part or (0, 0, stream["width"], stream["height"])
        if self.part[0] + self.part[2] > stream["width"] or self.part[1] + self.part[3] > stream["height"]:
            sys.exit(f"{path} is {stream['width']} by {stream['height']}: the part {self.part} reaches out of it")
        if self.still:
            self.start, self.end, self.rate = 0.0, 0.0, 1.0
        else:
            first, dash, last = seconds.partition("-")
            whole = float(looked["format"]["duration"])
            self.start, self.end = (float(first), min(float(last), whole)) if dash else (0.0, whole)
            if not 0 < self.end - self.start <= LONGEST:
                sys.exit(f"{text}: give a piece of at most {LONGEST} seconds, as film.mp4@12-17. The film has {whole:.1f}")
            over, under = map(int, stream["avg_frame_rate"].split("/"))
            self.rate = min(over / under, 60)
        self.meet = self.start
        self.body = None

    def moment(self, second):
        """A second of the film, as seconds of what happened, from the moment where both meet."""
        return (second - self.meet) * self.shown

    def picture_at(self, moment, count):
        """Which of its pictures shows a moment; the first or the last beyond its ends."""
        return min(max(int((moment / self.shown + self.meet - self.start) * self.rate + 1e-6), 0), count - 1)

    def pictures(self, look, width, height):
        """Its pictures one after another, as arrays, each `width` by `height` after `look`, a filter of ffmpeg's."""
        import numpy
        x, y, w, h = self.part
        how = f"crop={w}:{h}:{x}:{y}" + (",hflip" if self.mirrored else "")
        if not self.still:
            how += f",fps={self.rate}"
        cut = [] if self.still else ["-ss", str(self.start), "-t", str(self.end - self.start)]
        ran = subprocess.Popen(["ffmpeg", "-v", "error", *cut, "-i", self.path, "-vf", f"{how},{look}", "-f", "rawvideo",
                                "-pix_fmt", "rgb24", "-"], stdout=subprocess.PIPE)
        size = width * height * 3
        while len(data := ran.stdout.read(size)) == size:
            yield numpy.frombuffer(data, numpy.uint8).reshape(height, width, 3)
        if ran.wait() != 0:
            sys.exit(f"ffmpeg couldn't read {self.path}")


def output(*command):
    ran = subprocess.run(command, capture_output=True, text=True)
    if ran.returncode != 0:
        sys.exit(f"{command[0]} failed:\n{ran.stderr[-1500:]}")
    return ran.stdout


# Reading the body

def reader():
    """The Python that has the reader, fetched the first time."""
    python = CACHE / "venv/bin/python"
    if not (CACHE / "venv/ready").exists():
        print("Fetching the reader of bodies, once, about a minute", file=sys.stderr)
        output(sys.executable, "-m", "venv", str(CACHE / "venv"))
        output(str(python), "-m", "pip", "-q", "install", READER)
        (CACHE / "venv/ready").touch()
    model = CACHE / "pose.task"
    if not model.exists():
        data = urllib.request.urlopen(MODEL, timeout=120).read()
        if hashlib.sha256(data).hexdigest() != MODEL_IS:
            sys.exit(f"{MODEL} is no longer the file this was tried with")
        model.write_bytes(data)
    return python


def read(piece):
    """Where each joint is in each picture of the piece, with whether both readings agree. Kept, so it is read once."""
    x, y, width, height = piece.part
    asked = [str(Path(piece.path).resolve()), os.path.getmtime(piece.path), piece.start, piece.end, piece.part, piece.mirrored,
             piece.rate, READER]
    kept = CACHE / "read" / (hashlib.sha256(json.dumps(asked).encode()).hexdigest()[:20] + ".json")
    if not kept.exists():
        kept.parent.mkdir(parents=True, exist_ok=True)
        python = reader()
        ran = subprocess.Popen([str(python), __file__, "--read", str(CACHE / "pose.task"), str(width), str(height), str(piece.rate)],
                               stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
        with ThreadPoolExecutor(2) as both:
            said, wrong = both.submit(ran.stdout.read), both.submit(ran.stderr.read)
            try:
                for picture in piece.pictures("null", width, height):
                    ran.stdin.write(picture.tobytes())
                ran.stdin.close()
            except BrokenPipeError:
                pass
        if ran.wait() != 0:
            text = wrong.result().decode()
            if "libEGL" in text or "libGLES" in text:
                sys.exit("The reader needs two libraries of the system: apt-get install -y libegl1 libgles2")
            sys.exit(f"The reader failed:\n{text[-1500:]}")
        kept.write_bytes(said.result())
    body = json.loads(kept.read_text())
    doubt_jumps(body, 1 / piece.rate * piece.shown)
    return body


def doubt_jumps(body, step):
    """Both readings can agree on a wrong place. A joint that leaves the way between its neighbours faster than any hand can is
    unsure too: the farthest first, since it also pulls its neighbours' ways aside."""
    trunks = sorted(math.dist(between(j[11], j[12]), between(j[23], j[24])) for j in body if j)
    if not trunks:
        return
    trunk = max(trunks[len(trunks) // 2], 1)
    for joint in range(11, 33):
        known = [k for k, joints in enumerate(body) if joints and sure(joints[joint])]
        while len(known) > 2:
            worst, where = 0, 0
            for before, now, after in zip(known, known[1:], known[2:]):
                share = (now - before) / (after - before)
                way = [body[before][joint][i] * (1 - share) + body[after][joint][i] * share for i in (0, 1)]
                seconds = (now - before) * (after - now) * step * step  # squared: how far one gets grows with it
                off = math.dist(way, body[now][joint][:2]) / trunk / max(SURE, HARDEST / 2 * seconds)
                if off > worst:
                    worst, where = off, now
            if worst <= 1:
                break
            body[where][joint][2] = 9
            known.remove(where)
        # Beside a jump the reader is on its way to the wrong place or back: those pictures were up to 18 cm off, unmarked.
        for jump in [k for k, joints in enumerate(body) if joints and joints[joint][2] == 9]:
            for near in range(max(0, jump - round(0.045 / step)), min(len(body), jump + round(0.045 / step) + 1)):
                if body[near]:
                    body[near][joint][2] = max(body[near][joint][2], 1)


def read_from_stdin(model, width, height, rate):
    """Runs in the reader's own Python: pictures come in, joints go out."""
    import mediapipe
    import numpy
    from mediapipe.tasks.python import BaseOptions, vision

    def made(mode, people):
        return vision.PoseLandmarker.create_from_options(vision.PoseLandmarkerOptions(
            base_options=BaseOptions(model_asset_path=model), running_mode=mode, num_poses=people))

    knowing, alone = made(vision.RunningMode.VIDEO, 1), made(vision.RunningMode.IMAGE, 3)
    found = []
    while len(data := sys.stdin.buffer.read(width * height * 3)) == width * height * 3:
        picture = mediapipe.Image(image_format=mediapipe.ImageFormat.SRGB,
                                  data=numpy.frombuffer(data, numpy.uint8).reshape(height, width, 3).copy())
        first = knowing.detect_for_video(picture, round(len(found) * 1000 / rate)).pose_landmarks
        others = alone.detect(picture).pose_landmarks
        if not first or not others:
            found.append(None)
            continue
        one = numpy.array([[joint.x * width, joint.y * height] for joint in first[0]])
        same = min((numpy.array([[joint.x * width, joint.y * height] for joint in other]) for other in others),
                   key=lambda other: numpy.abs(other - one).sum())
        trunk = numpy.linalg.norm((one[11] + one[12] - one[23] - one[24]) / 2)
        apart = numpy.linalg.norm(one - same, axis=1) / max(trunk, 1)
        found.append([[round(float(x), 1), round(float(y), 1), round(float(off), 3)] for (x, y), off in zip(one, apart)])
    json.dump(found, sys.stdout)


def sure(joint):
    return joint[2] <= SURE


def between(a, b):
    return ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)


def height_of(body, name):
    """How tall the person stands, in pixels, from trunk and legs, which also holds while they crouch."""
    seen = []
    for joints in filter(None, body):
        if all(sure(joints[k]) for k in (*SHOULDER, *HIP, *KNEE, *ANKLE)):
            trunk = math.dist(between(joints[11], joints[12]), between(joints[23], joints[24]))
            legs = [math.dist(joints[HIP[s]][:2], joints[KNEE[s]][:2]) + math.dist(joints[KNEE[s]][:2], joints[ANKLE[s]][:2]) for s in (0, 1)]
            seen.append(trunk + max(legs))
    if len(seen) < max(3, len(body) // 10) and len(body) > 1 or not seen:
        sys.exit(f"No whole body found in {name}. Name the person's place with --part, or leave --body out")
    seen.sort()
    return seen[int(len(seen) * 0.9)] / 0.78  # from ankle to shoulder is 78 hundredths of a person


def measured(joints, tall):
    """What one picture says of the body, each as a share of its height or in degrees, and None where the reader isn't sure."""
    def all_sure(*which):
        return all(sure(joints[k]) for k in which)

    def bend(a, b, c):
        if not all_sure(a, b, c):
            return None
        first, second = (math.atan2(joints[k][1] - joints[b][1], joints[k][0] - joints[b][0]) for k in (a, c))
        turned = abs(math.degrees(first - second)) % 360
        return 180 - min(turned, 360 - turned)

    says = {}
    hips = between(joints[23], joints[24])
    for side, word in enumerate(("right", "left")):
        hand = all_sure(WRIST[side], *HIP)
        says[f"{word} hand over the hips, % of height"] = (hips[1] - joints[WRIST[side]][1]) / tall * 100 if hand else None
        says[f"{word} hand before the hips, % of height"] = (joints[WRIST[side]][0] - hips[0]) / tall * 100 if hand else None
        says[f"{word} elbow's bend, degrees"] = bend(SHOULDER[side], ELBOW[side], WRIST[side])
        says[f"{word} knee's bend, degrees"] = bend(HIP[side], KNEE[side], ANKLE[side])
    if all_sure(*SHOULDER, *HIP):
        chest = between(joints[11], joints[12])
        says["trunk's lean, degrees"] = math.degrees(math.atan2(chest[0] - hips[0], hips[1] - chest[1]))
    if all_sure(*ANKLE):
        says["feet apart, % of height"] = math.dist(joints[27][:2], joints[28][:2]) / tall * 100
        if all_sure(*HIP):
            says["hips over the feet, % of height"] = (max(joints[27][1], joints[28][1]) - hips[1]) / tall * 100
    return says


def differences(pieces, tall, moments):
    """Each thing that was measured, by how far ours is from the example on the middle one of the moments."""
    rows = {}
    for moment in moments:
        pair = [piece.body[piece.picture_at(moment, len(piece.body))] for piece in pieces]
        if None in pair:
            continue
        real, ours = (measured(joints, high) for joints, high in zip(pair, tall))
        for what in real:
            if real[what] is not None and ours.get(what) is not None:
                rows.setdefault(what, []).append((ours[what] - real[what], moment, real[what], ours[what]))
    listed = []
    for what, seen in rows.items():
        if len(seen) >= max(2, len(moments) // 4) or len(moments) == 1:
            middle = sorted(abs(row[0]) for row in seen)[len(seen) // 2]
            listed.append((middle, what, max(seen, key=lambda row: abs(row[0])), len(seen)))
    return sorted(listed, reverse=True)


# Drawing

def letters(size):
    from PIL import ImageFont
    return ImageFont.truetype(FONT, size)


def window(piece, tall, follow, wide, high):
    """How the piece is shown: its scale, and for each picture the corner of what is shown, in scaled pixels."""
    x0, x1, y0, y1 = [], [], [], []
    for joints in filter(None, piece.body):
        known = [joint for joint in joints if sure(joint)] or joints
        x0.append(min(j[0] for j in known)), x1.append(max(j[0] for j in known))
        y0.append(min(j[1] for j in known)), y1.append(max(j[1] for j in known))
    if follow:
        reach = max(b - a for a, b in zip(x0, x1)), max(b - a for a, b in zip(y0, y1))
    else:
        reach = max(x1) - min(x0), max(y1) - min(y0)
    room = [(side / tall) + 0.5 for side in reach]  # in heights, with a quarter of one free on each side for what is held
    return min(wide / room[0], high / room[1]), (x0, x1, y0, y1)


def corners(piece, follow, scale, box, wide, high):
    x0, x1, y0, y1 = box
    if not follow:
        corner = ((min(x0) + max(x1)) / 2 * scale - wide / 2, (min(y0) + max(y1)) / 2 * scale - high / 2)
        return [corner] * len(piece.body)
    middles, last = [], None
    for joints in piece.body:
        last = between(joints[23], joints[24]) if joints else last
        middles.append(last)
    first = next(middle for middle in middles if middle)
    middles = [middle or first for middle in middles]
    calm = max(1, round(piece.rate * 0.4))  # over so many pictures to each side, so that a step isn't lost in it
    level = []
    for k in range(len(middles)):
        near = middles[max(0, k - calm):k + calm + 1]
        level.append(tuple(sum(m[i] for m in near) / len(near) * scale - (wide, high)[i] / 2 for i in (0, 1)))
    return level


def shown(piece, scale, where, wide, high):
    """All pictures of a piece as they stand in the film, `wide` by `high`, with the body's lines on them."""
    import numpy
    from PIL import Image, ImageDraw
    full = [max(2, round(side * scale)) for side in piece.part[2:]]
    done = []
    for number, picture in enumerate(piece.pictures(f"scale={full[0]}:{full[1]}:flags=area", *full)):
        left, top = (round(value) for value in (where[min(number, len(where) - 1)] if where else ((full[0] - wide) / 2, (full[1] - high) / 2)))
        panel = numpy.full((high, wide, 3), 24, numpy.uint8)
        x, y = max(left, 0), max(top, 0)
        cut = picture[y:max(top + high, 0), x:max(left + wide, 0)]
        panel[y - top:y - top + cut.shape[0], x - left:x - left + cut.shape[1]] = cut
        joints = piece.body[number] if piece.body and number < len(piece.body) else None
        if joints:
            image = Image.fromarray(panel)
            draw = ImageDraw.Draw(image)
            for a, b, side in sorted(LINES, key=lambda line: sure(joints[line[0]]) and sure(joints[line[1]])):
                known = sure(joints[a]) and sure(joints[b])
                draw.line([(joints[k][i] * scale - (left, top)[i]) for k in (a, b) for i in (0, 1)],
                          fill=COLOURS[side] if known else (170, 170, 170), width=5 if known else 2)
            panel = numpy.asarray(image)
        done.append(panel)
    if not done:
        sys.exit(f"{piece.path} has no picture from {piece.start} s on")
    return done


def film(pieces, panels, out, wide, high, first, last):
    """Both beside each other, first as fast as it happened, then at a quarter of the speed."""
    import numpy
    from PIL import Image, ImageDraw
    across = wide * 2 + 8
    ran = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{across}x{high + BAR}", "-r", str(RATE),
                            "-i", "-", "-c:v", "libx264", "-preset", "veryfast", "-crf", "19", "-pix_fmt", "yuv420p", "-movflags", "+faststart",
                            f"{out}.mp4"], stdin=subprocess.PIPE)
    words = letters(20)
    for slower, said in ((1, "as fast as it happened"), (SLOW, "a quarter of the speed")):
        bar = Image.new("RGB", (across, BAR), (24, 24, 24))
        draw = ImageDraw.Draw(bar)
        draw.text((12, 12), pieces[0].name, font=words, fill="white")
        draw.text((wide + 20, 12), pieces[1].name, font=words, fill="white")
        draw.text((across - 12, 12), said, font=words, fill=(190, 190, 190), anchor="ra")
        whole = numpy.full((high + BAR, across, 3), 24, numpy.uint8)
        whole[:BAR] = numpy.asarray(bar)
        steps = max(1, round((last - first) * RATE * slower))
        for step in range(steps + RATE // 2):  # it rests half a second on its last picture
            moment = first + min(step, steps) / (RATE * slower)
            for side, (piece, pictures) in enumerate(zip(pieces, panels)):
                whole[BAR:, side * (wide + 8):side * (wide + 8) + wide] = pictures[piece.picture_at(moment, len(pictures))]
            ran.stdin.write(whole.tobytes())
    ran.stdin.close()
    if ran.wait() != 0:
        sys.exit("ffmpeg couldn't write the film")


def sheet(pieces, panels, out, wide, high, moments):
    """The same moments of both, the real one above ours."""
    from PIL import Image, ImageDraw
    one = len(moments) == 1
    columns = 1 if one else 6 if wide < high else 4
    small = (wide, high) if one else (1920 // columns, 1920 // columns * high // wide)
    rows = math.ceil(len(moments) / columns)
    page = Image.new("RGB", (small[0] * columns, rows * (small[1] * 2 + 16)), (24, 24, 24))
    draw, words = ImageDraw.Draw(page), letters(16)
    for number, moment in enumerate(moments):
        x, y = number % columns * small[0], number // columns * (small[1] * 2 + 16)
        for side, (piece, pictures) in enumerate(zip(pieces, panels)):
            picture = Image.fromarray(pictures[piece.picture_at(moment, len(pictures))]).resize(small)
            page.paste(picture, (x, y + side * (small[1] + 2)))
            text = piece.name if one else f"{piece.name} {moment:+.2f} s"
            draw.text((x + 6, y + side * (small[1] + 2) + 5), text, font=words, fill="white", stroke_width=2, stroke_fill="black")
    page.save(f"{out}.jpg", quality=90)


def main():
    if sys.argv[1:2] == ["--read"]:
        return read_from_stdin(sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), float(sys.argv[5]))
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("out", help="where to write, without an ending")
    ask.add_argument("real", metavar="real.mp4@12-17")
    ask.add_argument("ours", metavar="ours.mp4@3-8")
    ask.add_argument("--body", action="store_true")
    ask.add_argument("--meet", nargs=2, type=float, metavar=("REAL", "OURS"))
    ask.add_argument("--shown", nargs=2, type=float, default=(1, 1), metavar=("REAL", "OURS"))
    ask.add_argument("--part", nargs=2, default=("-", "-"), metavar=("REAL", "OURS"))
    ask.add_argument("--mirror", choices=("real", "ours"))
    ask.add_argument("--moments", type=int, default=12)
    ask.add_argument("--follow", action="store_true")
    given = ask.parse_args()
    out = Path(given.out)
    if out.resolve().is_relative_to(Path(__file__).resolve().parents[1]):
        sys.exit("Write it outside the repository, which anybody can read: an example is somebody else's film")
    out.parent.mkdir(parents=True, exist_ok=True)

    pieces = []
    for side, (name, text) in enumerate((("the real thing", given.real), ("ours", given.ours))):
        part = None if given.part[side] == "-" else tuple(map(int, given.part[side].split(",")))
        pieces.append(Piece(name, text, part, given.shown[side], given.mirror == ("real", "ours")[side]))
        if given.meet and not pieces[side].still:
            pieces[side].meet = given.meet[side]
    moving = [piece for piece in pieces if not piece.still]
    first = min((piece.moment(piece.start) for piece in moving), default=0)
    last = max((piece.moment(piece.end) for piece in moving), default=0)
    # The sheet and the numbers keep to what both films show.
    begin = max((piece.moment(piece.start) for piece in moving), default=0)
    until = min((piece.moment(piece.end) for piece in moving), default=0) - 0.02 * bool(moving)
    if moving and until <= begin:
        sys.exit("The two pieces share no moment: look at --meet and --shown")
    count = given.moments if moving else 1
    moments = [begin + (until - begin) * k / max(count - 1, 1) for k in range(count)]

    if given.body:
        reader()
        with ThreadPoolExecutor(2) as both:
            for piece, body in zip(pieces, both.map(read, pieces)):
                piece.body = body
        tall = [height_of(piece.body, piece.path) for piece in pieces]
        wide, high = 640, 720
        fits = [window(piece, size, given.follow, wide, high) for piece, size in zip(pieces, tall)]
        same = min(fit[0] for fit in fits)  # one person as tall as the other
        scales = [same / size for size in tall]
        wide = min(wide, round(max(piece.part[2] * scale for piece, scale in zip(pieces, scales)) / 2) * 2)
        places = [corners(piece, given.follow, scale, fit[1], wide, high) for piece, scale, fit in zip(pieces, scales, fits)]
    else:
        lying = max(piece.part[2] / piece.part[3] for piece in pieces) > 1.2
        wide, high = (960, 540) if lying else (640, 720)
        scales = [min(wide / piece.part[2], high / piece.part[3]) for piece in pieces]
        places = [None, None]

    with ThreadPoolExecutor(2) as both:
        panels = list(both.map(lambda side: shown(pieces[side], scales[side], places[side], wide, high), (0, 1)))
    if moving:
        film(pieces, panels, out, wide, high, first, last)
    sheet(pieces, panels, out, wide, high, moments)
    print(f"{out}.jpg" + (f" and {out}.mp4" if moving else ""))
    if given.body:
        tell(pieces, tall, begin, until, out)


def tell(pieces, tall, begin, until, out):
    """The numbers, and how far they can be believed."""
    for piece, high in zip(pieces, tall):
        hands = [joints is not None and sure(joints[16]) and sure(joints[15]) for joints in piece.body]
        lost = [f"{piece.moment(piece.start + k / piece.rate):+.2f}" for k, well in enumerate(hands) if not well]
        print(f"{piece.name}: {len(piece.body)} pictures, a hand unsure in {len(lost)}"
              + (f", at {' '.join(lost[:12])}{' ...' if len(lost) > 12 else ''} s" if lost else ""))
    dense = [begin + (until - begin) * k / 60 for k in range(61)] if until > begin else [begin]
    listed = differences(pieces, tall, dense)
    print("Where ours is farthest from it, seen in the picture (middle of all moments, then the worst one):")
    for middle, what, (_, moment, real, ours), seen in listed[:8]:
        print(f"  {middle:5.0f}  {what}; at {moment:+.2f} s {real:.0f} there, {ours:.0f} in ours ({seen} of {len(dense)} moments)")
    json.dump([{"film": piece.path, "from": piece.start, "rate": piece.rate, "shown": piece.shown, "meet": piece.meet, "height": high,
                "joints": piece.body} for piece, high in zip(pieces, tall)], open(f"{out}.json", "w"))


if __name__ == "__main__":
    main()
