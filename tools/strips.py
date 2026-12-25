#!/usr/bin/env python3
"""Strips of pictures for somebody who sees them blind: films in an order by chance, under names that say nothing.

    python3 tools/strips.py /tmp/blind farm.mp4@12 crypt.mp4@30 real.mp4@8        what is wrong in each, and how real it is
    python3 tools/strips.py /tmp/blind --pairs old.mp4@12 new.mp4@12 [...]        which of two is nearer to the real thing
    python3 tools/strips.py /tmp/blind --six farm-1051 farm-1093                  the six fixed pictures of two builds, old and new
    python3 tools/strips.py /tmp/blind --answers                                  what was answered, with the films' names

Each strip is two seconds of a film from the second behind the @, twelve pictures. The folder gets `ask.txt`: give it, as it is
and with nothing else, to a Claude who knows neither the game nor what was changed, and who writes `answers.json` there. Which
film is which stands beside the folder, in `<folder>.key.json`: never let them read it. Put a strip of the real thing in too,
to see that they know it: footage of dvidshub.net is in the public domain.

`--six` takes the pictures that the owner's PC made by `watch.py examples/farm --six 1093`. It also lays them side by side, the
old build on the left, into the project's `rivet/games/pictures/farm-1093.jpg`: that page is for whoever may know which is which.

What to believe, tried on 45 strips and 24 pairs of builds whose worth the owner had said (25 December 2026):
- They see what is ugly or impossible, 17 of the owner's 54 points, and find no fault in real footage. They name three to five
  faults in every build, also in one that is fine: read it as a list, never as a check that fails.
- Of a pair, believe the look only where it says 4 or more: 13 of 13 were right, below that 6 of 9. One pair of small
  differences in how the hands move turned round at the second asking: measure those with `senses.py`.
"""
import argparse, glob, json, os, random, subprocess, sys

TOP = "/mnt/project-files"

ASK = {
    False: """In this folder are pictures strip-01.jpg and so on. Each is one strip: twelve moments of two seconds of a film, in reading \
order, from left to right and then down. Some films may be of the real world, others of games. You aren't told which, nor what anybody \
thinks of them. Look only at these pictures, at each by itself, and open no other file.

Say for each what a careful viewer would find wrong beside the real thing: in shapes, light, surfaces, how people and things \
stand, hold and move, what sinks into what, what is missing, what jumps from one moment to the next. Name only what you can point \
at. If nothing is wrong, name nothing.

Write answers.json here, a list with one entry each:
{"strip": "strip-01", "real": 0 to 100 (how sure you are that it is real footage), "look": 0 to 10, "motion": 0 to 10 (10 is like \
real footage), "faults": [{"what": "one plain sentence", "where": [numbers of the moments], "sure": 1 to 5}]}
""",
    True: """In this folder are pictures pair-01.jpg and so on. Each holds two strips, A above and B below. A strip is twelve moments of \
two seconds of a film, in reading order. In each pair both show the same kind of thing. You aren't told what differs, nor which is \
newer, and a pair may be the same thing twice. Look only at these pictures, at each pair by itself, and open no other file.

Say for each pair which of the two is nearer to the real thing, in how it looks and in how it moves, and by how much: 0 is the \
same, 1 to 3 hard to tell, 4 to 6 plain, 7 to 10 another world.

Write answers.json here, a list with one entry each:
{"pair": "pair-01", "look": "A", "B" or "same", "look_by": 0 to 10, "motion": "A", "B" or "same", "motion_by": 0 to 10, \
"why_look": "one plain sentence", "why_motion": "one plain sentence"}
""",
}

SIX = """In this folder are pictures pair-01.jpg and so on. Each holds two pictures of a game, A above and B below, taken from \
the same place in two versions of it. You aren't told what differs, nor which is newer, and a pair may be the same thing twice. \
People and things that move may stand elsewhere: that is no difference. Look only at these pictures, at each pair by itself, and \
open no other file.

Say for each pair which of the two looks better, and by how much: 0 is the same, 1 to 3 hard to tell, 4 to 6 plain, 7 to 10 \
another world. And name what is worse in A than in B, and in B than in A, also when the other is better as a whole: something \
missing, blurred, cut off, too dark or too bright, a shape that got coarser. Name only what you can point at.

Write answers.json here, a list with one entry each:
{"pair": "pair-01", "look": "A", "B" or "same", "look_by": 0 to 10, "why_look": "one plain sentence", \
"worse_in_A": ["one plain sentence"], "worse_in_B": ["one plain sentence"]}
"""


def strip(film, second, columns, out):
    """Twelve pictures, a sixth of a second apart, without what the file says of itself."""
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", str(second), "-i", film, "-vf",
                    f"fps=6,scale=480:270:force_original_aspect_ratio=decrease,pad=480:270:-1:-1,tile={columns}x{12 // columns}",
                    "-frames:v", "1", "-map_metadata", "-1", "-q:v", "3", out], check=True)
    if not os.path.exists(out):
        sys.exit(f"{film} has no picture at {second} s")


def taken(build, number):
    """One of a build's six pictures, as the PC brought it, moved away or not."""
    name = f"135-{build}-{number}"
    there = [path for where in (TOP, f"{TOP}/rivet/overhaul/trials/play-machine/done/135-{build}") for path in glob.glob(f"{where}/{name}[.-]*")
             if path.endswith((".jpg", ".png"))]
    if there:
        return max(there, key=os.path.getmtime)
    sys.exit(f"No picture {name} from the PC. Ask for them: python3 tools/watch.py examples/{build.partition('-')[0]} --six {build.rpartition('-')[2]}")


