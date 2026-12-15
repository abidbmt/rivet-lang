#!/usr/bin/env python3
"""Pain 9: Luau's hard limits on one function, in every tool of the collection that writes or checks Luau.

    sh research/bench/fetch-tools.sh          # luau-lsp and Alloy
    python3 research/bench/limits.py > research/bench/limits.out
    ROBLOX=1 python3 research/bench/limits.py > research/bench/limits.out   # and the Luau cases on Roblox

Seven shapes of code, each written as each language writes it: in Luau by hand, in roblox-ts, in Alloy
and in Rivet. Five pass one of Luau 0.750's limits (BytecodeBuilder.h: 200 locals, 200 upvalues, 255
registers; Parser.cpp: a recursion depth of 1,000), and two come near one but compile on Roblox since
Luau 0.743, which stopped counting a local after its last use and a local that holds a constant:

  A  250 top-level locals in a script, each read at the end
  B  250 locals in one function, each read at the end
  C  a closure that reads 210 locals of the function around it
  D  one string joined from 300 parts of a list
  E  a function of 1,000 `if`/`elseif` branches, as a `match` of 1,000 cases is written
  F  250 locals in one function, each read once, right after it is made
  G  250 top-level locals that hold constants, each read at the end

Each tool's own check runs first: luau-lsp `analyze` for Luau, `rbxtsc`, `alloy flux`, `rivet build`.
Then the Luau each tool wrote goes through `luau-compile` 0.750 at -O1 -g1, which answered as Roblox
did for every Luau case (ROBLOX=1 runs them there too, each as a Luau execution task on the test
place, where nothing is saved). Every tool runs with no network.
"""
import os
import re
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
BUILD = os.environ.get("BUILD", "/tmp/rc/build")
WORK = os.environ.get("WORK", "/tmp/rivet-bench/limits")
LUAU_LSP = os.path.join(TOOLS, "luau-lsp", "luau-lsp")
DEFS = os.path.join(TOOLS, "defs", "globalTypes.d.luau")
ALLOY = os.path.join(BUILD, "alloy", "release", "alloy")
RIVET = os.path.join(ROOT, "compiler", "target", "release", "rivet")
LUAU_HOME = os.environ.get("RIVET_LUAU_HOME", os.path.expanduser("~/.cache/rivet-luau"))
LUAU_VERSION = open(os.path.join(ROOT, "tools", "luau-version")).read().strip()
LUAU_COMPILE = os.path.join(LUAU_HOME, LUAU_VERSION, "build", "luau-compile")
ROBLOX = os.environ.get("ROBLOX") == "1"

N, M, P, C = 250, 210, 300, 1000

WHAT = {
    "A": f"{N} top-level locals in a script, each read at the end",
    "B": f"{N} locals in one function, each read at the end",
    "C": f"a closure that reads {M} locals of the function around it",
    "D": f"one string joined from {P} parts of a list",
    "E": f"a function of {C:,} if/elseif branches",
    "F": f"{N} locals in one function, each read once, right after",
    "G": f"{N} top-level locals that hold constants, each read at the end",
}


def plus(names):
    return " + ".join(names)


# ---------------------------------------------------------------- the cases, in each language

def luau(case):
    v = [f"v{i}" for i in range(N)]
    if case == "A":
        return "".join(f"local v{i} = os.clock() + {i}\n" for i in range(N)) + f"print({plus(v)})\n"
    if case == "B":
        return ("local function big(n: number): number\n" + "".join(f"\tlocal v{i} = n + {i}\n" for i in range(N))
                + f"\treturn {plus(v)}\nend\n\nprint(big(1))\n")
    if case == "C":
        u = [f"u{i}" for i in range(M)]
        return ("local function make(n: number): () -> number\n" + "".join(f"\tlocal u{i} = n + {i}\n" for i in range(M))
                + f"\treturn function()\n\t\treturn {plus(u)}\n\tend\nend\n\nprint(make(1)())\n")
    if case == "D":
        return ("local function text(t: { string }): string\n\treturn " + " .. ".join(f"t[{i + 1}]" for i in range(P))
                + f"\nend\n\nlocal parts: {{ string }} = {{}}\nfor i = 1, {P} do\n\tparts[i] = tostring(i)\nend\nprint(#text(parts))\n")
    if case == "E":
        return ("local function pick(n: number): number\n"
                + "".join(("\tif" if i == 0 else "\telseif") + f" n == {i} then\n\t\treturn {i * 2}\n" for i in range(C))
                + "\tend\n\treturn 0\nend\n\nprint(pick(7))\n")
    if case == "F":
        return ("local function each(n: number)\n" + "".join(f"\tlocal v{i} = n + {i}\n\tprint(v{i})\n" for i in range(N))
                + "end\n\neach(1)\n")
    if case == "G":
        return "".join(f"local K{i} = {i}\n" for i in range(N)) + f"print({plus(f'K{i}' for i in range(N))})\n"


