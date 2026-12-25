#!/usr/bin/env python3
"""Names what is no longer true in our own pages.

    python3 tools/stale.py                              # the repository's pages
    python3 tools/stale.py --folder /mnt/project-files  # the project's folder: state, briefs, the PC's queue

In the repository: a link or a path to a file that is gone, a script that is
gone, a name said to be in a file that doesn't have it, and a script no table
names. It is one step of `lint`, so a page goes stale in no pull request.

In the folder it asks the same, and what only time makes wrong: a pull request
said to wait that has landed, a date that has passed, a task under "Start now"
that runs, a build that has a newer one, a request to the PC that is done, has
a later one or waits for days, and a copy that isn't the repository's. Each finding is one
line. Who looks for what was forgotten mends them (overhaul/said/README.md in the folder).

A page that tells what was true on its day is left out: docs/changed/,
decisions/, the watch's log, and a task's page once its thread has ended.
"""

import collections
import datetime
import glob
import json
import os
import re
import subprocess
import sys
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
# What was true on its day, and says so.
HISTORY = ("docs/changed/", "decisions/", "decisions.md", "platform/log.md")
# A folder that a command makes, and an example of a name.
MADE = ("compiler/target/", "site/pages.json", "site/build", ".github/workflows/rivet.yml", "decisions/2026-12-15-0421", "docs/docs-tour.")
# What a line says of a thread that has ended, so it isn't told again.
ENDED = re.compile(r"\b([Dd]one|ended|answered|finished)\b")
# A request with several runs brings its results one by one: this long after the last, it is done.
QUIET = 30 * 60
NAME = re.compile(r"`([A-Za-z_][\w.]*)(?:\([^`]*\))?` (?:in|of|from) \[?`([\w./-]+\.(?:rivet|rs|py|toml|yml|luau))`")
MONTHS = "January February March April May June July August September October November December".split()


def git(*args):
    return subprocess.run(["git", "-C", ROOT, "-c", "core.quotepath=off", *args],
                          capture_output=True, text=True, check=True).stdout


def lines(path):
    """The lines of a page outside its samples, numbered."""
    code = False
    with open(path, encoding="utf-8", errors="replace") as page:
        for n, line in enumerate(page, 1):
            if line.lstrip().startswith("```"):
                code = not code
            elif not code:
                yield n, line.rstrip("\n")


def targets(line):
    """The files a line points to: links, paths in backticks, scripts to run."""
    for t in re.findall(r"\]\(([^)\s]+)\)", line):
        if "://" not in t and "..." not in t and not t.startswith(("#", "mailto:")):
            yield "link", t.split("#")[0]
    for t in re.findall(r"`([^`\s]+/[^`\s]*)`", line):
        if not re.search(r"[<>*{}$|=()\[\]\"'…]|\.\.\.|^[~@/]|://", t):
            yield "path", t.rstrip(".,:")
    for t in re.findall(r"python3 (?:-I )?([\w./-]+/[\w-]+\.py)\b", line):
        yield "script", t


def above(folder):
    """The folder, those it lies in, and the repository: what a path on its page may begin from."""
    yield folder
    while folder:
        folder = os.path.dirname(folder)
        yield folder


class Files:
    """The repository's files, and the folders they are in."""

    def __init__(self):
        self.files = {f for f in git("ls-files", "--cached", "--others", "--exclude-standard").splitlines()
                      if os.path.lexists(os.path.join(ROOT, f))}
        self.folders = set()
        for f in self.files:
            while "/" in f:
                f = f.rsplit("/", 1)[0]
                self.folders.add(f)
        self.top = {f.split("/")[0] for f in self.files if "/" in f}

    def has(self, path):
        path = os.path.normpath(path)
        return path in self.files or path in self.folders


