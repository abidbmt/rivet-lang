#!/usr/bin/env python3
"""Asks a test player's side of the stand-in the questions that others asked a real player's side.

    python3 tests/standin/outside-player.py [name ...]
    python3 tests/standin/outside-player.py --sort <out.tsv>   every answer that differs, a line each
    python3 tests/standin/outside-player.py --kept --sort <out.tsv>   counts the last run's answers again

The player's half of `outside.py`: r-engine's makers wrote down what a client answered, most in Studio's play mode, some
taken from Roblox's documentation, some with a program of their own that drives a client. The header of each file says
which, and it is told apart here, since only the first is Roblox's word. Nothing of theirs comes into this repository.
"Wrong after a gap" stands below something in the same file that the stand-in says it lacks, and may only follow from it.
What stays otherwise has its reason in `outside.txt`, or, for a player's side alone, in `outside-player.txt`. Answers from
Studio's edit mode, where no game runs, are only counted: no test player's side is like it.

A file runs as the program of the one player of a test, whose screen is 1920 x 1080 as in their recordings. What the
stand-in says it doesn't have is counted by itself, as is what a file never reached after it stopped.

Needs $RIVET (or `rivet`) and the Luau that it names. All of it takes about a minute on four cores.
"""
import collections
import concurrent.futures
import os
import re
import shutil
import signal
import subprocess
import sys

import outside

HERE = os.path.dirname(os.path.abspath(__file__))
SERVER = vars(outside)
SAYS_SO, GAP, FROM, lines = (SERVER[name] for name in ("SAYS_SO", "GAP", "FROM", "lines"))
HOME = os.path.join(FROM, "tools/parity")
# It starts in a folder of its own, from where `compiler/target/debug/rivet` leads nowhere.
RIVET = os.environ.get("RIVET", "rivet")
RIVET = os.path.abspath(RIVET) if "/" in RIVET else RIVET
LUAU = os.environ.get("RIVET_LUAU", "luau")

# What a run says that can't be counted: this file no longer fits what Rivet writes, or the Luau is another.
BROKEN = "outside-player.py doesn't fit this Rivet"

# A game with one player. Its program is put in place of `client.luau`, and the test waits for that to end.
GAME = """client fn hello() -> int {
    print("hello")
    1
}

client let told = hello()

test("a player") {
    await join("Player1", at: Vector3(0, 5, 0))
    await task.wait(7.125)
}
"""
WAITS = """do
		local waited = 0
		repeat waited += task.wait() until rivet_s.asked ~= nil and coroutine.status(rivet_s.asked) == "dead" or waited > 125
		print(if waited > 125 then "--late--" else "--done--")
	end"""
# What the player's side itself uses of Roblox, so that it stands in the file's list of classes: as `standin.rs` has it.
with open(os.path.join(HERE, "../../compiler/src/standin.rs"), encoding="utf-8") as f:
    LISTS = dict(re.findall(r'^const (ON_A_\w+): &str = "((?:[^"\\]|\\.)*)";$', f.read(), re.M | re.S))
USES = re.sub(r"\\\n\s*", "", LISTS["ON_A_SIDE"] + LISTS["ON_A_SCREEN"]).replace('\\"', '"')


