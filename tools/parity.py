#!/usr/bin/env python3
"""How much of Roblox our test server is known to answer as Roblox does, and what it most often stops at.

    python3 tools/parity.py          # our own questions, a line for each file, in some ten seconds
    python3 tools/parity.py --stops  # what our own and others' questions stop at, the most frequent first

It writes no list of its own. It counts what stands in tests/standin: each question with Roblox's answer (confirmed),
otherwise.txt and the outside lists (different, with the reason), what the stand-in says it doesn't know, and
asked.tsv, the version of Roblox that answered. What was tried in vain stands in platform/tried.md.

`--stops` also reads what the last run of outside.py and outside-player.py left in ~/.cache/rivet-outside, if there is
one. Needs $RIVET (or `rivet`) and the Luau that it names, as `cargo test` does.
"""
import collections
import concurrent.futures
import glob
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASKS = os.path.join(ROOT, "tests", "standin")
sys.path.insert(0, ASKS)
import check  # noqa: E402
import outside  # noqa: E402

RIVET = os.environ.get("RIVET", "rivet")


def ours(name):
    ran = subprocess.run([RIVET, "standin", check.whole(name)], capture_output=True, text=True)
    if not ran.stdout:
        raise SystemExit(f"{name}.luau gave no answer: {ran.stderr[:300]}")
    return ran.stdout


def page(name):
    with open(os.path.join(ASKS, name), encoding="utf-8") as f:
        return f.read()


def versions():
    """Which version of Roblox answered each file, and when."""
    rows = [line.split("\t") for line in page("asked.tsv").splitlines()[1:]]
    return {name: (version, day) for name, version, day in rows}


def stop(line):
    """What a gap is about, without the member that it names: `has no `Folder:Fly`` becomes `has no Folder`."""
    line = line.removeprefix(outside.GAP)
    return re.sub(r"`(\w+)[.:]\w+`", r"\1", line)[:110]


def main():
    names = check.PROBES + check.OR_SAYS_SO
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        said = dict(zip(names, pool.map(ours, names)))
    if "--stops" in sys.argv:
        stops = collections.Counter()
        for text in said.values():
            for line in text.splitlines():
                if found := re.search(r"the stand-in(?: server)? (.*)", line):
                    stops[stop(found[1]) + "  (an answer of ours)"] += 1
        # Most files are asked twice, of a server and of a player: one that stops both times at the same thing counts once.
        files = set()
        for at in glob.glob(os.path.join(outside.FROM, "asked*", "*.out")):
            with open(at, encoding="utf-8", errors="replace") as f:
                gaps = [line.rstrip("\n").removeprefix("Player1: ") for line in f if outside.GAP in line]
            if gaps:
                files.add((os.path.basename(at), stop(gaps[-1])))
        stops.update(what + "  (a file of others)" for _, what in files)
        for what, n in stops.most_common(40):
            print(f"{n:6}  {what}")
        return
    asked, sums = versions(), collections.Counter()
    print(f"{'questions':12} {'same':>6} {'reason':>6} {'unknown':>7} {'wrong':>5}  asked on")
    for name in sorted(names):
        text = page(name + ".roblox")
        answers, known = check.read(name, text), check.otherwise(name)
        wrong, unknown = check.differing(name, text, said[name])
        reason = sum(1 for q in answers if q in known) if name in check.OR_SAYS_SO else 0
        row = {"same": len(answers) - reason - unknown - len(wrong), "reason": reason, "unknown": unknown, "wrong": len(wrong)}
        sums.update(row)
        version, day = asked.get(name, ("not written down", ""))
        print(f"{name:12} {row['same']:6} {row['reason']:6} {row['unknown']:7} {row['wrong']:5}  {version} {day}")
    print(f"{'all':12} {sums['same']:6} {sums['reason']:6} {sums['unknown']:7} {sums['wrong']:5}")
    lists = page("outside.txt") + page("outside-player.txt")
    mend, ask = (len(re.findall(f" :: {what}: ", lists)) for what in ("OURS, TO MEND", "TO ASK"))
    print(f"Of others' questions: {mend} rows of known faults to mend, {ask} rows to ask a real server or player (outside.txt, outside-player.txt)")


if __name__ == "__main__":
    main()