def repository():
    here, found = Files(), []
    for page in sorted(f for f in here.files if f.endswith(".md") and not f.startswith(HISTORY)):
        beside = os.path.dirname(page)
        for n, line in lines(os.path.join(ROOT, page)):
            for kind, t in targets(line):
                # A path in backticks is ours when it begins with a folder of ours.
                if t.startswith(MADE) or (kind == "path" and t.split("/")[0] not in here.top):
                    continue
                if not any(here.has(os.path.join(f, t)) for f in above(beside)):
                    found.append(f"{page}:{n}: no {t}")
            for name, file in NAME.findall(line):
                at = next((p for p in (file, os.path.normpath(os.path.join(beside, file))) if p in here.files), None)
                if at:
                    with open(os.path.join(ROOT, at), encoding="utf-8", errors="replace") as text:
                        if not re.search(rf"\b{re.escape(name.split('.')[-1])}\b", text.read()):
                            found.append(f"{page}:{n}: {at} has no {name}")
    with open(os.path.join(ROOT, "tools/CLAUDE.md"), encoding="utf-8") as table:
        told = table.read()
    for f in sorted(here.files):
        if re.fullmatch(r"tools/[\w-]+\.(py|sh)", f) and f"`{f[6:]}`" not in told:
            found.append(f"tools/CLAUDE.md: its table has no line for {f[6:]}")
    return found


