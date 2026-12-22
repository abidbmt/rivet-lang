#!/usr/bin/env python3
"""Pain 55: what Open Cloud keeps of each kind of log line, read back from outside.

    python3 research/scripts/live_cloud_log.py > research/bench/live-cloud-log.out

Runs a Luau execution task on the test place (tools/roblox-test-place.json) that
writes one line of each kind, print, warn, LogService:Info and Warn with a
context, and a Logger's Warn, then reads the task's log in Open Cloud's
STRUCTURED view, as `anvil errors` reads a live server's, and prints each line's
fields. Only the probe's own text is printed: ids and times are left out.
Nothing is saved to the place.
"""
import importlib.util
import json
import os
import sys
import time

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
spec = importlib.util.spec_from_file_location("roblox_run", os.path.join(ROOT, "tools", "roblox-run.py"))
run = importlib.util.module_from_spec(spec)
spec.loader.exec_module(run)

SCRIPT = """
local LogService = game:GetService("LogService")
print("cloud-a could not buy sword: 5 coins, needs 9")
warn("cloud-b could not buy sword: 5 coins, needs 9")
LogService:Info("cloud-c could not buy {item}: {coins} coins, needs {price}", { item = "sword", coins = 5, price = 9 })
LogService:Warn("cloud-d could not buy {item}: {coins} coins, needs {price}", { item = "sword", coins = 5, price = 9 })
LogService:GetLogger("Shop"):GetLogger("Buy"):Warn("cloud-e could not buy {item}", { item = "sword" })
pcall(function()
	LogService:Error("cloud-f could not buy {item}", { item = "sword" })
end)
"""

SKIP = {"messageTimestamp", "messageTimestampMs", "timestamp", "createTime", "path", "jobId"}


def main():
    universe, place = run.place_ids()
    task = run.request(
        "POST",
        f"{run.API}/cloud/v2/universes/{universe}/places/{place}{run.version_path()}/luau-execution-session-tasks",
        json.dumps({"script": SCRIPT, "timeout": "60s"}).encode("utf-8"),
        "application/json",
    )
    started = time.time()
    while task.get("state") not in run.DONE:
        if time.time() - started > 300:
            sys.exit("the task did not end")
        time.sleep(2)
        task = run.request("GET", f"{run.API}/cloud/v2/{task['path']}")
    print(f"task {task['state']}, {time.strftime('%Y-%m-%d', time.gmtime())}")
    page = run.request("GET", f"{run.API}/cloud/v2/{task['path']}/logs?view=STRUCTURED&maxPageSize=100")
    for chunk in page.get("luauExecutionSessionTaskLogs", []):
        for m in chunk.get("structuredMessages", []):
            if not str(m.get("message", "")).startswith("cloud-"):
                continue
            kept = {k: v for k, v in m.items() if k not in SKIP}
            print(json.dumps(kept, sort_keys=True))
            print("  fields:", ", ".join(sorted(m.keys())))


if __name__ == "__main__":
    main()