def ts(case):
    v = [f"v{i}" for i in range(N)]
    if case == "A":
        return "".join(f"const v{i} = os.clock() + {i};\n" for i in range(N)) + f"print({plus(v)});\n"
    if case == "B":
        return ("function big(n: number): number {\n" + "".join(f"\tconst v{i} = n + {i};\n" for i in range(N))
                + f"\treturn {plus(v)};\n}}\n\nprint(big(1));\n")
    if case == "C":
        u = [f"u{i}" for i in range(M)]
        return ("function make(n: number): () => number {\n" + "".join(f"\tconst u{i} = n + {i};\n" for i in range(M))
                + f"\treturn () => {plus(u)};\n}}\n\nprint(make(1)());\n")
    if case == "D":
        return ("function text(t: string[]): string {\n\treturn `" + "".join(f"${{t[{i}]}}" for i in range(P))
                + f"`;\n}}\n\nconst parts: string[] = [];\nfor (let i = 1; i <= {P}; i++) {{\n\tparts.push(tostring(i));\n}}\n"
                "print(text(parts).size());\n")
    if case == "E":
        return ("function pick(n: number): number {\n"
                + "".join(("\tif" if i == 0 else " else if") + f" (n === {i}) {{\n\t\treturn {i * 2};\n\t}}" for i in range(C))
                + "\n\treturn 0;\n}\n\nprint(pick(7));\n")
    if case == "F":
        return ("function each(n: number) {\n" + "".join(f"\tconst v{i} = n + {i};\n\tprint(v{i});\n" for i in range(N))
                + "}\n\neach(1);\n")
    if case == "G":
        return "".join(f"const K{i} = {i};\n" for i in range(N)) + f"print({plus(f'K{i}' for i in range(N))});\n"


def alloy(case):
    v = [f"v{i}" for i in range(N)]
    if case == "A":
        return "".join(f"local v{i} = os.clock() + {i}\n" for i in range(N)) + f"print({plus(v)})\n"
    if case == "B":
        return ("local function big(n: number) -> number\n" + "".join(f"  local v{i} = n + {i}\n" for i in range(N))
                + f"  return {plus(v)}\nend\n\nprint(big(1))\n")
    if case == "C":
        u = [f"u{i}" for i in range(M)]
        return ("local function make(n: number) -> () -> number\n" + "".join(f"  local u{i} = n + {i}\n" for i in range(M))
                + f"  return function() -> number\n    return {plus(u)}\n  end\nend\n\nprint(make(1)())\n")
    if case == "D":
        return ("local function text(t: { string }) -> string\n  return " + " .. ".join(f"t[{i + 1}]" for i in range(P))
                + f"\nend\n\nlocal parts: {{ string }} = {{}}\nfor i = 1, {P} do\n  parts[i] = tostring(i)\nend\n\nprint(#text(parts))\n")
    if case == "E":
        return ("local function pick(n: number) -> number\n"
                + "".join(("  if" if i == 0 else "  elseif") + f" n == {i} then\n    return {i * 2}\n" for i in range(C))
                + "  end\n  return 0\nend\n\nprint(pick(7))\n")
    if case == "F":
        return ("local function each(n: number)\n" + "".join(f"  local v{i} = n + {i}\n  print(v{i})\n" for i in range(N))
                + "end\n\neach(1)\n")
    if case == "G":
        return "".join(f"local K{i} = {i}\n" for i in range(N)) + f"print({plus(f'K{i}' for i in range(N))})\n"