class Folder:
    """The project's folder: what several threads write by hand, and only time makes wrong."""

    def __init__(self, top, now):
        self.top, self.now, self.found = top.rstrip("/"), now, []
        self.rivet = f"{self.top}/rivet"
        self.overhaul = f"{self.rivet}/overhaul"
        self.trials = f"{self.overhaul}/trials"
        self.here = Files()
        # What main has is asked anew: a page that is right about the newest merge would look wrong.
        git("fetch", "--quiet", "origin", "main")
        self.landed = {int(n) for n in re.findall(r"\(#(\d+)\)$", git("log", "--format=%s", "origin/main"), re.M)}
        # Each thread's id, whether it has ended, and its title, as `said.py threads` wrote them down.
        self.threads = {}
        if os.path.exists(f"{self.overhaul}/said/threads.tsv"):
            for line in open(f"{self.overhaul}/said/threads.tsv", encoding="utf-8"):
                tail, state, title = line.rstrip("\n").split("\t")
                self.threads[tail] = (state, title)
        self.tasks = {}
        for _, line in lines(f"{self.overhaul}/briefs/threads.md"):
            if m := re.match(r"\| (\d+) \| (.*?) \| (.*) \|$", line):
                self.tasks.setdefault(int(m[1]), []).append((m[2], m[3]))

    def say(self, page, n, what):
        self.found.append(f"{os.path.relpath(page, self.rivet)}{f':{n}' if n else ''}: {what}")

    def thread(self, task):
        """The state and title of the thread that has a task, or nothing."""
        for _, told in self.tasks.get(task, []):
            for tail, known in self.threads.items():
                if tail in told:
                    return known
        return None

    def there(self, t, beside):
        if t.startswith("/"):
            return os.path.exists(t)
        if self.here.has(t):
            return True
        roots = (beside, self.rivet, self.overhaul, self.trials, self.top, f"{self.trials}/play-machine")
        return any(os.path.exists(os.path.join(r, t)) for r in roots)

    def living(self):
        """The pages that say what is so now. A task's page is one until its thread ends, and common-in-full.md is only searched."""
        yield f"{self.rivet}/state.md"
        yield f"{self.trials}/whole/play.md"
        yield f"{self.trials}/play-machine/how-to.md"
        yield f"{self.trials}/play-machine/queue/README.md"
        for page in sorted(glob.glob(f"{self.overhaul}/briefs/*.md")):
            m = re.match(r"(\d+)-", os.path.basename(page))
            known = m and int(m[1]) and self.thread(int(m[1]))
            if (not m and not page.endswith("/common-in-full.md")) or (m and m[1] == "00") or (known and known[0] == "open"):
                yield page

    def pages(self):
        for page in self.living():
            for n, line in lines(page):
                for kind, t in targets(line):
                    # `place/` alone is said of a game's folder, and a task names what it will write.
                    if kind == "path" and (t.count("/") < 2 or "/briefs/" in page):
                        continue
                    if not self.there(t, os.path.dirname(page)):
                        self.say(page, n, f"no {t}")
                self.waits(page, n, line)
                self.dates(page, n, line)

    def waits(self, page, n, line):
        for m in re.finditer(r"(?:#|[Pp]ull requests? )(\d{2,4})\b", line):
            near = line[max(0, m.start() - 70):m.end() + 70]
            if int(m[1]) in self.landed and re.search(
                    r"\bdraft\b|\bit merges\b|\bnot (yet )?merged\b|\b(still|is) open\b|\bwhen #|\buntil #|\bwaits? for #", near):
                self.say(page, n, f"#{m[1]} is on main, and this says it isn't: …{near.strip()}…")

    def dates(self, page, n, line):
        for m in re.finditer(r"\b(?:until|by|before|next at) (?:the )?(\d{1,2}) (\w+)(?: (\d{4}))?(?:,? (\d\d):(\d\d) UTC)?", line):
            if m[2] in MONTHS:
                year = int(m[3] or self.now.year)
                when = datetime.datetime(year, MONTHS.index(m[2]) + 1, int(m[1]), int(m[4] or 23), int(m[5] or 59))
                if when < self.now and (self.now - when).days < 180 and "as it was until" not in line[:m.start() + 5]:
                    self.say(page, n, f"\"{m[0]}\" has passed: …{line[max(0, m.start() - 70):m.end() + 40].strip()}…")

    def table(self):
        """The table of threads against the threads themselves, and against the tasks."""
        page = f"{self.overhaul}/briefs/threads.md"
        for task, rows in self.tasks.items():
            if len(rows) > 1:
                self.say(page, 0, f"{task} stands {len(rows)} times")
            known = self.thread(task)
            for title, told in rows:
                if known and not re.search(r"same thread|thread of|'s thread", told) and not title.startswith(known[1]):
                    self.say(page, 0, f"{task} is called \"{known[1]}\" now, not \"{title}\"")
                if not known and (m := re.search(r"(?:waits for|after|starts when .*?) (\d+)\b", told)):
                    other = self.thread(int(m[1]))
                    if other and other[0] == "resolved":
                        self.say(page, 0, f"{task} \"{told[:50]}\", and {m[1]} has ended")
        told = " ".join(t for rows in self.tasks.values() for _, t in rows)
        for tail, (state, title) in self.threads.items():
            if state == "open" and tail not in told and tail not in open(page, encoding="utf-8").read():
                self.say(page, 0, f"no line for \"{title}\", which runs")
        for brief in glob.glob(f"{self.overhaul}/briefs/*.md"):
            m = re.match(r"(\d+)-", os.path.basename(brief))
            if m and int(m[1]) and int(m[1]) not in self.tasks:
                self.say(page, 0, f"no line for {os.path.basename(brief)}")

    def state(self):
        page = f"{self.rivet}/state.md"
        text = list(lines(page))
        length = len(open(page, encoding="utf-8").read().splitlines())
        if length >= 300:
            self.say(page, 0, f"{length} lines, and it stays under 300")
        part = ""
        for n, line in text:
            if line.startswith("## "):
                part = line[3:]
            if part.startswith("Start now"):
                # "110 sliders in the owner's builds": a task by its number.
                for m in re.finditer(r"(?:^- |[:,;] |\*\* )(\d{2,3}) (?=[a-z])", line):
                    known = self.thread(int(m[1]))
                    if known:
                        what = "runs" if known[0] == "open" else "has ended"
                        self.say(page, n, f"{m[1]} is under \"Start now\" and {what}: \"{known[1]}\"")
            if part.startswith("Running"):
                for m in re.finditer(r"\"([^\"]+)\"", line):
                    said = ENDED.search(line[max(0, m.start() - 200):m.end() + 60])
                    for state, name in self.threads.values():
                        if name == m[1].rstrip(",.") and state == "resolved" and not said:
                            self.say(page, n, f"\"{name}\" is under \"Running\" and has ended")

    def builds(self):
        """A build the owner is sent to, and the newest that is theirs."""
        newest, made, file = {}, {}, {}
        with open(f"{self.rivet}/games/places.json", encoding="utf-8") as places:
            for game, of in json.load(places).items():
                newest[game] = int(re.match(r"\d+", str(of["owner"]["version"]))[0])
                file[game] = os.path.basename(of["owner"]["file"])
                made[game] = max(int(re.match(r"\d+", str(build["version"]))[0]) for build in of.values())
        for page in (f"{self.rivet}/state.md", f"{self.trials}/whole/play.md"):
            told_of = 0
            for n, line in lines(page):
                # "Not in it yet: the new clouds (#857)", under a build made after it.
                if m := re.match(r"## .*-(\d{3,4})\.rbxl", line):
                    told_of = int(m[1])
                for brings in re.findall(r"#(\d{2,4})\b", line) if re.search(r"\byet\b", line) else []:
                    if int(brings) in self.landed and int(brings) <= told_of:
                        self.say(page, n, f"#{brings} is in build {told_of}, and this says it isn't yet")
                said = [(g, int(v)) for g, v in re.findall(r"\b([a-z]+)-(\d{3,4})(?:\.rbxl|`)", line) if g in newest]
                for game, version in sorted(set(said)):
                    if version < newest[game] and (game, newest[game]) not in said:
                        self.say(page, n, f"{game}-{version}, and the newest is {game}-{newest[game]}")
                    elif version > made[game]:
                        self.say(page, n, f"{game}-{version}, and places.json has only {game}-{made[game]}")
        told = open(page, encoding="utf-8").read()
        for game, version in newest.items():
            if version > 500 and file[game] not in told:
                self.say(page, 0, f"it doesn't name {file[game]}, the newest {game}")

    def queue(self):
        """What waits for the PC though it is done, or a later request of the same thread asks again."""
        folder = f"{self.trials}/play-machine"
        waiting = {os.path.basename(f)[:-3] for f in glob.glob(f"{folder}/queue/[0-9]*.md")}
        done = set(os.listdir(f"{folder}/done"))
        top = os.listdir(self.top)
        results = {q: [f for f in top if f.startswith(q) and not f[len(q):len(q) + 1].isdigit()] for q in waiting}
        running = {q for q, files in results.items() if any(time.time() - os.path.getmtime(f"{self.top}/{f}") < QUIET for f in files)}
        done_here = {q for q in waiting - running if q in done or results[q]}
        if done_here:
            self.say(f"{folder}/queue", 0, f"{len(done_here)} of {len(waiting)} requests have their results and stand here still: "
                     + ", ".join(sorted(done_here)[:6]) + (" …" if len(done_here) > 6 else ""))
        last = collections.defaultdict(int)
        for q in waiting | done:
            if m := re.match(r"(.*)-(\d+)$", q):
                last[m[1]] = max(last[m[1]], int(m[2]))
        for q in sorted(waiting - done_here - running):
            m = re.match(r"(.*)-(\d+)$", q)
            known = self.thread(int(q.split("-")[0]))
            if m and int(m[2]) < last[m[1]]:
                self.say(f"{folder}/queue/{q}.md", 0, f"waits, and {m[1]}-{last[m[1]]} came after it")
            elif (days := (time.time() - os.path.getmtime(f"{folder}/queue/{q}.md")) / 86400) > 1:
                self.say(f"{folder}/queue/{q}.md", 0, f"waits for {days:.0f} days: is it still needed?")
            elif known and known[0] == "resolved":
                self.say(f"{folder}/queue/{q}.md", 0, f"waits, and its thread \"{known[1]}\" has ended")
            for n, line in lines(f"{folder}/queue/{q}.md"):
                for t in re.findall(r"(/mnt/project-files/[\w./-]+\.(?:rbxlx?|py|luau))", line):
                    if not os.path.exists(t):
                        self.say(f"{folder}/queue/{q}.md", n, f"no {t}")

    def copies(self):
        for copy, of in (("plan.md", "plan.md"), ("games.md", "games.md"), ("pains.md", "pains.md"), ("language-mirror.md", "language.md")):
            # The mirror says what the owner's doc holds, so the doc comes first: copied alone, nothing looks behind any more.
            mend = ("the doc \"Rivet's forms\" is behind. Its changed parts first, then the copy: site/README.md, \"Mirroring language.md\""
                    if copy == "language-mirror.md" else f"git show origin/main:{of} > {self.rivet}/{copy}")
            with open(f"{self.rivet}/{copy}", encoding="utf-8") as mine:
                if mine.read() != git("show", f"origin/main:{of}"):
                    self.say(f"{self.rivet}/{copy}", 0, f"isn't main's: {mend}")

    def check(self):
        self.pages()
        self.table()
        self.state()
        self.builds()
        self.queue()
        self.copies()
        return self.found


def main():
    if len(sys.argv) == 3 and sys.argv[1] == "--folder":
        found = Folder(sys.argv[2], datetime.datetime.now(datetime.timezone.utc).replace(tzinfo=None)).check()
    elif len(sys.argv) == 1:
        found = repository()
    else:
        sys.exit(__doc__)
    print("\n".join(found) or "Nothing stale found.")
    if found:
        sys.exit(f"{len(found)} no longer true: mend the page, or take the line out.")


if __name__ == "__main__":
    main()
