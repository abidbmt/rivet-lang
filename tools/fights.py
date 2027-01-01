#!/usr/bin/env python3
"""Fights of a game's bots, without anybody playing: what a number changes, why somebody fell, and what would have been.

    python3 tools/fights.py examples/farm fighting.fights_within=20,60        # today's number against these two
    python3 tools/fights.py examples/farm --why --luck 7                      # who falls in a minute of fight 7
    python3 tools/fights.py examples/farm --why "South 5" --luck 7            # and for each of his deaths, why
    python3 tools/fights.py examples/farm --cheats                            # does a bot know what it can't know yet?
    python3 tools/fights.py examples/farm --if "South 5" --luck 7 --from 19   # and if he hadn't changed his mind then?

The same luck gives the same fight, down to the last bullet, so everything said here can be looked at again. Each fight is a
test on Rivet's own server: the game has a `fights.rivet`, and this puts its own in the place of that file's tests.

It counts bots, not people, and can't say what is fun. A difference counts as luck unless it is so large that one of 200
rows of fights without any change would show it.
"""
import argparse, math, os, re, statistics, subprocess, sys, tempfile

import copied

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RIVET = os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet")
MARK = "-- `tools/fights.py` puts its own in the place of these.\n"
SAYS = {
    "falls": "who fall in a fight",
    "life": "seconds a life lasts, in the middle",
    "metres": "metres a deadly shot goes, in the middle",
    "shots": "shots in a fight",
    "walled": "shots with a wall right before the barrel",
    "south": "of those who fall, by the south",
}


def play(game, tests):
    """What each test printed, by its name. `tests`: a name and the call that it makes."""
    text = open(os.path.join(game, "fights.rivet")).read()
    assert MARK in text, f"{game}/fights.rivet has no line `{MARK.strip()}`"
    with tempfile.TemporaryDirectory() as folder:
        copy = os.path.join(folder, os.path.basename(os.path.normpath(game)))
        copied.copy_game(game, copy, private="")
        with open(os.path.join(copy, "fights.rivet"), "w") as f:
            f.write(text[: text.index(MARK)])
            for name, call in tests:
                f.write(f'\ntest("{name}, of tools/fights.py") {{\n    await {call}\n}}\n')
        env = dict(os.environ, RIVET_ORDER="alone")
        env.setdefault("RIVET_FRAMEWORK", os.path.join(ROOT, "framework"))
        ran = subprocess.run(
            [RIVET, "test", copy, "--only", "of tools/fights.py", "--verbose"], env=env, capture_output=True, text=True
        )
    said, now = {}, None
    for line in (ran.stdout + ran.stderr).splitlines():
        head = re.match(r"(ok|FAIL) +(.*), of tools/fights\.py", line)
        if head:
            now = said[head[2]] = []
            if head[1] == "FAIL":
                sys.exit(f"{head[2]} went wrong:\n" + (ran.stdout + ran.stderr)[-3000:])
        elif now is not None:
            now.append(line.strip())
    if len(said) < len(tests):
        sys.exit("not every fight came to its end:\n" + (ran.stdout + ran.stderr)[-3000:])
    return said


def sure(ours, theirs):
    """Whether two rows of fights differ by more than luck: Welch's test, at one in 200."""
    spread = statistics.variance(ours) / len(ours) + statistics.variance(theirs) / len(theirs)
    apart = abs(statistics.mean(ours) - statistics.mean(theirs))
    return apart > 0 and (spread == 0 or apart / math.sqrt(spread) > 2.81 + 7 / len(ours))


