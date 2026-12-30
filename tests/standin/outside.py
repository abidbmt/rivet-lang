#!/usr/bin/env python3
"""Asks Rivet's stand-in server the questions that others asked real Roblox.

    python3 tests/standin/outside.py [name ...]

r-engine (https://github.com/anime-vanguards/roblox-engine-emulator) is a Roblox server by others, under the GNU GPL. Its makers wrote 1,047
files of questions and what Roblox Studio 0.751 answered in December 2026. This fetches them beside, never into this
repository, runs each on the stand-in (`rivet standin`), and lists each answer that is wrong and has no reason in
outside.txt. Where Roblox's own server answers otherwise than Studio, outside-server.txt says what, and that counts: a
test server stands for the server. An answer such as "the stand-in can't say" is honest and only counted; the files
are run with `--!gaps aloud`, so that one that is caught without a word is seen too. A file stops at the first thing
that the stand-in says it doesn't have; what comes after it was never asked, and a file that gave no answer at all is
listed. Exits 1 when a wrong answer has no reason, or a reason has no wrong answer any more (one that begins with "now
and then" may have none).

Needs $RIVET (or `rivet`) and the Luau that it names, as `cargo test` does. All of it takes about a minute on four cores.
"""
import collections
import concurrent.futures
import difflib
import os
import re
import signal
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
COMMIT = "8cc8cd31e2da89ea6656e9e81cf44c2d0c0125a8"
FROM = os.environ.get("R_ENGINE") or os.path.expanduser(f"~/.cache/rivet-outside/{COMMIT}")
SAYS_SO = re.compile(r"the stand-in|which is no number")
GAP = "--gap-- "
NUMBER = re.compile(r"-?\d+(?:\.\d+)?(?:e[-+]?\d+)?")


def fetch():
    if os.path.isdir(os.path.join(FROM, "tools/parity")):
        return
    os.makedirs(FROM, exist_ok=True)
    for args in (
        ["init", "-q"],
        ["remote", "add", "origin", "https://github.com/anime-vanguards/roblox-engine-emulator"],
        ["config", "core.sparseCheckout", "true"],
    ):
        subprocess.run(["git", "-C", FROM, *args], check=args[0] == "init")
    with open(os.path.join(FROM, ".git/info/sparse-checkout"), "w") as f:
        f.write("/tools/parity/\n")
    subprocess.run(["git", "-C", FROM, "fetch", "-q", "--depth", "1", "--filter=blob:none", "origin", COMMIT], check=True)
    subprocess.run(["git", "-C", FROM, "-c", "advice.detachedHead=false", "checkout", "-q", "FETCH_HEAD"], check=True)


def lines(text):
    return [line for line in text.split("\n") if line and not line.startswith("# ")]


def ask(name, prelude, folder, rivet):
    """What the stand-in answers to the questions of `name`."""
    with open(os.path.join(FROM, "tools/parity/probes", name + ".luau"), encoding="utf-8") as f:
        text = f.read()
    at = os.path.join(folder, name + ".luau")
    with open(at, "w", encoding="utf-8") as f:
        f.write(prelude + text)
    # In a group of its own: what never ends is stopped with the Luau that Rivet started for it.
    runs = subprocess.Popen([rivet, "standin", at], stdout=subprocess.PIPE, stderr=subprocess.PIPE, cwd=folder, start_new_session=True)
    try:
        said, wrong = runs.communicate(timeout=60)
    except subprocess.TimeoutExpired:
        os.killpg(runs.pid, signal.SIGKILL)
        said, wrong = runs.communicate()
    with open(at[:-5] + ".out", "wb") as f:
        f.write(said + wrong)
    return lines(said.decode("utf-8", "replace"))


def near(a, b):
    """Whether two answers are the same but for the last digits of their numbers."""
    a, b = (re.sub(r"0x[0-9a-f]+", "0x", re.sub(r"-0(?![\d.])", "0", v)) for v in (a, b))
    if NUMBER.sub("#", a) != NUMBER.sub("#", b):
        return False
    pairs = zip(NUMBER.findall(a), NUMBER.findall(b))
    return all(abs(float(x) - float(y)) <= 1e-4 * max(1, abs(float(x))) for x, y in pairs)


def server_answers():
    """What Roblox's server answered otherwise than Studio, by the file: which of Studio's answers, and what in their place."""
    found, name = {}, None
    with open(os.path.join(HERE, "outside-server.txt"), encoding="utf-8") as f:
        for line in f.read().split("\n"):
            if line.startswith("# "):
                name = line[2:]
                found[name] = []
            elif line.startswith("@ ") and name:
                found[name].append([*map(int, line[2:].split()), []])
            elif line.startswith("+") and name:
                found[name][-1][2].append(line[1:])
    return found


def on_the_server(studio, changes):
    for first, last, answers in reversed(changes):
        studio[first:last] = answers
    return studio


