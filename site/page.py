"""The owner's page: whether the published one is behind, and building it.

    python3 site/page.py              # what changed since the page was last published; exit 1 when it is behind
    python3 site/page.py build        # site/build/, every file of the page, and which of them to publish
    python3 site/page.py published    # after publishing site/build: what it was made from is what is published

What the published page was made from is kept in /mnt/project-files/rivet/page.json, or --state FILE.
site/README.md says how to publish.
"""
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
OUT = HERE / "build"
STATE = Path("/mnt/project-files/rivet/page.json")

sys.path.insert(0, str(ROOT / "tools"))
import lists  # noqa: E402


def digest(*paths):
    """One hash over every file at or under `paths` that git has or would take."""
    names = subprocess.run(
        ["git", "ls-files", "--cached", "--others", "--exclude-standard", "--", *paths],
        cwd=ROOT, check=True, capture_output=True, text=True).stdout.split("\n")
    h = hashlib.sha256()
    for name in sorted(set(filter(None, names))):
        if (ROOT / name).is_file():
            h.update(name.encode() + b"\0" + (ROOT / name).read_bytes() + b"\0")
    return h.hexdigest()[:16]


# The pages of the reference that aren't in docs/, and their names in the address.
OUTSIDE = {"framework/act.md": "docs-reference-act", "framework/witness.md": "docs-reference-witness"}


def text_of(path):
    """A page as it is read: the list a README keeps no copy of filled in, a guide's own line in it left out."""
    folder = path.removesuffix("/README.md")
    text = lists.filled(folder) if folder in lists.LISTS else (ROOT / path).read_text("utf-8")
    return lists.GUIDE.sub("\n", text, count=1)


def doc_paths():
    """The pages of the docs in the sidebar's order: those docs/README.md starts with, then each
    part's in the order its README links them, then the rest."""
    found = sorted(p.relative_to(ROOT).as_posix() for p in (ROOT / "docs").rglob("*.md")
                   if p.name != "CLAUDE.md" and (p.parent.name != "changed" or p.name == "README.md"))
    outside = ["language.md", *OUTSIDE]

    def linked(readme):
        out = []
        for link in re.findall(r"\]\(([^)#]+\.md)", text_of(readme)):
            p = os.path.normpath(os.path.join(os.path.dirname(readme), link))
            if p in found + outside and p not in out:
                out.append(p)
        return out

    first = ["docs/README.md", "docs/in-15-minutes.md", "docs/start.md", "docs/today.md", "docs/changed/README.md"]
    order = [p for p in first if p in found]
    for part in ("tour", "guides", "reference"):
        readme = f"docs/{part}/README.md"
        order.append(readme)
        order += [p for p in linked(readme) if p not in order and (p.startswith(f"docs/{part}/") or p in outside)]
        order += [f for f in found if f.startswith(f"docs/{part}/") and f not in order]
    order += [f for f in ("docs/from-luau.md", "docs/errors.md") if f not in order]
    return order + [f for f in found if f not in order]


def doc_id(path):
    """A page's name in the address, as page/index.html makes it."""
    if path in OUTSIDE:
        return OUTSIDE[path]
    return "docs-forms" if path == "language.md" else re.sub(r"(/README)?\.md$", "", path).replace("/", "-")


def games():
    """Every game the playground can open whole, numbered ones first: one with packages, with
    Luau of its own in place/, or with models beside its code, needs what the playground doesn't have."""
    out = []
    for main in sorted((ROOT / "examples").glob("*/main.rivet")):
        d = main.parent
        readme = d / "README.md"
        if (d / "rivet.toml").exists() or (d / "place").exists() or not readme.exists():
            continue
        title = readme.read_text("utf-8").split("\n", 1)[0].removeprefix("# ")
        number = re.match(r"Game (\d+): ", title)
        files = [[p.relative_to(d).as_posix(), p.read_text("utf-8")] for p in sorted(d.rglob("*.rivet"))
                 if not {"build", "packages"} & set(p.relative_to(d).parts)]
        if any("@file(" in text for _, text in files):
            continue
        # What it is: its page's first words, or its README's.
        page = HERE / "games" / f"{d.name}.md"
        first = (page if page.exists() else readme).read_text("utf-8").split("\n\n")[1]
        about = re.sub(r" \([^)]*\)|`|\[|\]\([^)]*\)", "", " ".join(first.split()))
        out.append({
            "game": d.name,
            "about": about if len(about) <= 110 else about[:110].rsplit(" ", 1)[0].rstrip(",:;") + "…",
            "title": re.sub(r"^(Game \d+|Large game): |: (?!.*\().*$", "", title),
            "number": int(number[1]) if number else None,
            "lines": sum(t.count("\n") for _, t in files),
            "page": page.exists(),
            "files": files,
        })
    return sorted(out, key=lambda g: (g["number"] is None, g["number"] or 0, g["game"]))


