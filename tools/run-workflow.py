#!/usr/bin/env python3
"""Runs the workflow `rivet new` writes, step by step, as GitHub runs it.

    python3 tools/run-workflow.py <game folder> [--rivet <folder>]

A game made by `rivet new` has `.github/workflows/rivet.yml`, which runs on
GitHub's Linux runner. `tools/check.sh` makes each starting point with
`rivet new` and runs its workflow here, in the thread's own Linux container,
as GitHub would: every `run` step in order, in the game's folder, with the
shell GitHub gives it on Linux (`bash -eo pipefail`), its `env` with `${{ secrets.X }}`
read from this process's environment, and `$GITHUB_PATH` honoured between
steps. `actions/checkout` is skipped: the game is already in its folder.

With `--rivet <folder>`, the step "Install Rivet" is skipped and the folder,
holding a rivet built from this commit, is put on the PATH instead: a pull
request's own rivet, before the release "latest" has it. Without it, the
step downloads the release as a game's repository does.

The file is read as `rivet new` writes it (one job, steps of `uses`, `name`,
`env` and `run`); anything else is an error, so a change to the workflow that
this can't run shows here first.
"""

import os
import re
import subprocess
import sys
import tempfile


def fail(message):
    print(f"run-workflow: {message}", file=sys.stderr)
    sys.exit(1)


def steps_of(text):
    """The steps of the workflow's one job, each a dict."""
    lines = text.splitlines()
    try:
        start = next(i for i, l in enumerate(lines) if l.strip() == "steps:")
    except StopIteration:
        fail("no `steps:` in the workflow")
    jobs = [l for l in lines if re.match(r"^  \S+:\s*$", l)]
    if len(jobs) > 3:  # on's push and pull_request, and the one job
        fail("the workflow has more than one job")
    steps = []
    i = start + 1
    while i < len(lines):
        line = lines[i]
        if not line.strip():
            i += 1
            continue
        if not line.startswith("      "):
            break
        m = re.match(r"^      - (\w[\w-]*):\s*(.*)$", line)
        if m:
            steps.append({})
            key, value = m.group(1), m.group(2)
        else:
            m = re.match(r"^        (\w[\w-]*):\s*(.*)$", line)
            if not m or not steps:
                fail(f"line {i + 1} is not a step's key: {line!r}")
            key, value = m.group(1), m.group(2)
        step = steps[-1]
        i += 1
        if key == "env":
            step["env"] = {}
            while i < len(lines) and lines[i].startswith("          "):
                k, _, v = lines[i].strip().partition(":")
                step["env"][k.strip()] = v.strip()
                i += 1
        elif key == "run" and value == "|":
            body = []
            while i < len(lines) and (lines[i].startswith("          ") or not lines[i].strip()):
                body.append(lines[i][10:])
                i += 1
            step["run"] = "\n".join(body).rstrip() + "\n"
        elif key in ("uses", "name", "run", "shell", "working-directory"):
            step[key] = value
        else:
            fail(f"line {i}: a step's `{key}` is not something this runs")
    return steps


def expand(value):
    """`${{ secrets.X }}` and `${{ env.X }}`, from this process's environment;
    `github.token`, the job's own token, from `$GITHUB_TOKEN`, else the GitHub
    CLI's; `a || b`, the first that isn't empty."""

    def term(expr):
        if expr == "github.token":
            if os.environ.get("GITHUB_TOKEN"):
                return os.environ["GITHUB_TOKEN"]
            got = subprocess.run(["gh", "auth", "token"], capture_output=True, text=True)
            return got.stdout.strip() if got.returncode == 0 else ""
        kind, _, name = expr.partition(".")
        if kind not in ("secrets", "env"):
            fail(f"`${{{{ {expr} }}}}` is not something this runs")
        return os.environ.get(name, "")

    def one(m):
        for expr in m.group(1).split("||"):
            value = term(expr.strip())
            if value:
                return value
        return ""

    return re.sub(r"\$\{\{(.*?)\}\}", one, value)


def main():
    args = sys.argv[1:]
    rivet = None
    if "--rivet" in args:
        at = args.index("--rivet")
        rivet = os.path.abspath(args[at + 1])
        del args[at : at + 2]
    if len(args) != 1:
        fail(__doc__.strip().splitlines()[2].strip())
    game = os.path.abspath(args[0])
    workflow = os.path.join(game, ".github", "workflows", "rivet.yml")
    with open(workflow, encoding="utf-8") as f:
        text = f.read()
    steps = steps_of(text)
    if "runs-on: ubuntu-latest" not in text:
        fail("the workflow runs on a system other than ubuntu-latest, which this doesn't run")
    path_file = os.path.join(tempfile.mkdtemp(), "github_path")
    open(path_file, "w").close()
    env = dict(os.environ)
    env["GITHUB_PATH"] = path_file
    # A job of its own: GitHub gives each job an empty RUNNER_TEMP.
    env["RUNNER_TEMP"] = tempfile.mkdtemp()
    if rivet:
        env["PATH"] = rivet + os.pathsep + env["PATH"]
    for n, step in enumerate(steps, 1):
        name = step.get("name") or step.get("uses") or step.get("run", "").strip()
        if "uses" in step:
            if not step["uses"].startswith("actions/checkout@"):
                fail(f"step {n} uses {step['uses']}, which this doesn't run")
            print(f"== {name}: skipped, the game is already here", flush=True)
            continue
        if rivet and step.get("name") == "Install Rivet":
            print(f"== {name}: skipped, rivet from {rivet}", flush=True)
            continue
        print(f"== {name}", flush=True)
        step_env = dict(env)
        for k, v in step.get("env", {}).items():
            step_env[k] = expand(v)
        # As GitHub runs a step on Linux: bash -eo pipefail, from the game's folder.
        command = ["bash", "--noprofile", "--norc", "-eo", "pipefail", "-c", step["run"]]
        done = subprocess.run(command, cwd=game, env=step_env)
        if done.returncode != 0:
            fail(f"step {n}, {name}, failed with exit code {done.returncode}")
        with open(path_file, encoding="utf-8") as f:
            added = [l.strip() for l in f if l.strip()]
        open(path_file, "w").close()
        for p in added:
            env["PATH"] = p + os.pathsep + env["PATH"]
    print(f"all {len(steps)} steps of {os.path.relpath(workflow, game)} passed", flush=True)


if __name__ == "__main__":
    main()
