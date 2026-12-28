#!/usr/bin/env python3
"""Which finds from Roblox woke: platform/finds.md, the list of what we try, wait for or turned down.

    python3 tools/finds.py          # asks the calendar, our own files, Roblox's list of pending updates and the DevForum
    python3 tools/finds.py --here   # the calendar and our own files alone, in a second

A row that WAITS or says NO names what would wake it, in words this script can ask. It prints each row that woke and why.
The day's watch runs it (platform/watch.md) and reads those rows again. `stale.py` asks `wrong()` that every row can be
read, so a row nobody could ever wake doesn't land.

It exits 1 when a row can't be read or a page can't be had: silence would look like a quiet day.
"""
import argparse
import concurrent.futures
import datetime
import json
import os
import re
import subprocess
import sys
import urllib.request

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
LIST = os.path.join(ROOT, "platform", "finds.md")
PENDING = "https://create.roblox.com/docs/en-us/updates/pending.md"
ENDS = ("TRY", "WAITS", "NO", "DONE")
FOR = {"account", "saves", "rules", "looks", "bodies", "sound", "feel", "speed", "tests", "making", "friends"}
ASKS = re.compile(
    r"on (?P<on>\d{4}-\d\d-\d\d)$"
    r'|live (?P<live>"[^"]+"(?: "[^"]+")*)$'
    r"|post (?P<post>\d+) after (?P<after>\d{4}-\d\d-\d\d)$"
    r"|api (?P<api>\w+\.\w+)$"
    r"|found (?P<found>.+) in (?P<paths>[\w./* -]+)$"
)


def rows(path=LIST):
    """Each find: its line, its name, what it is for, how it ends and what wakes it."""
    head = None
    with open(path, encoding="utf-8") as page:
        for n, line in enumerate(page, 1):
            # A `\|` is a stroke inside a cell.
            cells = [c.strip().replace("\\|", "|") for c in re.split(r"(?<!\\)\|", line.strip())[1:-1]]
            if not cells:
                head = None
            elif head is None:
                head = cells
            elif head[-1] == "Wakes" and not set(cells[0]) <= set("- "):
                name = re.search(r"\*\*(.+?)\*\*", cells[0])
                yield n, name.group(1) if name else cells[0][:60], cells[1:]


def wrong(path=LIST):
    """What can't be read in the list, a line each."""
    seen = 0
    for n, name, cells in rows(path):
        seen += 1
        said = []
        if len(cells) != 3:
            said.append(f"{len(cells) + 1} cells, and a find has 4")
        else:
            if not set(re.split(r", *", cells[0])) <= FOR:
                said.append(f"for `{cells[0]}`, and it is for {', '.join(sorted(FOR))}")
            end = re.match(r"(\w+)", cells[1])
            if not end or end.group(1) not in ENDS:
                said.append("it ends in none of TRY, WAITS, NO and DONE")
            elif end.group(1) in ("WAITS", "NO") and not cells[2]:
                said.append(f"{end.group(1)}, and nothing wakes it")
            elif end.group(1) == "TRY" and not re.match(r"TRY with ", cells[1]):
                said.append("TRY without the work that tries it: `TRY with ...`")
            said += [f"`{a}` is nothing this script can ask" for a in asks(cells[2]) if not ASKS.match(a)]
        yield from (f"platform/finds.md:{n}: {name}: {s}" for s in said)
    if not seen:
        yield "platform/finds.md: no find in it"


def asks(cell):
    return re.findall(r"`([^`]+)`", cell)


def get(url):
    said = None
    for _ in range(3):
        try:
            with urllib.request.urlopen(urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"}), timeout=30) as r:
                return r.read().decode("utf-8", "replace")
        except OSError as err:
            said = err
    raise OSError(f"{url}: {said}")


def woke(ask, today, page):
    """Why it woke, or None. `page` gives a page's text."""
    m = ASKS.match(ask)
    if m["on"]:
        return f"{m['on']} has come" if m["on"] <= today else None
    if m["live"]:
        words = re.findall(r'"([^"]+)"', m["live"])
        # A name in Roblox's page is a link: `[Lighting.Name](/docs/...)`.
        plain = [re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", line) for line in page(PENDING).splitlines()]
        about = [line for line in plain if all(w.lower() in line.lower() for w in words)]
        if not about:
            return "gone from Roblox's pending updates: read the release note"
        still = [line for line in about if re.search(r"\*\((Pending|Studio)\)\*", line)]
        return None if still else "live: " + about[0].strip("- ")[:160]
    if m["post"]:
        topic = json.loads(page(f"https://devforum.roblox.com/t/{m['post']}.json"))
        edited = topic["post_stream"]["posts"][0]["updated_at"][:10]
        return f"\"{topic['title']}\" was edited on {edited}" if edited > m["after"] else None
    if m["api"]:
        kind, member = m["api"].split(".")
        with open(os.path.join(ROOT, "compiler", "roblox", "api.txt"), encoding="utf-8") as f:
            of = re.search(rf"^class {kind} .*\n((?:  .*\n)*)", f.read(), re.M)
        return f"{m['api']} is in Roblox's API" if of and re.search(rf"^  \w+ {member}\b", of.group(1), re.M) else None
    hits = subprocess.run(["git", "-C", ROOT, "grep", "-lE", "-e", m["found"], "--", *m["paths"].split()],
                          capture_output=True, text=True)
    if hits.returncode > 1:
        raise OSError(f"git grep {m['found']}: {hits.stderr.strip()}")
    files = hits.stdout.split()
    return f"found in {', '.join(files[:3])}{' and more' if len(files) > 3 else ''}" if files else None


def main():
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--here", action="store_true", help="ask nothing of the network")
    args = parser.parse_args()
    bad = list(wrong())
    if bad:
        print("\n".join(bad))
        return 1
    today = datetime.datetime.now(datetime.timezone.utc).date().isoformat()
    todo = [(n, name, cells, a) for n, name, cells in rows() for a in asks(cells[2])
            if not (args.here and a.startswith(("live", "post")))]
    urls = {PENDING if a.startswith("live") else f"https://devforum.roblox.com/t/{a.split()[1]}.json"
            for *_, a in todo if a.startswith(("live", "post"))}
    had, lost = {}, []
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        for url, text in pool.map(lambda u: (u, had_or(u)), sorted(urls)):
            had[url] = text
    count = 0
    for n, name, cells, a in todo:
        try:
            why = woke(a, today, lambda url: fine(had[url]))
        except (OSError, KeyError, ValueError) as err:
            lost.append(f"platform/finds.md:{n}: {name}: `{a}` wasn't answered: {err}")
            continue
        if why:
            count += 1
            print(f"platform/finds.md:{n}: {name}: {why}\n    it says: {cells[1]}")
    every = len(list(rows()))
    print(f"{every} finds, {len(todo)} questions asked, {count} woke" + (f", {len(lost)} not answered" if lost else ""))
    print("\n".join(lost), end="\n" if lost else "")
    return 1 if lost else 0


def had_or(url):
    try:
        return get(url)
    except OSError as err:
        return err


def fine(text):
    if isinstance(text, OSError):
        raise text
    return text


if __name__ == "__main__":
    sys.exit(main())
