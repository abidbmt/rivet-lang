#!/usr/bin/env python3
"""Runs Zombie Strike's own Luau off Roblox, to print what the port must print.

    python3 examples/zombie-strike/original.py <drive.luau>

The original is fetched once, at the commit the port follows, into
~/.cache/anvil/zombie-strike, with its TypeScript compiled by the roblox-ts of
its day. A drive requires the original's modules as the game does,
`require(ReplicatedStorage.Core.GunScaling)`; this bundles each module the
drive reaches into one file, with a stand-in for what of Roblox they use, and
runs it with `luau`.
"""
import os, re, subprocess, sys, pathlib

COMMIT = "9a3497e49a"
REPO = "https://github.com/Kampfkarren/zombie-strike.git"
HERE = pathlib.Path(__file__).resolve().parent
CACHE = pathlib.Path(os.environ.get("ANVIL_CACHE", pathlib.Path.home() / ".cache/anvil")) / "zombie-strike"

def sh(*args, cwd=None):
    subprocess.run(args, cwd=cwd, check=True, stdout=subprocess.DEVNULL)

def fetch():
    src = CACHE / "src"
    if not (src / ".git").exists():
        sh("git", "clone", "-q", REPO, str(src))
    sh("git", "checkout", "-q", COMMIT, cwd=src)
    out = CACHE / "out"
    if not (out / "shared").exists():
        sh("npm", "install", "--no-audit", "--no-fund", "-s", "roblox-ts@0.3.2", cwd=src)
        out.mkdir(parents=True, exist_ok=True)
        (src / "out").mkdir(exist_ok=True)
        for place in ("mission", "hub"):
            sh("npx", "rbxtsc", "-i", "ts_include/", "-r", f"{place}.project.json",
               "-p", f"{place}.tsconfig.json", cwd=src)
        # rbxtsc writes beside the sources' out/
        sh("cp", "-r", str(src / "out") + "/.", str(out))
    return src, out

def tree(src, out):
    """Each module by its path in the place: ReplicatedStorage.Core.GunScaling."""
    mods = {}
    roots = {
        ("ReplicatedStorage",): [out / "shared/ReplicatedStorage", out / "mission/ReplicatedStorage"],
        ("ServerScriptService",): [out / "mission/ServerScriptService"],
        ("ServerScriptService", "Shared"): [out / "shared/ServerScriptService"],
        ("ReplicatedStorage", "Vendor", "t"): [src / "vendor/t/lib"],
    }
    for prefix, dirs in roots.items():
        for d in dirs:
            if not d.exists():
                continue
            for f in d.rglob("*.lua"):
                rel = f.relative_to(d).with_suffix("")
                parts = list(rel.parts)
                if parts[-1] == "init":
                    parts = parts[:-1]
                if parts and (parts[-1].endswith(".server") or parts[-1].endswith(".client")):
                    continue
                mods.setdefault(".".join(prefix + tuple(parts)), f)
    return mods

def main():
    drive = pathlib.Path(sys.argv[1])
    src, out = fetch()
    if not (src / "vendor/t/lib").exists():
        sh("git", "clone", "-q", "https://github.com/osyrisrblx/t.git", str(src / "vendor/t"))
        sh("git", "checkout", "-q", "0145c2f7fe74ecf6357b73d47de04b5e82ad28fb", cwd=src / "vendor/t")
    mods = tree(src, out)
    parts = [(HERE / "original/stand-in.luau").read_text()]
    for name, f in sorted(mods.items()):
        body = f.read_text()
        parts.append(f"__modules[{name!r}] = function(script)\n{body}\nend\n".replace("'", '"', 0))
    parts.append(drive.read_text())
    bundle = CACHE / "bundle.luau"
    bundle.write_text("\n".join(parts))
    luau = os.environ.get("ANVIL_LUAU", "luau")
    sys.exit(subprocess.run([luau, str(bundle)]).returncode)

main()
