#!/usr/bin/env python3
"""Merges pull requests on main as soon as their threads ask.

    python3 tools/land.py 217            merge 217 now, from its thread's checkout
    python3 tools/land.py 217 --dry-run  the same, merging nothing
    python3 tools/land.py 217 --later    put 217 in the queue for land.yml instead
    python3 tools/land.py --queue        the queue, oldest first
    python3 tools/land.py --run          land the queue in batches (land.yml runs this)
    python3 tools/land.py --run --here   the same from this container, in a clone of its own

`land.py 217`, run by the thread on its branch:

1. stops if the pull request's own checks have already failed. It doesn't wait
   for them to finish.
2. merges main in with main's tools/catch-up.py, which settles a conflict in a
   file the compiler writes and writes every such file again, building every
   program and running it at every level. A conflict in a file a person writes
   stops it, for the thread to settle.
3. pushes, and merges (squash) at once. If main moved meanwhile and GitHub
   won't merge, it merges main in again.
4. waits for main's own checks on the merge (tests, release), and if they fail
   says so: the thread fixes forward at once, since main is red for everyone.

The queue (`--later`, the label `land`) is landed by .github/workflows/land.yml
in batches of up to ten: merged into main one after the other, the compiler's
files written again once, then each merged in order, the last leaving main the
tree written. A batch that doesn't build is halved, down to one pull request,
which is sent back with a comment saying why.
"""

import base64
import calendar
import importlib.util
import json
import os
import re
import shutil
import signal
import subprocess
import sys
import tempfile
import threading
import time

LABEL = "land"
ROOT = subprocess.run(
    ["git", "rev-parse", "--show-toplevel"], capture_output=True, text=True, check=True
).stdout.strip()
# The step of tests.yml and release.yml that stopped, before they tested a
# conflicting branch alone, when the branch conflicted with main.
CONFLICT_STEP = "Check out the branch, merged with main"
# A pull request's checks that have not started this long after its head
# was pushed are not waited for.
NO_CHECKS_AFTER = 15 * 60
# The most pull requests a batch takes.
BATCH = 10
# The lander stops taking new batches after this long, and starts itself again.
RUN_FOR = 35 * 60
# A lander whose job GitHub shows running this long is dead: land.yml stops
# it at 50 minutes.
STALE = 55 * 60
# Or whose steps have all ended this long ago: its runner was lost.
ENDED_AGO = 2 * 60
# On a pull request while the lander works on it; a run that finds it there
# when it starts knows the last lander died on it.
LANDING, DIED = "landing", "land-died"
# A check is stopped when the runner has less than this left, memory or disk,
# so that it fails with a reason instead of taking the runner down with it.
LEAST_LEFT = 1 << 30

LANDED, SENT_BACK, WAIT = "landed", "sent back", "waiting"

# The token the lander pushes and calls GitHub with; never in the environment
# of the code it tests.
TOKEN = os.environ.pop("LAND_TOKEN", None)
for name in ("GH_TOKEN", "GITHUB_TOKEN"):
    if TOKEN is None and os.environ.get(name):
        TOKEN = os.environ[name]
CLEAN_ENV = {k: v for k, v in os.environ.items() if k not in ("GH_TOKEN", "GITHUB_TOKEN")}


def say(text):
    print(text, flush=True)


# ---------------------------------------------------------------- GitHub


class ApiError(Exception):
    def __init__(self, status, message):
        super().__init__(f"HTTP {status}: {message}")
        self.status = status
        self.message = message


def api(method, path, body=None):
    env = dict(CLEAN_ENV)
    if TOKEN:
        env["GH_TOKEN"] = TOKEN
    args = ["gh", "api", "-X", method, path, "-H", "Accept: application/vnd.github+json"]
    if body is not None:
        args += ["--input", "-"]
    out = subprocess.run(args, input=json.dumps(body) if body is not None else None,
                         capture_output=True, text=True, env=env)
    if out.returncode != 0:
        m = re.search(r"\(HTTP (\d{3})\)", out.stderr)
        status = int(m.group(1)) if m else 0
        try:
            message = json.loads(out.stdout).get("message", out.stderr.strip())
        except (ValueError, AttributeError):
            message = out.stderr.strip()
        raise ApiError(status, message)
    return json.loads(out.stdout) if out.stdout.strip() else None


def pages(path):
    sep = "&" if "?" in path else "?"
    page = 1
    while True:
        got = api("GET", f"{path}{sep}per_page=100&page={page}")
        items = got.get("workflow_runs", got.get("jobs")) if isinstance(got, dict) else got
        yield from items
        if len(items) < 100:
            return
        page += 1


def repo_name():
    if os.environ.get("GITHUB_REPOSITORY"):
        return os.environ["GITHUB_REPOSITORY"]
    url = git("remote", "get-url", "origin").stdout.strip()
    m = re.search(r"([^/:]+/[^/]+?)(?:\.git)?/?$", url)
    if not m:
        sys.exit(f"Can't tell the repository from origin's url, {url}")
    return m.group(1)


REPO = None


def comment(n, text):
    api("POST", f"repos/{REPO}/issues/{n}/comments", {"body": text})


def label(n, name):
    api("POST", f"repos/{REPO}/issues/{n}/labels", {"labels": [name]})


def unlabel(n, name=LABEL):
    try:
        api("DELETE", f"repos/{REPO}/issues/{n}/labels/{name}")
    except ApiError as e:
        if e.status != 404:
            raise


def labels_of(n):
    return {l["name"] for l in api("GET", f"repos/{REPO}/issues/{n}")["labels"]}


