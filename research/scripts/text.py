#!/usr/bin/env python3
"""How the collection's code puts text for players together (pain 62, research/text.md): rich text,
numbers, plurals and translations.

    python3 research/scripts/text.py /tmp/rc/repos research/pains/kinds.tsv > research/out/text.tsv

In each project's Luau and TypeScript code that is not a test, a fixture, a type file or a package
folder, with comments taken out (block comments too), it counts lines:

    rich tags          a string with a rich text tag in it: "<b>", "<font color=...>", "</i>"
    RichText on        `RichText = true`, `RichText: true`
    escapes            a `<` or `&` turned into `&lt;` or `&amp;`
    grouping           digits grouped by hand: a `gsub` whose pattern holds `%d%d%d` and whose
                       replacement puts `%1` back, `"%1,%2"`
    suffixes           a list of short suffixes: "K", "M", "B"
    plurals            a word given an "s" by hand when a count isn't 1: `n == 1 and "" or "s"`
    ordinals           files that name "st", "nd" and "rd"
    translation        Roblox's localization asked for: `LocalizationService`,
                       `GetTranslatorForPlayer`, `FormatByKey`, `LocalizationTable`
    AutoLocalize off   Roblox's translation turned off for an Instance: `AutoLocalize = false`
    text libraries     a require or an import of a library for text: formati, Markua,
                       rich-text-stream, abbreviate, number-manipulator, cldr, formatting,
                       roman-numerals, localize, lexi, Nevermore's RichTextUtils, JSONTranslator,
                       NumberLocalizationUtils, LocalizedTextUtils

A row a project, then totals and the number of projects with each, then the same for the
projects research/pains/kinds.tsv calls games. An npm package's code is in its `out` folder,
which is read there and skipped elsewhere.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
KINDS_FILE = sys.argv[2] if len(sys.argv) > 2 else None
SKIP_DIR = re.compile(
    r"^(\.git|node_modules|tests?|specs?|__tests__|fixtures?|benches|benchmarks?|_Index|Packages|DevPackages|"
    r"\.lune|\.lpm|target|dist|out|vendor)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$|\.d\.luau$|^RuntimeLib\.lua$", re.I)
CODE = re.compile(r"\.(luau?|tsx?)$", re.I)
BLOCK_LUAU = re.compile(r"--\[(=*)\[.*?\]\1\]", re.S)
BLOCK_TS = re.compile(r"/\*.*?\*/", re.S)
COMMENT = re.compile(r"^\s*(--|//)")
# Six repositories re-implement Roblox's engine or list its whole API (pains.py, _ENGINES).
ENGINES = {"Anime-Vanguards_roblox-engine-emulator", "MaximumADHD_Roblox-Client-Tracker", "Qquaded_Kinemium-Engine",
           "Roblox_creator-docs", "JohnnyMorganz_luau-lsp", "Scythe-Technology_luau-roblox"}

TAG = r"</?(?:b|i|u|s|br|font|stroke|mark|uc|uppercase|sc|smallcaps)\b[^<>\"'`]*/?>"
RICH = re.compile(r"[\"'`\[][^\"'`]*" + TAG)
RICH_ON = re.compile(r"\bRichText\s*(?:=|:)\s*\{?\s*true\b")
ESCAPE = re.compile(r"&(?:lt|gt|amp|quot|apos);")
GROUP = re.compile(r"\bgsub\b.*%d%d%d.*%1")
SUFFIX = re.compile(r"[\"']K[\"']\s*,\s*[\"']M[\"']\s*,\s*[\"']B[\"']|[\"']k[\"']\s*,\s*[\"']m[\"']\s*,\s*[\"']b[\"']")
PLURAL = re.compile(r"(?:[=~!]==?\s*1\s*(?:and|\?|then)\b.*[\"']s[\"'])|(?:[><]\s*1\s*(?:and|\?)\s*[\"']s[\"'])")
ORDINALS = [re.compile(r"[\"']%s[\"']" % s) for s in ("st", "nd", "rd")]
TRANSLATION = re.compile(r"\b(?:LocalizationService|GetTranslatorForPlayer(?:Async)?|GetTranslatorForLocaleAsync|"
                         r"FormatByKey|LocalizationTable)\b")
AUTO_OFF = re.compile(r"\bAutoLocalize\s*(?:=|:)\s*\{?\s*false\b")
LIBRARY_NAMES = (r"formati|[Mm]arkua|rich-text-stream|RichTextStream|abbreviate|number-manipulator|NumberManipulator|"
                 r"@rbxts/cldr|CLDRTools|@rbxts/formatting|roman-numerals|@rbxts/localize|[Ll]ocalize\b|[Ll]exi\b|"
                 r"RichTextUtils|JSONTranslator|NumberLocalizationUtils|LocalizedTextUtils")
LIBRARIES = re.compile(r"(?:\brequire\s*\(|\bimport\b|\bfrom\s*[\"'])[^\n]*\b(?:" + LIBRARY_NAMES + r")")
ORDER = ["rich tags", "RichText on", "escapes", "grouping", "suffixes", "plurals", "ordinals", "translation",
         "AutoLocalize off", "text libraries"]


def projects(root):
    for name in sorted(os.listdir(root)):
        if name in ENGINES:
            continue
        path = os.path.join(root, name)
        if name == "npm":
            for pkg in sorted(os.listdir(path)):
                if os.path.isdir(os.path.join(path, pkg)):
                    yield f"npm/{pkg}", os.path.join(path, pkg)
        elif os.path.isdir(path):
            yield name, path


def files(path, npm=False):
    for base, dirs, names in os.walk(path):
        dirs[:] = [d for d in dirs if not SKIP_DIR.match(d) or (npm and d == "out")]
        for f in names:
            if CODE.search(f) and not SKIP_FILE.search(f):
                yield os.path.join(base, f)


def count_file(text, count):
    lines = ["" if COMMENT.match(line) else line for line in text.split("\n")]
    for line in lines:
        count["rich tags"] += bool(RICH.search(line))
        count["RichText on"] += bool(RICH_ON.search(line))
        count["escapes"] += bool(ESCAPE.search(line))
        count["grouping"] += bool(GROUP.search(line))
        count["suffixes"] += bool(SUFFIX.search(line))
        count["plurals"] += bool(PLURAL.search(line))
        count["translation"] += bool(TRANSLATION.search(line))
        count["AutoLocalize off"] += bool(AUTO_OFF.search(line))
        count["text libraries"] += bool(LIBRARIES.search(line))
    joined = "\n".join(lines)
    count["ordinals"] += all(p.search(joined) for p in ORDINALS)


def main():
    print("project\t" + "\t".join(ORDER))
    totals = collections.Counter()
    having = collections.Counter()
    kind_of = {}
    if KINDS_FILE:
        for line in open(KINDS_FILE, encoding="utf-8").read().split("\n")[1:]:
            cells = line.split("\t")
            if len(cells) > 1:
                kind_of[cells[0]] = cells[1]
    games = sum(1 for k in kind_of.values() if k == "game")
    game_totals = collections.Counter()
    game_having = collections.Counter()
    for name, path in projects(REPOS):
        count = collections.Counter()
        for f in files(path, name.startswith("npm/")):
            try:
                text = open(f, encoding="utf-8", errors="replace").read()
            except OSError:
                continue
            if len(text) > 3_000_000:
                continue
            text = BLOCK_TS.sub("", text) if f.endswith((".ts", ".tsx")) else BLOCK_LUAU.sub("", text)
            count_file(text, count)
        if not any(count.values()):
            continue
        print("\t".join([name] + [str(count[k]) for k in ORDER]))
        for k in ORDER:
            totals[k] += count[k]
            if count[k]:
                having[k] += 1
            if kind_of.get(name) == "game":
                game_totals[k] += count[k]
                if count[k]:
                    game_having[k] += 1
    print()
    for k in ORDER:
        print(f"{k}\t{totals[k]}\t{having[k]} projects")
    if kind_of:
        print()
        for k in ORDER:
            print(f"{k}, games\t{game_totals[k]}\t{game_having[k]} of {games} games")


main()
