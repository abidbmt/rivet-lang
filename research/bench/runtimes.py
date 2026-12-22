#!/usr/bin/env python3
"""Times the Luau runtimes of pain 31 on the same programs.

    sh research/bench/fetch-tools.sh                  # the runtimes, into $TOOLS (default /tmp/rc/tools)
    eval "$(sh tools/build-luau.sh)"                  # Luau 0.750, the bar, and its benchmark programs
    python3 research/bench/runtimes.py > research/bench/runtimes.out

Every runtime runs in a network namespace of its own (`unshare -n`): the cloud environment adds the
Open Cloud key to requests to apis.roblox.com, and none of these programs needs the network.

start: a file that prints one line, run 21 times; the median is what starting the runtime costs.

cpu: eleven programs from Luau's own benchmark suite (bench/tests in Luau 0.750's source, MIT), each
made to stand alone: its `bench_support` is replaced by one that runs the program's work three
times. Each runs 5 times in each runtime; the median, less that runtime's start, is printed, or
the first line of the error when it fails. `r-engine run` runs a harness, a ModuleScript that
returns a function, in a running engine, so for it each program is wrapped in one, for one frame;
`r-engine lune` runs a plain script, as Lune would, with native code.
"""
import os
import re
import shutil
import statistics
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
BUILD = os.environ.get("BUILD", "/tmp/rc/build")
WORK = os.environ.get("WORK", "/tmp/anvil-bench/runtimes")
LUAU = os.environ.get("ANVIL_LUAU", "")
LUAU_SRC = os.path.dirname(os.path.dirname(LUAU)) if LUAU else ""

PROGRAMS = [
    "shootout/binary-trees.lua", "shootout/fannkuch-redux.lua", "shootout/n-body.lua",
    "shootout/spectral-norm.lua", "shootout/scimark.lua", "sieve.lua", "sha256.lua", "base64.lua",
    "life.lua", "qsort.lua", "chess.lua",
]
SHIM = "local bench = { runCode = function(f) for _ = 1, 3 do f() end end }"


def runtimes():
    """Each runtime's command for a file, where it is installed. The Luau in it is in its name."""
    found = {}

    def add(name, path, *args):
        if os.path.exists(path):
            found[name] = lambda f, p=path, a=args: [p, *a, f]

    add("luau 0.750 (the bar)", LUAU)
    add("luau 0.750 --codegen", LUAU, "--codegen")
    add("Lune 0.11.2 (Luau 0.748)", os.path.join(TOOLS, "lune", "lune"), "run")
    add("Lute 1.0.1-nightly.20261214 (0.750)", os.path.join(TOOLS, "lute", "lute"), "run")
    add("Zune 0.5.9 release (0.700)", os.path.join(TOOLS, "zune-rel", "zune"), "run")
    add("Zune 0.6.0 at 9bbb042 (0.750)", os.path.join(BUILD, "zune", "bin", "zune"), "run")
    add("seal 0.8.4 (0.730)", os.path.join(BUILD, "seal", "release", "seal"))
    add("vara 0.4.0 (0.748)", os.path.join(BUILD, "vara", "release", "vara"), "run")
    add("Lehua 0.3.8 (0.728)", os.path.join(BUILD, "lehua", "release", "lehua"), "run")
    r_engine = os.path.join(TOOLS, "r-engine", "r-engine")
    if os.path.exists(r_engine):
        found["r-engine 0.28.0 (0.750)"] = lambda f, p=r_engine: [p, "run", "--harness", f, "--seconds", "0.001"]
        found["r-engine 0.28.0 lune (0.750, native)"] = lambda f, p=r_engine: [p, "lune", f]
    return found


def run(cmd):
    """Runs a command with no network. Returns (seconds, exit code, output)."""
    t = time.perf_counter()
    p = subprocess.run(["unshare", "-n", *cmd], capture_output=True, text=True, errors="replace", cwd=WORK)
    return time.perf_counter() - t, p.returncode, p.stdout + p.stderr


def harness(name):
    return name.startswith("r-engine") and "lune" not in name


def failed(code, out, name):
    """A run failed if it exited with an error, or (an r-engine harness) if its JSON says so."""
    if code != 0:
        return True
    return harness(name) and '"status":"ok"' not in out.replace(" ", "")


def first_error(out):
    for line in out.splitlines():
        if re.search(r"error|attempt|not|unknown|invalid|fail", line, re.I):
            return line.strip()[:120]
    return (out.strip().splitlines() or ["(no output)"])[-1][:120]


def standalone(src, harness):
    """A program from Luau's suite with the shim in place of bench_support, as a script or a harness."""
    text = open(src, encoding="utf-8").read()
    text = re.sub(r"^local bench = .*$", SHIM, text, count=1, flags=re.M)
    if harness:
        return "return function(Context)\n" + text + "\nend\n"
    return text


def main():
    if not LUAU:
        raise SystemExit('ANVIL_LUAU is not set: run eval "$(sh tools/build-luau.sh)" first')
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(WORK)
    found = runtimes()
    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores, a shared cloud machine")
    open(os.path.join(WORK, "hi.luau"), "w").write('print("hi")\n')
    open(os.path.join(WORK, "hi.harness.luau"), "w").write('return function(Context)\n\tprint("hi")\nend\n')
    start = {}
    print("== start: print one line; median of 21 runs")
    for name, cmd in found.items():
        f = "hi.harness.luau" if harness(name) else "hi.luau"
        times, code, out = [], 0, ""
        for _ in range(21):
            took, code, out = run(cmd(f))
            times.append(took)
        start[name] = statistics.median(times)
        bad = failed(code, out, name)
        print(f"start | {name} | {start[name] * 1000:.1f} ms" + (f" | failed: {first_error(out)}" if bad else ""))
    print("== cpu: Luau's benchmark programs, each one's work 3 times; median of 5 runs, less the start")
    cpu = {name: {} for name in found}
    for prog in PROGRAMS:
        src = os.path.join(LUAU_SRC, "bench", "tests", prog)
        base = os.path.splitext(os.path.basename(prog))[0]
        open(os.path.join(WORK, base + ".luau"), "w").write(standalone(src, False))
        open(os.path.join(WORK, base + ".harness.luau"), "w").write(standalone(src, True))
        for name, cmd in found.items():
            f = base + (".harness.luau" if harness(name) else ".luau")
            times, code, out = [], 0, ""
            for _ in range(5):
                took, code, out = run(cmd(f))
                if failed(code, out, name):
                    break
                times.append(took)
            if len(times) < 5:
                print(f"cpu | {base} | {name} | failed: {first_error(out)}")
            else:
                cpu[name][base] = max(statistics.median(times) - start[name], 0.001)
                print(f"cpu | {base} | {name} | {cpu[name][base] * 1000:.0f} ms")
    bar = cpu[next(iter(found))]
    print("== against the bar (luau 0.750, interpreted): the geometric mean of time / the bar's time, over the programs both ran")
    for name, times in cpu.items():
        both = [b for b in times if b in bar]
        if both:
            mean = statistics.geometric_mean([times[b] / bar[b] for b in both])
            print(f"mean | {name} | {mean:.2f} | {len(both)} of {len(PROGRAMS)} programs")


if __name__ == "__main__":
    main()
