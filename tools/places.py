#!/usr/bin/env python3
"""Builds the places the owner plays from main, and says what is new in each.

    python3 tools/places.py build                 every place that changed since its last build
    python3 tools/places.py build farm crypt      these, changed or not
    python3 tools/places.py news                  what is new in each since the one the owner has
    python3 tools/places.py look                  what a new player reads in the first half minute of each,
                                                  off Roblox at 100 ms, and what stands near them
                                                  without a shadow; fails on one who reads nothing
    python3 tools/places.py keys farm             what each of its keys changes on a new player's screen, pressed
                                                  12 seconds after they came; --at 90 presses later. A key
                                                  that changes nothing says so in the game, or isn't offered
    python3 tools/places.py senses farm           whether its people walk like people, hold still what a person
                                                  would, and let their sounds ring out: a line each, OK or NO,
                                                  in about a minute. For the farm, the evening and the crypt
    python3 tools/places.py long farm             near four minutes of it: whether it holds ever more
                                                  Instances, or its scripts more memory. Real frames after ten minutes, and how long
                                                  Studio takes to stop, only the PC can say
    python3 tools/places.py pass farm             the newest farm was played and is fit: it is the owner's now,
                                                  under the path they know, and the one before is farm-old
    python3 tools/places.py list                  what lies there
    python3 tools/places.py try my-game out.rbxl  a place for a film or a test: any game's folder, built
                                                  with this checkout into the owner's template;
                                                  --baseplate for a game without a ground of its own

A game whose rivet.toml has [sliders] gets them in its place: I opens them. --plain leaves them out of a
`build` or a `try`, for how fast the game is to its players.

A place that anybody looks at is built with `build` or `try`, never without the template: a bare place
has no sky. The template's own baseplate would lie over a crypt's floor and before a city, so both take
it out.

`build` takes main's newest commit whose checks passed. A place is named by the newest pull request in it, farm-489.rbxl, and says so in play too:
workspace:GetAttribute("Version"), with the version of its private files behind it if it has any (`copied.py`): crypt-1120-p3fa2b1c4. A new one is nobody's until `pass`. The owner's settings come fresh from the test place each time.

What is new is the titles of the pull requests that touched the game or a library it uses. For each,
words.json holds the owner's words, by pull request and game: {"474": {"crypt": "..."}}; "" is
something nobody can see. One without words is listed by its title, marked with a star.
"""

import argparse
import concurrent.futures
import datetime
import hashlib
import json
import os
import re
import shutil
import subprocess
import sys

from copied import copy_game, keep

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CACHE = os.path.expanduser("~/.cache/rivet-places")
MAIN = os.path.join(CACHE, "main")
FILES = "/mnt/project-files/rivet"
PLACES = os.path.join(FILES, "games")

# Each place, and where its code is.
GAMES = {
    "farm": "examples/farm",
    "evening": "examples/evening",
    "road": "examples/road",
    "crypt": "examples/crypt",
    "depot": "examples/depot",
    "racer": "examples/racer",
    "flight": "examples/flight",
}

# Where the owner opens each, under rivet/: these paths stay, whatever lies there.
KNOWN = {
    "farm": "overhaul/trials/farm/places/farm.rbxl",
    "evening": "games/evening.rbxl",
    "road": "games/road.rbxl",
    "crypt": "overhaul/trials/crypt/places/crypt.rbxl",
    "depot": "overhaul/trials/depot/depot.rbxl",
    "racer": "overhaul/trials/racer/places/race.rbxl",
    "flight": "overhaul/trials/flight/places/fly.rbxl",
}

# The games in which people walk, and for `senses` how each is played, for how many seconds.
WALKS = {
    "farm": {"first": "45", "moves": "26"},
    "evening": {"first": "20"},
    "crypt": {"first": "45"},
}

# Files of a game that only its tests need.
LEFT_OUT = {"depot": ["courses.rivet"]}

# A line that a game has another way in its place: the owner races seven computer drivers from the start.
OTHERWISE = {"racer": ("main.rivet", "let ALONE = true\n", "let ALONE = false\n")}

