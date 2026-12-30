#!/usr/bin/env python3
"""Of the shots that hit on a player's screen, how many count when their line stops now and then?

    python3 tools/pauses.py [lucks] [first]     every line below, with so many lucks each (3)

One luck says little: with one the farm passed at a ping of 100 ms, with the next it didn't. So each line is played with
several, and the sum counts. `otherwise.yml` runs this each night with five new ones. It takes about 20 seconds a run."""
import concurrent.futures, os, re, subprocess, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# The line: ping, what is lost of a hundred, how long it stops once in ten seconds. Then how many of a hundred must count.
# 97 is the promise, for the lines that most players have. The others are worse than what the farm goes back for (`oldest`,
# 0.3 seconds): more would mean that somebody is hit who has been behind a wall for longer than that. They only mustn't
# get worse.
LINES = [((40, 0, 300), 97), ((100, 0, 300), 97), ((150, 2, 300), 94), ((40, 0, 600), 91)]
TEST = "of two hundred shots"


def run(line, luck):
    rivet = os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet")
    ping, loss, pause = map(str, line)
    ran = subprocess.run([rivet, "test", os.path.join(ROOT, "examples/farm"), "--verbose", "--only", TEST, "--ping", ping, "--loss", loss, "--pause", pause],
                         env=os.environ | {"RIVET_LUCK": str(luck)}, capture_output=True, text=True)
    said = re.search(r"(\d+) hit on the screen, (\d+) of them on the server too", ran.stdout)
    if not said:
        sys.exit(f"luck {luck}, {line}: the test said nothing\n{ran.stdout[-2000:]}{ran.stderr[-2000:]}")
    return int(said[1]), int(said[2])


def main():
    lucks, first = [int(n) for n in sys.argv[1:]] + [3, 1][len(sys.argv) - 1:]
    too_few = 0
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as side:
        runs = {line: [side.submit(run, line, first + k) for k in range(lucks)] for line, _ in LINES}
        for line, least in LINES:
            each = [one.result() for one in runs[line]]
            hit, count = map(sum, zip(*each))
            share = 100 * count / hit
            too_few += share < least
            print(f"ping {line[0]} ms, {line[1]} of 100 lost, stops of {line[2] / 1000:g} s: {share:.1f} of 100 count, at least {least}{'' if share >= least else ': TOO FEW'}"
                  f"  ({', '.join(f'{b} of {a}' for a, b in each)})", flush=True)
    sys.exit(1 if too_few else 0)


if __name__ == "__main__":
    main()
