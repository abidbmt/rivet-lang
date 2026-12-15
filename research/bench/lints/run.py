#!/usr/bin/env python3
"""Every linter for Luau in the collection on the same planted slips, and timed on the same real code.

slips.luau holds the slips of tests/cases/lints, lints-roblox.rivet and map-key-errors.rivet, one
function each, named for Rivet's lint; a tool catches a slip when it reports a line of that function
(or the one marked line). Then each tool lints the ports' originals (ports/*/original), and Rivet
checks the ports, five times each; the median is printed.

    python3 research/bench/lints/run.py > research/bench/lints/run.out

Tools come from research/bench/fetch-tools.sh ($TOOLS, default /tmp/rc/tools), Luau's from
tools/build-luau.sh, and Rivet's from `cargo build --release` in compiler/.
"""
import os
import re
import statistics
import subprocess
import sys
import time

here = os.path.dirname(os.path.abspath(__file__))
repo = os.path.abspath(os.path.join(here, "../../.."))
tools = os.environ.get("TOOLS", "/tmp/rc/tools")
luau = os.environ.get("RIVET_LUAU", os.path.expanduser("~/.cache/rivet-luau/0.750/build/luau"))
analyze = os.path.join(os.path.dirname(luau), "luau-analyze")
rivet = os.path.join(repo, "compiler/target/release/rivet")
coconut = os.environ.get("COCONUT", "/tmp/rc/repos/coconut-crew_lints")

# Each tool: its name and version, and the command that lints the given paths.
TOOLS = [
    ("luau-analyze 0.750", lambda p: [analyze] + p),
    ("selene 0.33.0", lambda p: [f"{tools}/selene/selene", "--display-style", "quiet"] + p),
    ("larvae 0.11.0", lambda p: [f"{tools}/larvae/larvae", "lint"] + p),
    ("lute lint 1.0.1-nightly.20261214", lambda p: [f"{tools}/lute/lute", "lint"] + p),
    (
        "coconut-crew/lints 9b7c3a2, on lute",
        lambda p: [f"{tools}/lute/lute", "lint", "--no-default-lints", "-r", f"{coconut}/src/rules"] + p,
    ),
    ("instar 45bc679", lambda p: [f"{tools}/instar/instar", "lint"] + p),
]


def slips():
    """Each slip's name and lines, from slips.luau's functions and its marked lines."""
    lines = open(os.path.join(here, "slips.luau"), encoding="utf-8").read().split("\n")
    out, name, start = [], None, 0
    for i, line in enumerate(lines, 1):
        m = re.match(r"local function (\w+)\(", line)
        if m:
            name, start = m.group(1), i
        elif line == "end" and name:
            out.append((name, start, i))
            name = None
        m = re.search(r"-- (\w+): ", line)
        if m:
            out.append((m.group(1), i, i))
    return out


# A global these tools don't know without Roblox's definitions, such as `Color3`, is not a slip.
UNKNOWN = re.compile(r"nknown global|UnknownGlobal|undefined_variable")


def caught(output, spans):
    """The slips whose lines a tool's output names in slips.luau, but for unknown globals: a
    finding's message is on the line that names the place, or after the place named before it."""
    said = set()
    since = []
    for line in output.split("\n"):
        since.append(line)
        m = re.search(r"slips\.luau[:(](\d+)", line)
        if m:
            if not any(UNKNOWN.search(x) for x in since):
                said.add(int(m.group(1)))
            since = []
    return {name for name, a, b in spans if any(a <= n <= b for n in said)}


def run(cmd, cwd):
    done = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    return done.stdout + done.stderr


def timed(cmd, cwd, times=5):
    took = []
    for _ in range(times):
        t = time.perf_counter()
        subprocess.run(cmd, cwd=cwd, capture_output=True)
        took.append((time.perf_counter() - t) * 1000)
    return statistics.median(took)


def main():
    spans = slips()
    names = []
    for name, _, _ in spans:
        if name not in names:
            names.append(name)
    found = {}
    for tool, cmd in TOOLS:
        exe = cmd([])[0]
        if not os.path.exists(exe):
            print(f"{tool}: not run, no {exe}", file=sys.stderr)
            continue
        found[tool] = caught(run(cmd(["slips.luau", "rules.luau"]), here), spans)
    # Rivet: tests/cases/lints, lints-roblox.rivet and map-key-errors.rivet hold each slip; its
    # warnings and errors there are pinned in their .warn and .err files.
    warned = ""
    for f in ["lints/main.warn", "lints-roblox.warn", "map-key-errors.err"]:
        warned += open(os.path.join(repo, "tests/cases", f), encoding="utf-8").read()
    rivet_names = {
        "unused": "`spare` is never read" in warned or "`unused` is never read" in warned,
        "unused_param": "`bonus` is never read" in warned,
        "unused_set": "is set, and never read" in warned,
        "unused_handler": "a handler may take no values" in warned,
        "uncalled": "is never called" in warned,
        "unused_use": "is brought in, and this file never uses it" in warned,
        "unreachable": "stops with an error" in warned,
        "same_test": "so this branch never runs" in warned,
        "dead_arm": "this arm never runs" in warned,
        "same_branches": "both branches of this `if` do the same" in warned,
        "fixed_test": "this test is always `true`" in warned and "its test is `false`" in warned,
        "empty": "its block is empty" in warned and "this `else` is empty" in warned,
        "self_set": "to itself, which changes nothing" in warned,
        "half_swap": "this doesn't swap" in warned,
        "backward": "counts up, and starts past its end" in warned,
        "dropped": "only gives back a value, and nothing keeps it" in warned,
        "color_range": "takes each part from 0 to 1" in warned,
        "key_twice": "is a key twice in this map" in warned,
    }
    found["Rivet"] = {n for n, yes in rivet_names.items() if yes}

    print("Planted slips: which tool says something on each (x), in slips.luau, or its Rivet in tests/cases")
    print()
    print("| Slip | " + " | ".join(found) + " |")
    print("|---|" + "---|" * len(found))
    for n in names:
        print(f"| {n} | " + " | ".join("x" if n in found[t] else "" for t in found) + " |")
    print("| caught | " + " | ".join(f"{len(found[t])} of {len(names)}" for t in found) + " |")
    print()

    originals = []
    for port in sorted(os.listdir(os.path.join(repo, "ports"))):
        d = os.path.join(repo, "ports", port, "original")
        for root, _, files in os.walk(d):
            originals += [os.path.join(root, f) for f in sorted(files) if f.endswith((".lua", ".luau"))]
    lines = sum(len(open(f, encoding="utf-8", errors="replace").read().split("\n")) for f in originals)
    print(f"Speed: the ports' originals, {len(originals)} files and {lines} lines, linted; median of five, ms")
    print()
    print("| Tool | ms |")
    print("|---|---|")
    for tool, cmd in TOOLS:
        if tool in found:
            print(f"| {tool} | {timed(cmd(originals), here):.0f} |")
    ports = [
        os.path.join(repo, "ports", p)
        for p in sorted(os.listdir(os.path.join(repo, "ports")))
        if os.path.exists(os.path.join(repo, "ports", p, "main.rivet"))
    ]
    took = sum(timed([rivet, "check", p], repo) for p in ports)
    print(f"| Rivet, `rivet check` on each of the {len(ports)} ports, summed | {took:.0f} |")


main()
