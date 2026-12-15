#!/usr/bin/env python3
"""What the 40 most downloaded rows of carried/research/real-code/scanned-npm.md
publish to npm, for plan step 21's decision on roblox-ts packages (P23).

    python3 research/scripts/npm_top40.py > research/npm-top40.tsv

For each row it takes one package (the first named, or the one OVERRIDE names),
downloads its newest tarball from npm, and counts its Luau files, those
roblox-ts wrote ("-- Compiled with roblox-ts"), those that load through
roblox-ts's runtime (`TS.import` or `_G[script]`), and its `.d.ts` files. KIND
is by hand, from those counts and Wally's index, as research/npm-packages.md
says.
"""
import io
import json
import re
import subprocess
import sys
import tarfile

ROOT = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True,
                      text=True, check=True).stdout.strip()
SCAN = f"{ROOT}/carried/research/real-code/scanned-npm.md"
OVERRIDE = {
    "littensy/rbxts-jest": "@rbxts/jest", "littensy/rbxts-react": "@rbxts/react",
    "FireTS/rbxts-flamework": "@flamework/core", "OverHash/Roblox-TS-Libraries": "@rbxts/janitor",
    "paradoxuum/centurion": "@rbxts/centurion", "littensy/ripple": "@rbxts/ripple",
    "Validark/Roblox-TS-Libraries": "@rbxts/cue", "roblox-aurora/rbx-log": "@rbxts/log",
}
# Each package's kind, and for a Luau library on Wally, its name there (each
# looked up in github.com/UpliftGames/wally-index, 2026-12-15).
KIND = {
    "@rbxts/types": "types", "@rbxts/compiler-types": "types", "@rbxts/services": "types",
    "roblox-ts": "tool", "rbxts-transformer-flamework": "tool",
    **{p: "roblox-ts" for p in [
        "@flamework/core", "@rbxts/set-timeout", "@rbxts/pretty-react-hooks", "@flamework/networking",
        "@rbxts/log", "@rbxts/centurion", "@flamework/components", "@rbxts/react-clean-ui",
        "@rbxts/beacon", "@rbxts/lunit"]},
    **{p: f"luau, on Wally as {w}" for p, w in {
        "@rbxts/jest": "jsdotlua/jest", "@rbxts/react": "jsdotlua/react", "@rbxts/ripple": "littensy/ripple",
        "@rbxts/janitor": "howmanysmall/janitor", "@rbxts/vide": "centau/vide",
        "@rbxts/profile-store": "lm-loleris/profilestore", "@rbxts/jabby": "alicesaidhi/jabby",
        "@rbxts/reflex": "littensy/reflex", "@rbxts/testez": "roblox/testez",
        "@rbxts/react-reflex": "littensy/react-reflex", "@rbxts/iris": "sirmallard/iris",
        "@rbxts/lapis": "nezuo/lapis", "@rbxts/pebble": "alicesaidhi/pebble",
        "@rbxts/flipper": "reselim/flipper", "@rbxts/luau-polyfill": "jsdotlua/luau-polyfill",
        "@rbxts/roact": "roblox/roact", "@rbxts/ui-labs": "pepeeltoro41/ui-labs"}.items()},
    **{p: "luau, not on Wally" for p in [
        "@rbxts/cue", "@rbxts/object-utils", "@rbxts/maid", "@rbxts/string-utils", "@rbxts/rewire",
        "@rbxts/lapis-mockdatastore", "@rbxts/lemon-signal", "@rbxts/repr"]},
}


def rows():
    out = []
    for line in open(SCAN):
        if not line.startswith("| ["):
            continue
        c = [x.strip() for x in line.strip().strip("|").split("|")]
        if len(c) < 20:
            continue
        name = re.match(r"\[([^\]]+)\]", c[0]).group(1)
        out.append((name, c[17], int(c[18].replace(",", ""))))
    return out


def curl(url):
    return subprocess.run(["curl", "-s", "-f", url], capture_output=True, check=True).stdout


def main():
    all_rows = rows()
    top = sorted(all_rows, key=lambda r: -r[2])[:40]
    print("downloads\tpackage\tversion\tluau files\tby roblox-ts\truntime\t.d.ts\tkind")
    for name, pkgs, dl in top:
        pkg = OVERRIDE.get(name) or re.findall(r"`([^`]+)`", pkgs)[0]
        meta = json.loads(curl("https://registry.npmjs.org/" + pkg.replace("/", "%2f")))
        version = meta["dist-tags"]["latest"]
        tar = tarfile.open(fileobj=io.BytesIO(curl(meta["versions"][version]["dist"]["tarball"])))
        luau = compiled = runtime = dts = 0
        for m in tar.getmembers():
            if not m.isfile() or "/node_modules/" in m.name:
                continue
            if m.name.endswith(".d.ts"):
                dts += 1
            elif m.name.endswith((".lua", ".luau")):
                luau += 1
                text = tar.extractfile(m).read().decode("utf-8", "replace")
                compiled += "Compiled with roblox-ts" in text
                runtime += "TS.import" in text or "_G[script]" in text
        print(f"{dl}\t{pkg}\t{version}\t{luau}\t{compiled}\t{runtime}\t{dts}\t{KIND.get(pkg, '?')}")
    total = sum(r[2] for r in all_rows)
    print(f"# the 40 rows: {sum(r[2] for r in top)} of {total} downloads a month", file=sys.stderr)


if __name__ == "__main__":
    main()
