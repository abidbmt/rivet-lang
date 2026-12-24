#!/usr/bin/env python3
"""A folder's README with its list filled in, from what each file says of itself.

    python3 tools/lists.py docs/changed    # what changed in Rivet's look, newest first
    python3 tools/lists.py docs/guides     # the guides, in the order to read them
    python3 tools/lists.py framework       # what each file of the framework gives
    python3 tools/lists.py tests           # what each folder of tests holds

No list is written by hand in one place, so two pull requests that each add a file never meet. The line
that ends with `<!-- list -->` in the README says where the list is, and gives its place to it here. site/page.py shows docs/changed and docs/guides filled in.
"""
import re
import sys
from datetime import date
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
HERE = re.compile(r"^.*<!-- list -->$", re.M)
# The top of a guide, under its title: its place in the list, the job, and what Luau has for it.
GUIDE = re.compile(r"\n*<!-- guide (\d+)\njob: (.+)\nluau: (.+)\n-->\n")


def title(text):
    return text.split("\n", 1)[0].removeprefix("# ")


def changed(folder):
    """Every entry under its day, newest first."""
    out, day = [], None
    for p in sorted(folder.glob("2*.md"), reverse=True):
        on = date.fromisoformat(p.name[:10])
        if on != day:
            out.append(f"\n## {on.day} {on:%B %Y}\n")
            day = on
        out.append("##" + p.read_text("utf-8").rstrip() + "\n")
    return "\n".join(out).strip()


def guides(folder):
    rows = []
    for p in folder.glob("*.md"):
        text = p.read_text("utf-8")
        if m := GUIDE.search(text):
            rows.append((int(m[1]), p.name, f"| [{title(text)}]({p.name}) | {m[2]} | {m[3]} |"))
    return "\n".join(["| Guide | The job | Luau's way, which it replaces |", "|---|---|---|",
                      *(row for _, _, row in sorted(rows))])


def short(said, most=300):
    """On one line, whole sentences up to about `most` characters."""
    said = " ".join(said.split())
    ends = [m.start() + 1 for m in re.finditer(r"[.:](?= [A-Z])", said)] + [len(said)]
    return said[:max([e for e in ends if e <= most] or ends[:1])]


def framework(folder):
    """Each file's first comment."""
    out = []
    for p in sorted(folder.glob("*.rivet")):
        said = re.match(r"(?:-- .*\n)+", p.read_text("utf-8"))[0]
        out.append(f"- [{p.name}]({p.name}): " + short(re.sub("^-- ", "", said, flags=re.M)))
    return "\n".join(out)


def tests(folder):
    """Each folder's README, its first lines."""
    out = []
    for p in sorted(folder.glob("*/README.md")):
        out.append(f"- `{p.parent.name}/`: " + short(p.read_text("utf-8").split("\n\n")[1]))
    return "\n".join(out)


LISTS = {"docs/changed": ("README.md", changed), "docs/guides": ("README.md", guides),
         "framework": ("README.md", framework), "tests": ("CLAUDE.md", tests)}


def filled(folder):
    readme, made = LISTS[folder]
    text = (ROOT / folder / readme).read_text("utf-8")
    assert len(HERE.findall(text)) == 1, f"{folder}/{readme} has one line that ends with <!-- list -->"
    return HERE.sub(lambda _: made(ROOT / folder), text)


if __name__ == "__main__":
    folder = sys.argv[1].strip("/") if len(sys.argv) == 2 else ""
    if folder not in LISTS:
        sys.exit(__doc__)
    print(filled(folder), end="")
