#!/usr/bin/env python3
"""Pain 9, the other half: where each of Luau 0.750's limits falls, and the five shapes of limits.py that
fail, written again so that they compile, as a compiler could write them for code it was given.

    python3 research/bench/limits-around.py > research/bench/limits-around.out
    ROBLOX=1 python3 research/bench/limits-around.py > research/bench/limits-around.out   # and each on Roblox

First, for one shape at a time, the largest size `luau-compile` 0.750 compiles at -O1 (binary search).
Then A to E of limits.py, each in Luau as it fails there and as written around the limit:

  A  250 top-level locals: the 180 first stay locals, the rest go in one table; the sum is added up in one local
  B  250 locals in a function: the same, inside the function
  C  a closure over 210 locals: the 180 first are upvalues, the rest are read through one table
  D  300 parts joined: in pieces of 100, each joined onto the last
  E  1,000 if/elseif branches: two chains of 500, under one `if n < 500`

Each value comes from a call, so nothing is folded, and each answer is printed with 17 digits and
compared with the same sum done in order in Python: adding in the order written gives the same float.
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
LUAU_HOME = os.environ.get("ANVIL_LUAU_HOME", os.path.expanduser("~/.cache/anvil-luau"))
LUAU_VERSION = open(os.path.join(ROOT, "tools", "luau-version")).read().strip()
LUAU_COMPILE = os.path.join(LUAU_HOME, LUAU_VERSION, "build", "luau-compile")
LUAU = os.path.join(LUAU_HOME, LUAU_VERSION, "build", "luau")
ROBLOX = os.environ.get("ROBLOX") == "1"
WORK = tempfile.mkdtemp(prefix="anvil-limits-around-")
KEEP = 180

F = "local function f(i: number): number\n\treturn i * 0.1\nend\n\n"


def compiles(src):
    path = os.path.join(WORK, "probe.luau")
    open(path, "w").write(src)
    return subprocess.run([LUAU_COMPILE, "--binary", "-O1", "-g1", path], capture_output=True).returncode == 0


def largest(make, lo, hi):
    """The largest n in lo..hi for which make(n) compiles, assuming every smaller one does."""
    if not compiles(make(lo)):
        return f"under {lo}"
    while lo < hi:
        mid = (lo + hi + 1) // 2
        if compiles(make(mid)):
            lo = mid
        else:
            hi = mid - 1
    return str(lo)


# ---------------------------------------------------------------- where each limit falls

def live_locals(n):
    return "".join(f"local v{i} = os.clock()\n" for i in range(n)) + "\n" + "".join(f"print(v{i})\n" for i in range(n))


def summed_locals(n):
    return "".join(f"local v{i} = os.clock()\n" for i in range(n)) + "print(" + " + ".join(f"v{i}" for i in range(n)) + ")\n"


def summed_fields(n):
    return "local t = {}\n\nprint(" + " + ".join(f"t.k{i}" for i in range(n)) + ")\n"


def joined_reads(n):
    return "local t = {}\n\nprint(" + " .. ".join(f"t[{i + 1}]" for i in range(n)) + ")\n"


def interpolated(n):
    return "local t = {}\n\nprint(`" + "".join(f"{{t[{i + 1}]}}" for i in range(n)) + "`)\n"


def call_args(n):
    return "local t = {}\n\nprint(" + ", ".join(f"t[{i + 1}]" for i in range(n)) + ")\n"


def upvalues(n):
    return ("local function make()\n" + "".join(f"\tlocal u{i} = os.clock()\n" for i in range(n))
            + "\treturn function()\n\t\treturn " + ", ".join(f"u{i}" for i in range(n)) + "\n\tend\nend\n\nprint(make()())\n")


def branches(n):
    return ("local function pick(n: number): number\n"
            + "".join(("\tif" if i == 0 else "\telseif") + f" n == {i} then\n\t\treturn {i * 2}\n" for i in range(n))
            + "\tend\n\n\treturn 0\nend\n\nprint(pick(7))\n")


LIMITS = [
    ("locals alive at once, each read in a line of its own at the end", live_locals, 150, 260),
    ("locals added up in one expression, `v0 + v1 + ...`", summed_locals, 2, 260),
    ("table fields added up in one expression, `t.k0 + t.k1 + ...`", summed_fields, 2, 400),
    ("list reads joined with `..`", joined_reads, 2, 400),
    ("list reads in one interpolated string", interpolated, 2, 400),
    ("arguments of one call", call_args, 2, 400),
    ("locals of the function around it that one closure reads", upvalues, 150, 260),
    ("`if`/`elseif` branches in one function", branches, 100, 1200),
]


# ---------------------------------------------------------------- A to E, failing and written around

def total(n, keep):
    """Locals for the first `keep`, fields of `top` for the rest, and the sum added up in one local."""
    head = "".join(f"local v{i} = f({i})\n" for i in range(keep)) + "local top = {}\n"
    head += "".join(f"top.v{i} = f({i})\n" for i in range(keep, n))
    name = lambda i: f"v{i}" if i < keep else f"top.v{i}"
    return head, f"local sum = {name(0)} + {name(1)}\n" + "".join(f"sum += {name(i)}\n" for i in range(2, n))


def indent(text, tabs):
    return "".join("\t" * tabs + line + "\n" if line else "\n" for line in text.split("\n")[:-1])


def shape(case, around):
    if case == "A":
        if not around:
            return F + "".join(f"local v{i} = f({i})\n" for i in range(250)) + "\nprint(string.format(\"%.17g\", " + " + ".join(f"v{i}" for i in range(250)) + "))\n"
        head, sum_ = total(250, KEEP)
        return F + head + "\n" + sum_ + "\nprint(string.format(\"%.17g\", sum))\n"
    if case == "B":
        if not around:
            body = "".join(f"local v{i} = n + f({i})\n" for i in range(250)) + "\nreturn " + " + ".join(f"v{i}" for i in range(250)) + "\n"
        else:
            head = "".join(f"local v{i} = n + f({i})\n" for i in range(KEEP)) + "local top = {}\n"
            head += "".join(f"top.v{i} = n + f({i})\n" for i in range(KEEP, 250))
            _, sum_ = total(250, KEEP)
            body = head + "\n" + sum_ + "\nreturn sum\n"
        return F + "local function big(n: number): number\n" + indent(body, 1) + "end\n\nprint(string.format(\"%.17g\", big(1)))\n"
    if case == "C":
        if not around:
            body = "".join(f"local u{i} = n + f({i})\n" for i in range(210))
            body += "\nreturn function(): number\n\treturn " + " + ".join(f"u{i}" for i in range(210)) + "\nend\n"
        else:
            body = "".join(f"local u{i} = n + f({i})\n" for i in range(KEEP)) + "local up = {}\n"
            body += "".join(f"up.u{i} = n + f({i})\n" for i in range(KEEP, 210))
            name = lambda i: f"u{i}" if i < KEEP else f"up.u{i}"
            inner = f"local sum = {name(0)} + {name(1)}\n" + "".join(f"sum += {name(i)}\n" for i in range(2, 210)) + "\nreturn sum\n"
            body += "\nreturn function(): number\n" + indent(inner, 1) + "end\n"
        return F + "local function make(n: number): () -> number\n" + indent(body, 1) + "end\n\nprint(string.format(\"%.17g\", make(1)()))\n"
    if case == "D":
        parts = [f"t[{i + 1}]" for i in range(300)]
        if not around:
            body = "return " + " .. ".join(parts) + "\n"
        else:
            body = "local text = " + " .. ".join(parts[:100]) + "\n"
            body += "".join("text ..= " + " .. ".join(parts[k:k + 100]) + "\n" for k in range(100, 300, 100))
            body += "\nreturn text\n"
        return ("local function text(t: { string }): string\n" + indent(body, 1) + "end\n\n"
                "local parts: { string } = {}\n\nfor i = 1, 300 do\n\tparts[i] = tostring(i)\nend\n\n"
                "local joined = text(parts)\n\nprint(#joined, string.sub(joined, -12))\n")
    if case == "E":
        def chain(lo, hi):
            return "".join(("if" if i == lo else "elseif") + f" n == {i} then\n\treturn {i * 2}\n" for i in range(lo, hi)) + "end\n"
        body = chain(0, 1000) if not around else "if n < 500 then\n" + indent(chain(0, 500), 1) + "else\n" + indent(chain(500, 1000), 1) + "end\n"
        return ("local function pick(n: number): number\n" + indent(body + "\nreturn 0\n", 1) + "end\n\n"
                "print(pick(7), pick(999), pick(1000))\n")


def expected(case):
    if case == "A":
        s = 0.0 * 0.1 + 1 * 0.1
        for i in range(2, 250):
            s += i * 0.1
        return f"{s:.17g}"
    if case == "B":
        s = (1 + 0 * 0.1) + (1 + 1 * 0.1)
        for i in range(2, 250):
            s += 1 + i * 0.1
        return f"{s:.17g}"
    if case == "C":
        s = (1 + 0 * 0.1) + (1 + 1 * 0.1)
        for i in range(2, 210):
            s += 1 + i * 0.1
        return f"{s:.17g}"
    if case == "D":
        joined = "".join(str(i) for i in range(1, 301))
        return f"{len(joined)}\t{joined[-12:]}"
    if case == "E":
        return "14\t1998\t0"


WHAT = {
    "A": "250 top-level locals added up",
    "B": "250 locals in one function added up",
    "C": "a closure that adds up 210 locals of the function around it",
    "D": "one string joined from 300 parts of a list",
    "E": "a function of 1,000 if/elseif branches",
}


def run_luau(path):
    p = subprocess.run([LUAU, "-O1", path], capture_output=True, text=True)
    return p.stdout.strip() if p.returncode == 0 else "fails: " + (p.stdout + p.stderr).strip().splitlines()[-1][:160]


def compile_says(path):
    p = subprocess.run([LUAU_COMPILE, "--binary", "-O1", "-g1", path], capture_output=True)
    if p.returncode == 0:
        return "compiles"
    return p.stderr.decode(errors="replace").strip().splitlines()[0].split(": ", 1)[-1]


def on_roblox(path):
    p = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), path],
                       capture_output=True, text=True, cwd=ROOT)
    said = [l for l in (p.stdout + p.stderr).strip().splitlines() if l.strip()]
    if p.returncode != 0:
        err = [l for l in said if l.startswith("error ")]
        return "fails: " + re.sub(r"^error SCRIPT_ERROR: TaskScript:(\d+): ", r"line \1: ", err[-1] if err else said[-1])[:160]
    start = said.index("--- what the task printed ---") + 1 if "--- what the task printed ---" in said else len(said)
    printed = said[start:said.index("---", start)] if "---" in said[start:] else []
    return "prints " + (printed[-1].strip() if printed else "nothing")


def main():
    print(f"Luau {LUAU_VERSION}, luau-compile -O1 -g1")
    for what, make, lo, hi in LIMITS:
        print(f"limit | {what} | the most that compiles: {largest(make, lo, hi)}")
    for case in WHAT:
        for around in (False, True):
            form = "written around" if around else "as written"
            path = os.path.join(WORK, f"{case}-{'around' if around else 'plain'}.luau")
            open(path, "w").write(shape(case, around))
            says = compile_says(path)
            line = f"{case} | {form} | {WHAT[case]} | Luau {LUAU_VERSION}: {says}"
            if says == "compiles":
                got = run_luau(path)
                line += f" | prints {got.replace(chr(9), ' ')} | in order, Python: {expected(case).replace(chr(9), ' ')}"
                line += " | same" if got == expected(case) else " | DIFFERENT"
            print(line)
            if ROBLOX:
                got = on_roblox(path)
                same = "" if got.startswith("fails") else " | same" if got == "prints " + expected(case).replace(chr(9), " ") else " | DIFFERENT"
                print(f"roblox | {case} | {form} | {got}{same}")


if __name__ == "__main__":
    main()
