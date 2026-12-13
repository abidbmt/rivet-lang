#!/usr/bin/env python3
"""Run a built Rivet project on real Roblox, through Open Cloud.

    cargo run --manifest-path compiler/Cargo.toml -- place examples/hello
    python3 tools/roblox-run.py examples/hello

It uploads <project>/build/place.rbxl to the test place as a saved version (not
published, so players never see it), runs tools/roblox-task.luau in that version
as a Luau execution task, and prints what the task printed, with Luau's line
numbers turned into Rivet's through the line map. The same text is written to
<project>/build/roblox.out. Exits 0 only when the task finished without error.

Needs:
- The Open Cloud key in $ROBLOX_API_KEY, with universe-places:write and
  universe.place.luau-execution-session:read,write on the test place. Where the
  environment adds the key to requests itself, as a network secret for
  apis.roblox.com, the variable can be left unset.
- The test place's ids, in tools/roblox-test-place.json, or in
  $RIVET_UNIVERSE_ID and $RIVET_PLACE_ID.

API reference, read 2026-12-13:
https://create.roblox.com/docs/cloud/reference/features/luau-execution
https://create.roblox.com/docs/cloud/reference/features/places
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


def request(method, url, body=None, content_type=None):
    headers = {"Accept": "application/json"}
    key = os.environ.get("ROBLOX_API_KEY", "").strip()
    if key:
        headers["x-api-key"] = key
    if content_type:
        headers["Content-Type"] = content_type
    for attempt in range(5):
        req = urllib.request.Request(url, data=body, headers=headers, method=method)
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                return json.loads(resp.read().decode("utf-8") or "{}")
        except urllib.error.HTTPError as err:
            text = err.read().decode("utf-8", "replace")
            if err.code in (429, 500, 502, 503, 504) and attempt < 4:
                time.sleep(2 ** attempt)
                continue
            hint = ""
            if err.code in (401, 403):
                hint = ("\nThe key is missing, wrong, expired or lacks a permission: it needs "
                        "universe-places:write and universe.place.luau-execution-session:read,write "
                        "on the test place.")
            sys.exit(f"{method} {url} answered {err.code}: {text}{hint}")
        except urllib.error.URLError as err:
            if attempt < 4:
                time.sleep(2 ** attempt)
                continue
            sys.exit(f"{method} {url} failed: {err}")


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


def translate(text, line_map):
    """Turns `ServerScriptService.Rivet.main:<luau line>` into `main.rivet:<rivet line>`."""
    lines = line_map["lines"]

    def rivet_line(match):
        n = int(match.group(1))
        for line in reversed(lines[:n]):
            if line:
                return f"{line_map['source']}:{line}"
        return match.group(0)

    return re.sub(re.escape(CHUNK) + r":(\d+)", rivet_line, text)


def main():
    if len(sys.argv) != 2:
        sys.exit(__doc__)
    build = os.path.join(sys.argv[1], "build")
    with open(os.path.join(build, "place.rbxl"), "rb") as f:
        place_file = f.read()
    with open(os.path.join(build, "luau", "main.luau.map"), encoding="utf-8") as f:
        line_map = json.load(f)
    with open(os.path.join(TOOLS, "roblox-task.luau"), encoding="utf-8") as f:
        script = f.read()
    universe, place = place_ids()

    out = []

    def say(line):
        print(line, flush=True)
        out.append(line)

    uploaded = request(
        "POST",
        f"{API}/universes/v1/{universe}/places/{place}/versions?versionType=Saved",
        place_file,
        "application/octet-stream",
    )
    version = uploaded["versionNumber"]
    say(f"uploaded {len(place_file)} bytes as version {version} of place {place} (saved, not published)")

    task = request(
        "POST",
        f"{API}/cloud/v2/universes/{universe}/places/{place}/versions/{version}/luau-execution-session-tasks",
        json.dumps({"script": script, "timeout": "120s"}).encode("utf-8"),
        "application/json",
    )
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

    with open(os.path.join(build, "roblox.out"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    return 0 if task["state"] == "COMPLETE" else 1


if __name__ == "__main__":
    sys.exit(main())
