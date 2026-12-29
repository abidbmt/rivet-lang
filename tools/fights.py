#!/usr/bin/env python3
"""Fights of a game's bots, without anybody playing: what a number changes, why somebody fell, and what would have been.

    python3 tools/fights.py examples/farm fighting.fights_within=20,60        # today's number against these two
    python3 tools/fights.py examples/farm --why --luck 7                      # who falls in a minute of fight 7
    python3 tools/fights.py examples/farm --why "South 5" --luck 7            # and for each of his deaths, why
    python3 tools/fights.py examples/farm --if "South 5" --luck 7 --from 19   # and if he hadn't changed his mind then?

The same luck gives the same fight, down to the last bullet, so everything said here can be looked at again. Each fight is a
test on Rivet's own server: the game has a `fights.rivet`, and this puts its own in the place of that file's tests.

It counts bots, not people, and can't say what is fun. A difference counts as luck unless it is so large that one of 200
rows of fights without any change would show it.
"""
import argparse, collections, math, os, re, shutil, statistics, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RIVET = os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet")
MARK = "-- `tools/fights.py` puts its own in the place of these.\n"
SAYS = {
    "falls": "who fall in a fight",
    "life": "seconds a life lasts, in the middle",
    "metres": "metres a deadly shot goes, in the middle",
    "shots": "shots in a fight",
    "south": "of those who fall, by the south",
}


def play(game, tests):
    """What each test printed, by its name. `tests`: a name and the call that it makes."""
    text = open(os.path.join(game, "fights.rivet")).read()
    assert MARK in text, f"{game}/fights.rivet has no line `{MARK.strip()}`"
    with tempfile.TemporaryDirectory() as folder:
        for beside in ("kits", "framework"):
            os.symlink(os.path.join(ROOT, beside), os.path.join(folder, beside))
        copy = os.path.join(folder, "examples", os.path.basename(os.path.normpath(game)))
        shutil.copytree(game, copy)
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
    told = asks.parse_args()
    game = os.path.abspath(told.game)
    if told.whom:
        what_if(game, told.luck, told.seconds or 60, told.whom, told.since, told.tries)
    elif told.why is not None:
        why(game, told.luck, told.seconds or 60, told.why)
    elif told.number:
        compare(game, told.number, told.fights, told.seconds or 180)
    else:
        asks.error("a number to try, --why or --if")


if __name__ == "__main__":
    main()
