#!/usr/bin/env python3
"""What each checker says of two mistakes in each version of game 19's controls (research/bench/input/):
a misspelt action where its handler is connected, and an action left without its gamepad key.

    NEVERMORE="<packages>" python3 research/bench/input-checks.py <work folder> <rivet binary> [version ...]

Luau versions go to luau-lsp 1.71.0 with Roblox's types and a Rojo sourcemap that mounts every library
as research/bench/mounts.txt does, and Nevermore's packages as input.sh does, so a library's own types count; each is checked as written
(nonstrict, no mode line) and with `--!strict` on top. The roblox-ts versions go to roblox-ts 3.0.0,
compiled in a copy of <work folder>/ts (input.sh installs it there). Rivet's goes to the compiler. A mistake is
caught when the checker says something it did not say of the version without it; the first new
message is printed. A version whose handler is given together with the action's keys has no name to
misspell there, and says so.
"""
import json
import os
import re
import shutil
import subprocess
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
REPOS = os.environ.get("REPOS", "/tmp/rc/repos")
LUAU_LSP = os.path.join(TOOLS, "luau-lsp", "luau-lsp")
DEFS = os.path.join(TOOLS, "defs", "globalTypes.d.luau")
ROJO = os.path.join(TOOLS, "rojo", "rojo")

SPELL = "a misspelt action at its handler"
PAD = "an action without its gamepad key"
GIVEN = "nothing to misspell: the handler is given with the action's keys"

# name: (kind, file, {mistake: (text, replacement) or None})
VERSIONS = {
    "by hand, UserInputService": ("luau", "uis.luau", {
        SPELL: ('if name == "swing" then', 'if name == "swnig" then'),
        PAD: ("Gamepad = Enum.KeyCode.ButtonR2, Touch = \"Swing\"", "Touch = \"Swing\""),
    }),
    "by hand, ContextActionService": ("luau", "cas.luau", {
        SPELL: ('if name == "Swing" then', 'if name == "Swnig" then'),
        PAD: (", Gamepad = Enum.KeyCode.ButtonR2 }", " }"),
    }),
    "by hand, input actions": ("luau", "ias.luau", {
        SPELL: ("swing.Pressed:Connect", "swnig.Pressed:Connect"),
        PAD: ('action("Swing", Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2)', 'action("Swing", Enum.KeyCode.MouseLeftButton)'),
    }),
    "Inputter": ("luau", "inputter.luau", {
        SPELL: ("swing.OnActivated:Connect", "swnig.OnActivated:Connect"),
        PAD: ('control("Swing", Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)', 'control("Swing", Enum.UserInputType.MouseButton1)'),
    }),
    "spark": ("luau", "spark.luau", {
        SPELL: ('actions:justPressedSignal("swing")', 'actions:justPressedSignal("swnig")'),
        PAD: ('bindings:bind("swing", Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)', 'bindings:bind("swing", Enum.UserInputType.MouseButton1)'),
    }),
    "OmrezKeyBind": ("luau", "omrezkeybind.luau", {
        SPELL: ('BindToActionActivated("Swing"', 'BindToActionActivated("Swnig"'),
        PAD: (", Gamepad = Enum.KeyCode.ButtonR2 }", " }"),
    }),
    "axis": ("luau", "axis.luau", {
        SPELL: ("inputs.swing:pressed()", "inputs.swnig:pressed()"),
        PAD: ("gamepad = Enum.KeyCode.ButtonR2, touch = \"Swing\"", "touch = \"Swing\""),
    }),
    "RbxUtil Input": ("luau", "rbxutil.luau", {
        SPELL: ('if name == "swing" then', 'if name == "swnig" then'),
        PAD: ("gamepad = Enum.KeyCode.ButtonR2, touch = \"Swing\"", "touch = \"Swing\""),
    }),
    "Praxis Input": ("luau", "praxis.luau", {
        SPELL: ('if name == "swing" then', 'if name == "swnig" then'),
        PAD: ("gamepad = Enum.KeyCode.ButtonR2, touch = \"Swing\"", "touch = \"Swing\""),
    }),
    "InputContextHandler": ("luau", "inputcontexthandler.luau", {
        SPELL: None,
        PAD: ('control("Swing", Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2)', 'control("Swing", Enum.KeyCode.MouseLeftButton)'),
    }),
    "combo": ("luau", "combo.luau", {
        SPELL: ('combo:GetSignal("Swing")', 'combo:GetSignal("Swnig")'),
        PAD: None,  # in combo-actions.luau, below
    }),
    "Nevermore input key maps": ("luau", "nevermore.luau", {
        SPELL: ('if name == "Swing" then', 'if name == "Swnig" then'),
        PAD: ('keys("Swing", Enum.UserInputType.MouseButton1, Enum.KeyCode.ButtonR2)', 'keys("Swing", Enum.UserInputType.MouseButton1)'),
    }),
    "mechanism": ("ts", "mechanism.ts", {
        SPELL: None,
        PAD: ('control("Swing", "MouseButton1", "ButtonR2", ', 'control("Swing", "MouseButton1", '),
    }),
    "GameJoy": ("ts", "gamejoy.ts", {
        SPELL: None,
        PAD: ('control("Swing", "MouseButton1", "ButtonR2", ', 'control("Swing", "MouseButton1", '),
    }),
    "clack": ("ts", "clack.ts", {
        SPELL: ('if (name === "Swing")', 'if (name === "Swnig")'),
        PAD: ("Swing: { keyboard: Enum.UserInputType.MouseButton1, gamepad: Enum.KeyCode.ButtonR2 }", "Swing: { keyboard: Enum.UserInputType.MouseButton1 }"),
    }),
    "input-actions": ("ts", "input-actions.ts", {
        SPELL: ("actions.Swing.Pressed", "actions.Swnig.Pressed"),
        PAD: ("KeyboardAndMouse: Enum.KeyCode.MouseLeftButton, Gamepad: Enum.KeyCode.ButtonR2 }", "KeyboardAndMouse: Enum.KeyCode.MouseLeftButton }"),
    }),
    "Rivet input struct": ("rivet", "input.rivet", {
        SPELL: ("on Net.swing.Pressed", "on Net.swnig.Pressed"),
        PAD: ('@keys(.MouseLeftButton, .ButtonR2, touch: "Swing")', '@keys(.MouseLeftButton, touch: "Swing")'),
    }),
}
# combo's actions are its own file, which the game edits: the gamepad key goes missing there.
COMBO_PAD = ("combo-actions.luau", ("{ Enum.KeyCode.MouseLeftButton, Enum.KeyCode.ButtonR2 }", "{ Enum.KeyCode.MouseLeftButton }"))


