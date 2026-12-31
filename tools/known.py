#!/usr/bin/env python3
"""What our pages already say about something: ask it before you answer or begin.

    python3 tools/known.py fighting game
    python3 tools/known.py complaint taken down account
    python3 tools/known.py --all saves lost      # 30 passages in place of 12
    python3 tools/known.py --check               # whether it still finds what was once missed

It reads every page of this repository, each `credits.toml` (whose work is in a
game), what the code of the shared parts and of the farm says of itself in its
comments, and the agreements in the project's folder, and prints the passages that
fit best, with their file and line. What the owner agreed to comes first. Give it several words for one thing, the
owner's and Roblox's own: "race gone" finds little, "complaint taken down" the
answer. It finds words, not meanings, so nothing found proves nothing.
"""

import functools
import math
import os
import re
import subprocess
import sys

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
AGREED = os.environ.get("ANVIL_PAGES", "/mnt/project-files/anvil")
OWNERS = ("owner.md", "plan.md", "failures.md")
# Pages that hold other people's words, or what was true on one day.
LEFT_OUT = ("/original/", "/packages/", "docs/changed/", "bench/targets/")
WIDTH = 420
BUILT = 4
# Each question once found nothing in somebody's head, and the answer stood in a page.
ASKED = (
    ("fighting game", "games.md"),
    ("complaint taken down account", "platform/roblox.md"),
    ("counter notice name address", "platform/roblox.md"),
    ("asset draft upload", "platform/finds.md"),
    ("glow window studio", "examples/CLAUDE.md"),
    ("game public strangers", "docs/guides/shipping.md"),
    ("draft plays only studio friend hears nothing", "platform/finds.md"),
    ("mixamo", "examples/crypt/credits.toml"),
    ("right to be forgotten delete user", "platform/roblox.md"),
    ("cant join any game early access", "platform/roblox.md"),
    ("type what should happen", "examples/farm/wishes.rivet"),
    ("last eight seconds play again", "examples/farm/repeats.rivet"),
)


def stem(word):
    """`complains`, `complained` and `complaint` are one word here."""
    word = word.lower()
    for end in ("ations", "ation", "ings", "ing", "ies", "ied", "ts", "ed", "es", "s", "t", "y", "e"):
        if word.endswith(end) and len(word) - len(end) >= 4:
            return word[: -len(end)]
    return word


SMALL = {
    stem(word)
    for word in "the and for with from that this what when how who was were are has have not down out into you your our".split()
}


NUMBERS = dict(zip("two three four five six seven eight nine ten eleven twelve".split(), map(str, range(2, 13))))


def words(text):
    text = re.sub(r"[A-Za-z]+", lambda m: NUMBERS.get(m[0].lower(), m[0]), text)
    found = re.findall(r"[A-Za-z][A-Za-z0-9]*(?:-[A-Za-z0-9]+)+|[A-Za-z][A-Za-z0-9]+|\d+", text)
    whole = [w.lower() for w in found if "-" in w]  # r-engine, and its parts
    return whole + [stem(part) for w in found for part in w.split("-") if len(part) > 1 or part.isdigit()]


def comments(text):
    """What a file of code says of itself: each block of comment lines at its left margin."""
    held, start = [], 0
    for number, line in enumerate(text.split("\n") + [""], 1):
        if line.startswith("--") and line.strip("- "):
            if not held:
                start = number
            held.append(line[2:].strip())
        elif held:
            yield start, "", " ".join(held)
            held = []


def passages(text):
    """Each row, list item or paragraph, with its line and the heading above."""
    head, start, held, fenced = "", 0, [], False
    for number, line in enumerate(text.split("\n") + [""], 1):
        if line.startswith("```"):
            fenced = not fenced
        begins = re.match(r"\s*([-*] |\d+\. |\||#+ )", line) and not fenced
        if held and (not line.strip() or begins):
            yield start, head, " ".join(held)
            held = []
        if re.match(r"#+ ", line) and not fenced:
            head = line.lstrip("# ").strip()
        elif line.strip():
            if not held:
                start = number
            held.append(line.strip())


