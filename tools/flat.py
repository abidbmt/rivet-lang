#!/usr/bin/env python3
"""Every picture that a game would send up to Roblox, on sheets to look at.

    python3 tools/flat.py <game>

`rivet assets <game> --look` lays them out, also those inside a `.glb`. This draws them twelve to a sheet, as they lie in
the file: also what is hidden under holes, and what clothes or a wall cover in the game. Then those that one sees come once
more dot for dot, in pieces, since nobody reads an address of 12 dots in small. Open each sheet at its full size.
None may show a bare body, an address or the name of a web site, a real firm's sign, hate, drugs or real blood. The last
sheet has the word for `rivet assets <game> --seen <word>`, and nothing prints it.

In red stands what looks like skin, or has letters that `tesseract` can read, if that is there. Wood and earth look like
skin too, and print on earth or bark stays unread: the marks say where to look first, never where not to.
"""
import glob
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

import numpy as np
from PIL import Image, ImageDraw, ImageOps
from scipy import ndimage

SIDE, WIDE, HIGH = 450, 4, 3
SKIN = 0.10  # so much of a picture in one piece, and it is marked
PIECE, OVER = 740, 120
ADDRESS = re.compile(r"(?i)\w{3}\.(org|com|net|io|de|gg|co)\b|www\.|https?:")


def skin(picture):
    """How much of the picture its largest piece takes that has a skin's color and shading . Tried on 14 people whose skin was
    a bare body: it named each."""
    a = np.asarray(picture.resize((256, 256)), float)
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    total = a.sum(2) + 1
    tone = (r / total > 0.36) & (r / total < 0.52) & (g / total > 0.27) & (g / total < 0.36) & (r > g) & (g > b * 0.95) & (r > 50)
    light = a.mean(2)
    grain = np.abs(light - ndimage.uniform_filter(light, 9))
    slope = ndimage.uniform_filter(np.hypot(ndimage.sobel(light, 0), ndimage.sobel(light, 1)), 9)
    alive = ndimage.binary_opening(tone & (grain < 14) & (slope > 0.9) & (slope < 60))
    pieces, many = ndimage.label(ndimage.binary_closing(alive, iterations=2))
    return float(np.bincount(pieces.ravel())[1:].max() / pieces.size) if many else 0.0


def colored(picture):
    """Whether it is what one sees, and not the bumps, the gloss or the metal of something."""
    a = np.asarray(picture.resize((64, 64)), float).reshape(-1, 3)
    bumps = abs(a[:, 0].mean() - 128) < 25 and abs(a[:, 1].mean() - 128) < 25 and a[:, 2].mean() > 190
    return not bumps and (a.max(1) - a.min(1)).mean() > 4


def pieces(picture):
    """Cut into pieces of PIECE dots that overlap, so that a small address lies whole in one of them."""
    for y in range(0, max(1, picture.height - OVER), PIECE - OVER):
        for x in range(0, max(1, picture.width - OVER), PIECE - OVER):
            yield picture.crop((x, y, min(picture.width, x + PIECE), min(picture.height, y + PIECE)))


def letters(picture):
    """Words that `tesseract` reads, upright and on each side: of what one sees in pieces at twice the size, where it finds
    print of 12 dots on a plain ground, and none on earth or bark."""
    seen = colored(picture)
    much = 1500 / max(picture.size)
    looks = [p.resize((p.width * 2, p.height * 2)) for p in pieces(picture)] if seen else [
        picture.resize((max(1, int(picture.width * much)), max(1, int(picture.height * much))))]
    found = []
    for look in looks:
        for turn in (0, 90, 270):
            with tempfile.NamedTemporaryFile(suffix=".png") as f:
                ImageOps.autocontrast(look.convert("L")).rotate(turn, expand=True).save(f.name)
                try:
                    said = subprocess.run(["tesseract", f.name, "-", "--psm", "11", "tsv"], capture_output=True, text=True,
                                          env={**os.environ, "OMP_THREAD_LIMIT": "1"}).stdout
                except FileNotFoundError:
                    return []
            cells = [line.split("\t") for line in said.split("\n")[1:]]
            found += [c[11] for c in cells if len(c) == 12 and len(re.sub(r"\W", "", c[11])) >= 4 and
                      (float(c[10]) > 80 or ADDRESS.search(c[11]))]
    return sorted(set(found), key=lambda word: (not ADDRESS.search(word), word))