def run(cmd, cwd):
    p = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    return p.stdout + p.stderr


def mutate(path, change):
    text = open(path, encoding="utf-8").read()
    old, new = change
    if text.count(old) != 1:
        sys.exit(f"input-checks.py: {os.path.basename(path)} holds {text.count(old)} of {old!r}")
    open(path, "w", encoding="utf-8").write(text.replace(old, new))
    return text


def mounts():
    for line in open(os.path.join(HERE, "mounts.txt"), encoding="utf-8"):
        parts = line.split()
        if parts and parts[0] == "input":
            for spec in parts[1:]:
                name, path = spec.split("=", 1)
                if "/" not in name and name != "rbxts_include":
                    yield name, os.path.join(REPOS, path)


def nevermore(root):
    """Nevermore's packages as input.sh mounts them, copied with its loader's stand-in beside every folder of modules."""
    tree = {"$className": "Folder"}
    for package in os.environ.get("NEVERMORE", "").split():
        copy = os.path.join(root, "nevermore", package)
        shutil.copytree(os.path.join(REPOS, "Quenty_NevermoreEngine", "src", package, "src"), copy)
        for folder, _, files in os.walk(copy):
            if any(f.endswith((".lua", ".luau")) for f in files):
                shutil.copy(os.path.join(HERE, "nevermore-loader.luau"), os.path.join(folder, "loader.luau"))
        tree[package] = {"$path": os.path.relpath(copy, root)}
    return tree


def luau_project(work):
    root = os.path.join(work, "check")
    shutil.rmtree(root, ignore_errors=True)
    os.makedirs(os.path.join(root, "src"))
    for f in os.listdir(os.path.join(HERE, "input")):
        if f.endswith(".luau"):
            shutil.copy(os.path.join(HERE, "input", f), os.path.join(root, "src", f))
    packages = {"$className": "Folder"}
    for name, path in mounts():
        packages[name] = {"$path": path}
    packages["Nevermore"] = nevermore(root)
    tree = {"$className": "DataModel", "ReplicatedStorage": {"$className": "ReplicatedStorage", "Packages": packages, "Game": {"$path": "src"}}}
    json.dump({"name": "input", "tree": tree}, open(os.path.join(root, "default.project.json"), "w"), indent=1)
    out = run([ROJO, "sourcemap", "default.project.json", "-o", "sourcemap.json"], root)
    if not os.path.exists(os.path.join(root, "sourcemap.json")):
        sys.exit("input-checks.py: rojo made no sourcemap: " + out)
    return root


