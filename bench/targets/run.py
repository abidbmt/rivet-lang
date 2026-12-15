#!/usr/bin/env python3
"""Times every form of one job: Rivet's, the target, and each library in the collection.

    eval "$(sh tools/build-luau.sh)"                 # Luau 0.750
    sh research/pains/clone.sh /tmp/rc/repos         # the collection (once)
    python3 bench/targets/run.py swarm               # off Roblox: nine runs each, taking turns
    python3 bench/targets/run.py swarm --roblox 3    # and three Luau execution tasks on Roblox
    python3 bench/targets/run.py swarm jecs target   # only these forms

A job is a folder here. `main.rivet` is Rivet's version, compiled at -O1 as `rivet`; when it has a
client's part, the server's and the client's run in one Luau, the server's first. Every other
`x.luau` is a form named x: `target.luau` is the target, the rest are libraries or other ways by
hand. `prelude.luau`, when there, goes before each Luau form (never before Rivet's); `stand-in.luau`
(the job's, or this folder's) goes before everything off Roblox only, so on Roblox every name is
Roblox's own. A form's lines `--!mount Name=repo/path` mount that library from the clones, at the
commit research/pains/out/code.json names, through research/bench/bundle.py (required as
`require(Packages.Name)`), or at another commit, `repo/path@commit`, when the census's is broken;
`--!mount Name=npm/pkg/path` reads the npm packages fetch-npm.sh fetched, and `Name=./path` a file
of the job's own, such as code a library wrote for it. `--!alias name=repo/path` gives the mounted
code a `require("@name/...")` alias that its build tool, not a .luaurc, holds. A form marked `--!roblox-only` needs Roblox's own types as its library loads, and runs
only there. A job's `remote-stand-in.luau` goes before every form, off Roblox and on it, since a
Luau execution task has no players to send to. A job's `harness.luau`, when there, times every
form alike: each form is a module handing it functions (Rivet's, the names its `--!form` line
lists), and it goes after the form. A stand-in that is the one line `--!use path` is that file.

Each run prints a line for each thing timed, `<time> <unit>, <form>: <what the world holds after>`,
and may print `<n> bytes a <remote>, <m> as sent`. Every form must print the same thing after its
name for each unit, or the run says which differ. Off Roblox each form runs in a
process of its own, interpreted (-O2) and native (--codegen -O2), taking turns so a busy spell on
the machine slows all alike; on Roblox each task runs every form seven times, in turns, so all run
on the same machine (Roblox has machines of two speeds), and a task's run of a form is the middle
of its seven, with `--!optimize 2` at the top, and Rivet and the target again with `--!native`.
Beside each form's middle time, the report gives its time over the target's run by run (the same
task on Roblox, the same turn off it): the middle of those and how many runs it was faster in.
"""
import json
import os
import re
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
NPM = os.environ.get("NPM", "/tmp/rc/npm")
OUT = os.path.join(os.environ.get("TMPDIR", "/tmp"), "rivet-targets")
LUAU = os.environ.get("RIVET_LUAU", "luau")
sys.path.insert(0, os.path.join(ROOT, "research", "bench"))
import bundle  # noqa: E402  research/bench/bundle.py, read only

LINE = re.compile(r"^([\d.]+) (\S+(?: a \w+)?), ([\w.-]+): (.*)$")
BYTES = re.compile(r"^(\d+) bytes a (\w+), (\d+) as sent$")


def heads():
    with open(os.path.join(ROOT, "research", "pains", "out", "code.json"), encoding="utf-8") as f:
        return {name: entry["head"] for name, entry in json.load(f).items()}


def at_census_commit(repo, wanted):
    path = os.path.join(REPOS, repo)
    have = subprocess.run(["git", "-C", path, "rev-parse", "HEAD"], capture_output=True, text=True).stdout.strip()
    if wanted and have != wanted:
        subprocess.run(["git", "-C", path, "checkout", "-q", wanted], check=True)
    return wanted or have


