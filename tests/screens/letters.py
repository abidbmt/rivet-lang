#!/usr/bin/env python3
"""Asks a real server how wide each letter and sign of Roblox's fonts is.

    python3 tests/screens/letters.py

Roblox gives each letter whole pixels. All follow one rule, which `width` below
has: a letter is as wide as its font's file says for a text one higher than its
size, counted in 64ths of a pixel. So for each font the height of a line is
enough, and for each letter one whole number, both in the units of that file.
What stands nearer to certain others has a number more, and what some fonts make
one sign of ("fi") its own. In 45 of the 52 fonts
every letter from 32 to 126 fits at each size from 5 to 100. In the others a few
fit with another height, and what then still is a pixel off is written down.

Writes compiler/src/standin/letters.luau, the letters from 32 to 126, and
marks.luau beside it: letters with marks, Greek and Cyrillic ones, signs and
emoji. That is large, so it is only read when a text has one of them. Needs
numpy and about seven minutes.

Which signs no font has comes from signs.txt, what signs.luau said on a player's
own Roblox: a server lacks fonts that a player's Roblox fetches, and would say
that ★ is missing too.
"""
import json
import os
import subprocess
import sys
import tempfile
import unicodedata
from concurrent.futures import ThreadPoolExecutor

import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
INTO = os.path.join(ROOT, "compiler", "src", "standin")
# How high a line of each font is, in units of its file. Found by trying all: with these every letter fits (`heights`).
HEIGHTS = {
    "AmaticSC": 1261, "Antique": 1049, "Arcade": 1000, "Bangers": 1064, "BuilderSans": 1260, "BuilderSansBold": 1260,
    "BuilderSansExtraBold": 1260, "BuilderSansMedium": 1260, "Cartoon": 3627, "Code": 2454, "Creepster": 1197, "DenkOne": 2560,
    "Fantasy": 4072, "Fondamento": 2834, "FredokaOne": 1210, "Gotham": 1219, "GothamBlack": 1219, "GothamBold": 1219,
    "GothamMedium": 1219, "GrenzeGotisch": 1480, "Highway": 1107, "IndieFlower": 1494, "JosefinSans": 1000, "Jura": 2366,
    "Kalam": 1594, "LuckiestGuy": 2048, "Merriweather": 1257, "Michroma": 2912, "Nunito": 1364, "Oswald": 1482,
    "PatrickHand": 1354, "Roboto": 2400, "RobotoCondensed": 2400, "RobotoMono": 1000, "Sarpanch": 1400, "SciFi": 1200,
    "SourceSans": 1257, "SourceSansBold": 1257, "SourceSansItalic": 1257, "SourceSansLight": 1257, "SourceSansSemibold": 1257,
    "SpecialElite": 2048, "TitilliumWeb": 1521,
    # In these some letters are off with any height that all share. These are the ones with the fewest.
    "Arial": 8344, "ArialBold": 7382, "Arimo": 8344, "ArimoBold": 7382, "Bodoni": 7959, "Garamond": 6089,
    "PermanentMarker": 8196, "Ubuntu": 6711,
}
# How much of that lies above the line that letters stand on, which shows how high a line of several fonts is. Found by
# laying each before and behind SourceSans, at sizes 6 to 99 and one more and less: with these all but 3 to 8 of 564 fit.
ABOVE = {
    "AmaticSC": 1016, "Antique": 859, "Arcade": 819, "Arial": 6568, "ArialBold": 5811, "Arimo": 6568,
    "ArimoBold": 5811, "Bangers": 883, "Bodoni": 6122, "BuilderSans": 980, "BuilderSansBold": 980,
    "BuilderSansExtraBold": 980, "BuilderSansMedium": 980, "Cartoon": 2826, "Code": 2010, "Creepster": 974,
    "DenkOne": 2118, "Fantasy": 3184, "Fondamento": 2061, "FredokaOne": 974, "Garamond": 4656, "Gotham": 968,
    "GothamBlack": 968, "GothamBold": 968, "GothamMedium": 968, "GrenzeGotisch": 1100, "Highway": 865,
    "IndieFlower": 996, "JosefinSans": 751, "Jura": 1930, "Kalam": 1063, "LuckiestGuy": 1440, "Merriweather": 984,
    "Michroma": 2368, "Nunito": 1011, "Oswald": 1193, "PatrickHand": 1041, "PermanentMarker": 6241, "Roboto": 1900,
    "RobotoCondensed": 1900, "RobotoMono": 795, "Sarpanch": 1051, "SciFi": 995, "SourceSans": 984,
    "SourceSansBold": 984, "SourceSansItalic": 984, "SourceSansLight": 984, "SourceSansSemibold": 984,
    "SpecialElite": 1440, "TitilliumWeb": 1133, "Ubuntu": 5444,
}
# Fonts with only an old table of pairs: each of the two letters gets half. And those where the second of two that stand
# nearer doesn't come nearer to the third. Found by asking three letters at a time.
HALVES = ["Creepster", "PermanentMarker"]
SKIPS = ["AmaticSC", "PatrickHand"]
# Those of the fonts from which most signs come that a font hasn't.
BEHIND = [1257, 2355, 2400, 2274]
SIZES = np.arange(5, 101)
# Letters with marks, Greek and Cyrillic ones, and the signs that stand beside letters: what is asked beside each other.
LETTERS = [(161, 172), (174, 383), (0x386, 0x386), (0x388, 0x38A), (0x38C, 0x38C), (0x38E, 0x3A1), (0x3A3, 0x3CE),
           (0x400, 0x45F), (0x490, 0x491)]