def main(game):
    rivet = os.environ.get("RIVET", "rivet")
    ran = subprocess.run([rivet, "assets", game, "--look"], capture_output=True, text=True)
    page = re.search(r"^\s*(\S.*look\.html)$", ran.stdout, re.M)
    if not page:
        print((ran.stdout + ran.stderr).strip())
        return ran.returncode
    folder = os.path.dirname(page[1])
    with open(page[1], encoding="utf-8") as f:
        text = f.read()
    names = [re.sub(r"&lt;", "<", re.sub(r"&amp;", "&", n)) for n in re.findall(r"^<p>(\d+\. .*?)(?:</p>|: a browser)", text, re.M)]
    files = sorted(p for p in glob.glob(folder + "/*") if re.search(r"/\d+\.\w+$", p))
    assert len(names) == len(files), "the page and the folder don't fit"

    def look(file):
        picture = Image.open(file).convert("RGB")  # without its holes, so that what lies under them is seen
        much, words = skin(picture), letters(picture)
        small = picture.copy()
        small.thumbnail((SIDE, SIDE))
        full = [p for p in pieces(picture) if np.ptp(np.asarray(p, int), (0, 1)).max() > 8] if (
            colored(picture) and max(picture.size) > SIDE) else []
        return small, full, [f"like skin: {much:.0%}"] * (much > SKIN) + ["letters: " + " ".join(words[:4])] * bool(words)

    with ThreadPoolExecutor(os.cpu_count()) as at_once:
        looked = list(at_once.map(look, files))
    sheets = []
    for first in range(0, len(files), WIDE * HIGH):
        sheet = Image.new("RGB", (WIDE * SIDE, HIGH * (SIDE + 30) + 40), (60, 60, 60))
        pen = ImageDraw.Draw(sheet)
        for i, ((picture, _, says), name) in enumerate(zip(looked[first:first + WIDE * HIGH], names[first:first + WIDE * HIGH])):
            x, y = i % WIDE * SIDE, i // WIDE * (SIDE + 30)
            for line in says:
                print(f"{name}: {line}")
            sheet.paste(picture, (x, y + 30))
            pen.text((x + 4, y + 2), name[-70:], fill="white")
            pen.text((x + 4, y + 15), ", ".join(says)[:70], fill=(255, 130, 130))
        sheets.append(sheet)
    # In small nobody reads an address at the edge: what one sees comes again dot for dot, cut into pieces.
    full = [(piece, name) for (_, cut, _), name in zip(looked, names) for piece in cut]
    for first in range(0, len(full), 4):
        sheet = Image.new("RGB", (2 * PIECE, 2 * (PIECE + 16) + 40), (60, 60, 60))
        for i, (piece, name) in enumerate(full[first:first + 4]):
            at = i % 2 * PIECE, i // 2 * (PIECE + 16)
            sheet.paste(piece, (at[0], at[1] + 16))
            ImageDraw.Draw(sheet).text((at[0] + 4, at[1] + 2), name[-90:], fill="white")
        sheets.append(sheet)
    word = re.search(r"<code>(\w+)</code>", text)[1]
    ImageDraw.Draw(sheets[-1]).text((8, sheets[-1].height - 32), f"All looked at? The word is {word}", fill="white", font_size=22)
    for i, sheet in enumerate(sheets):
        sheet.save(f"{folder}/sheet-{i + 1}.png")
    print(f"{len(files)} pictures. Open each of these, and look:", f"{folder}/sheet-1.png to sheet-{len(sheets)}.png", sep="\n  ")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1]) if len(sys.argv) == 2 else __doc__)
