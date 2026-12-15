#!/usr/bin/env python3
"""Brings this branch up to main in one step.

    python3 tools/catch-up.py            merge origin/main, remake what the compiler writes, test
    python3 tools/catch-up.py --no-test  the same, without the last `cargo test`

1. Fetches main and merges it into the branch.
2. Settles the conflicts no one needs to read: a file the compiler writes
   (a case's or a game's .luau, .out, .err, .warn, .tests, .coverage or
   .bench, a port's expected.out, site/pages.json, the extension's grammar)
   takes main's side, and is written again in step 4; decisions.md, which
   pull requests open when it closed still add to, keeps both sides' lines.
   Any other conflict is listed, and the script stops: fix those files, `git
   add` them, and run it again, which goes on with the same merge.
3. Moves any entry decisions.md has dated after it closed into decisions/.
4. Writes every expected file again from the merged code
   (RIVET_ACCEPT=1 cargo test for the tests that write them), and lists
   those that now differ from both sides: only those need reading.
5. Commits the merge, and runs `cargo test`.
"""

import datetime
import os
import re
import subprocess
import sys
import time

ROOT = subprocess.run(
    ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True
).stdout.strip()
CLOSED = "2026-12-15"  # as compiler/tests/decisions.rs
MADE_ENDINGS = (".client.luau", ".luau", ".out", ".err", ".warn", ".tests", ".coverage", ".bench")
MADE_FILES = {"site/pages.json", "editors/vscode/syntaxes/rivet.tmLanguage.json"}
# The tests that write expected files under RIVET_ACCEPT=1.
WRITERS = ["cases", "site", "lsp", "docs", "ports", "convert", "requires", "fix"]
# Where they write, for `git add`.
MADE_DIRS = ["tests/cases", "tests/convert", "tests/fix", "tests/requires", "examples", "ports", "docs", "site/pages.json",
             "editors/vscode/syntaxes", "decisions", "decisions.md"]


def git(*args, check=True, text=True):
    out = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=text)
    if check and out.returncode != 0:
        sys.exit(f"git {' '.join(args)} failed:\n{out.stderr}")
    return out


def lines(*args):
    return [l for l in git(*args).stdout.splitlines() if l]


def made(path):
    """A file the compiler writes, which a merge never needs a person for."""
    if path in MADE_FILES:
        return True
    parts = path.split("/")
    if parts[0] == "ports" and len(parts) == 3 and parts[2] in ("expected.out", "warnings.out"):
        return True
    if path.startswith("tests/requires/typed/") or path in ("tests/requires/uses.out", "tests/requires/wrong.err"):
        return True
    if path.startswith("tests/fix/fixed/") or path == "tests/fix/game.out":
        return True
    if parts[0] == "examples" or path.startswith("tests/cases/"):
        name = parts[-1]
        for end in MADE_ENDINGS:
            if name.endswith(end):
                stem = os.path.join(ROOT, *parts[:-1], name[: -len(end)] + ".rivet")
                return os.path.exists(stem)
    return False


def stage(n, path):
    out = git("show", f":{n}:{path}", check=False, text=False)
    return out.stdout if out.returncode == 0 else b""


def settle(path):
    """Settles one conflicted path, or says it needs a person."""
    if made(path):
        side = "--theirs" if stage(3, path) else "--ours"
        if not stage(3, path) and not stage(2, path):
            git("rm", "-q", "--", path)
        else:
            git("checkout", side, "--", path)
            git("add", "--", path)
        return True
    if path == "decisions.md":
        tmp = os.path.join(ROOT, ".git", "catch-up")
        os.makedirs(tmp, exist_ok=True)
        # Main's side first: its entries were merged before this branch's.
        names = []
        for n in (3, 1, 2):
            f = os.path.join(tmp, f"decisions.{n}")
            with open(f, "wb") as w:
                w.write(stage(n, path))
            names.append(f)
        out = subprocess.run(["git", "merge-file", "-p", "--union", *names],
                             cwd=ROOT, capture_output=True)
        with open(os.path.join(ROOT, path), "wb") as w:
            w.write(out.stdout)
        git("add", "--", path)
        return True
    return False


def slug(title):
    words = re.findall(r"[a-z0-9]+", title.lower().replace("'", ""))
    out = ""
    for w in words:
        if len(out) + len(w) + 1 > 48:
            break
        out = f"{out}-{w}" if out else w
    return out or "decision"