def template(folder):
    """What Luau is given for a test with one player, as `rivet test` writes it, with the wait changed."""
    at = os.path.join(folder, "game")
    os.makedirs(at)
    with open(os.path.join(at, "one.rivet"), "w") as f:
        f.write(GAME)
    keep = os.path.join(folder, "keep.sh")
    with open(keep, "w") as f:
        f.write(f'#!/bin/sh\n[ -f client.luau ] && [ ! -d "{folder}/side" ] && cp -r . "{folder}/side"\nexec "{LUAU}" "$@"\n')
    os.chmod(keep, 0o755)
    said = subprocess.run([RIVET, "test", os.path.join(at, "one.rivet")], capture_output=True, text=True, env={**os.environ, "RIVET_LUAU": keep})
    task = os.path.join(folder, "side/task.luau")
    if not os.path.exists(task):
        sys.exit("no test could be made:\n" + said.stdout + said.stderr)
    with open(task) as f:
        text = f.read()
    start = 'local rivet_s = require("./server") '
    assert text.count("task.wait(7.125)") == 1 and text.count(start) == 1
    text = text.replace("task.wait(7.125)", WAITS)
    text = text.replace(start, start + 'rivet_s.asking = "aloud" rivet_s.machine = { screen = { 1920, 1080 } } ')
    # An error of one thread ends a test of ours. On Roblox the file goes on, and so it does here.
    ends = "\tif rivet_failed == nil then\n\t\trivet_failed = message\n\tend\n"
    assert text.count(ends) == 1
    text = text.replace(ends, "")
    with open(task, "w") as f:
        f.write(text)
    os.remove(os.path.join(folder, "side/data.luau"))
    # What a side has of its own in place of Luau's, such as `math`, a file of theirs sees as a game's client does.
    own = os.path.join(folder, "side/client.luau")
    with open(own) as f:
        names = re.match(r"return function\(rivet_s\) local rivet_require = rivet_s\.rivet_require (local [\w, ]+ = [\w., ]+?) return \(function\(\)", f.read())
    if names is None or "rivet_s.math" not in names[1]:
        sys.exit("a client begins otherwise now: tests/standin/outside-player.py")
    os.remove(own)
    # `rivet standin <file>` finds which classes a file uses. This stands in for its Luau, and puts the file on the side.
    # Their own prints went another way than Roblox's log, which some of the files listen to.
    put = os.path.join(folder, "put.sh")
    with open(put, "w") as f:
        f.write(f"""#!/bin/sh
sed -e '1s|^local rivet_require = require local rivet_s = require("./server") rivet_s\\.asking[a-z_., ]* = "aloud"\\(, [a-z]*\\)\\{{0,1\\}} |return function(rivet_s) require("./server").asked = coroutine.running() local rivet_aloud = require("./server").aloud |' \\
    -e '1s| return rivet_s.run(function() | {names[1]} return (function() local print = rivet_aloud |' -e '$s|^end)$|end)() end|' task.luau > client.luau
grep -q '^return function(rivet_s) .* return (function() ' client.luau || {{ echo "{BROKEN}"; exit 1; }}
cp "{folder}"/side/*.luau .
exec "{LUAU}" -O2 task1.luau
""")
    os.chmod(put, 0o755)
    return put


def source(text):
    """Whose word a file of answers is."""
    head = [line for line in text.split("\n") if line.startswith("# ")]
    engine = next((line for line in head if line.startswith("# engine:")), "")
    if "play test's client" in engine:
        return "Studio's play mode"
    if "edit session" in engine:
        return "Studio's edit mode"
    if any(line.startswith("# source: docs") for line in head):
        return "the documentation"
    return "their own program"


def ask(name, prelude, folder, put):
    if put is None:
        kept = os.path.join(folder, name + ".out")
        return told(open(kept, encoding="utf-8").read()) if os.path.exists(kept) else ["--late--"]
    with open(os.path.join(HOME, "probes", name + ".luau"), encoding="utf-8") as f:
        text = f.read()
    at = os.path.join(folder, name + ".luau")
    with open(at, "w", encoding="utf-8") as f:
        f.write(prelude + text.rstrip("\n") + f"\n-- {USES}\n")
    run = subprocess.Popen([RIVET, "standin", at], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=folder, env={**os.environ, "RIVET_LUAU": put}, start_new_session=True)
    try:
        text = run.communicate(timeout=40)[0].decode("utf-8", "replace")
    except subprocess.TimeoutExpired:
        os.killpg(run.pid, signal.SIGKILL)
        run.communicate()
        return ["--late--"]
    if BROKEN in text or "these tests run in the Luau that comes with this Rivet" in text:
        raise SystemExit(f"{name}: {text[:400]}")
    with open(at[:-5] + ".out", "w", encoding="utf-8") as f:
        f.write(text)
    return told(text)


def told(text):
    """What the file itself said, without the name that each line of a player's program begins with."""
    return [line.removeprefix("Player1: ") for line in lines(text.split("\n--rivet--")[0])]