def stamp(text):
    return calendar.timegm(time.strptime(text, "%Y-%m-%dT%H:%M:%SZ"))


def queued():
    """The open pull requests labelled `land`, in the order they were first labelled."""
    out = []
    for issue in pages(f"repos/{REPO}/issues?state=open&labels={LABEL}"):
        if "pull_request" not in issue:
            continue
        n = issue["number"]
        at = ""
        for event in pages(f"repos/{REPO}/issues/{n}/events"):
            if event.get("event") == "labeled" and event.get("label", {}).get("name") == LABEL:
                at = at or event["created_at"]
        out.append((at, n))
    return [n for _, n in sorted(out)]


# ---------------------------------------------------------------- git


def git(*args, check=True, env=None):
    out = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True,
                         env=env or CLEAN_ENV)
    if check and out.returncode != 0:
        raise RuntimeError(f"git {' '.join(args)} failed:\n{out.stderr}")
    return out


def rev(name):
    return git("rev-parse", name).stdout.strip()


def remote_main():
    out = git("ls-remote", "origin", "refs/heads/main").stdout.split()
    return out[0] if out else ""


def push(branch, here, sha="HEAD"):
    if here:
        git("push", "-q", "origin", f"{sha}:refs/heads/{branch}")
        return
    auth = base64.b64encode(f"x-access-token:{TOKEN}".encode()).decode()
    git("-c", f"http.https://github.com/.extraheader=AUTHORIZATION: basic {auth}",
        "push", "-q", f"https://github.com/{REPO}.git", f"{sha}:refs/heads/{branch}")


class Starved(Exception):
    """A check that left the runner too little memory or disk, and was stopped."""


def left():
    """The memory and disk the runner has left, in bytes."""
    memory = None
    try:
        with open("/proc/meminfo") as f:
            for line in f:
                if line.startswith("MemAvailable:"):
                    memory = int(line.split()[1]) * 1024
    except OSError:
        pass
    return memory, shutil.disk_usage(ROOT).free


def run_logged(args, log, env=None):
    """Runs a step of the checks, its output to the log as it goes; True if it passed.
    Stopped, with Starved, if it leaves the runner too little memory or disk."""
    say(f"$ {' '.join(args)}")
    with open(log, "a", encoding="utf-8") as f:
        p = subprocess.Popen(args, cwd=ROOT, env={**CLEAN_ENV, **(env or {})}, stdout=subprocess.PIPE,
                             stderr=subprocess.STDOUT, text=True, errors="replace",
                             start_new_session=True)
        starved = []

        def watch():
            while p.poll() is None:
                memory, disk = left()
                if (memory is not None and memory < LEAST_LEFT) or disk < LEAST_LEFT:
                    starved.append(f"{memory / 2**30:.1f} GB of memory and {disk / 2**30:.1f} GB of disk left"
                                   if memory is not None else f"{disk / 2**30:.1f} GB of disk left")
                    try:
                        os.killpg(p.pid, signal.SIGKILL)
                    except ProcessLookupError:
                        pass
                    return
                time.sleep(1)

        watcher = threading.Thread(target=watch, daemon=True)
        watcher.start()
        for line in p.stdout:
            sys.stdout.write(line)
            sys.stdout.flush()
            f.write(line)
        passed = p.wait() == 0
        watcher.join(timeout=5)
        if starved:
            f.write(f"\nStopped by the lander: {starved[0]}\n")
            raise Starved(starved[0])
        return passed


def listed_after(text, heading):
    """The indented lines tools/catch-up.py prints under a heading."""
    m = re.search(re.escape(heading) + r"[^\n]*\n((?:  \S[^\n]*\n?)+)", text)
    return [l.strip() for l in m.group(1).splitlines() if l.strip()] if m else []


def tail(log, n=60):
    lines = open(log, encoding="utf-8", errors="replace").read().splitlines()
    return "\n".join(lines[-n:])


# ---------------------------------------------------------------- one pull request


def checks_of(sha, pushed_at):
    """WAIT while the head's checks run; else None if they passed, or why not."""
    latest = {}
    for run in pages(f"repos/{REPO}/actions/runs?head_sha={sha}"):
        if run.get("event") not in ("pull_request", "push"):
            continue
        name = run["name"]
        if name not in latest or run["run_number"] > latest[name]["run_number"]:
            latest[name] = run
    if not latest:
        return WAIT if time.time() - pushed_at < NO_CHECKS_AFTER else None
    for name, run in sorted(latest.items()):
        if run["status"] != "completed":
            return WAIT
    failed = []
    for name, run in sorted(latest.items()):
        if run["conclusion"] in ("success", "skipped", "neutral"):
            continue
        if run["conclusion"] == "failure":
            bad = [j for j in pages(f"repos/{REPO}/actions/runs/{run['id']}/jobs")
                   if j["conclusion"] == "failure"]
            if bad and all(any(s["name"] == CONFLICT_STEP and s["conclusion"] == "failure"
                               for s in j["steps"]) for j in bad):
                continue  # it stopped on a conflict with main, which the lander settles
        failed.append(f"[{name}]({run['html_url']}) {run['conclusion']}")
    return "its own checks failed: " + ", ".join(failed) if failed else None


