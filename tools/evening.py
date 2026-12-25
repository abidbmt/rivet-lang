#!/usr/bin/env python3
"""What people did in a game of rivet.counted, and the numbers of rivet.live, while they play.

    python3 tools/evening.py did 126266032320624                      today's table: how often, the middle, least and most
    python3 tools/evening.py did 126266032320624 2026-12-27           that day's (days are UTC)
    python3 tools/evening.py numbers 126266032320624                  what the configs say now
    python3 tools/evening.py numbers 126266032320624 hit_body=50      changes it, on every server, within a minute
    python3 tools/evening.py numbers 126266032320624 hit_body=        takes it away: the game's own number again

The place is any of the game's. The key is the one of `rivet publish`: `$ROBLOX_API_KEY`, or what the cloud environment
adds by itself. It needs `universe.place.luau-execution-session:read,write` for `did`, and to read and write the
universe for `numbers`.
"""
import json, math, os, subprocess, sys, time

API = "https://apis.roblox.com"
APART = 1.2  # rivet.counted's step of the spread


def ask(method, path, body=None):
    """The answer and its status. The key goes to curl by its input, so no list of programs shows it."""
    command = ["curl", "-sS", "-m", "30", "-X", method, "-w", "\n%{http_code}", "-K", "-", API + path]
    settings = 'header = "Content-Type: application/json"\n'
    if os.environ.get("ROBLOX_API_KEY"):
        settings += f'header = "x-api-key: {os.environ["ROBLOX_API_KEY"]}"\n'
    if body is not None:
        settings += f"data = {json.dumps(json.dumps(body))}\n"
    out = subprocess.run(command, input=settings, capture_output=True, text=True)
    if out.returncode:
        sys.exit(f"apis.roblox.com can't be reached: {out.stderr.strip()}")
    text, _, status = out.stdout.rpartition("\n")
    try:
        return json.loads(text or "{}"), int(status)
    except ValueError:
        return {"message": text[:300]}, int(status)


def need(answer, status, what):
    if status >= 300:
        sys.exit(f"{what}: {status}, {answer.get('message') or answer.get('detail') or answer.get('errors') or answer}")
    return answer


def middle(row):
    """The middle one, right to a tenth: the step of the spread that half of them lie under."""
    seen = 0
    for step, n in sorted(((int(step), n) for step, n in row.get("spread", {}).items())):
        seen += n
        if seen * 2 >= row["n"]:
            value = 0 if step == 0 else APART ** (step - 1000)
            return min(max(value, row["least"]), row["most"])
    return row["sum"] / row["n"]


def short(value):
    return f"{value:.0f}" if abs(value) >= 100 else f"{value:.1f}".removesuffix(".0")


def table(rows):
    lines = []
    for line, row in sorted(rows.items(), key=lambda one: (one[0].split(" | ")[0], -one[1]["n"])):
        lines.append([line, str(row["n"]), short(middle(row)), short(row["least"]), short(row["most"])])
    heads = ["what", "times", "middle", "least", "most"]
    wide = [max(len(row[i]) for row in [heads, *lines]) for i in range(5)]
    return "\n".join(
        "  ".join([row[0].ljust(wide[0]), *(row[i].rjust(wide[i]) for i in range(1, 5))]) for row in [heads, *lines]
    )


def did(universe, place, day):
    # A task on a server of the game reads the store, as `rivet data` does: the key needs no scope of its own for it.
    base = f"/cloud/v2/universes/{universe}/places/{place}/luau-execution-session-tasks"
    script = (
        'local kept = game:GetService("DataStoreService"):GetDataStore("RivetCounted"):GetAsync(' + json.dumps(day) + ")\n"
        'return game:GetService("HttpService"):JSONEncode(kept or {})'
    )
    task = need(*ask("POST", base, {"script": script, "timeout": "60s"}), "asking a server of the game")
    till = time.monotonic() + 150
    while task.get("state") not in ("COMPLETE", "FAILED", "CANCELLED"):
        if time.monotonic() > till:
            sys.exit("no server of the game answered in 150 seconds")
        time.sleep(2)
        task = need(*ask("GET", "/cloud/v2/" + task["path"]), "asking a server of the game")
    if task["state"] != "COMPLETE":
        sys.exit(f"reading the counts: {task.get('error', {}).get('message', task['state'])}")
    rows = json.loads(task["output"]["results"][0])
    print(f"{day}, UTC\n{table(rows)}" if rows else f"nothing was counted on {day}")


def numbers(universe, changes):
    base = f"/creator-configs-public-api/v1/configs/universes/{universe}/repositories/InExperienceConfig"
    if changes:
        entries = {}
        for change in changes:
            name, equals, value = change.partition("=")
            if not name or not equals:
                sys.exit(f"`{change}` isn't name=number")
            entries[name] = float(value) if value else None
            if value and not math.isfinite(entries[name]):
                sys.exit(f"`{value}` isn't a number")
        answer, status = ask("GET", base)
        now = {} if status == 404 else need(answer, status, "the configs").get("entries", {})
        after = {**now, **{name: value for name, value in entries.items() if value is not None}}
        after = {name: value for name, value in after.items() if entries.get(name, 0) is not None}
        # A draft somebody left on the Creator Hub isn't ours to publish or to throw away.
        answer, status = ask("GET", f"{base}/draft")
        draft = {} if status == 404 else need(answer, status, "the draft")
        if draft.get("entries"):
            sys.exit("somebody has changes on the Creator Hub, under Configs, that aren't published: publish or drop them there first")
        answer = need(*ask("PUT", f"{base}/draft:overwrite", {"entries": after}), "the draft")
        need(*ask("POST", f"{base}/publish", {
            "draftHash": answer["draftHash"], "message": " ".join(changes), "deploymentStrategy": "Immediate",
        }), "publishing it")
        print("published: every server has it within a minute")
        return
    answer, status = ask("GET", base)
    entries = {} if status == 404 else need(answer, status, "the configs").get("entries", {})
    print("\n".join(f"{name} = {value}" for name, value in sorted(entries.items())) or "no config: each number is the game's own")


def main():
    if len(sys.argv) < 3 or sys.argv[1] not in ("did", "numbers"):
        sys.exit(__doc__.strip())
    answer = need(*ask("GET", f"/universes/v1/places/{int(sys.argv[2])}/universe"), "the place")
    universe = answer["universeId"]
    if sys.argv[1] == "did":
        did(universe, int(sys.argv[2]), sys.argv[3] if len(sys.argv) > 3 else time.strftime("%Y-%m-%d", time.gmtime()))
    else:
        numbers(universe, sys.argv[3:])


if __name__ == "__main__":
    main()