def luau_says(root, file, strict):
    path = os.path.join(root, "src", file)
    text = open(path, encoding="utf-8").read()
    if strict:
        open(path, "w", encoding="utf-8").write("--!strict\n" + text)
    out = run([LUAU_LSP, "analyze", "--sourcemap=sourcemap.json", f"--definitions:@roblox={DEFS}", os.path.join("src", file)], root)
    open(path, "w", encoding="utf-8").write(text)
    return [line for line in out.splitlines() if re.search(rf"\bsrc/{re.escape(file)}\b", line) and "): " in line]


ANSI = re.compile(r"\x1b\[[0-9;]*m")


def ts_says(root):
    out = ANSI.sub("", run([os.path.join(root, "node_modules", ".bin", "rbxtsc")], root))
    return [line for line in out.splitlines() if "error" in line]


def rivet_says(rivet, path):
    out = run([rivet, "luau", path], os.path.dirname(path))
    return [line for line in out.splitlines() if "error" in line]


def verdict(before, after):
    """The first new message, an error before a lint; a lint alone only warns."""
    def bare(line):
        return re.sub(r"\s+", " ", re.sub(r"^.*?\(\d+,\d+\): |^.*?- error |^.*?:\d+:\d+: error: ", "", line))
    old = {bare(line) for line in before}
    new = [bare(line) for line in after if bare(line) not in old]
    errors = [m for m in new if re.match(r"(TypeError|SyntaxError|TS\d+|`)", m)]
    if errors:
        return f"caught: {errors[0][:200]}"
    if new:
        return f"only a lint warns: {new[0][:200]}"
    return "not caught"


def main():
    work, rivet, only = sys.argv[1], os.path.abspath(sys.argv[2]), sys.argv[3:]
    lsp = subprocess.run([LUAU_LSP, "--version"], capture_output=True, text=True).stdout.strip()
    print(f"luau-lsp {lsp}, roblox-ts 3.0.0, the rivet compiler of this commit")
    root = luau_project(work)
    # The roblox-ts versions are checked in a copy, so what input.sh compiled stays as it is.
    ts = os.path.join(work, "check-ts")
    shutil.rmtree(ts, ignore_errors=True)
    shutil.copytree(os.path.join(work, "ts"), ts, ignore=shutil.ignore_patterns("node_modules", "out"), symlinks=True)
    os.symlink(os.path.join(work, "ts", "node_modules"), os.path.join(ts, "node_modules"))
    rivet_dir = os.path.join(work, "check-rivet")
    os.makedirs(rivet_dir, exist_ok=True)
    rivet_file = os.path.join(rivet_dir, "input.rivet")
    shutil.copy(os.path.join(HERE, "input.rivet"), rivet_file)
    ts_base = ts_says(ts)
    if ts_base:
        print(f"check | roblox-ts | the versions as written | {len(ts_base)} errors: {ts_base[0][:200]}")
    rivet_base = rivet_says(rivet, rivet_file)
    for name, (kind, file, mistakes) in VERSIONS.items():
        if only and name not in only:
            continue
        for mistake in (SPELL, PAD):
            change = mistakes[mistake]
            target = file
            if name == "combo" and mistake == PAD:
                target, change = COMBO_PAD
            if change is None:
                print(f"check | {name} | {mistake} | {GIVEN}")
                continue
            if kind == "luau":
                path = os.path.join(root, "src", target)
                for strict in (False, True):
                    before = luau_says(root, file, strict)
                    text = mutate(path, change)
                    after = luau_says(root, file, strict)
                    open(path, "w", encoding="utf-8").write(text)
                    print(f"check | {name} | {mistake}, {'strict' if strict else 'as written'} | {verdict(before, after)}")
            elif kind == "ts":
                path = os.path.join(ts, "src", target)
                text = mutate(path, change)
                after = ts_says(ts)
                open(path, "w", encoding="utf-8").write(text)
                print(f"check | {name} | {mistake} | {verdict(ts_base, after)}")
            else:
                text = mutate(rivet_file, change)
                after = rivet_says(rivet, rivet_file)
                open(rivet_file, "w", encoding="utf-8").write(text)
                print(f"check | {name} | {mistake} | {verdict(rivet_base, after)}")


main()
