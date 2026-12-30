#!/usr/bin/env python3
"""Merges a pull request once its checks pass.

    python3 tools/land.py 217

Waits for the checks of its newest commit, merges it (squash), then waits for
main's own checks on the merge, or says that a newer merge's speak for it. It stops, and says why, when a check fails or
the pull request conflicts with main: merge main in (`git fetch origin main &&
git merge origin/main`), settle it, push, and run this again. Expected files
that conflict are written again, not merged by hand:
`RIVET_ACCEPT=1 cargo test`, then read the diff.

A pull request that changes no page says in its text what it learned and where
that is written, or that it learned nothing, in one line:

    Learned: Roblox cuts a part over 2,048 studs without a word, docs/guides/traps.md
    Learned: nothing

Each says who other than its maker looked at it, and what they found:

    Checked by: a second Claude who tried to break it, 17 faults, all mended
    Only I checked this: a typing mistake

When main's checks fail on the merge, mend it at once with a pull request
merged the same way: main is red for every thread until then. If the fault is
in the language or the compiler's core, take the change back instead and tell
the thread that holds the core.
"""

import json
import os
import re
import subprocess
import sys
import time

PASSED = ("success", "skipped", "neutral")
# How long to wait for the checks to end.
WAIT = 30 * 60
# Each night's hunts take an hour or more, on whatever main's newest commit is, and say nothing of that commit.
NO_CHECK = ("random", "act", "broken", "otherwise", "planted")


def api(method, path, body=None):
    """GitHub's answer, or (status, message) when it refuses."""
    args = ["gh", "api", "-X", method, path] + (["--input", "-"] if body else [])
    out = subprocess.run(args, input=json.dumps(body) if body else None, capture_output=True, text=True)
    if out.returncode == 0:
        return json.loads(out.stdout), None
    m = re.search(r"\(HTTP (\d{3})\)", out.stderr)
    return None, (int(m.group(1)) if m else 0, out.stderr.strip())


def get(path):
    for wait in (2, 4, 8, 16, None):
        got, refused = api("GET", path)
        if got is not None:
            return got
        if wait is None or 400 <= refused[0] < 500:
            sys.exit(f"GitHub: {refused[1]}")
        time.sleep(wait)


def repo_name():
    url = subprocess.run(["git", "remote", "get-url", "origin"], capture_output=True, text=True, check=True).stdout
    m = re.search(r"([^/:]+/[^/]+?)(?:\.git)?/?$", url.strip())
    return m.group(1) if m else sys.exit(f"Can't tell the repository from origin's url, {url}")


REPO = repo_name()
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def wait_for_checks(sha, what):
    """Waits for every check of a commit: what failed, or an empty list."""
    began, said = time.time(), None
    while time.time() - began < WAIT:
        runs = get(f"repos/{REPO}/commits/{sha}/check-runs?per_page=100")["check_runs"]
        runs = [r for r in runs if r["name"].split(" ")[0] not in NO_CHECK]
        failed = [f"  {r['name']} {r['conclusion']}: {r['html_url']}" for r in runs
                  if r["status"] == "completed" and r["conclusion"] not in PASSED]
        left = sorted(r["name"] for r in runs if r["status"] != "completed")
        if failed:
            return failed
        # The checks appear one after another once the commit is pushed, the tests after `needed`.
        if any(r["name"].startswith("tests") for r in runs) and not left and time.time() - began > 20:
            return []
        if left != said:
            print(f"Waiting for {what}: {', '.join(left) or 'its checks to start'}", flush=True)
            said = left
        time.sleep(10)
    return [f"  still not done after {WAIT // 60} minutes: https://github.com/{REPO}/commit/{sha}"]


def unchecked(pr):
    """Whether a pull request leaves out who looked at it. "Done" too early is the mistake we made more often than any other."""
    if re.search(r"^\W*(Checked by:\W*\w|Only I checked this)", pr["body"] or "", re.M):
        return None
    return ("It doesn't say who other than its maker looked at it. Add a line to the pull request's text, "
            "`Checked by: <who, and what they found>`, or `Only I checked this: <why that is enough>`, and run this again.")