def build(job, form, roblox):
    """The file that runs one form: off Roblox with the stand-in first, on Roblox without."""
    folder = os.path.join(HERE, job)
    os.makedirs(OUT, exist_ok=True)
    stand_in = os.path.join(folder, "stand-in.luau")
    if not os.path.exists(stand_in):
        stand_in = os.path.join(HERE, "stand-in.luau")
    head = "--!optimize 2\n"
    if roblox == "native":
        head += "--!native\n"
    stands = ""
    if not roblox:
        stands += stand_in_text(stand_in) + "\n"
    remotes = os.path.join(folder, "remote-stand-in.luau")
    if os.path.exists(remotes):
        stands += open(remotes, encoding="utf-8").read() + "\n"
    if form == "rivet":
        body = subprocess.run(
            [os.path.join(ROOT, "compiler", "target", "release", "rivet"), "luau", os.path.join(folder, "main.rivet"), "-O1"],
            check=True, capture_output=True, text=True,
        ).stdout
        body = body.replace("--!optimize 2\n", "")
        marker = "-- ---- each player's client ----\n"
        if marker in body:
            server, client = body.split(marker)
            part = lambda text: "do\n" + text[: last_return(text)] + "end\n"
            body = part(server) + part(client) + "rivet_bench_join()\n"
    else:
        source = os.path.join(folder, form + ".luau")
        text = open(source, encoding="utf-8").read()
        prelude = os.path.join(folder, "prelude.luau")
        if os.path.exists(prelude):
            text = open(prelude, encoding="utf-8").read() + "\n" + text
        mounts = re.findall(r"(?m)^--!mount (\S+)=(\S+)$", text)
        if mounts:
            census = heads()
            specs = []
            for name, path in mounts:
                if path.startswith("npm/"):
                    specs.append((name, os.path.join(NPM, path[4:])))
                elif path.startswith("./"):
                    specs.append((name, os.path.join(folder, path[2:])))
                else:
                    path, _, commit = path.partition("@")
                    repo = path.split("/")[0]
                    at_census_commit(repo, commit or census.get(repo))
                    specs.append((name, os.path.join(REPOS, path)))
            aliases = {n.lower(): os.path.join(REPOS, p) for n, p in re.findall(r"(?m)^--!alias (\S+)=(\S+)$", text)}
            plain = os.path.join(OUT, f"{job}-{form}.src.luau")
            open(plain, "w", encoding="utf-8").write(text)
            text = bundle_without_stand_in(plain, specs, aliases)
        body = text
    harness = os.path.join(folder, "harness.luau")
    if os.path.exists(harness):
        body = with_harness(body, form, open(harness, encoding="utf-8").read())
    # A module with any `@native` function runs only those as native code, and one with none runs
    # all of it so under --codegen: the stand-ins, which stand for Roblox's own C++, run as native
    # code for every form alike.
    if "@native" in body and roblox != "native":
        stands = native(stands)
    name = f"{job}-{form}" + {None: "", "o2": ".roblox", "native": ".native"}[roblox or None] + ".luau"
    path = os.path.join(OUT, name)
    open(path, "w", encoding="utf-8").write(head + stands + body)
    return path


def stand_in_text(path):
    """A stand-in's text; one that is a single line `--!use path` is that file, from the repository's
    root, so a job can run on the Instances research/bench timed its libraries on."""
    text = open(path, encoding="utf-8").read()
    use = re.fullmatch(r"--!use (\S+)\s*", text)
    return open(os.path.join(ROOT, use.group(1)), encoding="utf-8").read() if use else text


def last_return(text):
    """Where a side of Rivet's module gives back what it gives: `return nil`, or the table of its
    files' exports (`return {...}`), its last line that starts `return`."""
    return text.rindex("\nreturn ") + 1


def with_harness(body, form, harness):
    """A form as a module whose functions the job's harness times: the form's Luau runs inside a
    function, and the harness after it gets what it gives back as `rivet_form`. Rivet's program
    gives back nothing (`return nil`), or its files' typed modules' tables, so it gives the names the
    harness's `--!form` line lists in place of either."""
    names = [n.strip() for n in re.search(r"(?m)^--!form (.+)$", harness).group(1).split(",")]
    if form == "rivet":
        end = last_return(body)
        body = body[:end] + "return { " + ", ".join(f"{n} = {n}" for n in names) + " }\n"
    return f"local rivet_form = (function()\n{body}\nend)()\nlocal rivet_form_name = \"{form}\"\n{harness}"


def native(text):
    """Every function in the text marked `@native`."""
    text = re.sub(r"(?m)^(\s*)((?:local )?function )", r"\1@native \2", text)
    return re.sub(r"([=(,] *)function\(", r"\1@native function(", text)