def rivet(case):
    v = [f"v{i}" for i in range(N)]
    if case == "A":
        return "".join(f"let v{i} = os.clock() + {i}\n" for i in range(N)) + f"\nprint({plus(v)})\n"
    if case == "B":
        return ("fn big(n: int) -> int {\n" + "".join(f"    let v{i} = n + {i}\n" for i in range(N))
                + f"\n    {plus(v)}\n}}\n\nprint(big(1))\n")
    if case == "C":
        u = [f"u{i}" for i in range(M)]
        return ("fn make(n: int) -> fn() -> int {\n" + "".join(f"    let u{i} = n + {i}\n" for i in range(M))
                + f"\n    return || {plus(u)}\n}}\n\nprint(make(1)())\n")
    if case == "D":
        return ("fn text(t: [string]) -> string {\n    \"" + "".join(f"{{t[{i + 1}]}}" for i in range(P))
                + f"\"\n}}\n\nvar parts: [string] = []\n\nfor i in 1..{P} {{\n    parts.push(\"{{i}}\")\n}}\n\nprint(string.len(text(parts)))\n")
    if case == "E":
        return ("fn pick(n: int) -> int {\n    match n {\n" + "".join(f"        {i} => {i * 2}\n" for i in range(C))
                + "        _ => 0\n    }\n}\n\nprint(pick(7))\n")
    if case == "F":
        return ("fn each(n: int) {\n" + "".join(f"    let v{i} = n + {i}\n    print(v{i})\n" for i in range(N))
                + "}\n\neach(1)\n")
    if case == "G":
        return "".join(f"let K{i} = {i}\n" for i in range(N)) + f"\nprint({plus(f'K{i}' for i in range(N))})\n"


# ---------------------------------------------------------------- the checks

def run(cmd, cwd, env=None):
    p = subprocess.run(["unshare", "-n", *cmd], cwd=cwd, capture_output=True, text=True,
                       env=dict(os.environ, **(env or {})))
    return p.returncode, p.stdout + p.stderr


def compile_luau(path):
    """What Luau 0.750 says of a file, at the level Roblox compiles at: 'compiles', or its error."""
    p = subprocess.run([LUAU_COMPILE, "--binary", "-O1", "-g1", path], capture_output=True)
    if p.returncode == 0:
        return "compiles"
    err = p.stderr.decode(errors="replace").strip().splitlines()[0]
    return re.sub(r"^.*?\((\d+),\d+\): ", r"line \1: ", err)


def first(lines):
    return lines[0].strip()[:220] if lines else ""


def luau_forms(cases):
    root = os.path.join(WORK, "luau")
    os.makedirs(root)
    out = {}
    for case in cases:
        path = os.path.join(root, f"{case}.luau")
        open(path, "w").write(luau(case))
        _, said = run([LUAU_LSP, "analyze", f"--definitions:@roblox={DEFS}", path], root)
        errors = [l for l in said.splitlines() if re.search(r"\(\d+,\d+\): \w+Error", l)]
        tool = f"{len(errors)} errors, first: {first(errors)}" if errors else "nothing"
        out[case] = (tool, compile_luau(path), path)
    return out


def ts_forms(cases):
    root = os.path.join(WORK, "ts")
    shutil.copytree(os.path.join(HERE, "sides", "ts"), root)
    shutil.rmtree(os.path.join(root, "src"))
    os.makedirs(os.path.join(root, "src", "server"))
    os.makedirs(os.path.join(root, "src", "shared"))
    os.makedirs(os.path.join(root, "src", "client"))
    os.symlink(os.path.join(WORK, "node", "node_modules"), os.path.join(root, "node_modules"))
    for case in cases:
        open(os.path.join(root, "src", "server", f"{case}.server.ts"), "w").write(ts(case))
    _, said = run([os.path.join(root, "node_modules", ".bin", "rbxtsc")], root)
    lines = [l for l in re.sub(r"\x1b\[[0-9;]*m", "", said).splitlines() if " - error " in l]
    out = {}
    for case in cases:
        mine = [l for l in lines if f"/{case}.server.ts" in l]
        tool = f"{len(mine)} errors, first: {first(mine)}" if mine else "nothing"
        built = os.path.join(root, "out", "server", f"{case}.server.luau")
        out[case] = (tool, compile_luau(built) if os.path.exists(built) else "not written", built)
    return out


