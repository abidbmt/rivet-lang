#!/usr/bin/env python3
"""Whether what docs/guides/traps.md says of Roblox still holds, asked of a real server.

    python3 tools/traps.py                  every check of the page, and the entries that only eyes can check
    python3 tools/traps.py --write          and the date and Roblox's version beside each entry that holds
    python3 tools/traps.py --due --write    the same, if the last time was a week ago: for the daily watch

An entry is a `## ` part of the page. Its check is a `luau` block that starts `-- Still true?` and gives `true`
while the entry holds. It ends with `Seen: `, the date and the version. All checks run in one task (tools/roblox-run.py).
It fails, and names the entry, when one no longer holds: that entry is taken out, or written anew.
"""

import argparse
import datetime
import os
import re
import subprocess
import sys
import tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PAGE = os.path.join(ROOT, "docs/guides/traps.md")
CHECK = re.compile(r"^```luau\n-- Still true\?\n(.*?)^```$", re.M | re.S)
SEEN = re.compile(r"^Seen: (.+)$", re.M)
# Links to other pages, no entry of its own.
LINKS = "Told on other pages"


def entries(page):
    """Each entry: its title, its check or None, and what its `Seen: ` says."""
    out = []
    for part in re.split(r"^## ", page, flags=re.M)[1:]:
        title = part.split("\n", 1)[0]
        if title == LINKS:
            continue
        check, seen = CHECK.search(part), SEEN.search(part)
        if seen is None:
            sys.exit(f"{title}: it doesn't end with `Seen: ` and when it was last true")
        out.append((title, check and check[1], seen[1]))
    return out


def ask(checks):
    """What a real server says of each check, and its version."""
    task = ["print('VERSION ' .. version())"]
    for i, check in enumerate(checks):
        task.append(f"do local fine, said = pcall(function()\n{check}end) print('TRAP {i} ' .. tostring(fine and said == true) .. ' ' .. tostring(said)) end")
    with tempfile.TemporaryDirectory() as folder:
        path = os.path.join(folder, "traps.luau")
        with open(path, "w", encoding="utf-8") as f:
            f.write("\n".join([*task, "return 1"]))
        run = subprocess.run([sys.executable, os.path.join(ROOT, "tools/roblox-run.py"), path], capture_output=True, text=True)
    version = re.search(r"^VERSION (\S+)", run.stdout, re.M)
    said = {int(i): (fine == "true", what) for i, fine, what in re.findall(r"^TRAP (\d+) (true|false) (.*)$", run.stdout, re.M)}
    if version is None or len(said) != len(checks):
        sys.exit(f"the checks didn't all run:\n{run.stdout}{run.stderr}")
    return version[1], said


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--write", action="store_true")
    parser.add_argument("--due", action="store_true")
    asked = parser.parse_args()
    with open(PAGE, encoding="utf-8") as f:
        page = f.read()
    all_of_it = entries(page)
    checked = [e for e in all_of_it if e[1]]
    today = datetime.date.today()
    last = min(datetime.date.fromisoformat(seen[:10]) for _, _, seen in checked)
    if asked.due and (today - last).days < 7:
        print(f"asked last on {last}, so not before {last + datetime.timedelta(7)}")
        return
    version, said = ask([check for _, check, _ in checked])
    wrong = 0
    for i, (title, _, _) in enumerate(checked):
        fine, what = said[i]
        print(f"{'holds   ' if fine else 'NO LONGER'} {title}{'' if fine else f': the check gave {what}'}")
        wrong += not fine
        if fine and asked.write:
            at = page.index(f"## {title}\n")
            page = page[:at] + SEEN.sub(f"Seen: {today}, Roblox {version}", page[at:], count=1)
    for title, check, seen in all_of_it:
        if not check:
            day = re.search(r"\d{4}-\d\d-\d\d", seen)
            old = day is None or (today - datetime.date.fromisoformat(day[0])).days > 90
            print(f"{'LOOK AGAIN' if old else 'by eye  '} {title}: {seen}")
    if asked.write:
        with open(PAGE, "w", encoding="utf-8") as f:
            f.write(page)
    if wrong:
        sys.exit(f"{wrong} no longer true on Roblox {version}: take the entry out of docs/guides/traps.md, or write it anew")
    print(f"{len(checked)} asked of Roblox {version}, all still true")


if __name__ == "__main__":
    main()
