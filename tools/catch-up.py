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
   (RIVET_ACCEPT=1 cargo test for the tests that write them, on the Luau the
   merged tree names), and lists those that now differ from both sides: only
   those need reading. When one side changed nothing those files come from
   (a study, a decision, a tool), the other side's stand, and this is skipped.
5. Commits the merge, and runs `cargo test`.

Across the rename to Anvil (tools/rename-anvil.py), a branch that began
before it is brought through in three steps: main merged up to just
before the rename, the rename script run on the branch and committed, then
main merged as above. Run main's copy of this file for that, since the
branch's own is older:

    git fetch origin main && git show origin/main:tools/catch-up.py > /tmp/catch-up.py && python3 /tmp/catch-up.py

The rename's own branch, while main has the old name, merges main renamed
by the script instead of main itself.
"""

import datetime
import os
import re
import subprocess
import sys
import tempfile
import time

ROOT = subprocess.run(
    ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True
).stdout.strip()
CLOSED = "2026-12-15"  # as compiler/tests/decisions.rs
MADE_ENDINGS = (".client.luau", ".luau", ".out", ".err", ".warn", ".tests", ".coverage", ".bench")
MADE_FILES = {"site/pages.json", "editors/vscode/syntaxes/rivet.tmLanguage.json",
              "editors/vscode/syntaxes/anvil.tmLanguage.json"}  # rename: keep
# The tests that write expected files under RIVET_ACCEPT=1.
WRITERS = ["cases", "site", "lsp", "docs", "ports", "convert", "requires", "fix"]
# Where they write, for `git add`.
MADE_DIRS = ["tests/cases", "tests/convert", "tests/fix", "tests/requires", "examples", "ports", "docs",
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
                stems = [os.path.join(ROOT, *parts[:-1], name[: -len(end)] + e) for e in (".av", ".rivet")]  # rename: keep
                return any(os.path.exists(s) for s in stems)
    return False


def stage(n, path):
    out = git("show", f":{n}:{path}", check=False, text=False)
    return out.stdout if out.returncode == 0 else b""


def settle(path):
    """Settles one conflicted path, or says it needs a person."""
    if made(path):
        side = "--theirs" if stage(3, path) else "--ours"
        # Gone on main (a game's Luau since 2026-12-24), it stays gone: what
        # is still kept is written again.
        if not stage(3, path) and (stage(1, path) or not stage(2, path)):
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


# ---------------------------------------------------------------- the rename

# A tree is renamed when compiler/Cargo.toml names anvil.
RENAMED = 'name = "anvil"'  # rename: keep
ACCEPT = {"ANVIL_ACCEPT": "1", "RIVET_ACCEPT": "1"}  # rename: keep


def renamed(ref):
    """Whether `ref` has taken the name Anvil."""
    out = git("show", f"{ref}:compiler/Cargo.toml", check=False)
    return out.returncode == 0 and RENAMED in out.stdout


def rename_commit(ref="origin/main"):
    """The commit of `ref`'s main line that took the name Anvil, or None."""
    if not renamed(ref):
        return None
    for c in lines("log", "--format=%H", "--reverse", "--first-parent", ref, "--", "compiler/Cargo.toml"):
        if renamed(c):
            return c
    return None


def ancestor(a, b):
    return git("merge-base", "--is-ancestor", a, b, check=False).returncode == 0


