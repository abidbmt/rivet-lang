#!/usr/bin/env python3
"""Lay ours among many real examples: how far they vary, and where ours lies outside of them.

    python3 tools/among.py crawl.tsv /tmp/crawl

A line for each example, with tabs between, under a line that names the columns. The first four are always the same, and
every further one is something that was measured, under any name. An empty field means that this film doesn't show it.

    name            film                part          credit             one cycle, s    knee's sharpest bend, degrees
    corporal        lanes.mp4@27-31     -             Sar Paw, DVIDS     1.15            95
    second man      woods.mp4@6-9.5     960,0,960,1080  H. Carpenter, DVIDS  1.25
    ours, the side  crawl-90.mp4@1-4    -             the farm           1.4             140

`film` is a film's seconds or a picture, `part` the part of it as x,y,width,height or -. Who is called `ours` at the start is
ours: once from the examples' side, and once from another, since what is right from one side is often wrong from the next.

It writes /tmp/crawl.mp4, all of them beside each other, each beginning again when its piece is over, and then the same at a
quarter of the speed; /tmp/crawl.jpg, a row for each with eight moments of its piece; and /tmp/crawl.json. It prints for each
measure the least, the middle and the most of the examples, how many of them stand behind it, and whether ours lies inside.

Pick the pieces so that each shows the same thing once or a few times, whole, done in earnest. Read the numbers off large
pictures, or take them from `beside.py --body`: its reader finds nobody who crawls, and few who lie. Fewer than five
examples say little of how far people vary, and the tool says so. Nothing it writes goes into the repository.
"""
import argparse, csv, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

sys.path.append(os.path.dirname(os.path.abspath(__file__)))

import beside

FIRST = ["name", "film", "part", "credit"]
MOMENTS, FEW = 8, 5
CELL, HIGH, BAR = 480, 270, 30
ROUND, SLOW = 6, 4  # seconds of the film at full speed, and how much slower it is shown after that


def listed(path):
    """The examples and ours, each with its piece of film, and the names of what was measured."""
    rows = [row for row in csv.reader(open(path), delimiter="\t") if row and not row[0].startswith("#")]
    if rows[0][:4] != FIRST:
        sys.exit(f"The first line of {path} names the columns: {', '.join(FIRST)}, and then what was measured")
    asked, all_ = rows[0][4:], []
    for row in rows[1:]:
        name, film, part, credit, *values = [field.strip() for field in row] + [""] * (len(rows[0]) - len(row))
        there = os.path.join(os.path.dirname(os.path.abspath(path)), film)
        try:
            measured = {what: float(value) for what, value in zip(asked, values) if value}
        except ValueError as wrong:
            sys.exit(f"{name}: {wrong}")
        piece = beside.Piece(name, there, None if part in ("-", "") else tuple(map(int, part.split(","))), 1, False)
        all_.append({"name": name, "film": film, "credit": credit, "ours": name.startswith("ours"), "piece": piece, "measured": measured})
    if not any(one["ours"] for one in all_) or all(one["ours"] for one in all_):
        sys.exit("There must be examples, and at least one line whose name begins with `ours`")
    return sorted(all_, key=lambda one: one["ours"]), asked


