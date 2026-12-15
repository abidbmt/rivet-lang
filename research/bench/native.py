#!/usr/bin/env python3
"""Pain 37: native code is asked for by hand, a script or a function at a time. What each way of
asking costs and gains, on one game's work, and what each tool of the collection writes.

    sh research/bench/fetch-tools.sh          # Alloy
    python3 research/bench/native.py > research/bench/native.out

The game's work, the same in each form: 300 setup functions that each run once, a step that moves
20,000 entities and runs 300 frames, and a price lookup called 10,000 times. It runs through
`native/run.cpp`, built against Luau 0.750, which compiles to native code only what is marked, as
Roblox does; Luau's own command line compiles every function it finds worth it. Five ways:

  none          no mark: Luau by hand, roblox-ts and Alloy as written, Knit and the rest
  whole script  `--!native` on the script: what blink, zap, NetRay-Compile and Penumbra write
                into every file they make, and what roblox-ts writes for `//!native`
  step only     `@native` on the step: Luau or Alloy by hand
  Rivet         Rivet's own Luau, with the marks Rivet writes itself

and once more with no mark through Luau's own `luau --codegen-lazy`, which compiles hot functions
to native code as they run (a host option since 0.745; Roblox has not turned it on).

Each is run RUNS times in a fresh process; the times are the median. Native code runs only on
servers, Android and Studio, and a Luau execution task through Open Cloud runs none, so this is
off Roblox. Then: does roblox-ts keep `//!native`, does Alloy keep `@native`.
"""
import os
import re
import shutil
import statistics
import subprocess
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
BUILD = os.environ.get("BUILD", "/tmp/rc/build")
WORK = os.environ.get("WORK", "/tmp/rivet-bench/native")
RUNS = int(os.environ.get("RUNS", "5"))
ALLOY = os.path.join(BUILD, "alloy", "release", "alloy")
RIVET = os.path.join(ROOT, "compiler", "target", "release", "rivet")
LUAU_HOME = os.environ.get("RIVET_LUAU_HOME", os.path.expanduser("~/.cache/rivet-luau"))
LUAU_VERSION = open(os.path.join(ROOT, "tools", "luau-version")).read().strip()
LUAU = os.path.join(LUAU_HOME, LUAU_VERSION)

N, FRAMES, SETUPS, CALLS = 20000, 300, 300, 10000


def luau_game():
    setups = "".join(
        f"setups[{k}] = function()\n\tconfig.item{k} = {{ price = {k} * 3 + 1, weight = {k} % 7 }}\nend\n"
        for k in range(1, SETUPS + 1))
    return f"""--!strict
local N = {N}
local px: {{ number }} = {{}}
local py: {{ number }} = {{}}
local vx: {{ number }} = {{}}
local vy: {{ number }} = {{}}

for i = 1, N do
\tpx[i] = (i * 7) % 1000
\tpy[i] = (i * 13) % 1000
\tvx[i] = (i % 5) - 2
\tvy[i] = (i % 3) - 1
end

local config: {{ [string]: {{ price: number, weight: number }} }} = {{}}
local setups: {{ () -> () }} = {{}}
{setups}
local function step(dt: number)
\tfor i = 1, N do
\t\tlocal x = px[i] + vx[i] * dt
\t\tlocal y = py[i] + vy[i] * dt
\t\tif x < 0 or x > 1000 then
\t\t\tvx[i] = -vx[i]
\t\tend
\t\tif y < 0 or y > 1000 then
\t\t\tvy[i] = -vy[i]
\t\tend
\t\tpx[i] = x
\t\tpy[i] = y
\tend
end

local function price_of(id: number, amount: number): number
\tlocal entry = config["item" .. (id % {SETUPS} + 1)]
\treturn entry.price * amount
end

local t0 = os.clock()
for _, setup in setups do
\tsetup()
end
local t1 = os.clock()
for _ = 1, {FRAMES} do
\tstep(1 / 60)
end
local t2 = os.clock()
local total = 0
for k = 1, {CALLS} do
\ttotal += price_of(k, 2)
end
local t3 = os.clock()
print(`run | {{(t1 - t0) * 1000}} | {{(t2 - t1) * 1000 / {FRAMES}}} | {{(t3 - t2) * 1000}} | {{total + px[1]}}`)
"""


