#!/usr/bin/env python3
"""One sentence on each line, in the pages that are searched more than they are read.

    python3 tools/lines.py                        # language.md and docs/style.md
    python3 tools/lines.py docs/guides/ways.md    # another page

A search (`grep -n 'per_second' language.md`) gives back whole lines, so a sentence on a line of
its own is all that comes back. A page shows the same as before: a reader of Markdown joins the
lines of a paragraph. Code, tables and headings are left as they are. `cargo test --test format`
fails on a line of prose over 400 characters.
"""
import re
import sys
from pathlib import Path

LONG = 400
ROOT = Path(__file__).resolve().parent.parent
# What a line may not begin with, since Markdown would read a new block there.
BLOCK = re.compile(r"[-*+>|#]|\d+[.)] |```")


def breaks(text, at_marks):
    """Where `text` can go on in a new line: after a sentence, or after each of `at_marks`,
    never inside code, a link, brackets or quotes."""
    found, depth, quoted, i = [], 0, False, 0
    while i < len(text):
        c = text[i]
        if c == "`":
            run = len(text[i:]) - len(text[i:].lstrip("`"))
            end = text.find("`" * run, i + run)
            i = end + run if end >= 0 else i + run
            continue
        if c in "([":
            depth += 1
        elif c in ")]":
            depth = max(0, depth - 1)
        elif c == '"':
            quoted = not quoted
        elif depth == 0 and (c in ".!?" or c in at_marks):
            m = re.match(r"(.)([\"”]?(?:\*\*)?) (?=(\S))", text[i:])
            if m and (not quoted or m[2].startswith('"')):
                starts = m[3].isupper() or m[3] in "`[\"“*@" or m[3].isdigit()
                short = re.search(r"\b(e\.g|i\.e|etc|vs)$", text[:i])
                if (c in at_marks or starts and not short) and not BLOCK.match(text[i + m.end() :]):
                    if m[2].startswith('"'):
                        quoted = False
                    i += m.end()
                    found.append(i)
                    continue
        i += 1
    return found


def cut(text, at_marks=""):
    places = [0, *breaks(text, at_marks), len(text)]
    return [text[a:b].rstrip(" ") for a, b in zip(places, places[1:])]


def one_each(page):
    out, code = [], False
    for line in page.split("\n"):
        if line.lstrip().startswith("```"):
            code = not code
        elif not code and line.strip() and not line.startswith(("|", "#", "<", "    ")):
            indent, mark, text = re.match(r"(\s*)([-*] |\d+\. |> )?(.*)", line).groups(default="")
            on = indent + (mark if mark == "> " else " " * len(mark))
            pieces = []
            for sentence in cut(text):
                pieces += [sentence] if len(sentence) <= LONG else cut(sentence, ";:")
            out.append(indent + mark + pieces[0])
            out += [on + p for p in pieces[1:]]
            continue
        out.append(line)
    return "\n".join(out)


def main():
    pages = [Path(p) for p in sys.argv[1:]] or [ROOT / "language.md", ROOT / "docs/style.md"]
    for page in pages:
        was = page.read_text(encoding="utf-8")
        now = one_each(was)
        # Only spaces have become line breaks.
        assert was.split() == now.split(), page
        page.write_text(now, encoding="utf-8")


if __name__ == "__main__":
    main()
