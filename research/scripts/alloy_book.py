#!/usr/bin/env python3
"""Alloy's book, pulled out of the compiler.

Alloy keeps its docs in crates/alloy/src/docs/table.rs as ("key", "body")
tuples. This prints each entry with the line of its key, so a note can
link to that line.

    alloy_book.py extract TABLE_RS > book.txt
    alloy_book.py diff OLD_BOOK NEW_BOOK
    alloy_book.py show BOOK KEY...

Example, at the versions research/alloy.md read:

    git -C alloy show v0.1.9:crates/alloy/src/docs/table.rs > /tmp/t019.rs
    git -C alloy show v0.2.1:crates/alloy/src/docs/table.rs > /tmp/t021.rs
    alloy_book.py extract /tmp/t019.rs > /tmp/b019.txt   # 168 entries
    alloy_book.py extract /tmp/t021.rs > /tmp/b021.txt   # 195 entries
    alloy_book.py diff /tmp/b019.txt /tmp/b021.txt       # 27 added, 8 changed, 160 the same
"""

import re
import sys

HEAD = re.compile(r"^======== \[(.*)\] \(table\.rs L(\d+)\)$")
TUPLE = re.compile(r'\(\s*"((?:[^"\\]|\\.)*)"\s*,\s*"((?:[^"\\]|\\.)*)"\s*,?\s*\)', re.S)
ESCAPES = {"n": "\n", "t": "\t", '"': '"', "\\": "\\", "'": "'"}


def unescape(s):
    def one(m):
        e = m.group(1)
        if e.startswith("u{"):
            return chr(int(e[2:-1], 16))
        return ESCAPES[e]

    return re.sub(r"\\(n|t|\"|\\|'|u\{[0-9a-fA-F]+\})", one, s)


def extract(path):
    src = open(path, encoding="utf-8").read()
    count = 0
    for m in TUPLE.finditer(src):
        line = src.count("\n", 0, m.start(1)) + 1
        print(f"\n======== [{unescape(m.group(1))}] (table.rs L{line})\n{unescape(m.group(2))}")
        count += 1
    print(f"{count} entries", file=sys.stderr)


def load(path):
    entries = {}
    key = None
    for line in open(path, encoding="utf-8"):
        m = HEAD.match(line.rstrip("\n"))
        if m:
            key = m.group(1)
            entries[key] = [int(m.group(2)), ""]
        elif key is not None:
            entries[key][1] += line
    return entries


def diff(old_path, new_path):
    old, new = load(old_path), load(new_path)
    added = [k for k in new if k not in old]
    removed = [k for k in old if k not in new]
    changed = [k for k in new if k in old and old[k][1].strip() != new[k][1].strip()]
    same = [k for k in new if k in old and old[k][1].strip() == new[k][1].strip()]
    print(f"added {len(added)}: " + ", ".join(f"{k} L{new[k][0]}" for k in added))
    print(f"removed {len(removed)}: " + ", ".join(removed))
    print(f"changed {len(changed)}: " + ", ".join(f"{k} L{new[k][0]}" for k in changed))
    print(f"same {len(same)}")


def show(path, keys):
    entries = load(path)
    for k in keys:
        if k in entries:
            line, body = entries[k]
            print(f"======== [{k}] (table.rs L{line})\n{body}")
        else:
            print(f"missing: {k}")


def main(argv):
    if len(argv) >= 2 and argv[0] == "extract":
        extract(argv[1])
    elif len(argv) == 3 and argv[0] == "diff":
        diff(argv[1], argv[2])
    elif len(argv) >= 3 and argv[0] == "show":
        show(argv[1], argv[2:])
    else:
        print(__doc__, file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