def run_rename(cwd, script_from):
    """tools/rename-anvil.py, as `script_from` has it, run on the tree at `cwd`."""
    script = os.path.join(tempfile.mkdtemp(prefix="rename-anvil-"), "rename-anvil.py")
    with open(script, "w", encoding="utf-8") as f:
        f.write(git("show", f"{script_from}:tools/rename-anvil.py").stdout)
    out = subprocess.run([sys.executable, script], cwd=cwd, capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit(f"tools/rename-anvil.py failed:\n{out.stdout}{out.stderr}")


def renamed_main(main, script_from):
    """`main` with the rename script run on it, as a commit whose parent is
    `main`: what the rename's own branch merges while main has the old name."""
    tmp = tempfile.mkdtemp(prefix="renamed-main-")
    git("worktree", "add", "-q", "--detach", tmp, main)
    try:
        run_rename(tmp, script_from)
        subprocess.run(["git", "commit", "-q", "--no-verify", "--allow-empty", "-m",
                        "Main, with tools/rename-anvil.py run on it"], cwd=tmp, check=True)
        return subprocess.run(["git", "rev-parse", "HEAD"], cwd=tmp, capture_output=True,
                              text=True, check=True).stdout.strip()
    finally:
        git("worktree", "remove", "--force", tmp, check=False)


def target():
    """What to merge: main; main up to the rename, for a branch that began
    before it; or main renamed, for the rename's own branch."""
    first = rename_commit()
    if first and not renamed("HEAD"):
        before = f"{first}^"
        if not ancestor(before, "HEAD"):
            print(f"Main took the name Anvil in {first[:10]}: merging main up to just before that first")
            return rev_of(before)
        print("Renaming this branch to Anvil, with main's tools/rename-anvil.py")
        run_rename(ROOT, first)
        git("commit", "-q", "--no-verify", "-m", "This branch, renamed to Anvil by tools/rename-anvil.py")
    elif renamed("HEAD") and not renamed("origin/main"):
        print("This branch is the rename to Anvil: merging main with the same rename run on it")
        return renamed_main("origin/main", "HEAD")
    return rev_of("origin/main")


def rev_of(ref):
    return git("rev-parse", ref).stdout.strip()


# What the compiler writes comes only from these: when one side of a merge
# changed none of them, the other side's expected files stand as merged.
MADE_FROM = ("compiler/", "framework/", "starters/", "editors/", "tests/", "examples/", "docs/",
             "ports/", "site/", "language.md", "tools/luau-version", "rust-toolchain.toml")


def feeds(paths):
    return any(p.startswith(MADE_FROM) for p in paths)


def luau_env():
    """The Luau the merged tree names, built if it isn't yet: a branch may move to a new release."""
    out = subprocess.run(["sh", os.path.join(ROOT, "tools", "build-luau.sh")], cwd=ROOT,
                         capture_output=True, text=True)
    if out.returncode != 0:
        sys.exit(f"tools/build-luau.sh failed:\n{out.stderr}")
    return dict(re.findall(r"^export (\w+)=(.*)$", out.stdout, re.M))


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
        into = target()
        if ancestor(into, "HEAD"):
            print("Already up to date with main.")
            return 0
        print(f"Merging main ({lines('log', '-1', '--format=%h %s', 'origin/main')[0]})")
        git("merge", "--no-ff", "--no-commit", into, check=False)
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

    # Main up to the rename, merged: the rename and the rest of main follow,
    # and the expected files are written once, at the end.
    first = rename_commit()
    if first and rev_of("MERGE_HEAD") == rev_of(f"{first}^"):
        git("commit", "-q", "--no-edit")
        print(f"Merged main up to the rename: {lines('log', '-1', '--format=%h', 'HEAD')[0]}")
        return main()

    for name in move_late_decisions():
        print(f"Moved into its own file: {name}")

    base = lines("merge-base", "HEAD", "MERGE_HEAD")[0]
    if not (feeds(lines("diff", "--name-only", base, "HEAD"))
            and feeds(lines("diff", "--name-only", base, "MERGE_HEAD"))):
        git("add", "-A", "--", *[p for p in ("decisions", "decisions.md") if os.path.exists(os.path.join(ROOT, p))])
        git("commit", "-q", "--no-edit")
        print(f"\nMerged: {lines('log', '-1', '--format=%h %s')[0]}\n"
              "One side changed nothing the compiler's files come from, so they stand as merged.")
        if test:
            return 0 if cargo(["test", "-q"], luau_env()) == 0 else 1
        return 0

    luau = luau_env()
    print("\nWriting every expected file again from the merged code")
    if cargo(["test", "-q", *[a for t in WRITERS for a in ("--test", t)]], {**ACCEPT, **luau}) != 0:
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
        return 0 if cargo(["test", "-q"], luau) == 0 else 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