def alloy_forms(cases):
    root = os.path.join(WORK, "alloy")
    os.makedirs(root)
    for f in (".config.luau", "alloy.toml"):
        shutil.copy(os.path.join(HERE, "sides", "alloy", f), root)
    shutil.copy(DEFS, os.path.join(root, "roblox.d.luau"))
    for side in ("server", "client", "shared"):
        os.makedirs(os.path.join(root, "src", side))
    for case in cases:
        open(os.path.join(root, "src", "server", f"{case}.server.aly"), "w").write(alloy(case))
    env = {"PATH": f"{os.path.dirname(LUAU_LSP)}:{os.environ['PATH']}"}
    _, said = run([ALLOY, "flux"], root, env)
    lines = [l for l in said.splitlines() if re.search(r" error\(", l)]
    run([ALLOY, "build"], root, env)
    out = {}
    for case in cases:
        mine = [re.sub(r"^.*/src/", "src/", l) for l in lines if f"/{case}.server.aly:" in l]
        tool = f"{len(mine)} errors, first: {first(mine)}" if mine else "nothing"
        built = os.path.join(root, "build", "server", f"{case}.server.luau")
        out[case] = (tool, compile_luau(built) if os.path.exists(built) else "not written", built)
    return out


def rivet_forms(cases):
    out = {}
    for case in cases:
        root = os.path.join(WORK, "rivet", case)
        os.makedirs(root)
        open(os.path.join(root, "main.rivet"), "w").write(rivet(case))
        _, said = run([RIVET, "build", "."], root)
        errors = [l for l in said.splitlines() if ": error: " in l]
        tool = f"{len(errors)} errors, first: {first(errors)}" if errors else "nothing"
        built = os.path.join(root, "build", "luau", "main.luau")
        out[case] = (tool, compile_luau(built) if os.path.exists(built) and not errors else "not written", built)
    return out


def on_roblox(path):
    p = subprocess.run([sys.executable, os.path.join(ROOT, "tools", "roblox-run.py"), path],
                       capture_output=True, text=True, cwd=ROOT)
    said = (p.stdout + p.stderr).strip().splitlines()
    err = [l for l in said if l.startswith("error ")]
    if p.returncode == 0:
        return "compiles and runs"
    return re.sub(r"^error SCRIPT_ERROR: TaskScript:(\d+): ", r"line \1: ", err[-1]) if err else said[-1]


def main():
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(os.path.join(WORK, "node"))
    shutil.copy(os.path.join(HERE, "sides", "package.json"), os.path.join(WORK, "node"))
    npm = ["npm", "install", "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error"]
    subprocess.run(npm, cwd=os.path.join(WORK, "node"), check=True, capture_output=True)
    subprocess.run(["cargo", "build", "--release", "-q"], cwd=os.path.join(ROOT, "compiler"), check=True)
    cases = list(WHAT)
    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, Luau {LUAU_VERSION} (luau-compile -O1 -g1)")
    forms = [
        ("Luau by hand (luau-lsp 1.71.0)", luau_forms),
        ("roblox-ts 3.0.0", ts_forms),
        ("Alloy 0.3.0-rc.2 at 3e4db56", alloy_forms),
        ("Rivet", rivet_forms),
    ]
    hand = {}
    for name, make in forms:
        start = time.perf_counter()
        results = make(cases)
        ms = (time.perf_counter() - start) * 1000
        for case in cases:
            tool, luau_says, path = results[case]
            print(f"{case} | {name} | {WHAT[case]} | its check: {tool} | Luau {LUAU_VERSION}: {luau_says}")
        print(f"time | {name} | {ms:.0f} ms for the seven, checks and builds")
        if make is luau_forms:
            hand = results
    if ROBLOX:
        for case in cases:
            print(f"roblox | {case} | {WHAT[case]} | {on_roblox(hand[case][2])}")


if __name__ == "__main__":
    main()
