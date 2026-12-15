#!/usr/bin/env python3
"""How the collection finds hits and areas, and every hit, zone, cast and spatial module in it
(pain 47, research/hits.md).

    python3 research/scripts/hits.py /tmp/rc/repos > research/out/hits.tsv

Two parts. First, every Luau file that is not a test, in every project: the ways a game finds what
touches what (`.Touched`, `.TouchEnded`, `GetTouchingParts`), casts (`:Raycast(`, `:Blockcast(`,
`:Spherecast(`, `:Shapecast(`, the old `FindPartOnRay`), asks a space (`GetPartsInPart`,
`GetPartBoundsInBox`, `GetPartBoundsInRadius`, the old `FindPartsInRegion3`), the filters it builds
(`RaycastParams.new`, `OverlapParams.new`, `FilterDescendantsInstances`, `CollisionGroup`) and how
it finds the player hit (`GetPlayerFromCharacter`), counted per project and in all. Second, the
modules: a file, Luau or TypeScript and not a test, named for a hit, a zone or a cast (hitbox, zone,
region, cast, ray, projectile, bullet, octree, grid, spatial, collision, overlap, touch, trigger,
area, volume), with those calls it makes. A row a module:

    module | project | file | lines | calls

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
NAME = re.compile(r"hitbox|hit_?box|hitreg|zone|region|[a-z]*cast|raycast|projectile|bullet|octree|quadtree|hashgrid|spatial|collision|overlap|touch(?!screen|pad|input)|trigger|volume|bvh|aabb|broadphase", re.I)
MODULE = re.compile(r"\.(luau?|tsx?)$", re.I)

CALLS = {
    ".Touched": re.compile(r"[.:]Touched\b"),
    ".TouchEnded": re.compile(r"[.:]TouchEnded\b"),
    "GetTouchingParts": re.compile(r"[:.]GetTouchingParts\("),
    ":Raycast(": re.compile(r":Raycast\("),
    "a shapecast": re.compile(r":(Blockcast|Spherecast|Shapecast)\("),
    "FindPartOnRay (old)": re.compile(r":FindPartOnRay(WithIgnoreList|WithWhitelist)?\("),
    "GetPartsInPart": re.compile(r":GetPartsInPart\("),
    "GetPartBoundsInBox": re.compile(r":GetPartBoundsInBox\("),
    "GetPartBoundsInRadius": re.compile(r":GetPartBoundsInRadius\("),
    "FindPartsInRegion3 (old)": re.compile(r":FindPartsInRegion3(WithIgnoreList|WithWhiteList)?\("),
    "RaycastParams.new": re.compile(r"\bRaycastParams\.new\("),
    "OverlapParams.new": re.compile(r"\bOverlapParams\.new\("),
    "FilterDescendantsInstances": re.compile(r"\bFilterDescendantsInstances\b"),
    "CollisionGroup": re.compile(r"\bCollisionGroup\b|:SetPartCollisionGroup\(|RegisterCollisionGroup\("),
    "GetPlayerFromCharacter": re.compile(r"[:.]GetPlayerFromCharacter\("),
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
        stem = f.split(".")[0]
        named_by = stem if stem.lower() not in ("init", "index", "main") else os.path.basename(root)
        named = MODULE.search(f) and NAME.search(named_by)
        if not is_code and not named:
            continue
        try:
            text = strip_comments(open(path, encoding="utf-8", errors="replace").read())
        except OSError:
            continue
        c = {name: len(rx.findall(text)) for name, rx in CALLS.items()}
        if is_code:
            pc.update(c)
        if named:
            lines = sum(1 for line in text.split("\n") if line.strip())
            modules.append((project, rel, lines, c))
    per_project[project] = pc
    totals.update(pc)
    for k, v in pc.items():
        if v:
            users[k] += 1

names = list(CALLS)
print("# hit, zone, cast and spatial modules: module | project | file | lines | calls")
for project, rel, lines, c in modules:
    calls = ", ".join(f"{k} {v}" for k, v in c.items() if v) or "none"
    print(f"module\t{project}\t{rel}\t{lines}\t{calls}")
print("# per project: project | " + " | ".join(names))
for project in projects:
    pc = per_project[project]
    if any(pc.values()):
        print("project\t" + project + "\t" + "\t".join(str(pc[n]) for n in names))
print(f"# {len(projects)} projects; uses in all, and projects that use each")
for n in names:
    print(f"total\t{n}\t{totals[n]}\t{users[n]} projects")