def compare(game, turned, fights, seconds):
    """Prints what each value of the one number changes against today's."""
    name, _, values = turned.partition("=")
    sets = [("as today", "")] + [(f"{name} = {v}", f", || {{ numbers.{name} = {v} }}") for v in values.split(",")]
    lucks = range(1, fights + 1)
    said = play(game, [(f"{what}, luck {n}", f"fight({n}, {seconds}{call})") for what, call in sets for n in lucks])
    rows, sums = {}, {}
    for what, _ in sets:
        of = [said[f"{what}, luck {n}"] for n in lucks]
        sums[what] = [[line for line in one if line.startswith("SUM")] for one in of]
        found = [dict(line.split()[1:] for line in one if line.startswith("ROW")) for one in of]
        rows[what] = {key: [float(one[key]) for one in found] for key in found[0]}
    print(f"{fights} fights of {seconds} seconds each, with the same lucks for each row\n")
    today = rows["as today"]
    for key, words in SAYS.items():
        print(f"{words}:")
        for what, row in rows.items():
            mark = "" if what == "as today" else "  sure" if sure(row[key], today[key]) else "  can be luck"
            print(f"  {statistics.mean(row[key]):7.1f}  {what}{mark}")
    for what in rows:
        if what != "as today" and sums[what] == sums["as today"]:
            print(f"\n{what} changes nothing at all: every fight is the same, step for step. The bots don't feel it.")


def deaths(game, luck, seconds):
    """Who fell in a fight: the second, the id, the name, and each question with its answer."""
    found = []
    for line in play(game, [("why", f"why({luck}, {seconds})")])["why"]:
        if line.startswith("FELL"):
            _, at, who, name = line.split(" ", 3)
            found.append((float(at), int(who), name, []))
        elif line.startswith("ASKED"):
            found[-1][3].append(line[6:].split("|", 1))
    return found


def why(game, luck, seconds, whom):
    fell = deaths(game, luck, seconds)
    print(f"Fight {luck}: {len(fell)} fall in {seconds} seconds.")
    if whom and whom not in {one[2] for one in fell}:
        print(f"{whom} isn't among them: " + ", ".join(sorted({one[2] for one in fell})))
    for at, _, name, asked in fell:
        if whom and name != whom:
            continue
        print(f"\n{name}, at {at:.1f} s" + ("" if whom else f": {asked[0][1]}"))
        for question, answer in asked if whom else []:
            print(f"  {question}\n    {answer}")


def by_luck(a, b, of):
    """How often luck alone sets two rows of `of` tries as far apart as `a` and `b` (Fisher's test)."""
    all_ways = math.comb(2 * of, a + b)
    chance = {x: math.comb(of, x) * math.comb(of, a + b - x) / all_ways for x in range(max(0, a + b - of), min(of, a + b) + 1)}
    return sum(p for p in chance.values() if p <= chance[a] * 1.000001)


def what_if(game, luck, seconds, whom, since, tries):
    """The same fight up to a moment, and from there with other lucks: as he is, and if he doesn't change his mind."""
    fell = [one for one in deaths(game, luck, seconds) if one[2] == whom]
    ids = {one[1] for one in fell} or sys.exit(f"{whom} doesn't fall in {seconds} seconds of fight {luck}")
    since = since if since is not None else max(fell[0][0] - 3, 0)
    step = round(since * 60)
    tests = [
        (f"{keeps} {n}", f"if_he({luck}, {step}, {min(ids)}, {1000 + n}, {'true' if keeps else 'false'})")
        for keeps in (False, True)
        for n in range(tries)
    ]
    said = play(game, tests)
    starts = {line for one in said.values() for line in one if line.startswith("AT")}
    assert len(starts) == 1, f"the fight wasn't the same up to {since} s: {starts}"
    falls = {keeps: sum("FALLS true" in said[f"{keeps} {n}"] for n in range(tries)) for keeps in (False, True)}
    chance = by_luck(falls[False], falls[True], tries)
    print(f"Fight {luck}, the same up to {since:.1f} s, and from there {tries} times with another luck each.")
    print(f"As he is, {whom} falls within ten seconds in {falls[False]} of {tries}.")
    print(f"If he doesn't change his mind in them, in {falls[True]} of {tries}.")
    print("That is more than luck." if chance < 0.01 else f"That can be luck: it alone does so in {chance:.0%} of such tries.")


