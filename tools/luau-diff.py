#!/usr/bin/env python3
"""Shows what this checkout does to the Luau Rivet writes, against main.

    python3 tools/luau-diff.py beacons        a game's Luau, the server's and the client's
    python3 tools/luau-diff.py wire screens   two cases of tests/cases
    python3 tools/luau-diff.py                every case and game that changes, lines out and in
    python3 tools/luau-diff.py beacons --from HEAD~1   against another commit

Each side is its own compiler on its own copy of the program, so a change to
either shows. The other commit's compiler is built once and kept in
~/.cache/rivet-luau-diff. Luau itself isn't needed.
"""

import argparse
import concurrent.futures
import difflib
import os
import re
import shutil
import subprocess
import sys

ROOT = subprocess.run(["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True,
                      check=True).stdout.strip()
HOME = os.path.expanduser("~/.cache/rivet-luau-diff")


def git(*args):
    out = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit(f"git {' '.join(args)} failed:\n{out.stderr}")
    return out.stdout.strip()


def build(root):
    subprocess.run(["cargo", "build", "-q", "--manifest-path", f"{root}/compiler/Cargo.toml"], check=True)
    return f"{root}/compiler/target/debug/rivet"


def other(commit):
    """A checkout of `commit` with its compiler built; the one before it goes."""
    root = os.path.join(HOME, commit)
    if not os.path.exists(f"{root}/compiler/target/debug/rivet"):
        for old in os.listdir(HOME) if os.path.isdir(HOME) else []:
            shutil.rmtree(os.path.join(HOME, old))
        git("worktree", "prune")
        git("worktree", "add", "-q", "--detach", "--force", root, commit)
        print(f"Building the compiler of {commit[:10]}, once", file=sys.stderr)
    return root, build(root)


def programs(root):
    """Each case and game by name: its file, or its folder."""
    found = {}
    for folder in ("tests/cases", "examples"):
        for name in sorted(os.listdir(os.path.join(root, folder))):
            path = os.path.join(root, folder, name)
            if name.endswith(".rivet"):
                if not os.path.exists(path[:-6] + ".err"):
                    found[name[:-6]] = path
            elif os.path.exists(os.path.join(path, "main.rivet")) and not os.path.exists(os.path.join(path, "main.err")):
                found[name] = os.path.join(path, "main.rivet")
    return found


def luau(rivet, path):
    """The program's Luau, without the line map, which moves with every line."""
    if path is None:
        return []
    out = subprocess.run([rivet, "luau", path], capture_output=True, text=True)
    if out.returncode != 0:
        return [f"does not compile: {out.stderr}"]
    text = re.sub(r'(local map, files, shift = )".*', r"\1...", out.stdout)
    return text.splitlines()


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("names", nargs="*", help="cases or games; none for all")
    parser.add_argument("--from", dest="base", help="the commit to compare with (default: where this branch left main)")
    args = parser.parse_args()
    base = git("rev-parse", args.base + "^{commit}") if args.base else git("merge-base", "origin/main", "HEAD")
    root, before = other(base)
    after = build(ROOT)
    olds, news = programs(root), programs(ROOT)
    for name in args.names:
        if name not in olds and name not in news:
            sys.exit(f"No case or game is named {name}, or it is one that must not compile")
    names = args.names or sorted(olds.keys() | news.keys())
    with concurrent.futures.ThreadPoolExecutor(os.cpu_count()) as pool:
        sides = list(pool.map(lambda n: (luau(before, olds.get(n)), luau(after, news.get(n))), names))
    changed = 0
    for name, (a, b) in zip(names, sides):
        diff = list(difflib.unified_diff(a, b, f"{name}, {base[:10]}", f"{name}, this checkout", lineterm=""))
        changed += bool(diff)
        if args.names:
            print("\n".join(diff) if diff else f"{name}: the same")
        elif diff:
            out, into = (sum(l.startswith(c) for l in diff[2:]) for c in "-+")
            print(f"{name}: {out} lines out, {into} in")
    if not args.names:
        print(f"{changed} of {len(names)} programs change")


if __name__ == "__main__":
    main()
