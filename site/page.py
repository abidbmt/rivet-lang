"""The owner's page: whether the published one is behind, and building it.

    python3 site/page.py              # what changed since the page was last published; exit 1 when it is behind
    python3 site/page.py publish      # builds and checks main's newest green commit, and prints the calls that publish it
    python3 site/page.py published    # after them: what is published now
    python3 site/page.py build        # site/build/ alone, from the files as they are here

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
# What the last build was made from, beside the page and no file of it.
MADE = OUT.with_name("made-from.json")
STATE = Path("/mnt/project-files/rivet/page.json")
SLUG = "5fdba332-5adb-448b-98bf-c0498aac7c36"

sys.path.insert(0, str(ROOT / "tools"))
import lists  # noqa: E402


def git(*args):
    return subprocess.run(["git", *args], cwd=ROOT, check=True, capture_output=True, text=True).stdout.strip()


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

    first = ["docs/README.md", "docs/in-15-minutes.md", "docs/start.md", "docs/in-one-read.md", "docs/today.md", "docs/not-yet.md", "docs/changed/README.md"]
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
    """The games the page shows: the small ones that examples/README.md lists, in its order and with what it says
    each shows, then the large ones, which have a page in games/. Every other folder of examples/ is a test."""
    listed = dict(re.findall(r"^\| \[[^\]]+\]\(([\w-]+)/README\.md\) \| (.+) \|$",
                             (ROOT / "examples" / "README.md").read_text("utf-8"), re.M))
    out = []
    for name in [*listed, *sorted(p.stem for p in (HERE / "games").glob("*.md") if p.stem not in listed)]:
        d = ROOT / "examples" / name
        page = HERE / "games" / f"{name}.md"
        files = [[p.relative_to(d).as_posix(), p.read_text("utf-8")] for p in sorted(d.rglob("*.rivet"))
                 if not {"build", "packages"} & set(p.relative_to(d).parts)]
        # One with packages, with Luau of its own in place/, or with models beside its code needs what the
        # playground doesn't have.
        cannot = (d / "rivet.toml").exists() or (d / "place").exists() or any("@file(" in text for _, text in files)
        if name in listed and (cannot or not files):
            sys.exit(f"examples/README.md lists {name}, which the playground can't open whole")
        if cannot:
            continue
        title = (d / "README.md").read_text("utf-8").split("\n", 1)[0].removeprefix("# ")
        # What it is: what the list says it shows, or its page's first words.
        first = listed[name] if name in listed else page.read_text("utf-8").split("\n\n")[1]
        about = re.sub(r" \([^)]*\)|`|\[|\]\([^)]*\)", "", " ".join(first.split()))
        out.append({
            "game": name,
            "about": about if len(about) <= 110 else about[:110].rsplit(" ", 1)[0].rstrip(",:;") + "…",
            "title": re.sub(r"^(Game \d+|Large game): |: (?!.*\().*$", "", title),
            "lines": sum(t.count("\n") for _, t in files),
            "page": page.exists(),
            "files": files,
        })
    return out


def sources():
    """What the page is made from: a hash for each page of the docs, and for each other part."""
    return {
        "docs": {p: hashlib.sha256(text_of(p).encode()).hexdigest()[:16] if p.removesuffix("/README.md") in lists.LISTS
                 else digest(p) for p in doc_paths()},
        "the playground's compiler": digest("compiler/src", "compiler/roblox", "compiler/Cargo.toml",
                                            "compiler/Cargo.lock", "framework", "site/playground"),
        "the games": digest(*(f"examples/{g['game']}" for g in games()), "examples/README.md", "site/games"),
        "the page itself": digest("site/page"),
    }


def build(state):
    shutil.rmtree(OUT, ignore_errors=True)
    for d in ("docs", "games"):
        (OUT / d).mkdir(parents=True)

    # Each file but index.html has its contents' hash in its name, so none ever changes once it is published, and
    # index.html says which it reads. A name that changed is a new file.
    named = {}

    def keep(name, data):
        at = Path(name)
        named[name] = at.with_name(f"{at.stem}.{hashlib.sha256(data).hexdigest()[:10]}{at.suffix}").as_posix()
        (OUT / named[name]).write_bytes(data)

    def write(name, value):
        keep(name, json.dumps(value, ensure_ascii=False, separators=(",", ":")).encode())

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
    if wasm.wait() or pages.wait():
        sys.exit("the playground's compiler or the games' pages didn't build")
    keep("rivet.wasm", (HERE / "playground/target/wasm32-unknown-unknown/release/rivet_playground.wasm").read_bytes())
    keep("pages.json", (OUT / "pages.json").read_bytes())
    (OUT / "pages.json").unlink()
    index["files"] = named
    page = (HERE / "page" / "index.html").read_text("utf-8")
    held = json.dumps(index, ensure_ascii=False, separators=(",", ":")).replace("<", "\\u003c")
    assert page.count("{/*index*/}") == 1
    (OUT / "index.html").write_text(page.replace("{/*index*/}", held), "utf-8")
    commit = git("rev-parse", "--short=10", "HEAD")
    files = {p.relative_to(OUT).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest()
             for p in sorted(OUT.rglob("*")) if p.is_file()}
    was = json.loads(state.read_text("utf-8")) if state.exists() else {"files": {}}
    # A page that somebody has open reads the files of its own version, so those stay until the publish after this one.
    # What goes has to be read first, and one read takes 32 files, index.html among them: the rest goes another time.
    there = {**was.get("before", {}), **was["files"]}
    gone = [f for f in was.get("before", {}) if f not in files][:31]
    before = {f: h for f, h in there.items() if f not in files and f not in gone}
    call = {
        "slug": SLUG, "artifact_title": "Rivet", "shared_live": "public", "mode": "patch",
        "files": [{"as": f, "path": str(OUT / f)} for f, h in files.items() if there.get(f) != h],
        "remove": gone,
    }
    made = {"commit": commit, **sources(), "files": files, "before": before, "call": call}
    MADE.write_text(json.dumps(made, ensure_ascii=False), "utf-8")
    print(f"{OUT}: {len(files)} files, {sum((OUT / f).stat().st_size for f in files) / 1e6:.1f} MB, from {commit}")


def newest_green():
    """The newest of main's last commits whose checks have passed. It waits for none: main gets a merge every few
    minutes, and a page a little behind is better than one that is never published."""
    import land

    commits = git("log", "-30", "--format=%H", "origin/main").split("\n")
    for sha in commits:
        runs = land.get(f"repos/{land.REPO}/commits/{sha}/check-runs?per_page=100")["check_runs"]
        runs = [r for r in runs if r["name"].startswith("tests")]
        ended = [r["conclusion"] for r in runs if r["status"] == "completed"]
        if "success" in ended and len(ended) == len(runs) and all(c in land.PASSED for c in ended):
            later = git("log", "--format=%h %s", f"{sha}..origin/main", "--", "docs", "language.md", "site")
            if later:
                print(f"These change the docs too, and main's checks haven't passed on them yet. Once they have, "
                      f"run this again:\n{later}")
            return sha
    sys.exit(f"none of main's last {len(commits)} commits has passed its checks")


def publish(state):
    if git("status", "--porcelain"):
        sys.exit("commit what you changed first: this checks out main to build it")
    git("fetch", "-q", "origin", "main")
    back = git("branch", "--show-current") or git("rev-parse", "HEAD")
    git("checkout", "-q", "--detach", newest_green())
    try:
        here = [sys.executable, str(HERE / "page.py"), "--state", str(state)]
        if subprocess.run(here).returncode == 0:
            return
        subprocess.run([*here, "build"], check=True)
        subprocess.run(["node", str(HERE / "check.js")], check=True)
    except subprocess.CalledProcessError:
        sys.exit("not published: mend what it says above, land that, and run this again")
    finally:
        git("checkout", "-q", back)
    was, made = json.loads(state.read_text("utf-8")), json.loads(MADE.read_text("utf-8"))
    call = made["call"]
    read = {"slug": SLUG, "paths": ["index.html", *(f for f in call["remove"] if not f.endswith(".wasm"))]}
    print(f"""
1. read_file, since a file is replaced or removed only by who has read it. Nobody needs to look at them:

{json.dumps(read)}

   Its answer has the live version, for `base_version`, and index.html's sha256, which has to be
   {was["files"]["index.html"]}
   Another one means that somebody else published in the meantime: run this again.
2. publish_files, with `base_version` and:

{json.dumps(call)}

3. python3 site/page.py published""")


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
        case ["publish"]:
            publish(state)
        case ["published"]:
            made = json.loads(MADE.read_text("utf-8"))
            del made["call"]
            state.write_text(json.dumps(made, ensure_ascii=False), "utf-8")
            print(f"{state}: the published page is the one made from {made['commit']}")
        case _:
            sys.exit(__doc__)


main(sys.argv[1:])