def bundle_without_stand_in(bench, mounts, aliases):
    """research/bench/bundle.py's bundle, with this job's stand-in in place of research's, and the
    form's own aliases beside each .luaurc's."""
    empty = os.path.join(OUT, "empty-stand-in")
    os.makedirs(empty, exist_ok=True)
    open(os.path.join(empty, "stand-in.luau"), "w").write("")
    saved = bundle.HERE, bundle.luaurc_aliases
    bundle.HERE = empty
    bundle.luaurc_aliases = lambda directory: {**aliases, **saved[1](directory)}
    try:
        return bundle.bundle(bench, mounts)
    finally:
        bundle.HERE, bundle.luaurc_aliases = saved


def forms_of(job, only):
    folder = os.path.join(HERE, job)
    names = sorted(f[:-5] for f in os.listdir(folder) if f.endswith(".luau") and f not in ("prelude.luau", "stand-in.luau", "remote-stand-in.luau", "harness.luau"))
    names = (["rivet"] if os.path.exists(os.path.join(folder, "main.rivet")) else []) + names
    return [n for n in names if not only or n in only]


def roblox_only(job, form):
    """A form whose library needs Roblox's own types as it loads, marked `--!roblox-only`."""
    path = os.path.join(HERE, job, form + ".luau")
    return os.path.exists(path) and "\n--!roblox-only" in "\n" + open(path, encoding="utf-8").read()


TURNS = 7  # each form's turns in one task on Roblox


