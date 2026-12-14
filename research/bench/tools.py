#!/usr/bin/env python3
"""Times the tools of pains 35, 33 and 30 on the same code, and checks what each one made.

    sh research/bench/fetch-tools.sh                  # the tools, into $TOOLS (default /tmp/rc/tools)
    python3 research/bench/tools.py build             # build one place from the same files
    python3 research/bench/tools.py format            # format the same 252,000 lines
    python3 research/bench/tools.py all > research/bench/tools.out

Every tool runs in a network namespace of its own (`unshare -n`), so none can reach the network:
the cloud environment adds the Open Cloud key to requests to apis.roblox.com, and no tool here
needs the network.

build: the Luau of Quenty/NevermoreEngine (1,717 files, 266,874 lines, renamed .lua to .luau) as one
folder in ReplicatedStorage, built into a place file. Every build is read back with Lune and printed
as a sorted list of Instances (path, class, a hash of each script's source), and compared with
Rojo's. Also Nevermore as published, with its own project files, for the tools that read them.

format: corpus F, up to 2,500 lines from each of 148 licensed games and libraries in the collection
(research/bench/tools-corpus.py), formatted in place with each tool's defaults, told the files are
Luau where it asks (StyLua and breathers otherwise read Lua 5.x). Checked: how many files changed; how many it would not format, and why; that each changed file still compiles, to the
same bytecode as before (luau-compile --text -g0 --dump-constants, without lines and without the
types the compiler guesses for registers), and if not, whether only the order changed (the same
constants and instructions); and that a second run changes nothing. Each tool's
output is kept in $WORK/formatted/<tool>.
"""
import os
import re
import shutil
import statistics
import subprocess
import sys
import tempfile
import time
from collections import Counter

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.normpath(os.path.join(HERE, "..", ".."))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
WORK = os.environ.get("WORK", os.path.join(tempfile.gettempdir(), "rivet-bench", "tools"))
LUAU_COMPILE = os.environ.get("LUAU_COMPILE") or os.path.join(os.path.dirname(os.environ.get("RIVET_LUAU", "")), "luau-compile")
LUNE = os.path.join(TOOLS, "lune", "lune")
RUNS = 9


def tool(*parts):
    return os.path.join(TOOLS, *parts)


def run(cmd, cwd=None, check=False):
    """Runs a tool with no network. Returns (seconds, exit code, output)."""
    start = time.perf_counter()
    p = subprocess.run(["unshare", "-n", *cmd], cwd=cwd, capture_output=True, text=True, errors="replace")
    took = time.perf_counter() - start
    if check and p.returncode != 0:
        raise SystemExit(f"{cmd[0]} failed: {p.stderr or p.stdout}")
    return took, p.returncode, p.stdout + p.stderr


def median_ms(times):
    return statistics.median(times) * 1000


# build ------------------------------------------------------------------------------------------

PROJECT = """{
  "name": "bench",
  "tree": {
    "$className": "DataModel",
    "ReplicatedStorage": {
      "$className": "ReplicatedStorage",
      "Src": { "$path": "src" }
    }
  }
}
"""
FUSE = """{
  "project_name": "bench",
  "initStyle": "init",
  "mapping": { "src": "ReplicatedStorage/Src" },
  "customRoutes": {}
}
"""


def corpus_a():
    """Nevermore's Luau, alone, as .luau files, with a Rojo project and a Fuse config."""
    dest = os.path.join(WORK, "a")
    if os.path.isdir(dest):
        return dest
    src = os.path.join(REPOS, "Quenty_NevermoreEngine", "src")
    for root, dirs, files in os.walk(src):
        dirs.sort()
        for f in sorted(files):
            if f.endswith((".lua", ".luau")):
                rel = os.path.relpath(os.path.join(root, f), os.path.dirname(src))
                out = os.path.join(dest, rel[:-4] + ".luau" if rel.endswith(".lua") else rel)
                os.makedirs(os.path.dirname(out), exist_ok=True)
                shutil.copyfile(os.path.join(root, f), out)
    open(os.path.join(dest, "default.project.json"), "w").write(PROJECT)
    open(os.path.join(dest, "fuse.json"), "w").write(FUSE)
    return dest


def dump(place):
    _, code, out = run([LUNE, "run", os.path.join(HERE, "tools-dump.luau"), place])
    if code != 0:
        return None
    return out.splitlines()


