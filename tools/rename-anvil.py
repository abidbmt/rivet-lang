#!/usr/bin/env python3
"""Renames Rivet to Anvil in a tree that still says Rivet.

    python3 tools/rename-anvil.py            rename the working tree (git mv and rewrite), then list what is left
    python3 tools/rename-anvil.py --left     only list the lines still saying rivet
    python3 tools/rename-anvil.py --repo     only move links to abidbmt/rivet-lang to anvil-lang/anvil
    python3 tools/rename-anvil.py --branch   bring this branch up to main, across the rename

The same every time on the same tree, so it can run again on a newer main,
and on a branch that began before the rename. `--branch` does both. On a
branch that began before it: main merged up to just before the rename, this
script run on the branch and committed, then the rest of main merged. On the
rename's own branch, while main has the old name: main merged with this script
run on it. A merge that conflicts stops for you: settle it, commit, and run it
again. Run main's copy of this file, since an older branch may not have it:

    git fetch origin main && git show origin/main:tools/rename-anvil.py > /tmp/rename-anvil.py
    python3 /tmp/rename-anvil.py --branch

What it does:

- a file or folder named `x.rivet` becomes `x.av`; any other name holding
  rivet takes anvil (`rivet.toml`, `swing-rivet.luau`);
- in every text file, `.rivet` after a name becomes `.av` (`main.rivet`,
  `"*.rivet"`), an extension compared in code (`x == "rivet"` beside
  `extension()`) becomes `"av"`, and then Rivet, rivet and RIVET become
  Anvil, anvil and ANVIL;
- it leaves alone the old repository (`abidbmt/rivet`, `rivet-old`), the
  project files' folder (`/mnt/project-files/rivet/...`), the repository
  `abidbmt/rivet-lang` until it moves (`--repo`), and any line holding
  `rename: keep`, where an old form is kept on purpose.
"""

import os
import re
import subprocess
import sys
import tempfile

ROOT = subprocess.run(
    ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True
).stdout.strip()

OLD_REPO = "abidbmt/rivet-lang"
NEW_REPO = "anvil-lang/anvil"

# Kept as they are: the old repository, the project files' folder, and the
# repository until it moves.
KEEP = re.compile(
    r"abidbmt/rivet-lang"
    r"|abidbmt/rivet(?![\w-])"
    r"|rivet-old"
    r"|(?:/mnt/)?project-files/rivet/"
    r"|(?<![\w/.-])rivet/(?:games|state\.md|plan\.md|tools/|research/pains|editor/|sweep/|language-mirror\.md)"
    r"|^[^\n]*rename: keep[^\n]*$",
    re.MULTILINE,
)

# A field or a module named rivet, after a dot, in code: renamed as a name, not
# as a file's extension.
FIELDS = {"lock", "self"}
FIELDS_IN = {
    "research/bench/frameworks.luau": {"a"},
    "research/bench/instances.luau": {"L"},
    "research/bench/moves/swing-rivet.luau": {"Game"},
    "research/bench/moves/swish-rivet.luau": {"Game"},
    "site/page/index.html": {"b"},
}
# Files where `x.rivet` after a name is a TextMate scope (`source.rivet`),
# named for the language; `.rivet` after a quote or a space is still the
# extension.
SCOPES = {
    "compiler/src/editor/grammar.rs",
    "editors/vscode/package.json",
    "editors/vscode/syntaxes/rivet.tmLanguage.json",
    "editors/vscode/syntaxes/rivet.markdown.json",
}

DOT_RIVET = re.compile(r"(\w*)\.rivet(?![\w-])")
# In Rust, the lock's field `rivet`: `.rivet` alone on a line, or before a
# method or an assignment.
RUST_FIELD = re.compile(r"^\s*\.rivet$|\.rivet(?=\.[a-z_]+\(| = | \{)")
# An extension compared in code, on a line that reads one.
EXT_LINE = re.compile(r"extension\(\)|fileTypes|\|\| x == \"rbxmx\"|\.suffix ==|ext ==")
EXT_WORD = re.compile(r"(?<=[=!]= )\"rivet\"|\"rivet\"(?= ?[=!]=)|(?<=fileTypes\", vec!\[Json::from\()\"rivet\"")


# "a Rivet game", "a `.rivet` file": anvil takes "an".
ARTICLE = re.compile(r"\b([Aa]) (`?)(?=\.rivet(?![\w-])|Rivet|rivet|RIVET)")


# The same in a heading's anchor or a file's name: `#publishing-a-rivet-package`.
SLUG = re.compile(r"(?<![^#/-])a-(?=rivet)")


def name_part(text):
    text = SLUG.sub("an-", text)
    return text.replace("RIVET", "ANVIL").replace("Rivet", "Anvil").replace("rivet", "anvil")


def rewrite(text, path=""):
    """The text with Rivet renamed, all but what KEEP keeps."""
    fields = FIELDS | FIELDS_IN.get(path, set())
    scopes = path in SCOPES

    def dots(m):
        before = m.group(1)
        if before in fields or (scopes and before):
            return before + ".rivet"  # renamed below, as a name
        line, at, end = m.string, m.start(), m.end()
        # The folder setup installs into, `~/.rivet/bin`: a name, not an extension.
        if not before and (
            (line[end : end + 1] == "/" and line[at - 1 : at] in ("/", '"'))
            or line[at - 6 : at] == 'join("' and line[end : end + 2] == '")'
            and "home" in line
        ):
            return ".rivet"
        return before + ".av"

    def piece(s):
        out = []
        lines = s.split("\n")
        for i, line in enumerate(lines):
            if i and lines[i - 1].rstrip().endswith('"fileTypes": ['):
                line = line.replace('"rivet"', '"av"')
            if path.endswith(".rs"):
                line = RUST_FIELD.sub(lambda m: m.group(0).replace(".rivet", ".anvil"), line)
            line = ARTICLE.sub(r"\1n \2", line)
            line = DOT_RIVET.sub(dots, line)
            if EXT_LINE.search(line):
                line = EXT_WORD.sub('"av"', line)
            out.append(name_part(line))
        return "\n".join(out)

    out, at = [], 0
    for m in KEEP.finditer(text):
        out.append(piece(text[at : m.start()]))
        out.append(m.group(0))
        at = m.end()
    out.append(piece(text[at:]))
    return "".join(out)


