# Pain 3: "Luau's two type checkers disagree on many programs." Checks every file of corpus F that
# Luau compiles (grammars.sh lists them) with the old solver and with the new one, each file in its
# own mode (`--!strict`, `--!nonstrict`, `--!nocheck`; none means nonstrict), and compares the type
# errors: a file where one solver reports an error on a line where the other reports none is a
# disagreement (an error the two place in different columns of one line is the same). Lint warnings
# are left out, since both solvers run the same linter. Two checkers, each run once per solver on
# all the files at once:
#   luau-lsp 1.71.0 `analyze` with Roblox's types (globalTypes.d.luau), as an editor shows a game;
#     no sourcemap, so a require through `script` is unknown to both solvers alike;
#   luau-analyze from Luau 0.750, which knows no Roblox type: `game` and `Part` are unknown.
#   eval "$(sh tools/build-luau.sh)"; sh research/bench/fetch-tools.sh; sh research/bench/grammars.sh > /dev/null
#   python3 research/bench/solvers.py > research/bench/solvers.out
import collections, os, re, subprocess, time

TOOLS = os.environ.get("TOOLS", "/tmp/rc/tools")
ANALYZE = os.path.join(os.path.dirname(os.environ["RIVET_LUAU"]), "luau-analyze")
CORPUS = os.environ.get("CORPUS", "/tmp/rivet-bench/tools/f")
VALID = os.environ.get("VALID", "/tmp/rivet-bench/grammars/valid.txt")
ERROR = re.compile(r"^(.*)\((\d+),(\d+)\): (TypeError|SyntaxError): (.*)$")

files = [os.path.relpath(l.strip(), CORPUS) for l in open(VALID) if l.strip()]


def mode(path):
    head = open(os.path.join(CORPUS, path), encoding="utf-8", errors="replace").read(2000)
    m = re.search(r"--!(strict|nonstrict|nocheck)\b", head)
    return m.group(1) if m else "none"


CHECKERS = {
    "luau-lsp 1.71.0, Roblox types": lambda new: [
        "unshare", "-n", f"{TOOLS}/luau-lsp/luau-lsp", "analyze", "--platform", "roblox",
        f"--definitions=@roblox={TOOLS}/defs/globalTypes.d.luau", f"--flag:LuauSolverV2={'true' if new else 'false'}"],
    "luau-analyze 0.750, no Roblox types": lambda new: [ANALYZE, f"--solver={'new' if new else 'old'}"],
}


def run(command):
    t0 = time.perf_counter()
    p = subprocess.run(command + files, cwd=CORPUS, capture_output=True, text=True, timeout=3600)
    took = time.perf_counter() - t0
    errors = collections.defaultdict(list)
    for line in (p.stdout + p.stderr).splitlines():
        m = ERROR.match(line)
        if m:
            errors[os.path.normpath(m.group(1))].append((int(m.group(2)), int(m.group(3)), m.group(5)))
    return errors, took


modes = {f: mode(f) for f in files}
by_mode = collections.Counter(modes.values())
print(f"{time.strftime('%Y-%m-%d', time.gmtime())}, {os.cpu_count()} cores; {len(files)} files of corpus F: "
      + ", ".join(f"{n} {m}" for m, n in by_mode.most_common()))
for checker, command in CHECKERS.items():
    old, old_s = run(command(False))
    new, new_s = run(command(True))
    print(f"== {checker}")
    print(f"time | old solver {old_s:.1f} s | new solver {new_s:.1f} s | all files in one run each")
    differ, only_old, only_new = collections.Counter(), collections.Counter(), collections.Counter()
    count = {"old": collections.Counter(), "new": collections.Counter()}
    said = {"old": collections.Counter(), "new": collections.Counter()}
    examples = []
    for f in files:
        m = modes[f]
        o = {l: t for l, c, t in sorted(old.get(f, []), reverse=True)}
        n = {l: t for l, c, t in sorted(new.get(f, []), reverse=True)}
        count["old"][m] += len(old.get(f, []))
        count["new"][m] += len(new.get(f, []))
        if set(o) == set(n):
            continue
        differ[m] += 1
        if set(o) - set(n):
            only_old[m] += 1
        if set(n) - set(o):
            only_new[m] += 1
        for solver, mine, theirs in (("old", o, n), ("new", n, o)):
            for at, text in mine.items():
                if at not in theirs:
                    said[solver][re.sub(r"'[^']*'", "'…'", text)[:100]] += 1
        if m == "strict" and len(examples) < 10:
            oa = sorted(set(o) - set(n))[:1]
            na = sorted(set(n) - set(o))[:1]
            examples.append((f, [(a, o[a]) for a in oa], [(a, n[a]) for a in na]))
    for m in ("strict", "nonstrict", "none", "nocheck"):
        if by_mode[m]:
            print(f"solvers | {m} | {by_mode[m]} files | differ in {differ[m]} | only old reports an error, in "
                  f"{only_old[m]} | only new, in {only_new[m]} | errors: old {count['old'][m]}, new {count['new'][m]}")
    print(f"solvers | all | {len(files)} files | differ in {sum(differ.values())}")
    for solver in ("old", "new"):
        for text, k in said[solver].most_common(10):
            print(f"only the {solver} solver says | {k} | {text}")
    for f, o, n in examples:
        show = lambda e: f"{e[0][0]}: {e[0][1][:110]}" if e else "-"
        print(f"strict file | {f} | old alone: {show(o)} | new alone: {show(n)}")
