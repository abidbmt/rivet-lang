#!/usr/bin/env python3
"""Run a built Rivet project on real Roblox, through Open Cloud.

    cargo run --manifest-path compiler/Cargo.toml -- place examples/hello
    python3 tools/roblox-run.py examples/hello
    python3 tools/roblox-run.py examples/wave-defense 45   # let it run 45 s
    python3 tools/roblox-run.py bench/wave-step/bar.luau   # a Luau file, as the task
    RIVET_TASK_INPUT=examples/hedge/build/rivet.rbxm python3 tools/roblox-run.py check.luau
                                                           # with a file as its binary input

It runs tools/roblox-task.luau as a Luau execution task in the test place as it
is, with <project>/build/rivet.rbxm sent beside it as the task's binary input
(up to 100 MiB). The task puts Rivet's scripts into the place and requires the
program. Nothing is uploaded or saved,
so every setting the owner made in the place stays. It prints what the task
printed, with Luau's line numbers turned into Rivet's through the line map, and
writes the same text to <project>/build/roblox.out. Exits 0 only when the task
finished without error.

Needs:
- The Open Cloud key in $ROBLOX_API_KEY, with
  universe.place.luau-execution-session:read,write on the test place. Where the
  environment adds the key to requests itself, as a network secret for
  apis.roblox.com, the variable can be left unset.
- The test place's ids, in tools/roblox-test-place.json, or in
  $RIVET_UNIVERSE_ID and $RIVET_PLACE_ID. $RIVET_PLACE_VERSION runs the task
  on that saved version of the place instead of the latest
  (tests/roblox/run.py --server-authority sets it).

API reference, read 2026-12-13, and for binary inputs 2026-12-14:
https://create.roblox.com/docs/cloud/reference/features/luau-execution
https://create.roblox.com/docs/reference/engine/classes/SerializationService
"""
import json
import os
import re
import sys
import time
import urllib.error
import urllib.request

API = "https://apis.roblox.com"
TOOLS = os.path.dirname(os.path.abspath(__file__))
# The module's name in the place, as Roblox prints it in errors.
CHUNK = "ServerScriptService.Rivet.main"
DONE = {"COMPLETE", "FAILED", "CANCELLED"}


def key_header():
    """The Open Cloud key's header, when $ROBLOX_API_KEY holds it; where the
    environment adds the key to requests itself, nothing."""
    key = os.environ.get("ROBLOX_API_KEY", "").strip()
    return {"x-api-key": key} if key else {}


def stopped():
    """While `tools/roblox-stopped` is there, nothing is asked with the key: whoever told us to stop takes the file away."""
    file = os.path.join(TOOLS, "roblox-stopped")
    if os.path.exists(file):
        with open(file, encoding="utf-8") as f:
            sys.exit(f.read().strip())