# Two places that hardly anybody sees into, in metres, and what happens there in which second. In each pair only
# something differs that nobody in the north can know of yet.
SHED, HOUSE = "Vector3(20.5, 0, -21.9)", "Vector3(9.55, 0, -4.2)"
PAIRS = {
    "somebody who keeps still, in two places": (f"{SHED}, 1", f"{HOUSE}, 1"),
    "who of four it was that fired": (f"{SHED}, 1, shoots: 14", f"{SHED}, 2, shoots: 14"),
    "a shot, before it can be heard": (f"{SHED}, 1", f"{SHED}, 1, shoots: 14"),
    "somebody who falls, and nobody sees it": (f"{SHED}, 1", f"{SHED}, 1, falls: 14"),
    "somebody who was heard and then falls": (f"{SHED}, 1, shoots: 14", f"{SHED}, 1, shoots: 14, falls: 15"),
}
SOUND = 340
RATE = 60
FROM = 14 * RATE


def cheats(game, lucks, seconds):
    """Each pair twice, and the first step in which a bot acts otherwise before it can know of anything."""
    asked = [(f"{what}, {side}, luck {n}", f"hidden({n}, {seconds}, {pair[side]})")
             for what, pair in PAIRS.items() for side in (0, 1) for n in range(1, lucks + 1)]
    said = play(game, asked)
    bad = 0
    for what, pair in PAIRS.items():
        caught, looked = [], []
        for n in range(1, lucks + 1):
            runs = [said[f"{what}, {side}, luck {n}"] for side in (0, 1)]
            minds = [{int(l.split()[1]): l.split()[2:] for l in run if l.startswith("MIND")} for run in runs]
            first = lambda word: min(int(line.split()[1].split(".")[0]) for run in runs for line in run if line.startswith(word))
            ends = first("SEES")
            if "before it can be heard" in what:
                there = FROM + math.floor(float(minds[1][FROM][1]) / SOUND * RATE)
                ends = min(ends, there)
                if FROM <= first("HEARS") < there:
                    caught.append(f"luck {n}: heard {(there - first('HEARS')) / RATE:.2f} s too soon")
            elif "in two places" in what:
                ends = min(ends, first("HEARS"))
            looked.append(ends / RATE)
            other = next((t for t in sorted(minds[0]) if t < ends and t in minds[1] and minds[0][t][0] != minds[1][t][0]), None)
            if other is not None:
                caught.append(f"luck {n} at {other / RATE:.2f} s")
        bad += len(caught) > 0
        print(f"{'KNOWS IT' if caught else 'ok      '}  {what}{': ' + ', '.join(caught[:3]) if caught else f', looked at until {min(min(looked), seconds):.1f} s'}")
    return bad


def main():
    asks = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    asks.add_argument("game")
    asks.add_argument("number", nargs="?", help="one number and other values for it, as fighting.fights_within=20,60")
    asks.add_argument("--fights", type=int, default=16, help="of each kind (16)")
    asks.add_argument("--seconds", type=int, help="of a fight: 180, and 60 where one asks why")
    asks.add_argument("--luck", type=int, default=1, help="which fight, where one asks why")
    asks.add_argument("--why", nargs="?", const="", help="who fell, or why one of them did")
    asks.add_argument("--if", dest="whom", help="what would have been, had he not changed his mind")
    asks.add_argument("--from", dest="since", type=float, help="from which second on: 3 before he fell")
    asks.add_argument("--tries", type=int, default=20)
    asks.add_argument("--cheats", action="store_true", help="whether a bot acts on what it can't know yet")
    told = asks.parse_args()
    game = os.path.abspath(told.game)
    if told.cheats:
        sys.exit(cheats(game, min(told.fights, 8), told.seconds or 24) > 0)
    elif told.whom:
        what_if(game, told.luck, told.seconds or 60, told.whom, told.since, told.tries)
    elif told.why is not None:
        why(game, told.luck, told.seconds or 60, told.why)
    elif told.number:
        compare(game, told.number, told.fights, told.seconds or 180)
    else:
        asks.error("a number to try, --why, --if or --cheats")


if __name__ == "__main__":
    main()