def sources():
    """What the page is made from: a hash for each page of the docs, and for each other part."""
    return {
        "docs": {p: hashlib.sha256(text_of(p).encode()).hexdigest()[:16] if p.removesuffix("/README.md") in lists.LISTS
                 else digest(p) for p in doc_paths()},
        "the playground's compiler": digest("compiler/src", "compiler/roblox", "compiler/Cargo.toml",
                                            "compiler/Cargo.lock", "framework", "site/playground"),
        "the games": digest(*(f"examples/{g['game']}" for g in games()), "site/games"),
        "the page itself": digest("site/page"),
    }


def build(state):
    shutil.rmtree(OUT, ignore_errors=True)
    for d in ("docs", "games"):
        (OUT / d).mkdir(parents=True)

    def write(name, value):
        (OUT / name).write_text(json.dumps(value, ensure_ascii=False, separators=(",", ":")), "utf-8")

    # The compiler and the games' pages, side by side: each builds in a folder of its own.
    wasm = subprocess.Popen(["cargo", "build", "-q", "--release", "--target", "wasm32-unknown-unknown"],
                            cwd=HERE / "playground")
    pages = subprocess.Popen(["cargo", "test", "-q", "--test", "site"], cwd=ROOT / "compiler",
                             env={**os.environ, "RIVET_PAGES": str(OUT / "pages.json")}, stdout=subprocess.DEVNULL)
    docs = []
    for path in doc_paths():
        text = text_of(path)
        title = next((l[2:].strip() for l in text.splitlines() if l.startswith("# ")), path)
        docs.append({"path": path, "title": title, "text": text})
        write(f"docs/{doc_id(path)}.json", text)
    write("docs.json", docs)
    index = {"docs": [{"path": d["path"], "title": d["title"]} for d in docs], "games": []}
    for g in games():
        write(f"games/{g['game']}.json", g.pop("files"))
        index["games"].append(g)
    page = (HERE / "page" / "index.html").read_text("utf-8")
    held = json.dumps(index, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    assert page.count("{/*index*/}") == 1
    (OUT / "index.html").write_text(page.replace("{/*index*/}", held), "utf-8")
    if wasm.wait() or pages.wait():
        sys.exit("the playground's compiler or the games' pages didn't build")
    shutil.copy(HERE / "playground/target/wasm32-unknown-unknown/release/rivet_playground.wasm", OUT / "rivet.wasm")
    commit = subprocess.run(["git", "rev-parse", "--short=10", "HEAD"], cwd=ROOT, check=True,
                            capture_output=True, text=True).stdout.strip()
    files = {p.relative_to(OUT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
             for p in sorted(OUT.rglob("*")) if p.is_file()}
    write("made-from.json", {"commit": commit, **sources(), "files": files})
    print(f"{OUT}: {len(files)} files, {sum((OUT / f).stat().st_size for f in files) / 1e6:.1f} MB, from {commit}")
    was = json.loads(state.read_text("utf-8")).get("files", {}) if state.exists() else {}
    print("to publish: " + json.dumps([f for f, h in files.items() if was.get(f) != h]))
    print("to remove: " + json.dumps([f for f in was if f not in files]))


def behind(state):
    if not state.exists():
        sys.exit(f"behind: {state} doesn't say what was published")
    was, now = json.loads(state.read_text("utf-8")), sources()
    said = [f"  {p}: " + ("new" if p not in was["docs"] else "changed")
            for p, h in now["docs"].items() if was["docs"].get(p) != h]
    said += [f"  {p}: gone" for p in was["docs"] if p not in now["docs"]]
    said += [f"  {part}: changed" for part in now if part != "docs" and was.get(part) != now[part]]
    if not said:
        print(f"the published page, made from {was['commit']}, has everything here")
        return
    print(f"the published page, made from {was['commit']}, is behind:")
    print("\n".join(said))
    sys.exit(1)


def main(args):
    state = STATE
    if "--state" in args:
        k = args.index("--state")
        state = Path(args[k + 1])
        del args[k:k + 2]
    match args:
        case []:
            behind(state)
        case ["build"]:
            build(state)
        case ["published"]:
            shutil.copyfile(OUT / "made-from.json", state)
            print(f"{state}: the published page is site/build")
        case _:
            sys.exit(__doc__)


main(sys.argv[1:])