def rename_path(path):
    """`x.rivet` (a file or a folder) becomes `x.av`; rivet in any other name, anvil."""
    parts = []
    for p in path.split("/"):
        if p.endswith(".rivet"):
            p = p[: -len(".rivet")] + ".av"
        parts.append(name_part(p))
    return "/".join(parts)


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True, check=True).stdout


# This file names both, and is the same before and after; the zstd tests'
# `.raw` files are what the `.zst` beside them hold, byte for byte.
SELF = "tools/rename-anvil.py"
UNTOUCHED = ("compiler/tests/zstd/",)


def tracked():
    return [p for p in git("ls-files", "-z").split("\0") if p and p != SELF and not p.startswith(UNTOUCHED)]


def text_of(path):
    full = os.path.join(ROOT, path)
    if os.path.islink(full) or not os.path.isfile(full):
        return None
    data = open(full, "rb").read()
    if b"\0" in data:
        return None
    try:
        return data.decode("utf-8")
    except UnicodeDecodeError:
        return None


RENAMED = 'name = "anvil"'


def already_renamed():
    return RENAMED in (text_of("compiler/Cargo.toml") or "")


def renamed_at(ref):
    return RENAMED in git("show", f"{ref}:compiler/Cargo.toml")


def merge(ref):
    out = subprocess.run(["git", "merge", "--no-edit", ref], cwd=ROOT)
    if out.returncode != 0:
        sys.exit("rename-anvil.py: settle this merge, commit it, and run --branch again")


def commit(message, cwd=ROOT):
    subprocess.run(["git", "commit", "-q", "--allow-empty", "-m", message], cwd=cwd, check=True)


def branch():
    """This branch brought up to main, where one of them has the new name."""
    if git("status", "--porcelain", "--untracked-files=no"):
        sys.exit("rename-anvil.py: commit or stash your changes first")
    git("fetch", "-q", "origin", "main")
    main_renamed = renamed_at("origin/main")
    if main_renamed and not already_renamed():
        line = git("log", "--format=%H", "--reverse", "--first-parent", "origin/main", "--", "compiler/Cargo.toml")
        first = next(c for c in line.split() if renamed_at(c))
        merge(f"{first}^")
        rename()
        commit("This branch, renamed to Anvil by tools/rename-anvil.py")
        merge("origin/main")
    elif already_renamed() and not main_renamed:
        tree = tempfile.mkdtemp(prefix="renamed-main-")
        git("worktree", "add", "-q", "--detach", tree, "origin/main")
        try:
            subprocess.run([sys.executable, os.path.abspath(__file__)], cwd=tree, check=True, capture_output=True)
            commit("Main, with tools/rename-anvil.py run on it", tree)
            renamed = subprocess.run(["git", "rev-parse", "HEAD"], cwd=tree, capture_output=True, text=True,
                                     check=True).stdout.strip()
        finally:
            git("worktree", "remove", "--force", tree)
        merge(renamed)
    else:
        merge("origin/main")


def left():
    """Lines still saying rivet, outside what KEEP keeps."""
    found = []
    for path in tracked():
        text = text_of(path)
        if text is None:
            continue
        for i, line in enumerate(text.split("\n"), 1):
            bare = KEEP.sub("", line)
            if re.search("rivet|Rivet|RIVET", bare):
                found.append(f"{path}:{i}: {line.strip()[:160]}")
    return found


def rename():
    if already_renamed():
        sys.exit("rename-anvil.py: compiler/Cargo.toml already names anvil; this tree is renamed")
    # Contents first, under the old names, then the names.
    for path in tracked():
        text = text_of(path)
        if text is None:
            continue
        new = rewrite(text, path)
        if new != text:
            with open(os.path.join(ROOT, path), "w", encoding="utf-8", newline="") as f:
                f.write(new)
    moves = {}
    for path in tracked():
        new = rename_path(path)
        if new != path:
            moves[path] = new
    for old, new in sorted(moves.items()):
        # Moves the file, makes the folders it needs and takes out those left empty.
        os.renames(os.path.join(ROOT, old), os.path.join(ROOT, new))
    git("add", "-A", "--", *sorted(set(moves) | set(moves.values())))
    git("add", "-u")
    print(f"rename-anvil.py: {len(moves)} files moved")


def move_repo():
    n = 0
    for path in tracked():
        text = text_of(path)
        if text is None or OLD_REPO not in text:
            continue
        with open(os.path.join(ROOT, path), "w", encoding="utf-8", newline="") as f:
            f.write(text.replace(OLD_REPO, NEW_REPO))
        n += 1
    print(f"rename-anvil.py: {OLD_REPO} is {NEW_REPO} in {n} files")


def main():
    args = sys.argv[1:]
    if args == ["--repo"]:
        move_repo()
        return
    if args == ["--branch"]:
        branch()
        return
    if args not in ([], ["--left"]):
        sys.exit(__doc__)
    if not args:
        rename()
    rest = left()
    for line in rest:
        print(line)
    print(f"rename-anvil.py: {len(rest)} lines still say rivet")


if __name__ == "__main__":
    main()