BESIDE = [(0x2010, 0x2027), (0x2030, 0x203A), (0x20AC, 0x20AC), (0x2122, 0x2122), (0x2190, 0x2193), (0x2202, 0x2202),
          (0x2206, 0x2206), (0x220F, 0x220F), (0x2211, 0x2212), (0x221A, 0x221A), (0x221E, 0x221E), (0x222B, 0x222B), (0x2248, 0x2248),
          (0x2260, 0x2260), (0x2264, 0x2265), (0x25CA, 0x25CA)]


def width(units, high):
    """How wide a letter of so many units is at each of SIZES, in a font whose lines are so high."""
    scale = 64 * (SIZES + 1) * 65536 // high
    return ((units * scale + 32768) // 65536 + 32) // 64


def fit(wide, high):
    """The whole number of units that comes closest to widths measured at SIZES, and at how many sizes it is off."""
    ends = (wide - 0.5) / (SIZES + 1) * high, (wide + 0.5) / (SIZES + 1) * high
    low, top = sorted((ends[0].max(), ends[1].min()))
    units = np.arange(max(0, int(low) - 1), int(top) + 3)
    off = (width(units[:, None], high) != wide).sum(1)
    return int(off.min()), int(units[off.argmin()])


def fit_any(wide):
    """The same with any height, for a letter that fits none it should have: how many are off, the units, the height."""
    high = np.arange(700, 9000)
    scale = 64 * (SIZES + 1) * 65536 // high[:, None]
    units = np.round(((wide - 0.4) / (SIZES + 1)).max() / 2 * high + ((wide + 0.4) / (SIZES + 1)).min() / 2 * high).astype(int)
    off = np.concatenate([(((((units + by)[:, None] * scale + 32768) // 65536 + 32) // 64) != wide).sum(1) for by in (0, 1, -1, 2, -2)])
    best = int(off.argmin())
    return int(off[best]), int(units[best % len(high)] + (0, 1, -1, 2, -2)[best // len(high)]), int(high[best % len(high)])


def closest(wide, highs):
    """The units and the height that fit widths best: the first height of `highs` that fits them all, or any."""
    for high in highs:
        off, units = fit(wide, high)
        if off == 0:
            return units, high
    return min((fit(wide, highs[0]) + (highs[0],), fit_any(wide)))[1:]


def heights(name, wides):
    """Tries every height for a font that HEIGHTS lacks."""
    few = wides[:: max(1, len(wides) // 12)]
    tried = [(sum(fit(w, high)[0] for w in few), high) for high in range(800, 9000)]
    tried = [(sum(fit(w, high)[0] for w in wides), high) for off, high in sorted(tried)[:60]]
    print(f"{name} is new: write {min(tried)[1]} into HEIGHTS, {min(tried)[0]} off")
    return min(tried)[1]


def quoted(text):
    """A text as Luau writes it between quotes."""
    for sign, written in ("\\", "\\\\"), ('"', '\\"'), ("\t", "\\t"), ("\n", "\\n"):
        text = text.replace(sign, written)
    return text


def asked(source):
    """What a script printed on Roblox, each line as its first word and the rest."""
    with tempfile.NamedTemporaryFile("w", suffix=".luau", encoding="utf-8") as f:
        f.write(source)
        f.flush()
        ran = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), f.name], capture_output=True, text=True)
    if ran.returncode != 0 or "[trimmed]" in ran.stdout:
        sys.exit(f"the letters were not measured:\n{ran.stdout[-3000:]}{ran.stderr[-3000:]}")
    return [line.partition(" ")[::2] for line in ran.stdout.splitlines()]


def in_parts(name, parts, before):
    """What such a script printed in all its parts, six at a time."""
    with ThreadPoolExecutor(6) as six:
        return [line for part in six.map(asked, [f"local PART, PARTS = {n}, {parts}\n{before}{read("loaded.luau")}{read(name)}" for n in range(parts)]) for line in part]


def read(name):
    with open(os.path.join(HERE, name), encoding="utf-8") as f:
        return f.read()


def each(ranges):
    return [code for part in ranges.split() for code in range(int(part.split("-")[0]), int(part.split("-")[1]) + 1)]


def said(rows):
    return " ".join(f"{a}-{b}" for a, b in rows)


def table(name, rows):
    return f"\t{name} = {{\n" + "".join(f'\t\t{font} = "{row}",\n' for font, row in sorted(rows.items()) if row) + "\t},\n"


def is_plain(letter):
    """Whether it stands in letters.luau: those up to 126 and what they become as one sign (from U+E100 on)."""
    return ord(letter) < 128 or 0xE100 <= ord(letter) < 0xE200


def sizes_of(off):
    """At each size those that are a pixel narrower than they should be, and those that are one wider."""
    lines = []
    for i, size in enumerate(SIZES):
        less = "".join(chr(code) * -by[i] for code, by in sorted(off.items()) if by[i] < 0)
        more = "".join(chr(code) * by[i] for code, by in sorted(off.items()) if by[i] > 0)
        if less or more:
            lines.append(f"{size}\t{less}\t{more}")
    return quoted("\n".join(lines))


# The letter under each mark.
groups = {}
for code in range(161, 384):
    apart = unicodedata.normalize("NFD", chr(code))
    if len(apart) > 1 and ord(apart[0]) < 127:
        groups.setdefault(apart[0], []).append(chr(code))
under = " ".join(letter + "".join(those) for letter, those in sorted(groups.items()))
under_of = {ord(sign): ord(group[0]) for group in under.split() for sign in group[1:]}
signs = dict(asked(read("loaded.luau") + read("emoji.luau")))
# Garamond has signs of its own for some emoji.
few = " ".join(part for part in f"{signs['has']} {signs['emoji']}".split() if int(part.split("-")[0]) < 0x10000)
codes = f"160-160 {said(LETTERS)} {few}"

wides = {}
for what, rest in in_parts("letters.luau", 16, f'local UNDER = "{under}"\nlocal CODES = "{codes}"\n'):
    if what == "wide":
        name, _, rest = rest.partition(" ")
        wides.setdefault(name, []).extend(rest.split(" "))
plain, plain_sizes, signs_of, signs_sizes, letters = {}, {}, {}, {}, {}
emoji = set(each(signs["emoji"]))
for name in sorted(wides, key=lambda name: name != "BuilderSans"):
    box, *those = wides[name]
    if len(those) != 95 + len(each(codes)):
        sys.exit(f"{name} was not measured")

    def whole(hexed):
        return np.frombuffer(bytes.fromhex(hexed), np.uint8).astype(int)

    first = [whole(x) for x in those[:95]]
    high = HEIGHTS.get(name) or heights(name, first)
    units, off = [], {}
    letters[name] = {}
    for i, wide in enumerate(first):
        is_, of, _ = letters[name][32 + i] = closest(wide, [high]) + ('"own"',)
        units.append(f"{is_}" if of == high else f"{is_}/{of}")
        off[32 + i] = wide - width(is_, of)
    plain[name] = " ".join([str(high)] + units)
    plain_sizes[name] = sizes_of(off)
    count = sum(np.abs(by).sum() for by in off.values())

    # As many as have their usual width, then what the next one has.
    out, usual, off = [str(fit(whole(box), high)[1])], 0, {}
    for code, x in zip(each(codes), those[95:]):
        if x == "=" or x == "b" and code not in under_of or name == "BuilderSans" and code in emoji:
            usual += 1
            letters[name][code] = letters[name][under_of[code]] if x == "=" else letters["BuilderSans"].get(code, ())[:2] + ('"behind"',)
            continue
        if usual:
            out.append(f".{usual}")
            usual = 0
        if x == "b":
            letters[name][code] = letters["BuilderSans"][code][:2] + ('"behind"',)
        elif x != "?":
            wide = whole(x)
            is_, of = closest(wide, [high] + BEHIND)
            letters[name][code] = (is_, of, '"own"' if of == high else 'nil')
            off[code] = wide - width(is_, of)
            x = str(is_) if of == high else f"{is_}/{of}"
        out.append(x)
    signs_of[name] = " ".join(out + ([f".{usual}"] if usual else []))
    signs_sizes[name] = sizes_of(off)
    count += sum(np.abs(by).sum() for by in off.values())
    if count:
        print(f"{name}: {count} widths off, which are written down")

asks = set(range(32, 127)) | set(each(said(LETTERS + BESIDE)))
rows = "".join(
    f"\t{name} = {{ " + ", ".join(f"[{code}] = {{ {', '.join(map(str, is_))} }}" for code, is_ in those.items() if code in asks and len(is_) > 1) + " },\n"
    for name, those in letters.items()
)
halves = ", ".join(f"{name} = true" for name in HALVES)
plain_beside, signs_beside, joined = {}, {}, {}
for what, rest in in_parts("beside.luau", 26, f'local UNDER = "{under}"\nlocal HALVES: any = {{ {halves} }}\nlocal FONTS: any = {{\n{rows}}}\n'):
    if what == "joined":
        name, _, joined[name] = rest.partition(" ")
    if what == "beside":
        name, _, rest = rest.partition(" ")
        number, *pairs = json.loads(rest)
        lines = [number], [number]
        for a, b in zip(pairs[::2], pairs[1::2]):
            ascii_a, more_a = ("".join(x for x in a if is_plain(x) == is_) for is_ in (True, False))
            ascii_b, more_b = ("".join(x for x in b if is_plain(x) == is_) for is_ in (True, False))
            for line, first, then in (0, ascii_a, ascii_b), (1, ascii_a, more_b), (1, more_a, b):
                if first and then:
                    lines[line].extend([first, then])
        for line, into in zip(lines, (plain_beside, signs_beside)):
            if len(line) > 1:
                into.setdefault(name, []).append("\t".join(line))

lacks = [[int(end, 16) for end in part.split("-")] for part in read("signs.txt").split("; lacks ")[1].split()]
lacks = said((r[0], r[-1]) for r in lacks if r[0] >= 0x2000 and not 0x3000 <= r[0] < 0x1F000)
OFF = "\t-- The sizes at which letters are a pixel narrower than that or one wider: the size, the narrower, the wider ones.\n"
NEAR = "the number, then letters, those that they stand before, others, and so on."
with open(os.path.join(INTO, "letters.luau"), "w", encoding="utf-8") as f:
    f.write("-- For each of Roblox's fonts how high a line is and how wide each letter from 32 to 126, in units of its file, and the\n")
    f.write("-- signs none of them has. Written by `python3 tests/screens/letters.py`, never by hand.\nreturn {\n")
    f.write(table("fonts", plain) + OFF + table("sizes", plain_sizes))
    f.write(f"\t-- How many units nearer to certain others letters stand, or farther: {NEAR}\n")
    f.write(table("beside", {name: quoted("\n".join(lines)) for name, lines in plain_beside.items()}))
    f.write("\t-- Letters that become one sign, and how many units that has. In `beside` the first is U+E101, the next U+E102.\n")
    f.write(table("joined", {name: quoted(those) for name, those in joined.items()}))
    f.write("\t-- Fonts that give half of a nearness to each of the two letters, and those where the second of two that stand nearer\n")
    f.write("\t-- doesn't come nearer to the third.\n")
    f.write(f'\thalves = "{" ".join(HALVES)}",\n\tskips = "{" ".join(SKIPS)}",\n\tabove = "{" ".join(f"{name} {up}" for name, up in ABOVE.items())}",\n')
    f.write(f'\tlacks = "{lacks}",\n}}\n')
with open(os.path.join(INTO, "marks.luau"), "w", encoding="utf-8") as f:
    f.write("-- How wide letters with marks, Greek and Cyrillic ones, signs and emoji are in each of Roblox's fonts. Written by\n")
    f.write("-- `python3 tests/screens/letters.py`, never by hand.\nreturn {\n")
    f.write(f'\t-- The letter under each mark, whose width most have.\n\tunder = "{quoted(under)}",\n')
    f.write(f"\t-- Emoji, those that U+FE0F makes one, those that a skin's tone joins, and the flags.\n\temoji = \"{signs['emoji']}\",\n")
    f.write(f'\tturned = "{signs["turned"]}",\n\ttoned = "{signs["toned"]}",\n\tflags = "{signs["flags"]}",\n')
    f.write("\t-- For each of `codes` its units, with the height of a line where another font has it, `b` if it is as in BuilderSans,\n")
    f.write("\t-- `?` if a server hasn't it, or how many have their usual width: that of the letter under the mark, or else as in\n")
    f.write("\t-- BuilderSans. Before them the empty box's.\n")
    f.write(f'\tcodes = "{codes}",\n' + table("signs", signs_of) + OFF + table("sizes", signs_sizes))
    f.write(f"\t-- What is nearer or farther, where that isn't as with the letters under its marks: {NEAR} 0 is\n\t-- neither.\n")
    f.write(table("beside", {name: quoted("\n".join(lines)) for name, lines in signs_beside.items()}) + "}\n")
print(f"{len(plain)} fonts, {', '.join(f'{name} {os.path.getsize(os.path.join(INTO, name)) // 1000} KB' for name in ('letters.luau', 'marks.luau'))}")