def rivet_game():
    setups = "\n\n".join(
        f"fn setup_{k}() {{\n    config[\"item{k}\"] = Item(price: {k} * 3 + 1, weight: {k} % 7)\n}}"
        for k in range(1, SETUPS + 1))
    calls = "\n".join(f"setup_{k}()" for k in range(1, SETUPS + 1))
    return f"""struct Item {{
    price: number
    weight: number
}}

let N = {N}
var px: [number] = []
var py: [number] = []
var vx: [number] = []
var vy: [number] = []

for i in 1..N {{
    px.push((i * 7) % 1000)
    py.push((i * 13) % 1000)
    vx.push((i % 5) - 2)
    vy.push((i % 3) - 1)
}}

var config: [string: Item] = [:]

{setups}

fn step(dt: number) {{
    for i in 1..N {{
        let x = px[i] + vx[i] * dt
        let y = py[i] + vy[i] * dt

        if x < 0 or x > 1000 {{
            vx[i] = -vx[i]
        }}

        if y < 0 or y > 1000 {{
            vy[i] = -vy[i]
        }}

        px[i] = x
        py[i] = y
    }}
}}

fn price_of(id: int, amount: number) -> number {{
    if let entry = config["item{{id % {SETUPS} + 1}}"] {{
        return entry.price * amount
    }}

    0
}}

let t0 = os.clock()
{calls}
let t1 = os.clock()

for _ in 1..{FRAMES} {{
    step(1 / 60)
}}

let t2 = os.clock()
var total = 0.0

for k in 1..{CALLS} {{
    total += price_of(k, 2)
}}

let t3 = os.clock()
print("run | {{(t1 - t0) * 1000}} | {{(t2 - t1) * 1000 / {FRAMES}}} | {{(t3 - t2) * 1000}} | {{total + px[1]}}")
"""


def runner():
    out = os.path.join(WORK, "native-run")
    inc = [f"-I{os.path.join(LUAU, d, 'include')}" for d in ("VM", "Compiler", "CodeGen", "Common", "Ast", "Bytecode")]
    libs = [f"-L{os.path.join(LUAU, 'build')}", "-lLuau.CodeGen", "-lLuau.Compiler", "-lLuau.Bytecode", "-lLuau.Ast",
            "-lLuau.VM", "-lLuau.Common", "-lpthread"]
    subprocess.run(["g++", "-std=c++17", "-O2", "-o", out, os.path.join(HERE, "native", "run.cpp"), *inc, *libs], check=True)
    return out


def measure(run, mode, path):
    rows = []
    for _ in range(RUNS):
        p = subprocess.run(["unshare", "-n", run, mode, path], capture_output=True, text=True, check=True)
        r = next(l for l in p.stdout.splitlines() if l.startswith("run | "))
        n = next(l for l in p.stdout.splitlines() if l.startswith("native | "))
        setup, step, price, check = [x.strip() for x in r.split("|")[1:]]
        m = re.match(r"native \| (\d+) of (\d+) functions \| (\d+) bytes \| ([\d.]+) ms", n)
        rows.append((float(setup), float(step), float(price), check, m.groups()))
    med = lambda i: statistics.median(r[i] for r in rows)
    native = rows[-1][4]
    return med(0), med(1), med(2), rows[-1][3], native, statistics.median(float(r[4][3]) for r in rows)


def marks_in(path):
    text = open(path).read()
    head = "--!native" in text.split("\n", 5)[0:5] or text.startswith("--!native")
    fns = re.findall(r"@native\s+(?:local\s+)?function\s+([\w.:]+)", text)
    anon = len(re.findall(r"@native\s+function\s*\(", text))
    return head, fns, anon


def tools():
    """What roblox-ts and Alloy write for a mark."""
    out = []
    ts = os.path.join(WORK, "ts")
    shutil.copytree(os.path.join(HERE, "sides", "ts"), ts)
    shutil.rmtree(os.path.join(ts, "src"))
    for side in ("server", "shared", "client"):
        os.makedirs(os.path.join(ts, "src", side))
    os.symlink(os.path.join(WORK, "node", "node_modules"), os.path.join(ts, "node_modules"))
    open(os.path.join(ts, "src", "server", "step.server.ts"), "w").write(
        "//!native\nexport function step(xs: number[]) {\n\tfor (let i = 0; i < xs.size(); i++) {\n\t\txs[i] += 1;\n\t}\n}\n")
    subprocess.run(["unshare", "-n", os.path.join(ts, "node_modules", ".bin", "rbxtsc")], cwd=ts, capture_output=True)
    built = open(os.path.join(ts, "out", "server", "step.server.luau")).read()
    out.append(f"tool | roblox-ts 3.0.0 | `//!native` at the top of a file | first lines written: "
               f"{' / '.join(built.splitlines()[:2])}")
    al = os.path.join(WORK, "alloy")
    os.makedirs(os.path.join(al, "src", "server"))
    for f in (".config.luau", "alloy.toml"):
        shutil.copy(os.path.join(HERE, "sides", "alloy", f), al)
    for side in ("client", "shared"):
        os.makedirs(os.path.join(al, "src", side))
    open(os.path.join(al, "src", "server", "step.server.aly"), "w").write(
        "@native\nlocal function step(xs: { number })\n  for i = 1, #xs do\n    xs[i] += 1\n  end\nend\n\nstep({ 1, 2 })\n")
    subprocess.run(["unshare", "-n", ALLOY, "build"], cwd=al, capture_output=True)
    built = open(os.path.join(al, "build", "server", "step.server.luau")).read()
    line = next((l for l in built.splitlines() if "step" in l and "function" in l), "")
    out.append(f"tool | Alloy 0.3.0-rc.2 at 3e4db56 | `@native` on a function | written: {line.strip()}")
    return out