def request(method, url, body=None, content_type=None):
    stopped()
    headers = {"Accept": "application/json", **key_header()}
    if content_type:
        headers["Content-Type"] = content_type
    for attempt in range(10):
        req = urllib.request.Request(url, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                return json.loads(resp.read().decode("utf-8") or "{}")
        except urllib.error.HTTPError as err:
            text = err.read().decode("utf-8", "replace")
            # Tasks and binary inputs are 5 a minute per key owner, shared by
            # every run at once, so a busy minute is waited out.
            if err.code == 429 and attempt < 9:
                time.sleep(15)
                continue
            if err.code in (500, 502, 503, 504) and attempt < 4:
                time.sleep(2 ** attempt)
                continue
            hint = ""
            if err.code in (401, 403):
                hint = ("\nThe key is missing, wrong, expired or lacks a permission: it needs "
                        "universe.place.luau-execution-session:read,write on the test place.")
            sys.exit(f"{method} {url} answered {err.code}: {text}{hint}")
        except urllib.error.URLError as err:
            if attempt < 4:
                time.sleep(2 ** attempt)
                continue
            sys.exit(f"{method} {url} failed: {err}")


def binary_input(universe, data):
    """Uploads `data` as a binary input for tasks in the universe; gives its
    path. It stays usable for 15 minutes."""
    made = request(
        "POST",
        f"{API}/cloud/v2/universes/{universe}/luau-execution-session-task-binary-inputs",
        json.dumps({"size": len(data)}).encode("utf-8"),
        "application/json",
    )
    # The upload goes to the presigned URL Roblox gives, with no key.
    put = urllib.request.Request(made["uploadUri"], data=data, method="PUT")
    with urllib.request.urlopen(put, timeout=300) as resp:
        if resp.status != 200:
            sys.exit(f"uploading the binary input answered {resp.status}")
    return made["path"]


def place_ids():
    universe = os.environ.get("RIVET_UNIVERSE_ID")
    place = os.environ.get("RIVET_PLACE_ID")
    if not (universe and place):
        path = os.path.join(TOOLS, "roblox-test-place.json")
        try:
            with open(path, encoding="utf-8") as f:
                ids = json.load(f)
        except OSError:
            sys.exit(f"No test place: write {path} as {{\"universe\": ..., \"place\": ...}}, "
                     "or set $RIVET_UNIVERSE_ID and $RIVET_PLACE_ID.")
        universe, place = ids["universe"], ids["place"]
    return int(universe), int(place)


def version_path():
    """The saved version a task runs on, when $RIVET_PLACE_VERSION names one;
    otherwise the latest."""
    version = os.environ.get("RIVET_PLACE_VERSION", "").strip()
    return f"/versions/{int(version)}" if version else ""


def translate(text, line_map):
    """Turns `ServerScriptService.Rivet.main:<luau line>`, and the stack's
    `Script 'ServerScriptService.Rivet.main', Line <luau line>`, into
    `main.rivet:<rivet line>`."""
    lines = line_map["lines"]

    def rivet_line(match):
        n = int(match.group(1))
        for line in reversed(lines[:n]):
            if line:
                # A project of several files counts lines through all of them.
                for name, before in reversed(line_map.get("files", [])):
                    if before < line:
                        return f"{name}:{line - before}"
                return f"{line_map['source']}:{line}"
        return match.group(0)

    def stack_line(match):
        found = rivet_line(match)
        return "Rivet's own Luau" if found == match.group(0) else found

    text = re.sub(re.escape(CHUNK) + r":(\d+)", rivet_line, text)
    # Stack lines read: Script 'ServerScriptService.Rivet.main', Line 4
    return re.sub(r"Script '" + re.escape(CHUNK) + r"', Line (\d+)", stack_line, text)


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    seconds = int(sys.argv[2]) if len(sys.argv) == 3 else 0
    if not 0 <= seconds <= 100:
        sys.exit("A run lasts at most 100 seconds: the task stops at 120.")
    if sys.argv[1].endswith(".luau"):
        # A Luau file is sent as the task itself, as hand-written Luau to compare with.
        build = os.path.dirname(os.path.abspath(sys.argv[1]))
        with open(sys.argv[1], encoding="utf-8") as f:
            script = f.read()
        model = script.encode("utf-8")
        line_map = {"source": os.path.basename(sys.argv[1]), "lines": []}
    else:
        build = os.path.join(sys.argv[1], "build")
        with open(os.path.join(build, "rivet.rbxm"), "rb") as f:
            model = f.read()
        with open(os.path.join(build, "luau", "main.luau.map"), encoding="utf-8") as f:
            line_map = json.load(f)
        with open(os.path.join(TOOLS, "roblox-task.luau"), encoding="utf-8") as f:
            script = f.read().replace("{{RIVET_SECONDS}}", str(seconds))
    universe, place = place_ids()
    task_body = {"script": script, "timeout": "120s"}
    if not sys.argv[1].endswith(".luau"):
        task_body["binaryInput"] = binary_input(universe, model)
    elif os.environ.get("RIVET_TASK_INPUT"):
        # A Luau file's task can have a file beside it too, such as a game's
        # packages for a check on real Roblox.
        with open(os.environ["RIVET_TASK_INPUT"], "rb") as f:
            task_body["binaryInput"] = binary_input(universe, f.read())

    out = []

    def say(line):
        print(line, flush=True)
        out.append(line)

    task = request(
        "POST",
        f"{API}/cloud/v2/universes/{universe}/places/{place}{version_path()}/luau-execution-session-tasks",
        json.dumps(task_body).encode("utf-8"),
        "application/json",
    )
    say(f"sent {len(model)} bytes to place {place} in a Luau execution task")
    path = task["path"]
    started = time.time()
    while task.get("state") not in DONE:
        if time.time() - started > 360:
            sys.exit(f"task {path} still {task.get('state')} after 6 minutes")
        time.sleep(2)
        task = request("GET", f"{API}/cloud/v2/{path}")
    say(f"task {task['state']} after {time.time() - started:.0f} s: {path}")

    say("--- what the task printed ---")
    token = ""
    while True:
        query = "view=STRUCTURED&maxPageSize=10000" + (f"&pageToken={token}" if token else "")
        page = request("GET", f"{API}/cloud/v2/{path}/logs?{query}")
        for chunk in page.get("luauExecutionSessionTaskLogs", []):
            for m in chunk.get("structuredMessages", []):
                kind = m.get("messageType", "OUTPUT")
                prefix = "" if kind == "OUTPUT" else f"[{kind}] "
                say(prefix + translate(m.get("message", ""), line_map))
        token = page.get("nextPageToken", "")
        if not token:
            break
    say("---")
    if task["state"] == "COMPLETE":
        say("returned: " + json.dumps(task.get("output", {}).get("results", [])))
    else:
        error = task.get("error", {})
        say(f"error {error.get('code', '')}: {translate(error.get('message', ''), line_map)}")

    out_name = "roblox.out" if not sys.argv[1].endswith(".luau") else os.path.basename(sys.argv[1])[:-5] + ".roblox.out"
    with open(os.path.join(build, out_name), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    return 0 if task["state"] == "COMPLETE" else 1


if __name__ == "__main__":
    sys.exit(main())