def main():
    SERVER["fetch"]()
    args = [a for a in sys.argv[1:] if a != "--kept"]
    kept = "--kept" in sys.argv
    out = args[args.index("--sort") + 1] if "--sort" in args else None
    names = [a for k, a in enumerate(args) if a != "--sort" and args[k - 1 : k] != ["--sort"]]
    names = names or sorted(n[:-4] for n in os.listdir(os.path.join(HOME, "expected")) if n.endswith(".txt"))
    with open(os.path.join(HOME, "prelude.luau"), encoding="utf-8") as f:
        prelude = "--!gaps aloud\n" + f.read().rstrip("\n") + "\n"
    prelude = prelude.replace("local __ParityBase = 0", f"local __ParityBase = {prelude.count(chr(10))}")
    folder = os.path.join(FROM, "asked-player")
    put = None
    if not kept:
        os.makedirs(folder, exist_ok=True)
        shutil.rmtree(os.path.join(folder, "game"), ignore_errors=True)
        shutil.rmtree(os.path.join(folder, "side"), ignore_errors=True)
        for name in names:
            if os.path.exists(os.path.join(folder, name + ".out")):
                os.remove(os.path.join(folder, name + ".out"))
        put = template(folder)
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        answers = dict(zip(names, pool.map(lambda n: ask(n, prelude, folder, put), names)))
    # What `outside.py` found for the server's half holds here too: its reasons, and where Studio isn't as Roblox's server.
    reasons, own = [], 0
    for file in ("outside-player.txt", "outside.txt"):
        with open(os.path.join(HERE, file), encoding="utf-8") as f:
            reasons += [line.rstrip("\n").split(" :: ") for line in f if " :: " in line]
        own = own or len(reasons)
    used = set()
    servers = SERVER["server_answers"]()
    total, rows = collections.defaultdict(collections.Counter), []
    for name in names:
        with open(os.path.join(HOME, "expected", name + ".txt"), encoding="utf-8", errors="replace") as f:
            text = f.read()
        whose, theirs = source(text), lines(text)
        ours = [re.sub(r"^\[error\] \./client\.luau:", "[error] ./task.luau:", line) for line in answers[name] if line not in ("--done--",)]
        count, wrong = SERVER["compare"](theirs, ours, SERVER["left_out"](text))
        total[whose] += count
        begun = {}
        gap = next((k for k, line in enumerate(ours) if line.startswith(GAP)), len(ours))
        for k, line in enumerate(ours):
            begun.setdefault(line, k)
        for a, b in wrong:
            why = next((k for k, reason in enumerate(reasons) if SERVER["fits"](reason, name, a, b)), None)
            if whose == "Studio's edit mode":
                what = "of a game that doesn't run"
            elif why is not None:
                used.add(why)
                what = "otherwise, with a reason"
            elif any(b in answers_there for _, _, answers_there in servers.get(name, [])):
                what = "as Roblox's server, not as Studio"
            elif begun.get(b, 0) > gap:
                what = "wrong after a gap"
            else:
                what = "wrong"
            total[whose][what] += 1
            rows.append((name, whose, what, a, b))
        stop = next((o for o in reversed(ours) if o.startswith(("[error]", "--late--")) or SAYS_SO.search(o)), ours[-1] if ours else "nothing")
        if count["never asked"]:
            rows.append((name, whose, "never asked", str(count["never asked"]), stop))
        rows += [(name, whose, "not known", "", o) for o in ours if SAYS_SO.search(o) and not o.startswith("[error]")]
    idle = [k for k in range(own) if reasons[k][0] in names and k not in used and not reasons[k][2].startswith("now and then: ")]
    for k in idle:
        print(f"outside-player.txt gives a reason for nothing: {reasons[k][0]} :: {reasons[k][1]}")
    for whose, count in total.items():
        print(f"{whose}: " + ", ".join(f"{n} {what}" for what, n in count.most_common()))
    if out:
        with open(out, "w", encoding="utf-8") as f:
            f.writelines("\t".join(cell.replace("\t", " ") for cell in row) + "\n" for row in rows)
    else:
        for name, whose, what, a, b in rows:
            if what.startswith("wrong"):
                print(f"{name} ({whose})\n  Roblox:   {a[:180]}\n  stand-in: {b[:180]}")
    sys.exit(1 if idle or any(what.startswith("wrong") for _, _, what, _, _ in rows) else 0)


main()
