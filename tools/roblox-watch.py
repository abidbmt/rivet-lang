#!/usr/bin/env python3
"""The daily watch's run on today's Roblox (platform/watch.md, "Today's server").

    python3 tools/roblox-watch.py          # every game's checks on a server, and the stand-in's probe
    python3 tools/roblox-watch.py --api    # first, api.txt moved to the server's build when it is newer
    python3 tools/roblox-watch.py --api-only

1. Asks a server of the test place for `version()`: the Roblox a game meets
   first, often a build ahead of Studio and players (0.751 against 0.750 on
   2026-12-15, research/roblox-changes.md).
2. With --api: when the server's build is newer than compiler/roblox/api.txt's,
   writes api.txt and rollouts.txt again with tools/roblox-api.py, from that
   build's API-Dump.json in the Roblox-Client-Tracker (a community mirror,
   which has a build an hour after Roblox uploads it, while Roblox's own CDN
   names it only once Studio goes live) and creator-docs at its newest
   STUDIO_VERSION, even a build behind. Then `rivet check` on every example,
   naming any that no longer compiles.
3. `rivet test <game> --roblox` for every example with tests, and
   tests/cases/kits: each test that reaches Roblox runs on a fresh server.
4. tests/standin/check.py: the stand-in server's answers against Roblox's.
5. Writes platform/roblox-checks.tsv, each program's result today and the
   last build it passed on, and prints the lines for the log entry. A program
   that passed on the last build and fails on this one is a Breaks line
   naming both builds.

Needs what tools/roblox-run.py needs, git, and PyYAML for --api. Exits 1 when
a program's checks fail or an example no longer compiles.
"""
import os
import re
import subprocess
import sys
import tempfile
import time

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
TOOLS = os.path.join(ROOT, "tools")
API_TXT = os.path.join(ROOT, "compiler", "roblox", "api.txt")
TSV = os.path.join(ROOT, "platform", "roblox-checks.tsv")
TRACKER = "https://github.com/MaximumADHD/Roblox-Client-Tracker"
DOCS = "https://github.com/Roblox/creator-docs"
SUMMARY = re.compile(
    r"^(\d+) tests?: (\d+ passed(?: \(\d+ checked nothing\))?), (\d+) failed"
    r"(?:, \d+ in part)?(?:, (\d+) on Roblox not run)?(?:, (\d+) on Roblox (\S+))?"
)


def rivet(*args, check=False):
    """`rivet <args>`, built here, from the repository's top."""
    return subprocess.run(
        ["cargo", "run", "-q", "--release", "--manifest-path",
         os.path.join(ROOT, "compiler", "Cargo.toml"), "--", *args],
        cwd=ROOT, capture_output=True, text=True, check=check,
    )


def build_of(text):
    """A version such as 0.751.0.7511587 as numbers, to compare."""
    return tuple(int(x) for x in text.split("."))


def server_version():
    """`version()` as a server of the test place answers it."""
    with tempfile.NamedTemporaryFile("w", suffix=".luau", delete=False) as f:
        f.write('print(`--version-- {version()}`)\nreturn "done"\n')
    try:
        ran = subprocess.run(
            [sys.executable, os.path.join(TOOLS, "roblox-run.py"), f.name],
            capture_output=True, text=True,
        )
    finally:
        os.unlink(f.name)
        out = f.name[:-5] + ".roblox.out"
        if os.path.exists(out):
            os.unlink(out)
    found = re.search(r"--version-- (\S+)", ran.stdout)
    if not found:
        sys.exit(f"the server gave no version:\n{ran.stdout}{ran.stderr}")
    return found.group(1)


def api_version():
    """The build compiler/roblox/api.txt is of, from its header."""
    with open(API_TXT, encoding="utf-8") as f:
        for line in f:
            found = re.match(r"-- (?:Roblox|Studio) (\d+\.\d+\.\d+\.\d+)", line)
            if found:
                return found.group(1)
    sys.exit(f"{API_TXT} names no build")


def git(*args, cwd=None):
    return subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True, check=True).stdout


def move_api(version, work):
    """api.txt and rollouts.txt written again for `version`. Gives a line for
    the log entry."""
    tracker = os.path.join(work, "tracker")
    git("clone", "-q", "--filter=blob:none", "--no-checkout", "--single-branch",
        "-b", "roblox", TRACKER, tracker)
    commit = None
    for line in git("log", "--format=%H %s", cwd=tracker).splitlines():
        sha, subject = line.split(" ", 1)
        if subject.strip() == version:
            commit = sha
            break
    if commit is None:
        return f"api.txt stays at {api_version()}: the Roblox-Client-Tracker has no commit {version} yet"
    dump = os.path.join(work, "API-Dump.json")
    with open(dump, "w", encoding="utf-8") as f:
        f.write(git("show", f"{commit}:API-Dump.json", cwd=tracker))
    docs = os.path.join(work, "creator-docs")
    git("clone", "-q", "--depth", "1", "--filter=blob:none", "--sparse", DOCS, docs)
    git("sparse-checkout", "set", "content/en-us/reference/engine", cwd=docs)
    docs_commit = git("rev-parse", "HEAD", cwd=docs).strip()
    with open(os.path.join(docs, "content", "en-us", "reference", "engine", "STUDIO_VERSION")) as f:
        studio = f.read().split()[0]
    was = api_version()
    subprocess.run([sys.executable, os.path.join(TOOLS, "roblox-api.py"), dump, docs, version],
                   cwd=ROOT, check=True, capture_output=True)
    values = subprocess.run([sys.executable, os.path.join(TOOLS, "roblox-values.py")],
                            cwd=ROOT, capture_output=True, text=True)
    asked = ("values.txt asked anew" if values.returncode == 0
             else f"values.txt could not be asked anew: {(values.stderr or values.stdout).strip()[-300:]}")
    return (f"api.txt moved from {was} to {version}: the tracker's commit {commit[:12]}, "
            f"creator-docs {docs_commit[:12]} of Studio {studio}; {asked}")