def message_of(n, title):
    """The squash commit's message: each commit's body, trailers once at the end."""
    bodies, trailers = [], []
    commits = [c for c in pages(f"repos/{REPO}/pulls/{n}/commits") if len(c["parents"]) < 2]
    for c in commits:
        lines = c["commit"]["message"].strip().splitlines()
        subject, rest = lines[0], lines[1:]
        end = len(rest)
        while end > 0 and (re.match(r"^[A-Za-z][A-Za-z-]*: \S", rest[end - 1]) or not rest[end - 1].strip()):
            end -= 1
        for t in rest[end:]:
            if t.strip() and t.strip() not in trailers:
                trailers.append(t.strip())
        body = "\n".join(rest[:end]).strip()
        if len(commits) == 1:
            bodies.append(body)
        else:
            bodies.append(f"* {subject}" + (f"\n\n{body}" if body else ""))
    text = "\n\n".join(b for b in bodies if b)
    if trailers:
        text = (text + "\n\n" if text else "") + "\n".join(trailers)
    return text


def send_back(n, why, log=None, dry=False):
    say(f"#{n}: not landed: {why}")
    if dry:
        return SENT_BACK
    text = f"Not landed: {why}"
    if log:
        text += f"\n\n<details><summary>The last lines</summary>\n\n```\n{tail(log)}\n```\n</details>"
    text += f"\n\nFix it, push, and put it back in the queue: `python3 tools/land.py {n}`"
    comment(n, text)
    unlabel(n)
    unlabel(n, DIED)
    return SENT_BACK


def attempt(n, tools, here=False, dry=False):
    pr = api("GET", f"repos/{REPO}/pulls/{n}")
    if pr["state"] != "open":
        say(f"#{n} is {'merged' if pr.get('merged_at') else 'closed'}; out of the queue")
        if not dry:
            unlabel(n)
        return SENT_BACK
    if pr["base"]["ref"] != "main":
        return send_back(n, f"it is based on `{pr['base']['ref']}`; only pull requests into main land", dry=dry)
    if (pr["head"]["repo"] or {}).get("full_name") != REPO:
        return send_back(n, "its branch is not in this repository", dry=dry)
    branch, head = pr["head"]["ref"], pr["head"]["sha"]
    say(f"\n== #{n} {pr['title']} ({branch} at {head[:10]})")

    # As in a batch: its own checks are not waited for, only a failure already seen sends it back.
    checks = checks_of(head, 0)
    if checks not in (None, WAIT):
        return send_back(n, checks, dry=dry)

    if here:
        # A thread's own checkout: nothing in it is thrown away.
        if git("status", "--porcelain", "--untracked-files=no").stdout.strip():
            sys.exit("Commit or stash your changes first.")
        if rev("HEAD") != head:
            sys.exit(f"Push your branch first: HEAD is not {branch}'s head on GitHub, {head[:10]}.")
    marked = not (here or dry)
    if marked:
        label(n, LANDING)
    try:
        return merged(n, pr, branch, head, tools, here, dry)
    except Starved as e:
        return send_back(n, f"merged with main, its checks nearly used up the runner ({e}), so the lander "
                            "stopped them before they took the runner down. Run `sh tools/check.sh` yourself "
                            "and watch what it takes", dry=dry)
    finally:
        if marked:
            unlabel(n, LANDING)


def merged(n, pr, branch, head, tools, here, dry):
    """Main merged in, every check, and the merge: LANDED, SENT_BACK or WAIT."""
    for tries in range(3):
        log = os.path.join(tempfile.mkdtemp(prefix="land-"), "log")
        if not here:
            git("merge", "--abort", check=False)
            git("reset", "-q", "--hard")
            git("clean", "-fdq")
            if tries:
                again = api("GET", f"repos/{REPO}/pulls/{n}")
                if again["state"] != "open":
                    say(f"#{n} is {'merged' if again.get('merged_at') else 'closed'}; out of the queue")
                    if not dry:
                        unlabel(n)
                    return SENT_BACK
            git("fetch", "-q", "origin", f"+refs/heads/{branch}:refs/remotes/origin/{branch}")
            if rev(f"origin/{branch}") != head:
                say(f"#{n}: its branch moved; its new head's checks come first")
                return WAIT
            git("checkout", "-q", "-B", f"land-{n}", head)

        # Main merged in, the files the compiler writes written again.
        if not run_logged([sys.executable, os.path.join(tools, "catch-up.py"), "--no-test"], log):
            text = open(log, encoding="utf-8", errors="replace").read()
            files = listed_after(text, "These conflict, and need you") or listed_after(text, "These still hold conflict markers")
            if files:
                listed = "\n".join(f"- `{f}`" for f in files)
                return send_back(n, f"it conflicts with main in files a person writes:\n\n{listed}\n\n"
                                    "Merge main with `python3 tools/catch-up.py`, settle these", dry=dry)
            return send_back(n, "merged with main, the files the compiler writes don't build again", log, dry)
        text = open(log, encoding="utf-8", errors="replace").read()
        # What a program prints or reports, different from both sides: worth a
        # look. Luau and site/pages.json that differ hold both sides' changes.
        neither = [p for p in listed_after(text, "Expected files neither side had")
                   if p.endswith((".out", ".err", ".tests", ".warn"))]
        merged_main = rev("origin/main")

        # Every check, on the merge.
        if not run_logged(["sh", "tools/check.sh"], log):
            return send_back(n, f"merged with main ({merged_main[:10]}), `sh tools/check.sh` fails", log, dry)
        merged_main = rev("origin/main")  # check.sh merges main again if it moved meanwhile
        if git("merge-base", "--is-ancestor", merged_main, "HEAD", check=False).returncode != 0:
            continue
        if remote_main() != merged_main:
            say(f"#{n}: main moved while its checks ran; merging it again")
            continue
        now = api("GET", f"repos/{REPO}/pulls/{n}")
        if now["head"]["sha"] != head or now["state"] != "open":
            say(f"#{n}: its branch moved while its checks ran")
            return WAIT

        # GitHub's squash merges the head with main itself. Where that plain
        # merge is the tree the checks passed on, the head lands as it is;
        # else the merge tested here goes on the branch first.
        plain = git("merge-tree", "--write-tree", merged_main, head, check=False)
        as_is = plain.returncode == 0 and plain.stdout.split()[0] == rev("HEAD^{tree}")
        landing = head if as_is else rev("HEAD")
        if dry:
            how = "as it is" if as_is else f"after pushing {landing[:10]} to {branch}"
            say(f"#{n}: would merge it {how}, on main {merged_main[:10]}")
            return LANDED
        if landing != head:
            try:
                push(branch, here)
            except RuntimeError as e:
                if "workflow" in str(e):
                    return send_back(n, "main changed a workflow since this branch began, and the lander may not "
                                        "push a workflow; merge main yourself with `python3 tools/catch-up.py` and push")
                raise
        if now["draft"]:
            subprocess.run(["gh", "pr", "ready", str(n), "--repo", REPO], env={**CLEAN_ENV, "GH_TOKEN": TOKEN or ""},
                           capture_output=True)
        body = {"merge_method": "squash", "sha": landing, "commit_title": f"{pr['title']} (#{n})",
                "commit_message": message_of(n, pr["title"])}
        for wait in (0, 3, 6, 12, 24, 48):
            time.sleep(wait)
            try:
                done = api("PUT", f"repos/{REPO}/pulls/{n}/merge", body)
                break
            except ApiError as e:
                if e.status == 409:
                    say(f"#{n}: its branch moved as it merged")
                    return WAIT
                if e.status != 405 or wait == 48:
                    return send_back(n, f"GitHub would not merge it: {e.message}", dry=dry)
        note = f"Landed as {done['sha'][:10]}: main {merged_main[:10]} merged in, and `sh tools/check.sh` passed."
        if neither:
            note += ("\n\nWhat these programs print came out different from both sides; read their diff "
                     f"(`git show {done['sha'][:10]} -- <file>`):\n\n" + "\n".join(f"- `{p}`" for p in neither))
        comment(n, note)
        unlabel(n)
        unlabel(n, DIED)
        say(f"#{n}: landed as {done['sha'][:10]}")
        return LANDED
    say(f"#{n}: main moved three times while its checks ran; it stays in the queue")
    return WAIT