def pictures(one):
    """Its pictures as cells of the film, with its name over them."""
    from PIL import Image, ImageDraw
    piece = one["piece"]
    scale = min(CELL / piece.part[2], HIGH / piece.part[3])
    wide, high = (round(size * scale / 2) * 2 for size in piece.part[2:])
    font, cells = beside.letters(17), []
    for picture in piece.pictures(f"scale={wide}:{high}", wide, high):
        cell = Image.new("RGB", (CELL, HIGH + BAR), (24, 24, 26))
        cell.paste(Image.fromarray(picture), ((CELL - wide) // 2, BAR + (HIGH - high) // 2))
        pen = ImageDraw.Draw(cell)
        if one["ours"]:
            pen.rectangle([0, 0, CELL, BAR], fill=(196, 92, 20))
        pen.text((8, 5), one["name"], font=font, fill=(255, 255, 255))
        cells.append(cell)
    if not cells:
        sys.exit(f"{one['film']} has no picture there")
    return cells


def film(all_, cells, out):
    from PIL import Image
    across = min(4, max(2, round(len(all_) ** 0.5 + 0.4)))
    down = -(-len(all_) // across)
    size = (across * CELL, down * (HIGH + BAR))
    ran = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", f"{size[0]}x{size[1]}", "-r", "30", "-i", "-",
                            "-c:v", "libx264", "-preset", "veryfast", "-crf", "23", "-pix_fmt", "yuv420p", "-movflags", "+faststart", out + ".mp4"],
                           stdin=subprocess.PIPE)
    longest = max(max(one["piece"].end - one["piece"].start for one in all_), ROUND / 2)
    before = [None] * len(all_)
    whole = Image.new("RGB", size, (24, 24, 26))
    for slower, seconds in ((1, max(ROUND, longest)), (SLOW, longest * SLOW)):
        for frame in range(round(seconds * 30)):
            for k, (one, his) in enumerate(zip(all_, cells)):
                now = int(frame / 30 / slower * one["piece"].rate) % len(his)
                if now != before[k]:
                    whole.paste(his[now], (k % across * CELL, k // across * (HIGH + BAR)))
                    before[k] = now
            ran.stdin.write(whole.tobytes())
    ran.stdin.close()
    if ran.wait() != 0:
        sys.exit("ffmpeg couldn't write the film")


def sheet(all_, cells, out):
    from PIL import Image, ImageDraw
    wide, high = CELL * 2 // 3, HIGH * 2 // 3
    whole = Image.new("RGB", (MOMENTS * wide, len(all_) * (high + BAR)), (24, 24, 26))
    pen, font = ImageDraw.Draw(whole), beside.letters(17)
    for k, (one, his) in enumerate(zip(all_, cells)):
        top = k * (high + BAR)
        if one["ours"]:
            pen.rectangle([0, top, whole.width, top + BAR], fill=(196, 92, 20))
        pen.text((8, top + 5), f"{one['name']}   {one['film']}   {one['credit']}", font=font, fill=(255, 255, 255))
        for moment in range(MOMENTS):
            now = his[round(moment * (len(his) - 1) / (MOMENTS - 1))]
            whole.paste(now.crop((0, BAR, CELL, HIGH + BAR)).resize((wide, high)), (moment * wide, top + BAR))
    whole.save(out + ".jpg", quality=88)


def told(all_, asked):
    """Each measure: what the examples share, and where ours is."""
    out = []
    for what in asked:
        real = sorted(one["measured"][what] for one in all_ if not one["ours"] and what in one["measured"])
        ours = [one["measured"][what] for one in all_ if one["ours"] and what in one["measured"]]
        if not real:
            print(f"  --  {what}: no example shows it")
            continue
        low, middle, high = real[0], real[len(real) // 2], real[-1]
        outside = max((max(one - high, low - one, 0) for one in ours), default=None)
        out.append({"what": what, "least": low, "middle": middle, "most": high, "examples": len(real), "ours": ours, "outside": outside})
        said = "not measured in ours" if outside is None else f"ours {' and '.join(f'{one:g}' for one in dict.fromkeys(ours))}"
        print(f"  {'--' if outside is None else 'NO' if outside else 'OK'}  {what}: {low:g} to {high:g}, middle {middle:g}, {said} ({len(real)} examples"
              f"{', too few to say how far people vary' if len(real) < FEW else ''})")
    return out


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("list")
    ask.add_argument("out", help="where to write, without an ending")
    ask.add_argument("--numbers", action="store_true", help="only the numbers, no pictures")
    ask = ask.parse_args()
    if Path(ask.out).resolve().is_relative_to(Path(__file__).resolve().parents[1]):
        sys.exit("Write it outside the repository, which anybody can read: an example is somebody else's film")
    all_, asked = listed(ask.list)
    found = told(all_, asked)
    if ask.numbers:
        return
    Path(ask.out).parent.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(os.cpu_count()) as many:
        cells = list(many.map(pictures, all_))
    sheet(all_, cells, ask.out)
    film(all_, cells, ask.out)
    json.dump({"measures": found, "examples": [{k: v for k, v in one.items() if k != "piece"} for one in all_]}, open(ask.out + ".json", "w"), indent=1)
    print(f"{ask.out}.mp4, .jpg and .json")


if __name__ == "__main__":
    main()