def placed(line, theirs):
    """What stopped a file, as Studio's record says it: by its line in the file, not in the task that we make of it."""
    stop = re.match(r"\[error\] \./task\.luau:(\d+): (.*)", line)
    said = stop and next((t for t in theirs if re.fullmatch(r"probe-error (@\d+: )?" + re.escape(stop[2]), t)), None)
    return said or line


def honest(ours):
    """Whether a file that gave no answer stopped at something that the stand-in says it doesn't have."""
    return any(line.startswith(GAP) or SAYS_SO.search(line) for line in ours)


def fits(reason, name, theirs, ours):
    """A reason is for one answer by how it begins, or for answers of one shape: `Roblox's => ours`, both as patterns."""
    if reason[0] != name:
        return False
    if " => " not in reason[1]:
        return theirs.startswith(reason[1])
    return re.fullmatch(reason[1], f"{theirs} => {ours}") is not None


def compare(theirs, ours):
    """How many are the same, not known and never asked, and each that is wrong with what it should be."""
    count, wrong, unsure, told = collections.Counter(), [], set(), []
    heard = False
    for line in ours:
        if line.startswith(GAP):
            heard = True
            continue
        if heard:
            unsure.add(line)
        # A thread that stops there says it once more, before the answer that it leaves unfinished.
        heard = heard and SAYS_SO.search(line) is not None
        told.append(line)
    ours = [placed(line, theirs) for line in told]
    for what, a, b, c, d in difflib.SequenceMatcher(None, theirs, ours, autojunk=False).get_opcodes():
        if what == "equal":
            count["same"] += b - a
            continue
        left = ours[c:d]
        for line in theirs[a:b]:
            mine = next((o for o in left if o.split(" ")[0] == line.split(" ")[0]), None)
            if mine is None:
                count["never asked"] += 1
                continue
            left.remove(mine)
            if SAYS_SO.search(mine) or mine in unsure:
                count["not known"] += 1
            elif near(line, mine):
                count["same"] += 1
            else:
                wrong.append((line, mine))
    return count, wrong


def main():
    fetch()
    home = os.path.join(FROM, "tools/parity")
    with open(os.path.join(home, "prelude.luau"), encoding="utf-8") as f:
        prelude = f.read().rstrip("\n") + "\n"
    # What their own server gives a file, such as `Context.Join()`, a player: Rivet's gives a test, and no question file.
    context = "local Context = setmetatable({}, { __index = function(_, k) return function() error(`the stand-in has no Context.{k}`, 0) end end })\n"
    prelude = "--!gaps aloud\n" + context + prelude
    prelude = prelude.replace("local __ParityBase = 0", f"local __ParityBase = {prelude.count(chr(10))}")
    names = sys.argv[1:] or sorted(n[:-4] for n in os.listdir(os.path.join(home, "expected/server")) if n.endswith(".txt"))
    reasons = []
    with open(os.path.join(HERE, "outside.txt"), encoding="utf-8") as f:
        for line in f:
            if " :: " in line:
                reasons.append(line.rstrip("\n").split(" :: "))
    rivet = os.environ.get("RIVET", "rivet")
    if os.sep in rivet:
        rivet = os.path.abspath(rivet)
    folder = os.path.join(FROM, "asked")
    os.makedirs(folder, exist_ok=True)
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        answers = dict(zip(names, pool.map(lambda n: ask(n, prelude, folder, rivet), names)))
    total, bad, used, server = collections.Counter(), 0, set(), server_answers()
    for name in names:
        with open(os.path.join(home, "expected/server", name + ".txt"), encoding="utf-8", errors="replace") as f:
            theirs = on_the_server(lines(f.read()), server.get(name, []))
        count, wrong = compare(theirs, answers[name])
        total += count
        if not count["same"] and not wrong and theirs and not honest(answers[name]):
            wrong = [(theirs[0], f"(none of its {len(theirs)} answers: {(answers[name] or ['nothing'])[-1]})")]
        for theirs, ours in wrong:
            why = next((k for k, reason in enumerate(reasons) if fits(reason, name, theirs, ours)), None)
            if why is not None:
                used.add(why)
                total["otherwise, with a reason"] += 1
                continue
            bad += 1
            total["wrong"] += 1
            at = next((k for k, (x, y) in enumerate(zip(theirs, ours)) if x != y), 0)
            print(f"{name}\n  Roblox:   {theirs[max(0, at - 60):at + 120]}\n  stand-in: {ours[max(0, at - 60):at + 120]}")
    for k, (name, start, why) in enumerate(reasons):
        if name in names and k not in used and not why.startswith("now and then: "):
            bad += 1
            print(f"outside.txt gives a reason for nothing: {name} :: {start}")
    print(", ".join(f"{n} {what}" for what, n in total.most_common()))
    sys.exit(1 if bad else 0)


main()
