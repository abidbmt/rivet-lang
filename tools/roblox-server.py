#!/usr/bin/env python3
"""Asks a running Roblox server, with physics, what a Luau file answers.

    python3 tools/roblox-server.py fall.luau                          # prints what the file returns
    python3 tools/roblox-server.py fall.luau --out fall.txt SEED=7    # writes it, with every __SEED__ in the file as 7

A Luau execution task (`roblox-run.py`) runs no physics: a loose part stands still there. This starts a server of the
Game Server API on the empty version of our private place, clears it of its baseplate, runs the file on it, takes what
it returns, a text of up to some 3 MB, and ends the server. So one run of 20 seconds can measure hundreds of parts
over a hundred frames: write what is measured into a `buffer` and return it as hex. A game's own tests go there with
`rivet test --roblox`.

A place holds five such servers, for all threads together, and Roblox starts 12 a minute. This starts one and ends it
again also when the file fails. Needs the Open Cloud key, as `roblox-run.py` does.

API reference, read 2026-12-31: https://create.roblox.com/docs/cloud/reference/features/luau-execution
"""
import argparse
import importlib.util
import json
import os
import sys
import time

TOOLS = os.path.dirname(os.path.abspath(__file__))


def beside(name):
    spec = importlib.util.spec_from_file_location(name.replace("-", "_"), os.path.join(TOOLS, name + ".py"))
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


# The empty place has a floor of its own, a baseplate of plastic whose top is at height 0. A part that lands on a floor
# put there lands on both, and what is measured is neither. On the file's first line, so that its line numbers stay.
CLEAR = "for _, x in workspace:GetChildren() do if x:IsA('BasePart') and x ~= workspace.Terrain then x:Destroy() end end "


def filled(source, settings):
    for setting in settings:
        name, _, value = setting.partition("=")
        if f"__{name}__" not in source:
            sys.exit(f"the file has no __{name}__")
        source = source.replace(f"__{name}__", value)
    return source


def ask(source, seconds):
    """What a running server returns for one file: its state, its error, and its text."""
    run = beside("roblox-run")
    with open(os.path.join(TOOLS, "roblox-test-place.json"), encoding="utf-8") as f:
        place = json.load(f)

    def post(path, body):
        return run.request("POST", path, json.dumps(body).encode(), "application/json")

    of = f"{run.API}/game-runtime/v1/universes/{place['universe']}/places/{place['scratch']}"
    made = post(f"{of}/versions/{place['empty']}/game-servers", {"serverType": "TEAM_TEST"})
    server = f"{of}/game-servers/{made['path'].rsplit('/', 1)[1]}"
    try:
        until = time.time() + 120
        while time.time() < until:
            time.sleep(1.5)
            try:
                if run.request("GET", server).get("status") == "READY":
                    break
            except SystemExit:  # it isn't there yet
                pass
        else:
            sys.exit("no server was ready within two minutes")
        task = post(f"{server}/tasks", {"script": CLEAR + source, "timeoutSeconds": seconds})
        at = f"{server}/tasks/{task['path'].rsplit('/', 1)[1]}"
        until = time.time() + seconds + 40
        while task.get("state") not in run.DONE and time.time() < until:
            time.sleep(3)
            task = run.request("GET", at)
    finally:
        run.request("DELETE", server)
    said = task.get("output", {}).get("results", [])
    text = "\n".join(s if isinstance(s, str) else json.dumps(s) for s in said)
    if len(said) == 1 and text[:1] == '"':
        text = json.loads(text)  # a text comes as JSON within JSON
    return task.get("state"), task.get("error"), text


def main():
    args = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    args.add_argument("file")
    args.add_argument("settings", nargs="*", metavar="NAME=VALUE")
    args.add_argument("--out", help="write the answer here instead of printing it")
    args.add_argument("--seconds", type=int, default=90, help="how long the file may run (90)")
    got = args.parse_args()
    with open(got.file, encoding="utf-8") as f:
        source = filled(f.read(), got.settings)
    state, error, text = ask(source, got.seconds)
    if state != "COMPLETE":
        sys.exit(f"{state}: {error}")
    if got.out:
        with open(got.out, "w", encoding="utf-8") as f:
            f.write(text)
        print(f"{len(text):,} letters in {got.out}")
    else:
        print(text)


if __name__ == "__main__":
    main()