def middle(xs):
    xs = sorted(xs)
    return xs[(len(xs) - 1) // 2]


def report(title, runs):
    """runs: form -> list of runs, each a list of (time, unit, rest) and the bytes lines. Prints the
    middle time of each unit for each form, and checks the rest."""
    print(f"== {title}")
    units = []
    for got in runs.values():
        for run in got:
            for _, unit, _ in run[0]:
                if unit not in units:
                    units.append(unit)
    for unit in units:
        rests = {}
        for form, got in runs.items():
            times = [t for run in got for t, u, _ in run[0] if u == unit]
            if not times:
                print(f"{form:24} failed")
                continue
            rest = next(r for run in got for _, u, r in run[0] if u == unit)
            print(f"{form:24} {middle(times):10.3f} {unit}   ({len(times)} runs: {', '.join(str(t) for t in times)})")
            paired = paired_with_target(runs, form, unit)
            if paired:
                print(f"{'':24} {paired}")
            rests.setdefault(rest, []).append(form)
        if len(rests) > 1:
            print("!! the forms differ in what they hold after:")
            for rest, forms in rests.items():
                print(f"   {', '.join(forms)}: {rest}")
    weighed = {form: got[0][1] for form, got in runs.items() if got and got[0][1]}
    if weighed:
        print("bytes, as Roblox would send them before (and after) packing:")
        for form, lines in weighed.items():
            print(f"{form:24} " + ", ".join(f"{name} {raw}" + (f" ({sent})" if sent != raw else "") for name, raw, sent in lines))


def paired_with_target(runs, form, unit):
    """The form's time over the target's in the same run, when both have every run."""
    target = next((f for f in runs if f.split(" ")[0] == "target" and f.split(" ")[1:] == form.split(" ")[1:]), None)
    if target is None or target == form or len(runs[target]) != len(runs[form]):
        return ""
    ratios = []
    for mine, theirs in zip(runs[form], runs[target]):
        a = [t for t, u, _ in mine[0] if u == unit]
        b = [t for t, u, _ in theirs[0] if u == unit]
        if len(a) != 1 or len(b) != 1:
            return ""
        ratios.append(a[0] / b[0])
    faster = sum(1 for r in ratios if r < 1)
    return f"over the target, run by run: middle {middle(ratios):.3f}, faster in {faster} of {len(ratios)}"


def parse(text, form):
    """The form's timed lines, and the bytes lines printed before them, which are its own."""
    found, weighed, pending = [], [], []
    for line in text.splitlines():
        b = BYTES.match(line.strip())
        if b:
            pending.append((b.group(2), int(b.group(1)), int(b.group(3))))
            continue
        m = LINE.match(line.strip())
        if m:
            if m.group(3) == form:
                found.append((float(m.group(1)), m.group(2), m.group(4)))
                weighed.extend(pending)
            pending = []
    return (found, weighed) if found else None


def run_off(job, forms, rounds):
    files = {f: build(job, f, None) for f in forms}
    for level, flags in (("interpreted, -O2", ["-O2"]), ("native, --codegen -O2", ["--codegen", "-O2"])):
        runs = {f: [] for f in forms}
        for _ in range(rounds):
            for f in forms:
                p = subprocess.run([LUAU, *flags, files[f]], capture_output=True, text=True)
                got = parse(p.stdout, f)
                if got is None:
                    sys.stderr.write(f"{f}: {p.stdout[-400:]}{p.stderr[-800:]}\n")
                else:
                    runs[f].append(got)
        report(f"off Roblox, {level}", runs)


def run_roblox(job, forms, rounds):
    """Each task runs every form seven times, in turns (A B B A A B ...), so all of them run on one
    machine (Roblox lands tasks on machines of two speeds), and a task's run of a form is the middle
    of its seven: a slow machine's busy spells move one turn by a tenth. Rivet and the target run
    again, together, with `--!native`."""
    for kind, names in (("o2", forms), ("native", [f for f in forms if f in ("rivet", "target")])):
        if not names:
            continue
        files = {f: build(job, f, kind) for f in names}
        label = lambda f: f + ("" if kind == "o2" else " --!native")
        runs = {label(f): [] for f in names}
        for r in range(rounds):
            order = names if r % 2 == 0 else names[::-1]
            turns = [f for t in range(TURNS) for f in (order if t % 2 == 0 else order[::-1])]
            path = together(job, kind, [(f, files[f]) for f in turns])
            for wait in (30, 60, 120, 240, 0):
                p = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), path],
                                   capture_output=True, text=True)
                if "answered 429" not in p.stdout + p.stderr or not wait:
                    break
                time.sleep(wait)  # Open Cloud's limit on new tasks: wait and ask again
            for f in names:
                got = parse(p.stdout, f)
                if got is None:
                    sys.stderr.write(f"{f} on Roblox: {p.stdout[-400:]}{p.stderr[-800:]}\n")
                    continue
                found, weighed = got
                units = []
                for _, u, _ in found:
                    if u not in units:
                        units.append(u)
                middle_of = [(middle([t for t, v, _ in found if v == u]), u, next(r for _, v, r in found if v == u)) for u in units]
                runs[label(f)].append((middle_of, weighed[: len(weighed) // TURNS or None]))
        report(f"on Roblox 0.750, Luau execution tasks, each the middle of {TURNS} turns{' (--!native)' if kind == 'native' else ''}", runs)


def together(job, kind, built):
    """One task's Luau: each form's file as a function of its own, called in the order given."""
    head = "--!optimize 2\n" + ("--!native\n" if kind == "native" else "")
    parts, calls, seen = [], [], {}
    for form, path in built:
        if form not in seen:
            seen[form] = len(seen)
            text = open(path, encoding="utf-8").read()
            text = text.replace("--!optimize 2\n", "", 1).replace("--!native\n", "", 1)
            parts.append(f"local function form_{seen[form]}()\n{text}\nend\n")
        calls.append(f"form_{seen[form]}()\n")
    path = os.path.join(OUT, f"{job}-{'-'.join(seen)}.{kind}.luau")
    open(path, "w", encoding="utf-8").write(head + "".join(parts) + "".join(calls))
    return path


def main():
    args = sys.argv[1:]
    if not args:
        sys.exit(__doc__)
    job = args.pop(0)
    roblox = 0
    if "--roblox" in args:
        i = args.index("--roblox")
        roblox = int(args[i + 1])
        del args[i:i + 2]
    rounds = int(os.environ.get("ROUNDS", "9"))
    forms = forms_of(job, args)
    luau_version = open(os.path.join(ROOT, "tools", "luau-version")).read().strip()
    print(f"{job}: Luau {luau_version}, {subprocess.run(['date', '-u', '+%F'], capture_output=True, text=True).stdout.strip()}, "
          f"{os.cpu_count()} cores, a shared cloud machine")
    if rounds:
        run_off(job, [f for f in forms if not roblox_only(job, f)], rounds)
    if roblox:
        run_roblox(job, forms, roblox)


if __name__ == "__main__":
    main()