def build():
    a = corpus_a()
    files = sum(len(fs) for _, _, fs in os.walk(os.path.join(a, "src")))
    lines = sum(open(os.path.join(r, f), encoding="utf-8").read().count("\n") for r, _, fs in os.walk(os.path.join(a, "src")) for f in fs)
    print(f"== build: {files} files, {lines} lines of Nevermore's Luau, into one place; median of {RUNS} runs")
    out = os.path.join(WORK, "out")
    os.makedirs(out, exist_ok=True)
    builders = {
        "Rojo 7.7.1": lambda o: [tool("rojo", "rojo"), "build", "-o", o, "."],
        "Argon 2.0.29": lambda o: [tool("argon", "bin", "argon"), "build", "-o", o],
        "Fuse 0.2.0": lambda o: [tool("fuse", "fuse"), "compile", "-o", o],
    }
    trees = {}
    for name, cmd in builders.items():
        place = os.path.join(out, name.split()[0].lower() + ".rbxl")
        times = []
        for _ in range(RUNS):
            if os.path.exists(place):
                os.remove(place)
            took, code, text = run(cmd(place), cwd=a)
            if code != 0:
                print(f"build | {name} | failed: {text.strip().splitlines()[-1]}")
                break
            times.append(took)
        else:
            trees[name] = dump(place)
            print(f"build | {name} | {median_ms(times):.0f} ms | {os.path.getsize(place):,} bytes | {len(trees[name]):,} Instances")
    base = trees.get("Rojo 7.7.1")
    for name, tree in trees.items():
        if name == "Rojo 7.7.1" or tree is None:
            continue
        mine, theirs = set(tree), set(base)
        kinds = {}
        for line in mine ^ theirs:
            kinds[line.split("\t")[1]] = kinds.get(line.split("\t")[1], 0) + 1
        what = ", ".join(f"{k} {v}" for k, v in sorted(kinds.items())) or "none"
        print(f"build | {name} | lines that differ from Rojo's tree: {len(mine ^ theirs)} ({what})")

    # Nevermore as published: its own project file, nested projects, JSON, models and text. Its root
    # is a Folder, so it builds into a model.
    nm = os.path.join(REPOS, "Quenty_NevermoreEngine")
    print(f"== build: Nevermore as published, with its own default.project.json; median of {RUNS} runs")
    for name, cmd in {
        "Rojo 7.7.1": lambda o: [tool("rojo", "rojo"), "build", "-o", o, "."],
        "Argon 2.0.29": lambda o: [tool("argon", "bin", "argon"), "build", "-o", o],
    }.items():
        place = os.path.join(out, "nm-" + name.split()[0].lower() + ".rbxm")
        times = []
        for _ in range(RUNS):
            if os.path.exists(place):
                os.remove(place)
            took, code, text = run(cmd(place), cwd=nm)
            if code != 0:
                print(f"published | {name} | failed: {text.strip().splitlines()[-1]}")
                break
            times.append(took)
        else:
            trees["nm " + name] = dump(place)
            print(f"published | {name} | {median_ms(times):.0f} ms | {os.path.getsize(place):,} bytes | {len(trees['nm ' + name]):,} Instances")
    if trees.get("nm Rojo 7.7.1") and trees.get("nm Argon 2.0.29"):
        diff = set(trees["nm Rojo 7.7.1"]) ^ set(trees["nm Argon 2.0.29"])
        print(f"published | Argon 2.0.29 | lines that differ from Rojo's tree: {len(diff)}")
        for line in sorted(diff)[:6]:
            print(f"published | Argon 2.0.29 | {'only Argon' if line in trees['nm Argon 2.0.29'] else 'only Rojo'}: {line}")


# format -----------------------------------------------------------------------------------------


def corpus_f():
    dest = os.path.join(WORK, "f")
    if not os.path.isdir(dest):
        subprocess.run([sys.executable, "-I", os.path.join(HERE, "tools-corpus.py"),
                        os.path.join(ROOT, "research", "out", "census.json"), REPOS, dest], check=True)
    return dest


def luau_files(d):
    return sorted(os.path.relpath(os.path.join(r, f), d) for r, _, fs in os.walk(d) for f in fs if f.endswith((".lua", ".luau")))


def bytecode(path):
    """The file's bytecode as text, without lines or the types the compiler guesses for registers."""
    p = subprocess.run([LUAU_COMPILE, "--text", "-g0", "--dump-constants", path], capture_output=True, text=True, errors="replace")
    if p.returncode != 0 or "SyntaxError" in p.stdout:
        return None
    return "\n".join(l for l in p.stdout.splitlines() if not re.match(r"R\d+: ", l))


