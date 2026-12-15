#!/usr/bin/env python3
"""The helpers every project writes, and every helper module in the collection (pain 58,
research/helpers.md).

    python3 research/scripts/helpers.py /tmp/rc/repos > research/out/helpers.tsv

Two parts. First, every Luau file that is not a test, in every project: the helpers it defines
(a function named for a deep copy, a deep compare, a lerp, a rounding, a split, a trim, a
starts-with, a pad, a shuffle, a weighted pick, a sort by key, a pretty print, or a table helper:
keys, values, merge, map, filter, reduce, count, reverse, slice, flatten, sum), and the same jobs
written in place (a lerp as `a + (b - a) * t`, a rounding to places as `math.floor(x * n + 0.5) / n`,
a starts-with as `:sub(1, #p) == p`, a trim as `match("^%s*(.-)%s*$")`, a split as
`gmatch("[^,]+")`), with `table.sort` given a comparator, which is not stable, and one whose
comparator returns a `>=` or `<=`, which Luau's sort may stop on. Counted per project
and in all. Second, the modules: a file, Luau or TypeScript and not a test, that defines two or
more of those helpers. A row a module:

    module | project | file | lines | helpers (kind: names)

then a row a project with its counts, then the totals.
"""
import collections
import os
import re
import sys

REPOS = sys.argv[1]
SKIP_DIR = re.compile(r"^(\.git|node_modules|tests?|specs?|__tests__|benches|benchmarks?|examples?|docs|out|dist|vendor|_Index|\.lune|\.lpm)$", re.I)
SKIP_FILE = re.compile(r"\.(spec|test|story|bench)\.(luau?|tsx?)$|\.d\.ts$", re.I)
CODE = re.compile(r"\.(luau?)$", re.I)
MODULE = re.compile(r"\.(luau?|tsx?)$", re.I)

# a function's name, in Luau (`function a.b(`, `function a:b(`, `local function b(`, `b = function(`)
# and in TypeScript (`export function b(`, `b(...) {` in a class, `const b = (`)
LUAU_DEF = re.compile(r"(?:\bfunction\s+(?:[\w.]+[.:])?(\w+)\s*[(<])|(?:(?:^|[\s,{])(?:[\w.]+\.)?(\w+)\s*=\s*function\s*[(<])", re.M)
TS_DEF = re.compile(r"(?:\bfunction\s+(\w+)\s*[(<])|(?:^\s*(?:export\s+)?(?:const|let)\s+(\w+)\s*=\s*(?:<[^>]*>)?\s*\()|(?:^\s+(?:public\s+|static\s+|private\s+)*(\w+)\s*(?:<[^>]*>)?\([^)]*\)\s*(?::[^{]*)?\{)", re.M)

KINDS = {
    "deep copy": re.compile(r"^(deep_?(copy|clone)|copy_?deep|clone_?deep|deep_?copy_?table|table_?deep_?copy|clone_?table_?deep)$", re.I),
    "deep compare": re.compile(r"^(deep_?equals?|equals?_?deep|deep_?compare|is_?deep_?equal|deep_?equivalent|deep_?eq|table_?equals?|tables_?equal|compare_?tables?)$", re.I),
    "lerp": re.compile(r"^(lerp|lerp_?(number|value|color3?|vector[23]?|angle|clamp|clamped)|(number|value|color|angle)_?lerp|inverse_?lerp|slerp)$", re.I),
    "rounding": re.compile(r"^(round(_?(to|to_?places|to_?decimals?|to_?nearest|places|decimals?|decimal_?places|nearest|by|down|up|towards?_?zero|number|half|precision|to_?precision))?|to_?fixed|truncate_?(number|decimals?)|snap_?to(_?grid)?)$", re.I),
    "split": re.compile(r"^(split|split_?(string|by|on|lines|text|words|comma)|string_?split|explode)$", re.I),
    "trim": re.compile(r"^(trim|trim_?(start|end|left|right|front|back|string|whitespace|spaces)|strip|ltrim|rtrim)$", re.I),
    "starts or ends with": re.compile(r"^(starts?_?with|ends?_?with|has_?prefix|has_?suffix)$", re.I),
    "pad": re.compile(r"^(pad_?(start|end|left|right|string|number)|lpad|rpad|left_?pad|right_?pad|zero_?pad)$", re.I),
    "shuffle": re.compile(r"^(shuffle|shuffled|shuffled_?copy|shuffle_?(array|list|table))$", re.I),
    "weighted pick": re.compile(r"^(weighted\w*|\w*_?weighted|pick_?weighted|roll_?weighted|random_?weighted)$", re.I),
    "sort by key": re.compile(r"^(sort_?by\w*|stable_?sort|merge_?sort|sort_?stable|order_?by)$", re.I),
    "pretty print": re.compile(r"^(repr|pretty|pretty_?print|pretty_?format|inspect|dump_?table|table_?to_?string|stringify|serialize_?table|print_?table|format_?table|to_?string_?table)$", re.I),
    "table helper": re.compile(r"^(keys|values|entries|merge|assign|extend|map|filter|reduce|fold|count|count_?keys|reverse|slice|flatten|flat|sum|find_?index|index_?of|includes|contains|is_?empty|length|len|union|difference|intersection|zip|chunk|group_?by|partition|some|every|any|all)$", re.I),
}

