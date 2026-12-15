#!/usr/bin/env python3
"""Code in the collection that runs differently in Studio (pain 56, research/studio-and-live.md).

    python3 research/scripts/studio.py /tmp/rc/repos > research/out/studio.tsv

Every `RunService:IsStudio()` and `IsRunMode()` in a Luau or TypeScript file that is not a test,
and every use of a name the file gives its answer (`local IS_STUDIO = RunService:IsStudio()`), is a
place where the code does one thing in Studio and another on a live server. Each is sorted by the
lines around it (three before, eight after) into what it changes, the first kind that matches:

    plugins       whether a plugin or Studio's edit mode is running, not a game
    saving        data stores, profiles, sessions and their locks: mocked, skipped or slowed in Studio
    text filtering  chat and text filtering, which Studio does not do
    purchases     MarketplaceService, receipts, game passes, products
    teleports     TeleportService, reserved servers, places
    cross-server  MessagingService, MemoryStore
    analytics     analytics and telemetry kept off Studio
    http          HttpService and webhooks
    permissions   who counts as an admin, the owner, a tester
    timing        waits, intervals, timeouts and limits set apart
    debugging     prints, warnings, logs, debug views, checks run only in Studio
    other         none of these

A row an occurrence (project, file, line, kind), then a row a project (its kinds), then the totals:
occurrences and projects per kind.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
SKIP_DIR = re.compile(r"^(\.git|node_modules|tests?|specs?|__tests__|benches|benchmarks?|examples?|docs|out|dist|vendor|_Index|Packages|\.lune|\.lpm)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
ASK = re.compile(r"[.:]Is(Studio|RunMode)\(\)")
NAMED = re.compile(r"\b(?:export\s+)?(?:local\s+|const\s+|let\s+)?([A-Za-z_]\w*)\s*(?::\s*\w+\s*)?=\s*[\w.:]*[.:]IsStudio\(\)\s*$")

KINDS = [
    ("plugins", re.compile(r"Plugin|IsEdit|IsRunning|edit mode", re.I)),
    ("saving", re.compile(r"DataStore|Profile|SaveIn|[Ss]ave|[Ss]ession|Lapis|Mock\w*Store|GetAsync|SetAsync|UpdateAsync|[Ll]ocks?\b", re.I)),
    ("text filtering", re.compile(r"FilterString|TextFilter|GetChatForUserAsync|runFilter|[Ff]ilter(ed|ing)? ?(text|message|chat)", re.I)),
    ("purchases", re.compile(r"Marketplace|Receipt|Purchase|GamePass|Gamepass|DevProduct|ProductId|Robux", re.I)),
    ("teleports", re.compile(r"Teleport|ReserveServer|ReservedServer", re.I)),
    ("cross-server", re.compile(r"MessagingService|MemoryStore|PublishAsync|SubscribeAsync", re.I)),
    ("analytics", re.compile(r"Analytics|Telemetry|track(Event)?\(|Sentry|Mixpanel|PlayFab", re.I)),
    ("http", re.compile(r"HttpService|Webhook|RequestAsync|PostAsync|discord", re.I)),
    ("permissions", re.compile(r"[Aa]dmin|CreatorId|[Oo]wner|[Pp]ermission|GetRankInGroup|IsInGroup|[Tt]ester|[Dd]eveloper", re.I)),
    ("timing", re.compile(r"\bwait\(|task\.wait|[Ii]nterval|[Tt]imeout|[Cc]ooldown|[Dd]elay|RATE|[Ll]imit", re.I)),
    ("debugging", re.compile(r"print\(|warn\(|[Ll]og|[Dd]ebug|[Vv]erbose|assert|[Tt]race|[Pp]rofil|[Ww]arning|DEV\b|__DEV__|[Dd]iagnostic|[Ee]rror|[Oo]verlay|[Ii]nspect|[Vv]isuali", re.I)),
]


def projects(root):
    for name in sorted(os.listdir(root)):
        if name == "npm":
            npm = os.path.join(root, name)
            for pkg in sorted(os.listdir(npm)):
                yield f"npm/{pkg}", os.path.join(npm, pkg)
        elif os.path.isdir(os.path.join(root, name)):
            yield name, os.path.join(root, name)


def files(path):
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d)]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def kind(window):
    for name, pattern in KINDS:
        if pattern.search(window):
            return name
    return "other"


def main():
    per_kind = collections.Counter()
    projects_per_kind = collections.defaultdict(set)
    total_projects = set()
    print("project\tfile\tline\tkind")
    for project, path in projects(REPOS):
        kinds = collections.Counter()
        for full in files(path):
            try:
                lines = open(full, encoding="utf-8", errors="replace").read().split("\n")
            except OSError:
                continue
            if max((len(l) for l in lines), default=0) > 5000:
                continue
            names = set()
            for line in lines:
                m = NAMED.search(line)
                if m:
                    names.add(m.group(1))
            uses = re.compile(r"\b(" + "|".join(map(re.escape, sorted(names))) + r")\b") if names else None
            for i, line in enumerate(lines):
                stripped = line.strip()
                if stripped.startswith(("--", "//")):
                    continue
                if ASK.search(line) and NAMED.search(line):
                    continue  # the name is counted where it is used
                if not (ASK.search(line) or (uses and uses.search(line))):
                    continue
                window = os.path.relpath(full, path) + "\n" + "\n".join(lines[max(0, i - 3):i + 9])
                k = kind(window)
                kinds[k] += 1
                print(f"{project}\t{os.path.relpath(full, path)}\t{i + 1}\t{k}")
        if kinds:
            total_projects.add(project)
            print(f"{project}\t*\t{sum(kinds.values())}\t" + ", ".join(f"{k} {n}" for k, n in kinds.most_common()))
            for k, n in kinds.items():
                per_kind[k] += n
                projects_per_kind[k].add(project)
    print()
    print(f"total\t{sum(per_kind.values())} occurrences\t{len(total_projects)} projects")
    for k, _ in KINDS + [("other", None)]:
        print(f"{k}\t{per_kind[k]}\t{len(projects_per_kind[k])} projects")


if __name__ == "__main__":
    main()