def shape(code):
    """What the bytecode holds, without its order: constants and instructions, leaving out MOVEs.
    Two files with the same shape and other bytecode run the same steps in another order."""
    c = Counter()
    for l in code.splitlines():
        m = re.match(r"K\d+: (.*)", l)
        if m:
            c["K " + m.group(1)] += 1
        elif l.split() and l.split()[0].isupper() and l.split()[0] != "MOVE":
            c[l.split()[0]] += 1
    return c


# How each tool names a file it would not format.
REFUSED = {
    "StyLua": re.compile(r"could not format file \./(\S+?): "),
    "larvae": re.compile(r"^✗ (.+?), ", re.M),
    "breathers": re.compile(r"× (.+?): Syntax errors"),
    "instar": re.compile(r",-\[(.+?):\d+:\d+\]"),
}


def snapshot(d, files):
    return {f: open(os.path.join(d, f), "rb").read() for f in files}


def format_():
    f = corpus_f()
    files = luau_files(f)
    lines = sum(open(os.path.join(f, x), "rb").read().count(b"\n") for x in files)
    print(f"== format: corpus F, {len(files)} files, {lines} lines from 148 projects; median of 5 runs, each on a fresh copy")
    before = snapshot(f, files)
    compiled = {x: bytecode(os.path.join(f, x)) for x in files}
    print(f"format | corpus | Luau 0.750 cannot compile {sum(1 for v in compiled.values() if v is None)} of the files as they are")
    formatters = {
        "StyLua 2.7.0": lambda d: [tool("stylua", "stylua"), "--syntax", "luau", "."],
        "larvae 0.11.0": lambda d: [tool("larvae", "larvae"), "fmt", "."],
        "breathers 0.6.7": lambda d: [tool("breathers", "breathers-x86_64-unknown-linux-gnu", "breathers"), "-q", "-l", "luau", "."],
    }
    instar = os.path.join(TOOLS, "instar", "instar")
    if os.path.exists(instar):
        formatters["instar 0.2.8"] = lambda d: [instar, "format", "."]
    for name, cmd in formatters.items():
        times, code, text = [], 0, ""
        for i in range(5):
            d = os.path.join(WORK, "fmt")
            shutil.rmtree(d, ignore_errors=True)
            shutil.copytree(f, d)
            took, code, text = run(cmd(d), cwd=d)
            times.append(took)
        after = snapshot(d, files)
        changed = [x for x in files if after[x] != before[x]]
        new = {x: bytecode(os.path.join(d, x)) for x in changed if compiled[x] is not None}
        broken = [x for x in new if new[x] is None]
        different = [x for x in new if new[x] is not None and new[x] != compiled[x]]
        moved = [x for x in different if shape(new[x]) == shape(compiled[x])]
        refused = sorted(set(REFUSED[name.split()[0]].findall(text)))
        _, _, _ = run(cmd(d), cwd=d)
        again = snapshot(d, files)
        unstable = [x for x in files if again[x] != after[x]]
        print(f"format | {name} | {median_ms(times):.0f} ms | changed {len(changed)} of {len(files)} files"
              f" | refused {len(refused)}, of which Luau parses {sum(1 for x in refused if compiled.get(x) is not None)}"
              f" | broken {len(broken)} | compiles differently {len(different)}, of which only lines moved {len(moved)}"
              f" | changed by a second run {len(unstable)}")
        for x in broken[:5]:
            print(f"format | {name} | broken: {x}")
        for x in [x for x in different if x not in moved][:5] + moved[:3]:
            print(f"format | {name} | compiles differently{' (lines moved)' if x in moved else ''}: {x}")
        for x in unstable[:3]:
            print(f"format | {name} | changed by a second run: {x}")
        keep = os.path.join(WORK, "formatted", name.split()[0])
        shutil.rmtree(keep, ignore_errors=True)
        shutil.move(d, keep)


def main():
    job = sys.argv[1] if len(sys.argv) > 1 else "all"
    if not os.path.exists(LUAU_COMPILE):
        raise SystemExit('luau-compile not found: run eval "$(sh tools/build-luau.sh)" first')
    os.makedirs(WORK, exist_ok=True)
    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores, a shared cloud machine")
    if job in ("build", "all"):
        build()
    if job in ("format", "all"):
        format_()


if __name__ == "__main__":
    main()