def pages():
    listed = subprocess.run(
        ["git", "ls-files", "*.md", "*credits.toml", "framework/*.rivet", "examples/farm/*.rivet"], cwd=HERE, capture_output=True, text=True
    ).stdout.split("\n")
    if len(listed) < 2:  # a copy without git
        listed = [
            os.path.relpath(os.path.join(at, name), HERE)
            for at, _, names in os.walk(HERE)
            for name in names
            if name.endswith((".md", "credits.toml", ".rivet"))
        ]
    for name in OWNERS:
        yield "agreed", os.path.join(AGREED, name)
    for name in listed:
        if name and not any(part in "/" + name for part in LEFT_OUT):
            kind = "decided" if name.startswith("decisions/") or name == "games.md" else "known"
            kind = "built" if name.endswith(".rivet") else kind
            yield kind, os.path.join(HERE, name)


def shown(text, asked):
    """The part of a long passage that says it."""
    if len(text) <= WIDTH:
        return text
    hits = [m.start() for m in re.finditer(r"[A-Za-z0-9]+", text) if stem(m[0]) in asked]
    best = max(hits, key=lambda at: len({stem(w) for w in re.findall(r"\w+", text[at : at + WIDTH])} & asked))
    start = max(0, best - 60)
    return ("… " if start else "") + text[start : start + WIDTH].strip() + " …"


@functools.cache
def all_passages():
    """Each passage with its words, and which pages couldn't be read."""
    found, missing = [], []
    for kind, path in pages():
        try:
            text = open(path, encoding="utf-8").read()
        except OSError:
            missing.append(path)
            continue
        for line, head, passage in (comments if path.endswith(".rivet") else passages)(text):
            above = set(words(head + " " + os.path.basename(path)))
            found.append((kind, path, line, head, passage, words(passage), above))
    return found, missing


def find(asked, most):
    every, missing = all_passages()
    count, found = len(every), []
    seen_in = dict.fromkeys(asked, 0)
    for each in every:
        here, above = set(each[5]), each[6]
        if asked & here:
            for word in asked & (here | above):
                seen_in[word] += 1
            found.append(each)
    rare = {w: math.log(1 + count / (1 + n)) for w, n in seen_in.items()}
    scored = []
    for kind, path, line, head, passage, here, above in found:
        score = 0
        for word in asked:
            often = here.count(word)
            if often or word in above:
                score += rare[word] * (1 + 0.2 * min(often, 3) + 0.3 * (word in above))
        score *= {"agreed": 1.25, "decided": 1.15, "known": 1, "built": 1}[kind]
        score /= 1 + len(here) / 400
        scored.append((score, kind, path, line, head, passage))
    scored.sort(key=lambda each: -each[0])
    # What the code says has places of its own, so that it pushes no page out.
    kept, of_page, room = [], {}, {True: BUILT, False: most}
    for each in scored:
        built = each[1] == "built"
        if of_page.get(each[2], 0) < 3 and room[built] > 0:
            of_page[each[2]] = of_page.get(each[2], 0) + 1
            room[built] -= 1
            kept.append(each)
    return kept, [w for w, n in seen_in.items() if not n], missing


def finds(question, page):
    kept, _, _ = find(set(words(question)) - SMALL, 12)
    return any(each[2] == os.path.join(HERE, page) for each in kept)


def main():
    args = sys.argv[1:]
    if args == ["--check"]:
        lost = [f"{q}: {page}" for q, page in ASKED if not finds(q, page)]
        sys.exit("No longer found:\n" + "\n".join(lost) if lost else 0)
    most = 30 if "--all" in args else 12
    said = " ".join(a for a in args if a != "--all")
    asked = set(words(said)) - SMALL
    if not asked:
        sys.exit(__doc__)
    kept, nowhere, missing = find(asked, most)
    for path in missing:
        print(f"Not read: {path}")
    for kind, title in (
        ("agreed", "Agreed with the owner"),
        ("decided", "Decided, and the games"),
        ("known", "Known"),
        ("built", "Built already: what the code says of itself"),
    ):
        ours = [each for each in kept if each[1] == kind]
        if ours:
            print(f"\n## {title}\n")
        for _, _, path, line, head, passage in ours:
            path = os.path.relpath(path, HERE) if path.startswith(HERE + os.sep) else path
            print(f"{path}:{line}  ({head})\n    {shown(passage, asked)}\n")
    if nowhere:
        print("In no page: " + ", ".join(sorted(nowhere)) + ". Try another word for it.")
    if not kept:
        print("Nothing found. That proves nothing: ask with other words.")


if __name__ == "__main__":
    main()