NO_BASEPLATE = 'workspace.FindFirstChild("Baseplate")?.Destroy()\n'

# What every game has without a `use`.
ALWAYS = ["prelude", "parts", "players", "lives"]


def run(*args, cwd=ROOT, env=None):
    out = subprocess.run(args, cwd=cwd, capture_output=True, text=True, env=env)
    if out.returncode != 0:
        raise RuntimeError(f"{' '.join(args)} failed:\n{out.stdout[-2000:]}{out.stderr[-4000:]}")
    return out.stdout


def read(name):
    path = os.path.join(PLACES, name)
    return json.load(open(path)) if os.path.exists(path) else {}


def write(name, value):
    path = os.path.join(PLACES, name)
    with open(path + ".new", "w") as f:
        json.dump(value, f, indent=2, sort_keys=True)
        f.write("\n")
    os.replace(path + ".new", path)


def main_checkout(commit):
    """A checkout of `commit` of its own, with its compiler built."""
    run("git", "fetch", "-q", "origin", "main")
    commit = run("git", "rev-parse", commit).strip()
    if not os.path.exists(os.path.join(MAIN, ".git")):
        os.makedirs(CACHE, exist_ok=True)
        run("git", "worktree", "prune")
        run("git", "worktree", "add", "-q", "--detach", "--force", MAIN, commit)
    else:
        run("git", "checkout", "-q", "--detach", "--force", commit, cwd=MAIN)
    subprocess.run(["cargo", "build", "-q", "--release"], cwd=os.path.join(MAIN, "compiler"), check=True)
    return commit


def newest_green():
    """Main's newest commit whose checks all passed. One whose tests were left to a newer merge doesn't count."""
    run("git", "fetch", "-q", "origin", "main")
    for commit in run("git", "log", "-30", "--format=%H", "origin/main").split():
        path = f"repos/abidbmt/rivet-lang/commits/{commit}/check-runs?per_page=100"
        ends = [(one["name"], one["conclusion"]) for one in json.loads(run("gh", "api", path))["check_runs"]]
        tested = any(name.startswith("tests") and end == "success" for name, end in ends)
        if tested and all(end in ("success", "skipped", "neutral") for _, end in ends):
            return commit
    raise RuntimeError("none of main's last 30 commits passed its checks")


def pull_request(commit):
    """The highest pull request in `commit`: they don't land in their order."""
    found = re.findall(r"\(#(\d+)\)$", run("git", "log", "-50", "--format=%s", commit), re.M)
    if not found:
        raise RuntimeError(f"no pull request in the last 50 commits of {commit}")
    return max(map(int, found))


def libraries(folder):
    """The framework's files a game uses, and those they use."""
    found, left = set(), list(ALWAYS)
    for file in os.listdir(folder):
        if file.endswith(".rivet"):
            left += re.findall(r"\brivet\.(\w+)", open(os.path.join(folder, file)).read())
    while left:
        path = f"framework/{left.pop()}.rivet"
        if path not in found and os.path.exists(os.path.join(MAIN, path)):
            found.add(path)
            left += re.findall(r"^use rivet\.(\w+)", open(os.path.join(MAIN, path)).read(), re.M)
    return sorted(found)


def copy_of(name):
    """The game's code in a folder of its own, ready to build, and which version of its private files is in it."""
    folder = os.path.join(CACHE, "games", name)
    shutil.rmtree(folder, ignore_errors=True)
    private = copy_game(os.path.join(MAIN, GAMES[name]), folder, leaves=("build", "*.luau.map"))
    for file in LEFT_OUT.get(name, []):
        if os.path.exists(os.path.join(folder, file)):
            os.remove(os.path.join(folder, file))
    if name in OTHERWISE:
        file, line, instead = OTHERWISE[name]
        path = os.path.join(folder, file)
        code = open(path).read()
        if code.count(line) != 1:
            raise RuntimeError(f"{file} of {name} has no line {line.strip()!r} any more: see OTHERWISE")
        with open(path, "w") as f:
            f.write(code.replace(line, instead))
    return folder, private