def six(folder, old, new):
    """The six pictures of two builds: in pairs by chance for somebody blind, and on a page with the old one on the left."""
    pairs = [(taken(old, number), taken(new, number)) for number in range(1, 7)]
    os.makedirs(folder)
    key = {}
    for number, pair in enumerate(random.sample(pairs, 6), 1):
        pair = random.sample(pair, 2)
        key[f"pair-{number:02}"] = dict(zip("AB", map(os.path.basename, pair)))
        lay(pair, "[a]pad=iw:ih+24:0:0:white[a];[a][b]vstack", 1280, os.path.join(folder, f"pair-{number:02}.jpg"))
    json.dump(key, open(folder + ".key.json", "w"), indent=1)
    open(os.path.join(folder, "ask.txt"), "w").write(SIX)
    page = f"{TOP}/rivet/games/pictures/{new}.jpg"
    os.makedirs(os.path.dirname(page), exist_ok=True)
    rows = []
    for number, pair in enumerate(pairs):
        rows.append(f"{folder}.{number}.jpg")
        lay(pair, "[a]pad=iw+8:ih+8:0:0:white[a];[b]pad=iw:ih+8:0:0:white[b];[a][b]hstack", 1280, rows[-1])
    subprocess.run(["ffmpeg", "-v", "error", "-y", *[a for row in rows for a in ("-i", row)], "-filter_complex", "vstack=inputs=6",
                    "-q:v", "3", page], check=True)
    for row in rows:
        os.remove(row)
    print(f"Six pairs in {folder}, and what to ask in ask.txt; which is which in {folder}.key.json\n{page}: {old} on the left, {new} on the right")


def lay(pair, how, wide, out):
    """Two pictures on one, each without what its file says of itself."""
    same = f"scale={wide}:{wide * 9 // 16}:force_original_aspect_ratio=decrease,pad={wide}:{wide * 9 // 16}:-1:-1"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", pair[0], "-i", pair[1], "-filter_complex",
                    f"[0]{same}[a];[1]{same}[b];{how}", "-map_metadata", "-1", "-q:v", "2", out], check=True)


def answers(folder):
    key = json.load(open(folder + ".key.json"))
    for one in json.load(open(os.path.join(folder, "answers.json"))):
        if "strip" in one:
            print(f"\n{key[one['strip']]}: real {one['real']}, look {one['look']}, motion {one['motion']}")
            for fault in one["faults"]:
                print(f"  {fault['sure']}/5 {fault['what']}")
            continue
        two = key[one["pair"]]
        print(f"\n{two['A']} beside {two['B']}")
        for what in ("look", "motion") if "motion" in one else ("look",):
            nearer, by = one[what], one[what + "_by"]
            sure = "" if by >= 4 else ", too little to believe"
            print(f"  {what}: " + ("the same" if nearer not in two else f"{two[nearer]} is {'nearer' if 'motion' in one else 'better'}, by {by} of 10{sure}") + f". {one['why_' + what]}")
        for letter in "AB":
            for worse in one.get("worse_in_" + letter, []):
                print(f"  worse in {two[letter]}: {worse}")


def main():
    ask = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ask.add_argument("folder", help="a new folder, for the pictures alone")
    ask.add_argument("films", nargs="*", metavar="film@second")
    ask.add_argument("--pairs", action="store_true", help="the films two by two, the one beside the other")
    ask.add_argument("--six", nargs=2, metavar=("OLD", "NEW"), help="two builds' six fixed pictures, as farm-1051 farm-1093")
    ask.add_argument("--answers", action="store_true")
    ask = ask.parse_args()
    folder = os.path.abspath(ask.folder)
    if ask.answers:
        return answers(folder)
    if ask.six:
        return six(folder, *ask.six)
    if not ask.films or ask.pairs and len(ask.films) % 2:
        sys.exit("name the films, each with its second: old.mp4@12 new.mp4@12")
    os.makedirs(folder)
    films = [(film.rpartition("@")[0], float(film.rpartition("@")[2])) for film in ask.films]
    key = {}
    if ask.pairs:
        pairs = list(zip(films[::2], films[1::2]))
        random.shuffle(pairs)
        for number, pair in enumerate(pairs, 1):
            pair = random.sample(pair, 2)
            name = f"pair-{number:02}"
            key[name] = {letter: f"{film}@{second:g}" for letter, (film, second) in zip("AB", pair)}
            halves = [os.path.join(folder, letter + ".jpg") for letter in "AB"]
            for half, one in zip(halves, pair):
                strip(*one, 6, half)
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", halves[0], "-i", halves[1], "-filter_complex",
                            "[0]pad=iw:ih+24:0:0:white[a];[a][1]vstack", "-q:v", "3", os.path.join(folder, name + ".jpg")], check=True)
            for half in halves:
                os.remove(half)
    else:
        random.shuffle(films)
        for number, (film, second) in enumerate(films, 1):
            key[f"strip-{number:02}"] = f"{film}@{second:g}"
            strip(film, second, 4, os.path.join(folder, f"strip-{number:02}.jpg"))
    json.dump(key, open(folder + ".key.json", "w"), indent=1)
    open(os.path.join(folder, "ask.txt"), "w").write(ASK[ask.pairs])
    print(f"{len(key)} in {folder}, and what to ask in ask.txt; which is which in {folder}.key.json")


if __name__ == "__main__":
    main()
