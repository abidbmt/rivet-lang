#!/usr/bin/env python3
"""Lands pull requests on main one at a time, each tested as it lands.

    python3 tools/land.py 217            put pull request 217 in the queue (a thread runs this)
    python3 tools/land.py --queue        the queue, oldest first
    python3 tools/land.py --run          land every pull request in the queue (land.yml runs this)
    python3 tools/land.py --run --only 217 --dry-run
                                         the same for 217 alone, pushing and merging nothing
    python3 tools/land.py 217 --here     land 217 from this container, when the lander can't run

The queue is the open pull requests labelled `land`, oldest label first. For
each, the lander:

1. waits for the pull request's own checks on its head. One that fails sends
   it back, except a check that stopped because the branch conflicts with
   main: that conflict is the lander's to settle.
2. merges main into it with tools/catch-up.py, which writes every file the
   compiler writes again from the merged code. Any other conflict sends it
   back.
3. runs `sh tools/check.sh` on the merge. A failure sends it back.
4. merges the pull request (squash) if main is still the main it merged; if
   main moved, it goes back to 2. Where GitHub's own merge of the branch
   would not be the tree the checks passed on (a conflict settled, a file
   written again), the merge goes on the branch first.

Sending back is a comment on the pull request saying why, and the label taken
off; a thread subscribed to its pull request wakes on the comment. Only the
lander merges, so main is always a tree the checks passed on.
"""

import base64
import calendar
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
# The lander stops taking new pull requests after this long, and starts itself again.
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
    """The open pull requests labelled `land`, oldest label first."""
    out = []
    for issue in pages(f"repos/{REPO}/issues?state=open&labels={LABEL}"):
        if "pull_request" not in issue:
            continue
        n = issue["number"]
        at = ""
        for event in pages(f"repos/{REPO}/issues/{n}/events"):
            if event.get("event") == "labeled" and event.get("label", {}).get("name") == LABEL:
                at = event["created_at"]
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


def push(branch, here):
    if here:
        git("push", "-q", "origin", f"HEAD:refs/heads/{branch}")
        return
    auth = base64.b64encode(f"x-access-token:{TOKEN}".encode()).decode()
    git("-c", f"http.https://github.com/.extraheader=AUTHORIZATION: basic {auth}",
        "push", "-q", f"https://github.com/{REPO}.git", f"HEAD:refs/heads/{branch}")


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


def run_logged(args, log):
    """Runs a step of the checks, its output to the log as it goes; True if it passed.
    Stopped, with Starved, if it leaves the runner too little memory or disk."""
    say(f"$ {' '.join(args)}")
    with open(log, "a", encoding="utf-8") as f:
        p = subprocess.Popen(args, cwd=ROOT, env=CLEAN_ENV, stdout=subprocess.PIPE,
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

    commit = api("GET", f"repos/{REPO}/commits/{head}")
    pushed = stamp(commit["commit"]["committer"]["date"])
    checks = checks_of(head, pushed)
    if checks == WAIT:
        say(f"#{n}: its checks are still running")
        return WAIT
    if checks:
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
    say(f"#{n} is in the queue. The lander waits for its checks, merges main in, writes the\n"
        "compiler's files again, runs tools/check.sh, and merges it, or comments on it why not.\n"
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
        return run(only=numbers[0] if numbers else None, dry=dry)
    if here and numbers:
        return run(only=numbers[0], here=True, dry=dry)
    if len(numbers) == 1:
        return enqueue(numbers[0])
    sys.exit(__doc__)


if __name__ == "__main__":
    sys.exit(main())