def move_late_decisions():
    """Entries decisions.md has dated after it closed go into decisions/."""
    path = os.path.join(ROOT, "decisions.md")
    text = open(path, encoding="utf-8").read().split("\n")
    keep, moved, entry = [], [], None
    for line in text:
        m = re.match(r"^(\d{4}-\d{2}-\d{2})  (\S.*)$", line)
        if m:
            entry = [m.group(1), m.group(2), [line]] if m.group(1) > CLOSED else None
            if entry:
                moved.append(entry)
                continue
        if entry is not None and (line.startswith(" ") or line == ""):
            entry[2].append(line)
            continue
        entry = None
        keep.append(line)
    if not moved:
        return []
    while len(keep) > 1 and keep[-1] == "" and keep[-2] == "":
        keep.pop()
    open(path, "w", encoding="utf-8").write("\n".join(keep))
    now = datetime.datetime.now(datetime.timezone.utc)
    os.makedirs(os.path.join(ROOT, "decisions"), exist_ok=True)
    names = []
    for i, (date, title, body) in enumerate(moved):
        while body and body[-1] == "":
            body.pop()
        stamp = (now + datetime.timedelta(minutes=i)).strftime("%H%M")
        name = f"decisions/{date}-{stamp}-{slug(title)}.md"
        open(os.path.join(ROOT, name), "w", encoding="utf-8").write("\n".join(body) + "\n")
        names.append(name)
    return names


def cargo(args, env=None):
    print(f"$ cargo {' '.join(args)}", flush=True)
    return subprocess.run(["cargo", *args], cwd=os.path.join(ROOT, "compiler"),
                          env={**os.environ, **(env or {})}).returncode


def main():
    test = "--no-test" not in sys.argv[1:]
    merging = git("rev-parse", "-q", "--verify", "MERGE_HEAD", check=False).returncode == 0
    if not merging:
        if lines("status", "--porcelain", "--untracked-files=no"):
            sys.exit("Commit or stash your changes first: the merge needs a clean branch.")
        for wait in (0, 2, 4, 8, 16):
            time.sleep(wait)
            if git("fetch", "-q", "origin", "main", check=False).returncode == 0:
                break
        else:
            sys.exit("git fetch origin main failed five times.")
        if git("merge-base", "--is-ancestor", "origin/main", "HEAD", check=False).returncode == 0:
            print("Already up to date with main.")
            return 0
        print(f"Merging main ({lines('log', '-1', '--format=%h %s', 'origin/main')[0]})")
        git("merge", "--no-ff", "--no-commit", "origin/main", check=False)
        if git("rev-parse", "-q", "--verify", "MERGE_HEAD", check=False).returncode != 0:
            sys.exit("git merge did not start:\n" + git("status").stdout)

    unmerged = lines("diff", "--name-only", "--diff-filter=U")
    settled = [p for p in unmerged if settle(p)]
    left = [p for p in unmerged if p not in settled]
    if settled:
        print(f"Settled without a person: {len(settled)} files the compiler writes, or decisions.md")
    if left:
        print("\nThese conflict, and need you: fix each, `git add` it, then run "
              "`python3 tools/catch-up.py` again.")
        for p in left:
            print(f"  {p}")
        return 1
    marked = [p for p in lines("diff", "--cached", "--name-only", "HEAD")
              if os.path.isfile(os.path.join(ROOT, p))
              and re.search(rb"^(<<<<<<<|>>>>>>>) ", open(os.path.join(ROOT, p), "rb").read(), re.M)]
    if marked:
        print("These still hold conflict markers:")
        for p in marked:
            print(f"  {p}")
        return 1

    for name in move_late_decisions():
        print(f"Moved into its own file: {name}")

    print("\nWriting every expected file again from the merged code")
    if cargo(["test", "-q", *[a for t in WRITERS for a in ("--test", t)]], {"RIVET_ACCEPT": "1"}) != 0:
        print("\nThe merged code does not build or its tests fail with RIVET_ACCEPT=1; "
              "fix it, `git add` the fix, and run this again.")
        return 1
    git("add", "-A", "--", *[p for p in MADE_DIRS if os.path.exists(os.path.join(ROOT, p))])

    ours = set(lines("diff", "--cached", "--name-only", "HEAD"))
    theirs = set(lines("diff", "--cached", "--name-only", "MERGE_HEAD"))
    new = sorted(p for p in ours & theirs if made(p))
    if new:
        print("\nExpected files neither side had: read these diffs (git show HEAD -- <file>)")
        for p in new:
            print(f"  {p}")
    git("commit", "-q", "--no-edit")
    print(f"\nMerged: {lines('log', '-1', '--format=%h %s')[0]}")
    if test:
        return 0 if cargo(["test", "-q"]) == 0 else 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