# ---------------------------------------------------------------- a batch


def load_catch_up(tools):
    """tools/catch-up.py as a module: how it settles a conflict, and what the compiler writes."""
    spec = importlib.util.spec_from_file_location("catch_up", os.path.join(tools, "catch-up.py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


def lines_of(*args):
    return [l for l in git(*args).stdout.splitlines() if l]


def takeable(n, dry=False):
    """The pull request, if a batch can take it now; else SENT_BACK, once it is sent back."""
    pr = api("GET", f"repos/{REPO}/pulls/{n}")
    if pr["state"] != "open":
        say(f"#{n} is {'merged' if pr.get('merged_at') else 'closed'}; out of the queue")
        if not dry:
            unlabel(n)
        return SENT_BACK
    if pr["base"]["ref"] != "main":
        return send_back(n, f"it is based on `{pr['base']['ref']}`; only pull requests into main land", dry=dry)
    if (pr["head"]["repo"] or {}).get("full_name") != REPO:
        return send_back(n, "its branch is not in this repository", dry=dry)
    # Its own checks are not waited for: tools/check.sh runs on the batch, and
    # main's own runs follow every landing. Only a failure already seen sends it back.
    checks = checks_of(pr["head"]["sha"], 0)
    if checks not in (None, WAIT):
        return send_back(n, checks, dry=dry)
    return pr


def stack(batch, catch, dry=False):
    """Main with each pull request merged in, one after the other.
    Gives main, [(n, pr, head, its merge)], and those that wait for the next batch."""
    git("merge", "--abort", check=False)
    git("reset", "-q", "--hard")
    git("clean", "-fdq")
    git("fetch", "-q", "origin", "+refs/heads/main:refs/remotes/origin/main")
    base = rev("origin/main")
    git("checkout", "-q", "--detach", base)
    stacked, later, renaming = [], [], False
    for n, pr in batch:
        if len(stacked) == BATCH:
            break
        branch, head = pr["head"]["ref"], pr["head"]["sha"]
        git("fetch", "-q", "origin", f"+refs/heads/{branch}:refs/remotes/origin/{branch}")
        if rev(f"origin/{branch}") != head:
            say(f"#{n}: its branch moved; the next batch takes it")
            later.append(n)
            continue
        # Across the rename to Anvil (tools/catch-up.py): a branch that
        # began before it goes back to its thread to be brought through; the
        # rename's own branch lands alone, merged with main renamed.
        if catch.renamed("HEAD") and not catch.renamed(head):
            if renaming:
                say(f"#{n}: began before the rename landing in this batch; the next batch takes it")
                later.append(n)
            else:
                send_back(n, "main took the name Anvil since this branch began. Bring the branch through "
                             "with main's catch-up, which renames it too, then push and land it again:\n\n"
                             "```sh\ngit fetch origin main && git show origin/main:tools/catch-up.py > "
                             "/tmp/catch-up.py && python3 /tmp/catch-up.py\n```", dry=dry)
            continue
        if catch.renamed(head) and not catch.renamed("HEAD"):
            if stacked:
                say(f"#{n} is the rename to Anvil and lands alone; the next batch takes it")
                later.append(n)
                continue
            say(f"#{n} is the rename to Anvil: main, renamed by its tools/rename-anvil.py, merged in first")
            git("checkout", "-q", "--detach", catch.renamed_main("HEAD", head))
            renaming = True
        git("merge", "--no-ff", "--no-commit", head, check=False)
        if git("rev-parse", "-q", "--verify", "MERGE_HEAD", check=False).returncode != 0:
            if git("merge-base", "--is-ancestor", head, "HEAD", check=False).returncode == 0:
                say(f"#{n}: already in main")
                stacked.append((n, pr, head, rev("HEAD")))
                continue
            raise RuntimeError(f"git merge of #{n} did not start:\n{git('status').stdout}")
        unmerged = lines_of("diff", "--name-only", "--diff-filter=U")
        left = [p for p in unmerged if not catch.settle(p)]
        if left:
            git("merge", "--abort")
            alone = git("merge-tree", "--write-tree", "--name-only", base, head, check=False)
            names = alone.stdout.split("\n\n")[0].splitlines()[1:] if alone.returncode == 1 else []
            mine = [p for p in names if not catch.made(p) and p != "decisions.md"]
            if mine:
                listed = "\n".join(f"- `{p}`" for p in mine)
                send_back(n, f"it conflicts with main in files a person writes:\n\n{listed}\n\n"
                             "Merge main with `python3 tools/catch-up.py`, settle these", dry=dry)
            else:
                say(f"#{n}: conflicts with one before it in this batch ({', '.join(left)}); the next batch takes it")
                later.append(n)
            continue
        git("commit", "-q", "--no-verify", "-m", f"#{n} merged in")
        say(f"#{n}: merged in ({pr['title']})")
        stacked.append((n, pr, head, rev("HEAD")))
    return base, stacked, later


def written_again(catch, log):
    """Every file the compiler writes, written again from the whole batch, as one commit.
    False if the batch doesn't build."""
    for name in catch.move_late_decisions():
        say(f"Moved into its own file: {name}")
    if not run_logged(["cargo", "test", "-q", "--manifest-path", "compiler/Cargo.toml",
                       *[a for t in catch.WRITERS for a in ("--test", t)]], log,
                      {**catch.ACCEPT, **catch.luau_env()}):
        return False
    git("add", "-A", "--", *[p for p in catch.MADE_DIRS if os.path.exists(os.path.join(ROOT, p))])
    if git("diff", "--cached", "--quiet", check=False).returncode != 0:
        git("commit", "-q", "--no-verify", "-m", "The files the compiler writes, written again")
    return True


def changed_from_all(before, heads, base):
    """What a program prints or reports that came out different from main and from
    every pull request of the batch: worth a look."""
    out = []
    for p in lines_of("diff", "--name-only", before, "HEAD"):
        if not p.endswith((".out", ".err", ".tests", ".warn")):
            continue
        now = git("rev-parse", f"HEAD:{p}", check=False).stdout.strip()
        if all(git("rev-parse", f"{c}:{p}", check=False).stdout.strip() != now for c in [base, *heads]):
            out.append(p)
    return out


def try_batch(batch, catch, here, dry):
    """Lands a batch: ([landed], None), or ([], (the pull requests it tried, log)) if the checks fail."""
    base, stacked, _ = stack(batch, catch, dry)
    if not stacked:
        return [], None
    log = os.path.join(tempfile.mkdtemp(prefix="land-"), "log")
    numbers = [n for n, *_ in stacked]
    say(f"\n== The batch: {', '.join(f'#{n}' for n in numbers)} on main {base[:10]}")
    marked = not (here or dry)
    if marked:
        for n in numbers:
            label(n, LANDING)
    try:
        before = rev("HEAD")
        if not written_again(catch, log):
            say("The batch doesn't build, or its tests fail with RIVET_ACCEPT=1")
            return [], (stacked, log)
        # The rest of the checks run on main after the merge (tests.yml), as for a
        # pull request landed by its thread: writing the files again has built
        # every program and run it at every level.
    except Starved as e:
        with open(log, "a", encoding="utf-8") as f:
            f.write(f"\nThe checks nearly used up the runner ({e}), so the lander stopped them.\n")
        return [], (stacked, log)
    finally:
        if marked:
            for n in numbers:
                unlabel(n, LANDING)
    if rev("origin/main") != base or remote_main() != base:
        say("Main moved while the checks ran; the next batch takes these")
        return [], None
    final = rev("HEAD^{tree}")
    neither = changed_from_all(before, [h for _, _, h, _ in stacked], base)
    landed, parent = [], base
    for i, (n, pr, head, merge) in enumerate(stacked):
        tree = final if i == len(stacked) - 1 else rev(f"{merge}^{{tree}}")
        if remote_main() != parent:
            say(f"Main moved; #{n} and those after it wait for the next batch")
            break
        now = api("GET", f"repos/{REPO}/pulls/{n}")
        if now["head"]["sha"] != head or now["state"] != "open":
            say(f"#{n}: its branch moved while the checks ran; it and those after it wait for the next batch")
            break
        # Main with this one and those before it merged in. Where GitHub's own
        # merge of the head is that tree, the head lands as it is; else the
        # tree goes on the branch first, as a merge of main and the head.
        plain = git("merge-tree", "--write-tree", parent, head, check=False)
        if plain.returncode == 0 and plain.stdout.split()[0] == tree:
            landing = head
        else:
            landing = git("commit-tree", tree, "-p", parent, "-p", head,
                          "-m", "Main merged in, with the pull requests landing before this one").stdout.strip()
        if dry:
            how = "as it is" if landing == head else f"after pushing {landing[:10]} to {pr['head']['ref']}"
            say(f"#{n}: would land {how}")
            landed.append(n)
            continue
        if landing != head:
            try:
                push(pr["head"]["ref"], here, landing)
            except RuntimeError as e:
                if "workflow" in str(e):
                    send_back(n, "main changed a workflow since this branch began, and the lander may not "
                                 "push a workflow; merge main yourself with `python3 tools/catch-up.py` and push")
                else:
                    say(f"#{n}: couldn't push to its branch: {e}")
                break
        if now["draft"]:
            subprocess.run(["gh", "pr", "ready", str(n), "--repo", REPO],
                           env={**CLEAN_ENV, "GH_TOKEN": TOKEN or ""}, capture_output=True)
        body = {"merge_method": "squash", "sha": landing, "commit_title": f"{pr['title']} (#{n})",
                "commit_message": message_of(n, pr["title"])}
        done = None
        for wait in (0, 3, 6, 12, 24):
            time.sleep(wait)
            try:
                done = api("PUT", f"repos/{REPO}/pulls/{n}/merge", body)
                break
            except ApiError as e:
                if e.status == 409:
                    say(f"#{n}: its branch moved as it merged; it and those after it wait for the next batch")
                    break
                if e.status != 405 or wait == 24:
                    send_back(n, f"GitHub would not merge it: {e.message}")
                    break
        if not done:
            break
        others = [f"#{m}" for m in numbers if m != n]
        note = f"Landed as {done['sha'][:10]}: main {base[:10]} merged in"
        note += f", tested together with {', '.join(others)}" if others else ""
        note += ", and `sh tools/check.sh` passed."
        if neither and i == len(stacked) - 1:
            note += ("\n\nWhat these programs print came out different from main and from every pull request "
                     f"of the batch; read their diff (`git show {done['sha'][:10]} -- <file>`):\n\n"
                     + "\n".join(f"- `{p}`" for p in neither))
        comment(n, note)
        unlabel(n)
        unlabel(n, DIED)
        say(f"#{n}: landed as {done['sha'][:10]}")
        landed.append(n)
        parent = done["sha"]
        git("fetch", "-q", "origin", "+refs/heads/main:refs/remotes/origin/main")
        if rev("origin/main") == parent and rev(f"{parent}^{{tree}}") != tree:
            say(f"#{n} landed as {parent[:10]}, but that is not the tree it was to be; the batch stops here")
            break
    return landed, None


def run_batches(here=False, dry=False):
    """Lands the queue a batch at a time, until it is empty or nothing more can land."""
    if git("status", "--porcelain").stdout.strip():
        sys.exit("Run this in a clone of its own, with nothing changed: it checks out each batch there.")
    tools = tempfile.mkdtemp(prefix="land-tools-")
    shutil.copy(os.path.join(ROOT, "tools", "catch-up.py"), tools)  # main's, not a branch's
    catch = load_catch_up(tools)
    if not git("config", "user.email", check=False).stdout.strip():
        git("config", "user.name", "github-actions[bot]")
        git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
    start, landed, settled, stumbled = time.time(), [], set(), 0
    if not (here or dry):
        for n in queued():
            marks = labels_of(n)
            if LANDING not in marks:
                continue
            unlabel(n, LANDING)
            if DIED in marks:
                send_back(n, "the lander's runner stopped twice while landing it, the second time with it "
                             "alone. GitHub gave no reason; a test that needs more memory or disk than a runner "
                             "has (16 GB, 14 GB) is the likeliest, so run `sh tools/check.sh` yourself and "
                             "watch what it takes")
            else:
                say(f"#{n}: the last lander's runner stopped while landing it; it goes alone next")
                label(n, DIED)
    while True:
        if time.time() - start > RUN_FOR and not dry:
            say("Run long enough; starting again for the rest.")
            api("POST", f"repos/{REPO}/actions/workflows/land.yml/dispatches", {"ref": "main"})
            break
        line = [n for n in queued() if n not in settled]
        if not line:
            say("The queue is empty.")
            break
        say("The queue: " + ", ".join(f"#{n}" for n in line))
        batch = []
        try:
            for n in line:
                pr = takeable(n, dry)
                if pr == SENT_BACK:
                    settled.add(n)
                    continue
                if DIED in {l["name"] for l in pr["labels"]}:
                    # Its runner died under it once: alone, so it takes no one with it.
                    if not batch:
                        batch = [(n, pr)]
                        break
                    continue
                # More than a batch: those that conflict drop out as it is merged.
                batch.append((n, pr))
                if len(batch) == 3 * BATCH:
                    break
            if not batch:
                break
            # On a failure, the first half; down to one, which goes back. Once a
            # half passes and lands, the rest still fails on the main it left,
            # so the halving goes on in the rest without checking it whole.
            bad = None
            while batch:
                done, failed = try_batch(batch, catch, here, dry)
                landed += done
                settled.update(done)
                if failed:
                    tried, log = failed
                    bad, bad_log = [(n, pr) for n, pr, *_ in tried], log
                    if len(bad) == 1:
                        n = bad[0][0]
                        send_back(n, f"merged with main ({rev('origin/main')[:10]}), `sh tools/check.sh` fails",
                                  log, dry)
                        settled.add(n)
                        break
                elif bad is None or dry or set(done) != {n for n, _ in batch}:
                    break
                else:
                    passed = [f"#{n}" for n in done]
                    bad = [(n, pr) for n, pr in bad if n not in done]
                    if len(bad) == 1:
                        n = bad[0][0]
                        send_back(n, f"`sh tools/check.sh` failed on it merged with main and {', '.join(passed)}, "
                                     "which passed without it and landed; the last lines are from that failure",
                                  bad_log)
                        settled.add(n)
                        break
                batch = bad[:len(bad) // 2]
                say(f"The checks fail on {', '.join(f'#{n}' for n, _ in bad)}; "
                    f"trying {', '.join(f'#{n}' for n, _ in batch)}")
        except (ApiError, RuntimeError) as e:
            # Something not the pull requests' doing: twice, and the lander stops until the next run.
            stumbled += 1
            say(f"The lander stumbled: {e}")
            if stumbled >= 2:
                break
            continue
        if dry:
            break
    if landed and not dry and not here:
        # A merge by the lander's token starts no workflow by itself: main's own runs, started here.
        for workflow in ("tests.yml", "release.yml"):
            try:
                api("POST", f"repos/{REPO}/actions/workflows/{workflow}/dispatches", {"ref": "main"})
            except ApiError as e:
                say(f"Couldn't start {workflow} on main: {e}")
    say(f"Landed: {', '.join(f'#{n}' for n in landed) or 'none'}")
    return 0


# ---------------------------------------------------------------- now, by its thread


def main_checks(sha, wait=15 * 60):
    """Waits for main's own checks on a merge: None if they passed, else what failed."""
    deadline = time.time() + wait
    while time.time() < deadline:
        runs = [r for r in pages(f"repos/{REPO}/actions/runs?head_sha={sha}")
                if r["name"] in ("tests", "release") and r["event"] in ("push", "workflow_dispatch")]
        names = {r["name"] for r in runs}
        if names >= {"tests", "release"} and all(r["status"] == "completed" for r in runs):
            bad = [f"{r['name']}: {r['html_url']}" for r in runs
                   if r["conclusion"] not in ("success", "skipped", "neutral")]
            return "\n".join(bad) or None
        time.sleep(20)
    return f"still running after {wait // 60} minutes: https://github.com/{REPO}/commits/{sha}"


def land_now(n, dry=False):
    """Merges pull request n now, from its thread's checkout: main merged in, the
    files the compiler writes written again, pushed, merged. Then waits for
    main's own checks on the merge, and says to fix forward if they fail."""
    pr = api("GET", f"repos/{REPO}/pulls/{n}")
    if pr["state"] != "open":
        sys.exit(f"#{n} is {'merged' if pr.get('merged_at') else 'closed'}.")
    if pr["base"]["ref"] != "main":
        sys.exit(f"#{n} is based on {pr['base']['ref']}; only pull requests into main land.")
    branch, head = pr["head"]["ref"], pr["head"]["sha"]
    if git("status", "--porcelain", "--untracked-files=no").stdout.strip():
        sys.exit("Commit or stash your changes first.")
    if rev("HEAD") != head:
        sys.exit(f"Check out {branch} at its head on GitHub, {head[:10]}, and run this there.")
    checks = checks_of(head, 0)
    if checks not in (None, WAIT):
        sys.exit(f"#{n}: {checks}. Fix them first.")
    tools = tempfile.mkdtemp(prefix="land-tools-")
    for tries in range(6):
        git("fetch", "-q", "origin", "+refs/heads/main:refs/remotes/origin/main")
        if git("merge-base", "--is-ancestor", "origin/main", "HEAD", check=False).returncode != 0:
            # main's catch-up, never a branch's older one
            with open(os.path.join(tools, "catch-up.py"), "w") as f:
                f.write(git("show", "origin/main:tools/catch-up.py").stdout)
            say(f"$ catch-up.py --no-test   (main {rev('origin/main')[:10]})")
            out = subprocess.run([sys.executable, os.path.join(tools, "catch-up.py"), "--no-test"],
                                 cwd=ROOT, env=CLEAN_ENV)
            if out.returncode != 0:
                sys.exit(f"#{n}: merging main needs you (above). Fix it, commit, push, and run this again.")
            if not dry:
                push(branch, True)
        head = rev("HEAD")
        if dry:
            say(f"#{n}: would merge {head[:10]} on main {rev('origin/main')[:10]}")
            return 0
        body = {"merge_method": "squash", "sha": head, "commit_title": f"{pr['title']} (#{n})",
                "commit_message": message_of(n, pr["title"])}
        try:
            done = api("PUT", f"repos/{REPO}/pulls/{n}/merge", body)
            break
        except ApiError as e:
            if e.status == 409:
                sys.exit(f"#{n}: its branch on GitHub is no longer {head[:10]}; pull it and run this again.")
            if e.status != 405:
                raise
            say(f"#{n}: GitHub won't merge it yet ({e.message}); main moved, merging it again")
            time.sleep(3)
    else:
        sys.exit(f"#{n}: main moved six times as it merged; run this again.")
    sha = done["sha"]
    say(f"#{n}: merged as {sha[:10]}")
    unlabel(n)
    unlabel(n, LANDING)
    unlabel(n, DIED)
    say("Waiting for main's own checks on it (tests, release)...")
    failed = main_checks(sha)
    if failed:
        say(f"\nMain's checks fail on your merge:\n{failed}\n\nFix forward now: a pull request "
            "with the fix, landed the same way. Main stays red for every thread until then.")
        return 1
    say("Main's checks pass on it.")
    return 0


# ---------------------------------------------------------------- the commands


def run(only=None, here=False, dry=False):
    """Lands each pull request in the queue that is ready, until none is."""
    tools = tempfile.mkdtemp(prefix="land-tools-")
    shutil.copy(os.path.join(ROOT, "tools", "catch-up.py"), tools)  # main's, not a branch's
    if not git("config", "user.email", check=False).stdout.strip():
        git("config", "user.name", "github-actions[bot]")
        git("config", "user.email", "41898282+github-actions[bot]@users.noreply.github.com")
    start, landed, errors, settled = time.time(), [], {}, set()
    if not (here or dry or only):
        for n in queued():
            marks = labels_of(n)
            if LANDING not in marks:
                continue
            unlabel(n, LANDING)
            if DIED in marks:
                send_back(n, "the lander's runner stopped twice while landing it. GitHub gave no reason; "
                             "a test that needs more memory or disk than a runner has (16 GB, 14 GB) is the "
                             "likeliest, so run `sh tools/check.sh` yourself and watch what it takes")
            else:
                say(f"#{n}: the last lander's runner stopped while landing it; trying once more")
                label(n, DIED)
    while True:
        todo = [only] if only else [n for n in queued() if n not in settled]
        if not todo:
            say("The queue is empty.")
            break
        say("The queue: " + ", ".join(f"#{n}" for n in todo))
        moved = False
        for n in todo:
            try:
                result = attempt(n, tools, here=here, dry=dry)
            except (ApiError, RuntimeError) as e:
                # Something not the pull request's doing: once, it waits for the next run;
                # twice, it goes back to its thread with the error.
                errors[n] = errors.get(n, 0) + 1
                say(f"#{n}: the lander stumbled: {e}")
                if errors[n] < 2 or dry:
                    result = WAIT
                else:
                    result = send_back(n, f"the lander stumbled twice on it:\n\n```\n{e}\n```", dry=dry)
            if result == LANDED:
                landed.append(n)
            if result != WAIT:
                settled.add(n)
                moved = True
                break
        if only or not moved:
            break
        if time.time() - start > RUN_FOR and not dry:
            say("Run long enough; starting again for the rest.")
            api("POST", f"repos/{REPO}/actions/workflows/land.yml/dispatches", {"ref": "main"})
            break
    if landed and not dry and not here:
        # A merge by the lander's token starts no workflow by itself: main's own runs, started here.
        for workflow in ("tests.yml", "release.yml"):
            try:
                api("POST", f"repos/{REPO}/actions/workflows/{workflow}/dispatches", {"ref": "main"})
            except ApiError as e:
                say(f"Couldn't start {workflow} on main: {e}")
    say(f"Landed: {', '.join(f'#{n}' for n in landed) or 'none'}")
    return 0


def dead_landers():
    """Lander runs GitHub shows running whose runner is gone."""
    me = os.environ.get("GITHUB_RUN_ID", "")
    now, dead = time.time(), []
    for run in pages(f"repos/{REPO}/actions/workflows/land.yml/runs?status=in_progress"):
        if str(run["id"]) == me:
            continue
        for job in pages(f"repos/{REPO}/actions/runs/{run['id']}/jobs"):
            if job["name"] != "land" or job["status"] != "in_progress" or not job.get("started_at"):
                continue
            steps = job.get("steps") or []
            ended = [stamp(s["completed_at"]) for s in steps if s.get("completed_at")]
            all_ended = steps and len(ended) == len(steps)
            if (all_ended and now - max(ended) > ENDED_AGO) or now - stamp(job["started_at"]) > STALE:
                dead.append(run["id"])
    return dead


def lock():
    """For land.yml: the lock a lander takes, past any dead one, and the queue's length."""
    dead = dead_landers()
    for run_id in dead:
        print(f"Run {run_id} is dead: its runner is gone, but GitHub shows it running.", file=sys.stderr)
        for how in ("cancel", "force-cancel"):
            try:
                api("POST", f"repos/{REPO}/actions/runs/{run_id}/{how}")
            except ApiError as e:
                print(f"  {how}: {e}", file=sys.stderr)
    line = queued()
    print(f"The queue: {', '.join(f'#{n}' for n in line) or 'empty'}", file=sys.stderr)
    print(f"name=land-{max(dead)}" if dead else "name=land")
    print(f"count={len(line)}")
    return 0


def enqueue(n):
    pr = api("GET", f"repos/{REPO}/pulls/{n}")
    if pr["state"] != "open":
        sys.exit(f"#{n} is {pr['state']}.")
    api("POST", f"repos/{REPO}/issues/{n}/labels", {"labels": [LABEL]})
    api("POST", f"repos/{REPO}/actions/workflows/land.yml/dispatches", {"ref": "main"})
    say(f"#{n} is in the queue. The lander merges it into main with up to nine others, writes the\n"
        "compiler's files again, runs tools/check.sh once on them, and lands each, or comments why not.\n"
        f"https://github.com/{REPO}/pull/{n}\n"
        f"https://github.com/{REPO}/actions/workflows/land.yml")
    return 0


def main():
    global REPO
    args = sys.argv[1:]
    REPO = repo_name()
    dry = "--dry-run" in args
    here = "--here" in args
    numbers = [int(a) for a in args if a.isdigit()]
    if "--only" in args:
        numbers = [int(args[args.index("--only") + 1])]
    if "--lock" in args:
        return lock()
    if "--queue" in args:
        for n in queued():
            pr = api("GET", f"repos/{REPO}/pulls/{n}")
            say(f"#{n}  {pr['title']}")
        return 0
    if "--run" in args:
        if numbers:
            return run(only=numbers[0], dry=dry)
        return run_batches(here=here, dry=dry)
    if len(numbers) == 1 and "--later" in args:
        return enqueue(numbers[0])
    if len(numbers) == 1:
        return land_now(numbers[0], dry=dry)
    sys.exit(__doc__)


if __name__ == "__main__":
    sys.exit(main())
