#!/usr/bin/env python3
"""Asset ids in the collection's code (pain 49, research/assets.md).

    python3 research/scripts/assets.py /tmp/rc/repos > research/out/assets.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a package
folder, and not on a line that is a comment:

    ids         asset ids in strings: "rbxassetid://123", "http://www.roblox.com/asset/?id=123",
                "rbxthumb://type=Asset&id=123&w=150&h=150" (a thumbnail of another type takes a
                user's, a badge's or a place's id, not an asset's), and bare numbers of 6 digits or
                more given to a field or property whose name says asset (Image, SoundId,
                AnimationId, MeshId, TextureId, Texture, Icon, Decal, Anim..., Sound...)
    own files   "rbxasset://..." paths to Roblox's own files
    studio only "rbxasset://..." paths into the content folder of the Studio an asset tool synced
                to (asphalt's .asphalt-*, tungsten's .tungsten*, rebar's .rebar/, assetman's
                assetman/): they load on that computer only
    content     Roblox's `Content` type: Content.fromAssetId, Content.fromUri, Content.fromObject
    preload     ContentProvider:PreloadAsync
    load asset  InsertService:LoadAsset, which some code uses to turn a decal's id into its image's
    generated   files an asset tool wrote (asphalt, tarmac, tungsten, rebar, assetman, ...), by their
                header, counted apart: their ids are not typed by hand

For each project: the ids typed by hand, how many distinct, how many of those are typed in two or
more files, and the files that hold 5 or more (a list of the game's assets). A row a project, then
totals.

    python3 research/scripts/assets.py /tmp/rc/repos --each > research/out/assets-each.tsv

prints instead each id typed by hand, where it is, and what the line wants by the names on it
before the id: image (Image, Icon, Texture, Decal, Thumbnail), audio (Sound, Audio, Music),
animation (Anim...), mesh (Mesh), or unknown.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
EACH = "--each" in sys.argv[2:]
WANTS = [
    ("animation", re.compile(r"anim", re.I)),
    ("audio", re.compile(r"sound|audio|music|sfx", re.I)),
    ("mesh", re.compile(r"mesh", re.I)),
    ("image", re.compile(r"image|icon|texture|decal|thumb|sprite|colormap|background", re.I)),
]


def wants(before):
    for kind, pattern in WANTS:
        if pattern.search(before):
            return kind
    return "unknown"
SKIP_DIR = re.compile(
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|_Index|Packages|DevPackages|"
    r"\.lune|\.lpm|target|dist|out|vendor|include)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)

ID_IN_STRING = re.compile(
    r"rbxassetid://(\d+)|roblox\.com/asset/?\?id=(\d+)|"
    r"rbxthumb://(?=[^\"'`]*type=Asset\b)[^\"'`]*?\bid=(\d+)", re.I)
BARE = re.compile(
    r"\b\w*(?:Image|Icon|Sound|SoundId|Anim\w*|AnimationId|Mesh|MeshId|Texture|TextureId|Decal)\w*\s*[=:]\s*(\d{6,})\b")
STUDIO_ONLY = re.compile(r"rbxasset://(?:\.asphalt|\.tungsten|\.rebar/|assetman/)[\w/.\-]*")
OWN = re.compile(r"rbxasset://(?!\.asphalt|\.tungsten|\.rebar/|assetman/)[\w/.\-]+")
COMMENT = re.compile(r"^\s*(--|//|/?\*)")
CONTENT = re.compile(r"\bContent\.from(?:AssetId|Uri|Object)\b")
PRELOAD = re.compile(r"\bPreloadAsync\b")
LOAD_ASSET = re.compile(r"\bLoadAsset\s*\(")
GENERATED = re.compile(
    r"(generated|written|created|made) (by|with) (asphalt|tarmac|tungsten|rebar|assetman|uploader)|"
    r"@generated|do not edit|auto-?generated", re.I)


def projects(root):
    for name in sorted(os.listdir(root)):
        if name == "npm":
            npm = os.path.join(root, name)
            for pkg in sorted(os.listdir(npm)):
                if os.path.isdir(os.path.join(npm, pkg)):
                    yield f"npm/{pkg}", os.path.join(npm, pkg)
        elif os.path.isdir(os.path.join(root, name)):
            yield name, os.path.join(root, name)


def files(path):
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d)]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def main():
    if EACH:
        print("project\tfile\tline\tid\twants")
    totals = collections.Counter()
    with_ids = 0
    if not EACH:
        print("project\tids by hand\tdistinct\tin 2+ files\tlists of 5+\tgenerated ids\town files\tstudio only\tcontent\tpreload\tload asset")
    for name, path in projects(REPOS):
        where = collections.defaultdict(set)
        count = collections.Counter()
        lists = 0
        for f in files(path):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 3_000_000 or max((len(l) for l in text.split("\n")), default=0) > 5000:
                continue
            generated = GENERATED.search(text[:600])
            text = "\n".join("" if COMMENT.match(line) else line for line in text.split("\n"))
            found = [next(g for g in m.groups() if g) for m in ID_IN_STRING.finditer(text)]
            found += [m.group(1) for m in BARE.finditer(text)]
            if EACH and not generated:
                rel = os.path.relpath(f, path)
                for n, line in enumerate(text.split("\n"), 1):
                    for m in list(ID_IN_STRING.finditer(line)) + list(BARE.finditer(line)):
                        i = next(g for g in m.groups() if g)
                        print(f"{name}\t{rel}\t{n}\t{i}\t{wants(line[:m.start()])}")
                continue
            if generated:
                count["generated ids"] += len(found)
            else:
                count["ids by hand"] += len(found)
                for i in found:
                    where[i].add(f)
                if len(set(found)) >= 5:
                    lists += 1
            count["own files"] += len(OWN.findall(text))
            count["studio only"] += len(STUDIO_ONLY.findall(text))
            count["content"] += len(CONTENT.findall(text))
            count["preload"] += len(PRELOAD.findall(text))
            count["load asset"] += len(LOAD_ASSET.findall(text))
        if EACH or not any(count.values()):
            continue
        distinct = len(where)
        shared = sum(1 for fs in where.values() if len(fs) >= 2)
        count["distinct"] = distinct
        count["in 2+ files"] = shared
        count["lists of 5+"] = lists
        if count["ids by hand"]:
            with_ids += 1
        print("\t".join([name] + [str(count[k]) for k in (
            "ids by hand", "distinct", "in 2+ files", "lists of 5+", "generated ids", "own files",
            "studio only", "content", "preload", "load asset")]))
        for k, v in count.items():
            totals[k] += v
            if v:
                totals["projects with " + k] += 1
    if EACH:
        return
    print()
    print(f"projects with ids by hand\t{with_ids}")
    for k in ("ids by hand", "distinct", "in 2+ files", "lists of 5+", "generated ids", "own files",
              "studio only", "content", "preload", "load asset"):
        print(f"{k}\t{totals[k]}\t{totals['projects with ' + k]} projects")


main()