def unsaid(pr, files):
    """What a pull request leaves out of what it learned, or nothing. A game's own page is read by nobody else."""
    if any(f.endswith(".md") and not f.startswith("examples/") for f in files):
        return None
    said = re.search(r"^\W*Learned:\W*(.+)$", pr["body"] or "", re.M)
    if not said:
        return ("It changes no page. What did you learn that another thread would need: what Roblox does without a word, "
                "what you tried and dropped, what the next one trips over? Write it on a page, then add a line to the "
                "pull request's text, `Learned: <what>, <the page>`, or `Learned: nothing`, and run this again.")
    if said[1].lower().startswith("nothing"):
        return None
    if not any(os.path.exists(os.path.join(ROOT, f)) for f in re.findall(r"[\w./-]+\.\w+", said[1])):
        return f"\"{said[0].strip()}\" names no file that is there: say where it is written."
    return None


def settled(n):
    """The pull request, once GitHub knows its newest push and whether it conflicts. For half a minute after a push it still
    names the commit before, whose failed checks would then count for this one."""
    for _ in range(40):
        pr = get(f"repos/{REPO}/pulls/{n}")
        if pr["state"] != "open":
            return pr
        pushed = get(f"repos/{REPO}/git/ref/heads/{pr['head']['ref']}")["object"]["sha"]
        if pr["head"]["sha"] == pushed and pr["mergeable"] is not None:
            return pr
        time.sleep(3)
    sys.exit(f"#{n}: GitHub still doesn't say whether its newest push conflicts with main. Run this again in a minute.")


def message_of(n):
    """The squash commit's message: each commit's text, trailers once at the end."""
    commits = [c["commit"]["message"].strip() for c in get(f"repos/{REPO}/pulls/{n}/commits?per_page=100")
               if len(c["parents"]) < 2]
    texts, trailers = [], []
    for message in commits:
        lines = message.splitlines()
        while lines[1:] and (not lines[-1].strip() or re.match(r"^[A-Z][A-Za-z-]*: \S", lines[-1])):
            line = lines.pop().strip()
            if line and line not in trailers:
                trailers.append(line)
        texts.append("\n".join(lines[1:]).strip() if len(commits) == 1 else "* " + "\n".join(lines))
    return "\n\n".join([t for t in texts if t] + ["\n".join(sorted(trailers))]).strip()


def main():
    if len(sys.argv) != 2 or not sys.argv[1].isdigit():
        sys.exit(__doc__)
    n = int(sys.argv[1])
    pr = settled(n)
    if pr["state"] != "open" or pr["base"]["ref"] != "main":
        sys.exit(f"#{n} is {'merged' if pr.get('merged_at') else pr['state']}, into {pr['base']['ref']}.")
    if not pr["mergeable"]:
        sys.exit(f"#{n} conflicts with main: git fetch origin main && git merge origin/main, settle it, push, and run this again.")
    files = [f["filename"] for f in get(f"repos/{REPO}/pulls/{n}/files?per_page=100")]
    if left_out := unchecked(pr) or unsaid(pr, files):
        sys.exit(f"#{n} is not merged. {left_out}")
    head = pr["head"]["sha"]
    failed = wait_for_checks(head, f"#{n}'s checks")
    if failed:
        sys.exit(f"#{n} is not merged:\n" + "\n".join(failed))
    body = {"merge_method": "squash", "sha": head, "commit_title": f"{pr['title']} (#{n})",
            "commit_message": message_of(n)}
    for wait in (3, 6, 12, None):
        done, refused = api("PUT", f"repos/{REPO}/pulls/{n}/merge", body)
        if done:
            break
        # 405 for a moment while GitHub looks at main's newest merge.
        if refused[0] != 405 or wait is None:
            sys.exit(f"#{n} is not merged: {refused[1]}")
        time.sleep(wait)
    print(f"#{n}: merged as {done['sha'][:10]}", flush=True)
    failed = wait_for_checks(done["sha"], "main's checks on it")
    if failed:
        sys.exit("Main's checks fail on your merge. Fix forward now:\n" + "\n".join(failed))
    tests = [r for r in get(f"repos/{REPO}/commits/{done['sha']}/check-runs?per_page=100")["check_runs"]
             if r["name"].startswith("tests")]
    if all(r["conclusion"] == "skipped" for r in tests):
        print("Merged. A newer merge is on main already, and its checks speak for yours too.")
    else:
        print("Main's checks pass on it.")
    if any(f == "language.md" or f.startswith(("docs/", "site/")) for f in files):
        print("The owner's page is behind: python3 site/page.py publish")


if __name__ == "__main__":
    main()
