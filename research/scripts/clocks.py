#!/usr/bin/env python3
"""How the collection reads the clock and waits, and every clock or timer module in it (pain 61,
research/clocks.md).

    python3 research/scripts/clocks.py /tmp/rc/repos > research/out/clocks.tsv

Two parts. First, every Luau file that is not a test, in every project: the calls that read a clock
(`tick()`, `os.time()`, `os.clock()`, `time()`, `DateTime.now()`, `workspace:GetServerTimeNow()`,
`os.date(`) and the calls that wait or run later (`wait(`, `delay(`, `spawn(` as Roblox's old
globals, `task.wait(`, `task.delay(`, and `Heartbeat`/`RenderStepped`/`Stepped` connections),
counted per project and in all. Second, the clock and timer modules: a file, Luau or TypeScript and
not a test, named for one (timer, clock, cooldown, stopwatch, countdown, interval, timeout, timespan,
duration, time sync, server time, or `time`), with the clock calls it makes. A row a module:

    module | project | file | lines | reads (which clocks) | waits (which ways)

then a row a project with its counts, then the totals.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
SKIP_DIR = re.compile(r"^(\.git|node_modules|tests?|specs?|__tests__|benches|benchmarks?|examples?|docs|out|dist|vendor|_Index|Packages|\.lune|\.lpm)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$", re.I)
CODE = re.compile(r"\.(luau?)$", re.I)
MODULE = re.compile(r"^(.*(timer|clock|cooldown|stopwatch|countdown|interval|timeout|timespan|duration|timesync|servertime).*|time|timeutils?|init)\.(luau?|tsx?)$", re.I)
FOLDER = re.compile(r"(timer|clock|cooldown|stopwatch|countdown|interval|timeout|timespan|duration|timesync|servertime|^time$)", re.I)

READS = {
    "tick()": re.compile(r"(?<![\w.:])tick\(\)"),
    "os.time()": re.compile(r"\bos\.time\("),
    "os.clock()": re.compile(r"\bos\.clock\("),
    "time()": re.compile(r"(?<![\w.:])time\(\)"),
    "DateTime.now()": re.compile(r"\bDateTime\.now\("),
    "GetServerTimeNow()": re.compile(r"[:.]GetServerTimeNow\("),
    "os.date()": re.compile(r"\bos\.date\("),
}
WAITS = {
    "wait()": re.compile(r"(?<![\w.:])wait\("),
    "delay()": re.compile(r"(?<![\w.:])delay\("),
    "spawn()": re.compile(r"(?<![\w.:])spawn\("),
    "task.wait()": re.compile(r"\btask\.wait\("),
    "task.delay()": re.compile(r"\btask\.delay\("),
    "a frame event": re.compile(r"\b(Heartbeat|RenderStepped|Stepped|PreSimulation|PostSimulation|PreRender)\b"),
}


def strip_comments(text):
    text = re.sub(r"--\[(=*)\[.*?\]\1\]", "", text, flags=re.S)
    return "\n".join(re.sub(r"--.*$", "", line) for line in text.split("\n"))


def walk(project):
    for root, dirs, files in os.walk(os.path.join(REPOS, project)):
        dirs[:] = sorted(d for d in dirs if not SKIP_DIR.match(d))
        for f in sorted(files):
            if not SKIP_FILE.search(f):
                yield root, f


def counts(text, table):
    return {name: len(rx.findall(text)) for name, rx in table.items()}


projects = sorted(p for p in os.listdir(REPOS) if os.path.isdir(os.path.join(REPOS, p)) and p not in ("npm", "forest"))
modules = []
per_project = {}
totals = collections.Counter()
users = collections.Counter()
for project in projects:
    pc = collections.Counter()
    for root, f in walk(project):
        path = os.path.join(root, f)
        rel = os.path.relpath(path, os.path.join(REPOS, project))
        is_code = CODE.search(f)
        named = MODULE.match(f) and (f.lower().split(".")[0] not in ("init", "index") or FOLDER.search(os.path.basename(root)))
        if not is_code and not named:
            continue
        try:
            text = strip_comments(open(path, encoding="utf-8", errors="replace").read())
        except OSError:
            continue
        r, w = counts(text, READS), counts(text, WAITS)
        if is_code:
            pc.update(r)
            pc.update(w)
        if named and (f.lower().split(".")[0] not in ("init", "index") or FOLDER.search(os.path.basename(root))):
            if any(r.values()) or any(w.values()) or re.search(r"timer|clock|cooldown|interval|timeout", f, re.I):
                lines = sum(1 for line in text.split("\n") if line.strip())
                modules.append((project, rel, lines, r, w))
    per_project[project] = pc
    totals.update(pc)
    for k, v in pc.items():
        if v:
            users[k] += 1

names = list(READS) + list(WAITS)
print("# clock and timer modules: module | project | file | lines | reads | waits")
for project, rel, lines, r, w in modules:
    reads = ", ".join(f"{k} {v}" for k, v in r.items() if v) or "none"
    waits = ", ".join(f"{k} {v}" for k, v in w.items() if v) or "none"
    print(f"module\t{project}\t{rel}\t{lines}\t{reads}\t{waits}")
print("# per project: project | " + " | ".join(names))
for project in projects:
    pc = per_project[project]
    if any(pc.values()):
        print("project\t" + project + "\t" + "\t".join(str(pc[n]) for n in names))
print(f"# {len(projects)} projects; uses in all, and projects that use each")
for n in names:
    print(f"total\t{n}\t{totals[n]}\t{users[n]} projects")