def examples():
    return sorted(
        os.path.join("examples", d) for d in os.listdir(os.path.join(ROOT, "examples"))
        if os.path.exists(os.path.join(ROOT, "examples", d, "main.rivet"))
    )


def has_tests(program):
    folder = os.path.join(ROOT, program)
    for name in os.listdir(folder):
        if name.endswith(".rivet"):
            with open(os.path.join(folder, name), encoding="utf-8") as f:
                if re.search(r"^test\(", f.read(), re.M):
                    return True
    return False


def read_tsv():
    rows = {}
    if os.path.exists(TSV):
        with open(TSV, encoding="utf-8") as f:
            for line in f.read().splitlines()[1:]:
                program, date, version, passed, result, last = line.split("\t")
                rows[program] = {"date": date, "version": version, "passed": passed == "yes",
                                 "result": result, "last": last}
    return rows


def write_tsv(rows):
    with open(TSV, "w", encoding="utf-8") as f:
        f.write("program\tdate\tserver\tpassed\tresult\tlast passed on\n")
        for program in sorted(rows):
            r = rows[program]
            f.write(f"{program}\t{r['date']}\t{r['version']}\t{'yes' if r['passed'] else 'no'}"
                    f"\t{r['result']}\t{r['last']}\n")


def main():
    args = sys.argv[1:]
    if any(a not in ("--api", "--api-only") for a in args):
        sys.exit(__doc__)
    today = time.strftime("%Y-%m-%d", time.gmtime())
    lines = []
    failed = False

    version = server_version()
    lines.append(f"Today's server: Roblox {version}; api.txt is of {api_version()}.")

    if "--api" in args or "--api-only" in args:
        if build_of(version) > build_of(api_version()):
            with tempfile.TemporaryDirectory() as work:
                lines.append(move_api(version, work))
            for program in examples():
                checked = rivet("check", program)
                if checked.returncode != 0:
                    failed = True
                    lines.append(f"Breaks: {program} no longer compiles on Roblox {version}:\n"
                                 + checked.stdout + checked.stderr)
        else:
            lines.append(f"api.txt is of {api_version()}, as new as the server's.")
        if "--api-only" in args:
            print("\n".join(lines))
            return 1 if failed else 0

    before = read_tsv()
    rows = dict(before)
    programs = [p for p in examples() if has_tests(p)] + ["tests/cases/kits"]
    for program in programs:
        ran = rivet("test", program, "--roblox")
        tail = (ran.stdout.strip().splitlines() or [""])
        summary = next((l for l in reversed(tail) if SUMMARY.match(l)), "")
        found = SUMMARY.match(summary)
        if not found:
            failed = True
            lines.append(f"{program}: did not run: {(ran.stderr or ran.stdout).strip()[:400]}")
            continue
        total, passed, fails, _, on_roblox, met = found.groups()
        if not on_roblox:
            # No test reaches Roblox: its checks ran off Roblox alone.
            continue
        ok = ran.returncode == 0
        result = f"{passed}, {fails} failed, {on_roblox} on Roblox"
        last = before.get(program, {}).get("last", "")
        if ok:
            last = met
        rows[program] = {"date": today, "version": met, "passed": ok, "result": result, "last": last}
        was = before.get(program)
        if ok:
            lines.append(f"{program}: {result}, on {met}.")
        else:
            failed = True
            fails_named = [l[6:] for l in ran.stdout.splitlines() if l.startswith("FAIL  ")]
            if was and was["passed"] and was["version"] != met:
                lines.append(f"Breaks: {program} passed on Roblox {was['version']} ({was['date']}) "
                             f"and fails on {met}: {'; '.join(fails_named)}")
            else:
                lines.append(f"{program}: {result}, on {met}; failing: {'; '.join(fails_named)}"
                             + (f" (last passed on {last})" if last else ""))
    write_tsv(rows)

    probe = subprocess.run([sys.executable, os.path.join(ROOT, "tests", "standin", "check.py")],
                           cwd=ROOT, capture_output=True, text=True)
    counts = [l for l in probe.stdout.splitlines() if re.search(r"\d+ answers?, \d+ differ", l)]
    lines.append(f"The stand-in's questions on {version}: {'; '.join(counts) or (probe.stderr or 'no answer').strip()[-300:]}")
    if probe.returncode != 0:
        failed = True

    print("\n".join(lines))
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