def main():
    shutil.rmtree(WORK, ignore_errors=True)
    os.makedirs(os.path.join(WORK, "node"))
    shutil.copy(os.path.join(HERE, "sides", "package.json"), os.path.join(WORK, "node"))
    npm = ["npm", "install", "--ignore-scripts", "--no-audit", "--no-fund", "--loglevel=error"]
    subprocess.run(npm, cwd=os.path.join(WORK, "node"), check=True, capture_output=True)
    subprocess.run(["cargo", "build", "--release", "-q"], cwd=os.path.join(ROOT, "compiler"), check=True)
    run = runner()

    base = luau_game()
    forms = {
        "none": base,
        "whole script": "--!native\n" + base,
        "step only": base.replace("local function step(", "@native\nlocal function step(", 1),
    }
    paths = {}
    for name, text in forms.items():
        paths[name] = os.path.join(WORK, f"{name.replace(' ', '-')}.luau")
        open(paths[name], "w").write(text)
    rv = os.path.join(WORK, "rivet")
    os.makedirs(rv)
    open(os.path.join(rv, "main.rivet"), "w").write(rivet_game())
    p = subprocess.run(["unshare", "-n", RIVET, "build", "."], cwd=rv, capture_output=True, text=True)
    if p.returncode != 0:
        raise SystemExit(p.stdout + p.stderr)
    paths["Rivet"] = os.path.join(rv, "build", "luau", "main.luau")

    print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores, a shared cloud machine; "
          f"Luau {LUAU_VERSION} at -O2 -g1 through native/run.cpp; each time the median of {RUNS} runs")
    print(f"== {SETUPS} setup functions run once, a step over {N:,} entities for {FRAMES} frames, "
          f"a price lookup called {CALLS:,} times")
    jobs = [("none", "interp"), ("none", "marked"), ("whole script", "marked"), ("step only", "marked"),
            ("Rivet", "interp"), ("Rivet", "marked")]
    for name, mode in jobs:
        setup, step, price, check, native, codegen_ms = measure(run, mode, paths[name])
        label = {"interp": "bytecode only", "marked": "native where marked"}[mode]
        head, fns, anon = marks_in(paths[name])
        marks = ("`--!native`" if head else "") + (f"`@native` on {', '.join(fns)}" if fns else "") + \
            (f" and {anon} function values" if anon else "")
        print(f"{name} | {label} | marks: {marks or 'none'} | setup {setup:.3f} ms | step {step:.3f} ms a frame | "
              f"price {price:.3f} ms | native: {native[0]} of {native[1]} functions, {native[2]} bytes, "
              f"{codegen_ms:.2f} ms to build | check {check}")
    p = subprocess.run(["unshare", "-n", os.path.join(LUAU, "build", "luau"), "--codegen-lazy", "--dump-promotion", "-O2",
                        paths["none"]], capture_output=True, text=True, check=True)
    promoted = [l.split("] ", 1)[1] for l in p.stdout.splitlines() if "promoting to native" in l]
    built = [l.split("] ", 1)[1] for l in p.stdout.splitlines() if "function(s) total" in l]
    step = next(l for l in p.stdout.splitlines() if l.startswith("run | ")).split("|")[2].strip()
    print(f"promoted | luau --codegen-lazy, no mark | promoted: {'; '.join(promoted) or 'nothing'} | "
          f"{'; '.join(built)} | step {float(step):.3f} ms a frame, one run")
    for line in tools():
        print(line)


if __name__ == "__main__":
    main()