INLINE = {
    "lerp in place": re.compile(r"(\b\w+(?:\.\w+)?)\s*\+\s*\(\s*(\b\w+(?:\.\w+)?)\s*-\s*\1\s*\)\s*\*"),
    "rounding to places": re.compile(r"math\.(floor|round)\(\s*[^()]+?\*\s*(10+|\w+)\s*(\+\s*0?\.5\s*)?\)\s*/\s*\2\b"),
    "starts-with in place": re.compile(r":sub\(\s*1\s*,\s*#\w+\s*\)\s*==|string\.sub\(\s*\w+\s*,\s*1\s*,\s*#\w+\s*\)\s*=="),
    "trim in place": re.compile(r"""match\(\s*(\w+\s*,\s*)?["']\^%s\*\(\.-\)%s\*\$["']"""),
    "split in place": re.compile(r"""gmatch\(\s*(\w+\s*,\s*)?["']\[\^[^\]]+\]\+["']"""),
    "table.sort with a comparator": re.compile(r"\btable\.sort\(\s*[^,()]+(\([^()]*\))?\s*,"),
    "table.sort with >= or <=": re.compile(r"\btable\.sort\(\s*[^,()]+(\([^()]*\))?\s*,\s*function\s*\(\s*\w+\s*,\s*\w+\s*\)\s*return\b[^\n]*?(>=|<=)"),
    "string.split": re.compile(r"(?<![\w.]):split\(|\bstring\.split\("),
    "math.lerp": re.compile(r"\bmath\.lerp\("),
    "table.clone": re.compile(r"\btable\.clone\("),
}


def strip_comments(text, ts):
    if ts:
        text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
        return "\n".join(re.sub(r"(?<!:)//.*$", "", line) for line in text.split("\n"))
    text = re.sub(r"--\[(=*)\[.*?\]\1\]", "", text, flags=re.S)
    return "\n".join(re.sub(r"--.*$", "", line) for line in text.split("\n"))


def walk(project):
    for root, dirs, files in os.walk(os.path.join(REPOS, project)):
        # a folder of installed packages holds _Index; a monorepo's own packages/ is read
        dirs[:] = sorted(d for d in dirs if not SKIP_DIR.match(d) and not os.path.isdir(os.path.join(root, d, "_Index")))
        for f in sorted(files):
            if not SKIP_FILE.search(f):
                yield root, f


def defined(text, ts):
    found = collections.defaultdict(set)
    for m in (TS_DEF if ts else LUAU_DEF).finditer(text):
        name = next(g for g in m.groups() if g)
        if name in ("if", "for", "while", "switch", "catch", "function", "constructor"):
            continue
        for kind, rx in KINDS.items():
            if rx.match(name):
                found[kind].add(name)
                break
    return found


projects = sorted(p for p in os.listdir(REPOS) if os.path.isdir(os.path.join(REPOS, p)) and p not in ("npm", "forest"))
modules = []
per_project = {}
totals = collections.Counter()
users = collections.Counter()
names = list(KINDS) + list(INLINE)
for project in projects:
    pc = collections.Counter()
    for root, f in walk(project):
        if not MODULE.search(f):
            continue
        path = os.path.join(root, f)
        rel = os.path.relpath(path, os.path.join(REPOS, project))
        ts = not CODE.search(f)
        try:
            text = strip_comments(open(path, encoding="utf-8", errors="replace").read(), ts)
        except OSError:
            continue
        found = defined(text, ts)
        if not ts:
            for kind, got in found.items():
                pc[kind] += len(got)
            for kind, rx in INLINE.items():
                pc[kind] += len(rx.findall(text))
        if sum(1 for k in found if k != "table helper") + (1 if found.get("table helper") else 0) >= 2:
            lines = sum(1 for line in text.split("\n") if line.strip())
            modules.append((project, rel, lines, found))
    per_project[project] = pc
    totals.update(pc)
    for k, v in pc.items():
        if v:
            users[k] += 1

print("# helper modules, two kinds or more: module | project | file | lines | helpers")
for project, rel, lines, found in modules:
    helpers = "; ".join(f"{k}: {', '.join(sorted(found[k]))}" for k in KINDS if k in found)
    print(f"module\t{project}\t{rel}\t{lines}\t{helpers}")
print("# per project, Luau only: project | " + " | ".join(names))
for project in projects:
    pc = per_project[project]
    if any(pc.values()):
        print("project\t" + project + "\t" + "\t".join(str(pc[n]) for n in names))
print(f"# {len(projects)} projects; in all, and projects with any")
for n in names:
    print(f"total\t{n}\t{totals[n]}\t{users[n]} projects")