def sliders(folder):
    """What the owner can turn while they play, as the game's rivet.toml has it: "" without any."""
    path = os.path.join(folder, "rivet.toml")
    found = re.search(r"^\[sliders\]\n.*?(?=^\[|\Z)", open(path).read(), re.M | re.S) if os.path.exists(path) else None
    return found[0] if found else ""


def place(rivet, folder, template, plain):
    """The game as build/place.rbxl, with its sliders unless it is `plain`: the Luau that players get."""
    run(rivet, "place", folder, "--template", template, *(["--sliders"] if sliders(folder) and not plain else []))


def digest(folder):
    """What the game is, whatever its version: the Luau written for it, what it keeps of its place, and its sliders."""
    sums = hashlib.sha256(sliders(folder).encode())
    for top in ("build/luau", "place"):
        for where, folders, files in os.walk(os.path.join(folder, top)):
            folders.sort()
            for file in sorted(files):
                if not file.endswith(".map"):
                    path = os.path.join(where, file)
                    sums.update(os.path.relpath(path, folder).encode())
                    sums.update(open(path, "rb").read())
    return sums.hexdigest()[:16]


def build_one(name, version, template, known, wanted, plain):
    rivet = os.path.join(MAIN, "compiler/target/release/rivet")
    folder, private = copy_of(name)
    run(rivet, "build", folder)
    luau = digest(folder)
    if not wanted and any(one["luau"] == luau for one in known.get(name, {}).values()):
        return None
    with open(os.path.join(folder, "version.rivet"), "w") as f:
        f.write(f'{NO_BASEPLATE}workspace.SetAttribute("Version", "{name}-{version}{"-p" + private if private else ""}")\n')
    keep(name, private)
    place(rivet, folder, template, plain)
    file = f"{name}-{version}.rbxl"
    shutil.copyfile(os.path.join(folder, "build/place.rbxl"), os.path.join(PLACES, file))
    return {"file": file, "version": version, "luau": luau,
            "built": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC")}


def fresh_template():
    template = os.path.join(CACHE, "template")
    run(sys.executable, os.path.join(ROOT, "tools/roblox-template.py"), template)
    return template


def build(names, commit, plain):
    commit = main_checkout(commit or newest_green())
    version = pull_request(commit)
    print(f"from main at #{version}")
    template = fresh_template()
    known, failed = read("places.json"), []
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        jobs = {name: pool.submit(build_one, name, version, template, known, bool(names), plain) for name in names or GAMES}
    known = read("places.json")
    for name, job in jobs.items():
        if job.exception():
            failed.append(name)
            print(f"{name}: not built\n{job.exception()}\n")
        elif made := job.result():
            known.setdefault(name, {})["new"] = {**made, "commit": commit}
            print(f"{name}: {made['file']}")
        else:
            print(f"{name}: the same as before")
    write("places.json", known)
    if failed:
        sys.exit(f"not built: {', '.join(failed)}")


def bare_copy(name, folder):
    """The game without its tests, with a mouse that stays where it is: the stand-in has none."""
    shutil.rmtree(folder, ignore_errors=True)
    copy_game(os.path.join(MAIN, GAMES[name]), folder)
    for file in os.listdir(folder):
        if file.endswith(".rivet"):
            path = os.path.join(folder, file)
            code = open(path).read()
            code = re.sub(r"\n(@\w+[^\n]*\n)*(test|bench|story)(\(| fn )[^\n]*\{\n.*?\n\}(?=\n)", "\n", code, flags=re.S)
            open(path, "w").write(code.replace("UserInputService.GetMouseDelta()", "Vector2(0, 0)"))


def rivet_test(*args):
    return [os.path.join(MAIN, "compiler/target/release/rivet"), "test", "--verbose", *args]


def look_one(name):
    """What stands on a new player's screen in the first 30 seconds: (second, words) at each change."""
    folder = os.path.join(CACHE, "look", name)
    bare_copy(name, folder)
    shutil.copyfile(os.path.join(ROOT, "tools/places-look.rivet"), os.path.join(folder, "places_look.rivet"))
    out = subprocess.run(rivet_test("--ping", "100", folder), capture_output=True, text=True)
    seen, last = [], None
    for second, words in re.findall(r"LOOK (\d+) ?(.*)", out.stdout):
        # A number that counts isn't a change.
        if (plain := re.sub(r"[\d.:]+", "0", words)) != last:
            seen.append((int(second), words))
            last = plain
    shadows = [(int(a), int(b), what) for a, b, what in re.findall(r"SHADOWS (\d+) (\d+) (.*)", out.stdout)]
    return seen, shadows, out.stdout + out.stderr


def keys(name, at):
    """Presses each key of a game in a play of its own, and says what differs from a play without."""
    folder = os.path.join(CACHE, "keys", name)
    bare_copy(name, folder)
    # What a key is for: the name of the field under it.
    offered = {}
    for file in sorted(os.listdir(folder)):
        if file.endswith(".rivet"):
            code = open(os.path.join(folder, file)).read()
            for listed, field in re.findall(r"@keys\((.*)\)\n\s+(\w+):", code):
                group = re.match(r"\(([^)]*)\)|(\.\w+)", listed)
                for key in re.findall(r"\.(\w+)", group[0] if group else ""):
                    offered[key] = field
    code = open(os.path.join(ROOT, "tools/places-keys.rivet")).read()
    for number, key in enumerate(["", ""] + list(offered)):
        press = f"    hold(ana, .{key})\n    await task.wait(0.4)\n    release(ana, .{key})\n" if key else "    await task.wait(0.4)\n"
        code += (f'test("KEY {number}") {{\n    let ana = await join("Ana")\n    await task.wait({at})\n'
                 f'    print("PRESS {key}.")\n{press}    await task.wait(1.6)\n}}\n\n')
    open(os.path.join(folder, "places_keys.rivet"), "w").write(code)
    out = subprocess.run(rivet_test(folder), capture_output=True, text=True)
    plays = []
    for line in out.stdout.splitlines():
        if pressed := re.search(r"PRESS (\w*)\.", line):
            plays.append((pressed[1], []))
        elif "SEEN " in line and plays and len(plays[-1][1]) < 8:
            plays[-1][1].append(line.split("SEEN ", 1)[1].split("~~"))
    # A play that our server can't go on with is left out of its output: that key only Roblox can say.
    tried = {key for key, _ in plays}
    unsaid = [key for key in offered if key not in tried]
    if len(plays) != len(offered) + 2 - len(unsaid) or len(unsaid) > 3 or not plays or not plays[0][1]:
        sys.exit(f"{name}: its plays didn't run\n" + (out.stdout + out.stderr)[-1500:])
    quiet = plays[0][1]
    if plays[1][1] != quiet:
        print(f"{name}: two plays without a key differ, so what follows is a guess")
    print(f"\n{name}, {at} s after they came")
    for key, seen in plays[2:]:
        changed = [what for i, what in enumerate(("words", "view", "things", "sounds"))
                   if any(a[i] != b[i] for a, b in zip(quiet, seen))]
        print(f"  {key:18} {offered[key]:10} {', '.join(changed) or 'NOTHING changes'}")
    for key in unsaid:
        why = re.search(r"has no `[^`\n]*`(?=[^\n]*it stops there)", out.stdout + out.stderr)
        print(f"  {key:18} {offered[key]:10} not tried here, {'our server ' + why[0] if why else 'its play stopped'}: press it on Roblox")


def senses(names):
    """`senses.py` on each game with people, played by whom tools/watch/ has for it."""
    if wrong := [name for name in names if name not in WALKS]:
        sys.exit(f"senses.py measures people who walk, and there are none in {', '.join(wrong)}: only in {', '.join(WALKS)}")
    env = dict(os.environ, RIVET=os.path.join(MAIN, "compiler/target/release/rivet"))
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        jobs = [(name, play, pool.submit(subprocess.run, [sys.executable, os.path.join(ROOT, "tools/senses.py"),
                                                          os.path.join(MAIN, GAMES[name]), "--play", play, "--seconds", seconds],
                                         capture_output=True, text=True, env=env, timeout=600))
                for name in names or WALKS for play, seconds in WALKS[name].items()]
        for name, play, job in jobs:
            out = job.result()
            print(f"\n{name}, {play}\n{out.stdout or out.stderr[-1500:]}", end="")
    if any(job.result().returncode for *_, job in jobs):
        sys.exit(1)


def long(name):
    """Near four minutes of a game, the most a test may take: what each side holds every 20 seconds."""
    folder = os.path.join(CACHE, "long", name)
    bare_copy(name, folder)
    shutil.copyfile(os.path.join(ROOT, "tools/places-long.rivet"), os.path.join(folder, "places_long.rivet"))
    # The memory of the scripts, once all that was thrown away is let go of: a name of Luau's that Rivet doesn't have.
    luau = os.path.join(CACHE, "long", f"luau-{name}")
    with open(luau, "w") as f:
        f.write(f"""#!/bin/sh
for one in "$@"; do
    if [ -f "$one" ]; then
        sed -i 's|print("HELD memory")|collectgarbage("collect") print("HELD memory " .. collectgarbage("count") // 1024)|' "$(dirname "$one")"/*.luau
    fi
done
exec {shutil.which(os.environ.get("RIVET_LUAU", "luau"))} "$@"
""")
    os.chmod(luau, 0o755)
    out = subprocess.Popen(rivet_test("--ping", "100", folder), env=dict(os.environ, RIVET_LUAU=luau), stdout=subprocess.PIPE,
                           stderr=subprocess.STDOUT, text=True)
    held = {"her": [], "server": [], "memory": []}
    for line in out.stdout:
        if found := re.search(r"HELD (her|server|memory) (\d+)", line):
            held[found[1]].append(int(found[2]))
        elif " error" in line or "stopped early" in line:
            print(f"{name}: {line.strip()[:200]}")
    return held


def look(names):
    if not os.path.exists(MAIN):
        sys.exit("nothing is built yet: python3 tools/places.py build")
    silent = []
    names = names or list(GAMES)
    with concurrent.futures.ThreadPoolExecutor(4) as pool:
        for name, (seen, shadows, out) in zip(names, pool.map(look_one, names)):
            print(f"\n{name}")
            for second, words in seen:
                print(f"  {second:2} s  {words[:300] or '(nothing)'}")
            if not seen:
                print("  its player's side didn't run:\n" + out[-400:])
            if not any(words and second <= 5 for second, words in seen):
                silent.append(name)
            dark = sum(one[0] for one in shadows)
            bare = sorted((one[1:] for one in shadows if one[1]), reverse=True)
            bright = sum(count for count, _ in bare)
            print(f"  {dark} of {dark + bright} things that stand near the player throw a shadow"
                  + (f"; not {', '.join(f'{count} {what}' for count, what in bare[:12])}" if bare else ""))
    if silent:
        sys.exit(f"nothing to read in the first 5 seconds: {', '.join(silent)}")


def long_all(names):
    dead = []
    with concurrent.futures.ThreadPoolExecutor(3) as pool:
        for name, held in zip(names, pool.map(long, names)):
            print(f"\n{name}, every 20 seconds: Instances, and the memory of both sides' scripts in MB")
            for side, counts in held.items():
                grows = len(counts) > 5 and min(counts[-3:]) > max(counts[2:5]) * 1.1
                print(f"  {side:7} {' '.join(map(str, counts)) or 'did not run'}{'   GROWS' if grows else ''}")
                if not counts:
                    dead.append(f"{name}, {side}")
    if dead:
        sys.exit(f"didn't run, so nothing is known of it: {'; '.join(dead)}")


def try_out(folder, out, baseplate, plain):
    """Any game's folder as a place, with this checkout's compiler."""
    subprocess.run(["cargo", "build", "-q", "--release"], cwd=os.path.join(ROOT, "compiler"), check=True)
    copy = os.path.join(CACHE, "try", os.path.basename(os.path.abspath(folder)))
    shutil.rmtree(copy, ignore_errors=True)
    copy_game(folder, copy)
    # Its end is no number: tools/here.py takes one for a pull request.
    now = datetime.datetime.now(datetime.timezone.utc)
    version = f"{os.path.basename(copy)}-try-{now:%d-%H%M}-g{run('git', 'rev-parse', '--short', 'HEAD').strip()}"
    with open(os.path.join(copy, "try_version.rivet"), "w") as f:
        f.write(f'{"" if baseplate else NO_BASEPLATE}workspace.SetAttribute("Version", "{version}")\n')
    place(os.path.join(ROOT, "compiler/target/release/rivet"), copy, fresh_template(), plain)
    shutil.copyfile(os.path.join(copy, "build/place.rbxl"), out)
    print(out)


def news(names):
    known, words = read("places.json"), read("words.json")
    if not os.path.exists(MAIN):
        sys.exit("nothing is built yet: python3 tools/places.py build")
    for name in names or GAMES:
        has = known.get(name, {})
        if "new" not in has:
            print(f"\n{name}: nothing new since {has['owner']['file'] if 'owner' in has else 'ever'}")
            continue
        new, old = has["new"], has.get("owner")
        print(f"\n{new['file']}, since {old['file'] if old else 'the first'}")
        if not old:
            continue
        paths = libraries(os.path.join(MAIN, GAMES[name])) + [GAMES[name]]
        for line in run("git", "log", "--format=%s", f"{old['commit']}..{new['commit']}", "--", *paths).splitlines():
            found = re.search(r"^(.*) \(#(\d+)\)$", line)
            title, number = (found[1], found[2]) if found else (line, "?")
            said = words.get(number, {}).get(name)
            if said is None:
                print(f"  * {number}: {title}")
            elif said:
                print(f"  {number}: {said}")


def passed(names):
    known = read("places.json")
    for name in names:
        new = known.get(name, {}).get("new") or sys.exit(f"{name}: nothing new is built")
        last = known[name].get("owner", {}).get("file")
        theirs = os.path.join(FILES, KNOWN[name])
        before = theirs.replace(".rbxl", "-old.rbxl")
        if os.path.exists(theirs):
            os.replace(theirs, before)
        shutil.copyfile(os.path.join(PLACES, new["file"]), theirs)
        known[name] = {"owner": new}
        write("places.json", known)
        # Builds that nobody will open again. The owner's last one stays: a message still links to it.
        for file in os.listdir(PLACES):
            if re.fullmatch(rf"{name}(-\d+)+\.rbxl", file) and file not in (new["file"], last):
                os.remove(os.path.join(PLACES, file))
        print(f"{name}: {KNOWN[name]} is {new['file']} now, the one before is {os.path.basename(before)}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("what", choices=["build", "news", "look", "keys", "senses", "long", "pass", "list", "try"])
    parser.add_argument("names", nargs="*", metavar="place")
    parser.add_argument("--from", dest="commit", help="another commit than main's newest that passed its checks")
    parser.add_argument("--baseplate", action="store_true", help="try: keep the template's baseplate")
    parser.add_argument("--plain", action="store_true", help="build, try: without the game's sliders, as players get it")
    parser.add_argument("--at", type=int, default=12, help="keys: seconds after the player came")
    args = parser.parse_args()
    if args.what == "try":
        if len(args.names) != 2 or not args.names[1].endswith(".rbxl"):
            parser.error("try takes a game's folder and the file to write: try my-game out.rbxl")
        return try_out(*args.names, args.baseplate, args.plain)
    if wrong := [name for name in args.names if name not in GAMES]:
        parser.error(f"no place {', '.join(wrong)}; there are {', '.join(GAMES)}")
    if args.what == "build":
        build(args.names, args.commit, args.plain)
    elif args.what == "news":
        news(args.names)
    elif args.what == "look":
        look(args.names)
    elif args.what == "keys":
        for name in args.names or GAMES:
            keys(name, args.at)
    elif args.what == "senses":
        senses(args.names)
    elif args.what == "long":
        long_all(args.names or list(GAMES))
    elif args.what == "pass":
        passed(args.names or parser.error("name the places that passed"))
    else:
        for name, has in read("places.json").items():
            print(f"{name}: " + ", ".join(f"{who} {one['file']}, {one['built']}" for who, one in sorted(has.items())))


if __name__ == "__main__":
    main()
