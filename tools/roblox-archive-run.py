#!/usr/bin/env python3
"""Run a game built into a Roblox Archive on real Roblox: Roblox itself reads
the archive, not Anvil.

    cargo run --manifest-path compiler/Cargo.toml -- place examples/wave-defense --template ~/.cache/anvil/template --archive
    python3 tools/roblox-archive-run.py examples/wave-defense 10

It downloads the test place as it is now, saves <project>/build/place.rbx to
the test place as a new saved version (not published, so no live server runs
it), runs a Luau execution task on that version which requires the place's own
ServerScriptService.Anvil.main, then saves the downloaded place back on top.
The test place ends as it began, with two more entries in its version history.
tools/roblox-run.py is the everyday run, which saves nothing.
Run it alone: for the seconds it runs, the place's latest version is the
archive, which a template download or a plain run started then would get.
The owner chose this run on 2026-12-14; ask again before another.

Needs the Open Cloud key with universe-places:write (to save a version),
legacy-asset:manage (to download the place) and
universe.place.luau-execution-session:read,write, and the test place's ids as
tools/roblox-run.py reads them.

API reference, read 2026-12-14:
https://create.roblox.com/docs/cloud/reference/features/places (Place Publishing)
https://create.roblox.com/docs/cloud/reference/features/luau-execution
"""
import gzip
import json
import os
import sys
import time
import urllib.error
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
roblox_run = __import__("roblox-run")
API = roblox_run.API

TASK = """print(`Roblox {version()}, place {game.PlaceId}, version {game.PlaceVersion}`)
require(game:GetService("ServerScriptService").Anvil.main)
local SECONDS = %d
if SECONDS > 0 then
	task.wait(SECONDS)
	local counts, names = {}, {}
	for _, child in workspace:GetChildren() do
		if not counts[child.Name] then
			table.insert(names, child.Name)
		end
		counts[child.Name] = (counts[child.Name] or 0) + 1
	end
	table.sort(names)
	local parts = {}
	for _, name in names do
		table.insert(parts, `{name} {counts[name]}`)
	end
	print(`after {SECONDS} s the workspace holds: {table.concat(parts, ", ")}`)
end
return "finished"
"""


def download(place):
    answer = roblox_run.request("GET", f"{API}/asset-delivery-api/v1/assetId/{place}")
    req = urllib.request.Request(answer["location"], headers={"Accept-Encoding": "gzip"})
    with urllib.request.urlopen(req, timeout=120) as resp:
        data = resp.read()
    if data[:2] == b"\x1f\x8b":
        data = gzip.decompress(data)
    return data


def save(universe, place, data):
    """Saves a place file or archive as a new version; gives its number."""
    kind = "application/xml" if data.startswith(b"<roblox ") else "application/octet-stream"
    req = urllib.request.Request(
        f"{API}/universes/v1/{universe}/places/{place}/versions?versionType=Saved",
        data=data,
        headers={"Content-Type": kind, "Accept": "application/json", **roblox_run.key_header()},
        method="POST",
    )
    for attempt in range(5):
        try:
            with urllib.request.urlopen(req, timeout=120) as resp:
                return json.loads(resp.read().decode("utf-8"))["versionNumber"]
        except urllib.error.HTTPError as err:
            text = err.read().decode("utf-8", "replace")
            if err.code in (429, 500, 502, 503, 504) and attempt < 4:
                time.sleep(2 ** attempt)
                continue
            raise SystemExit(f"saving a version answered {err.code}: {text}")


def main():
    if len(sys.argv) not in (2, 3):
        sys.exit(__doc__)
    seconds = int(sys.argv[2]) if len(sys.argv) == 3 else 0
    if not 0 <= seconds <= 100:
        sys.exit("A run lasts at most 100 seconds: the task stops at 120.")
    build = os.path.join(sys.argv[1], "build")
    with open(os.path.join(build, "place.rbx"), "rb") as f:
        archive = f.read()
    if not archive.startswith(b"PK\x03\x04"):
        sys.exit("build/place.rbx is not an archive; build it with anvil place --archive")
    with open(os.path.join(build, "luau", "main.luau.map"), encoding="utf-8") as f:
        line_map = json.load(f)
    universe, place = roblox_run.place_ids()

    out = []

    def say(line):
        print(line, flush=True)
        out.append(line)

    before = download(place)
    say(f"downloaded place {place} as it is ({len(before)} bytes), to save back afterwards")
    version = save(universe, place, archive)
    try:
        say(f"saved build/place.rbx ({len(archive)} bytes) as version {version}")
        task = roblox_run.request(
            "POST",
            f"{API}/cloud/v2/universes/{universe}/places/{place}/versions/{version}/luau-execution-session-tasks",
            json.dumps({"script": TASK % seconds, "timeout": "120s"}).encode("utf-8"),
            "application/json",
        )
        path = task["path"]
        started = time.time()
        while task.get("state") not in roblox_run.DONE:
            if time.time() - started > 360:
                sys.exit(f"task {path} still {task.get('state')} after 6 minutes")
            time.sleep(2)
            task = roblox_run.request("GET", f"{API}/cloud/v2/{path}")
        say(f"task {task['state']} after {time.time() - started:.0f} s: {path}")
        say("--- what the task printed ---")
        token = ""
        while True:
            query = "view=STRUCTURED&maxPageSize=10000" + (f"&pageToken={token}" if token else "")
            page = roblox_run.request("GET", f"{API}/cloud/v2/{path}/logs?{query}")
            for chunk in page.get("luauExecutionSessionTaskLogs", []):
                for m in chunk.get("structuredMessages", []):
                    kind = m.get("messageType", "OUTPUT")
                    prefix = "" if kind == "OUTPUT" else f"[{kind}] "
                    say(prefix + roblox_run.translate(m.get("message", ""), line_map))
            token = page.get("nextPageToken", "")
            if not token:
                break
        say("---")
        if task["state"] == "COMPLETE":
            say("returned: " + json.dumps(task.get("output", {}).get("results", [])))
        else:
            error = task.get("error", {})
            say(f"error {error.get('code', '')}: {roblox_run.translate(error.get('message', ''), line_map)}")
    finally:
        restored = save(universe, place, before)
        say(f"saved the place as it was back as version {restored}")
    with open(os.path.join(build, "roblox-archive.out"), "w", encoding="utf-8") as f:
        f.write("\n".join(out) + "\n")
    return 0 if task["state"] == "COMPLETE" else 1


if __name__ == "__main__":
    sys.exit(main())
