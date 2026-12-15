#!/usr/bin/env python3
"""How far each fork of Roblox's player scripts in the collection has fallen behind (pain 42,
research/player-scripts.md).

    python3 research/scripts/forkage.py /tmp/rc/repos /tmp/rc/extra/client-tracker > research/out/forks.tsv

The tracker is a clone of MaximumADHD/Roblox-Client-Tracker's `roblox` branch, deep enough to
reach 0.460 (2021-01-06): `git fetch --filter=blob:none --shallow-since=2021-01-01 origin roblox`.
For each file of a fork, every version of the script it copies in the tracker's history is
compared with it, comment and blank lines left out and spaces folded; the nearest is the version
with the fewest lines in one and not the other (the newest of equals). Then the nearest is
compared with Roblox's script today. A row per file, then a row per fork that sums its files:

    fork, file, lines, nearest path, nearest version, its date, lines only in the fork,
    lines only in Roblox's then, Roblox's lines today, lines Roblox took out since, put in since
"""
import difflib
import os
import re
import subprocess
import sys

REPOS, TRACKER = sys.argv[1], sys.argv[2]
HEAD = "FETCH_HEAD" if os.path.exists(os.path.join(TRACKER, ".git", "FETCH_HEAD")) else "HEAD"
PM = "scripts/PlayerScripts/StarterPlayerScripts/PlayerModule.module"
NEW_PM = "scripts/PlayerScripts/StarterPlayer/PlayerModule"


def git(*args, check=True):
    return subprocess.run(["git", "-C", TRACKER, *args], capture_output=True, text=True, errors="replace", check=check).stdout


def norm(text):
    out = []
    for line in text.replace("\r\n", "\n").split("\n"):
        line = re.sub(r"\s+", " ", line).strip()
        if line and not line.startswith("--"):
            out.append(line)
    return out


def differ(a, b):
    matcher = difflib.SequenceMatcher(None, a, b, autojunk=False)
    same = sum(block.size for block in matcher.get_matching_blocks())
    return len(a) - same, len(b) - same


blobs = {}


def blob(ref, path):
    sha = git("rev-parse", f"{ref}:{path}", check=False).strip()
    if len(sha) != 40:
        return None
    if sha not in blobs:
        blobs[sha] = norm(git("cat-file", "-p", sha))
    return blobs[sha]


def nearest(fork_file, paths, now_path=None):
    mine = norm(open(fork_file, encoding="utf-8", errors="replace").read())
    best = None
    for path in paths:
        for line in git("log", "--format=%H %cs %s", HEAD, "--", path).splitlines():
            commit, day, subject = line.split(" ", 2)
            theirs = blob(commit, path)
            if theirs is None:
                continue
            only_mine, only_theirs = differ(mine, theirs)
            if best is None or only_mine + only_theirs < best[0]:
                best = (only_mine + only_theirs, only_mine, only_theirs, path, commit, day, subject.split(" ")[0])
    if best is None:
        return None
    _, only_mine, only_theirs, path, commit, day, version = best
    now = blob(HEAD, now_path or path) or []
    gone, added = differ(blob(commit, path), now) if now else (0, 0)
    return [len(mine), path, version, day, only_mine, only_theirs, len(now), gone, added]


def module_path(rel):
    rel = re.sub(r"\.(luau|lua)$", "", rel)
    rel = re.sub(r"\.(client|server)$", "", rel)
    if rel == "init":
        return PM + ".lua"
    if rel.endswith("/init"):
        rel = rel[: -len("/init")]
    return f"{PM}/{rel}.lua"


animate = sorted({p for p in git("log", "--name-only", "--format=", HEAD, "--", "avatar/").split("\n") if "nimate" in p and p.endswith(".lua")})
R15_NOW = "avatar/scripts/humanoidAnimateR15.lua"
R6_NOW = "avatar/unification/humanoidClassicAnimate.lua"

forks = []
for name, base in [("Luanoid PlayerModule", "raphtalia_Luanoid/assets/PlayerModule"), ("Traitor PlayerModule", "Skekdog_Traitor/Source/Shared/PlayerModule")]:
    root = os.path.join(REPOS, base)
    for folder, _, files in sorted(os.walk(root)):
        for f in sorted(files):
            if f.endswith((".lua", ".luau")):
                full = os.path.join(folder, f)
                forks.append((name, full, [module_path(os.path.relpath(full, root))], None))
forks += [
    ("Traitor PlayerModule", "Skekdog_Traitor/Services/StarterPlayer/StarterPlayerScripts/PlayerModule.luau", [PM + ".lua"], None),
    ("gravity-controller PlayerScriptsLoader", "AngleOpera_gravity-controller/GravityController/Client/PlayerScriptsLoader/init.client.luau", ["scripts/PlayerScripts/StarterPlayerScripts/PlayerScriptsLoader.lua"], None),
    ("gravity-controller RbxCharacterSounds", "AngleOpera_gravity-controller/GravityController/Client/RbxCharacterSounds/init.client.luau", ["scripts/PlayerScripts/StarterPlayerScriptsCommon/RbxCharacterSounds.lua"], None),
    ("gravity-controller Animate R15", "AngleOpera_gravity-controller/GravityController/Client/Animate/R15.luau", animate, R15_NOW),
    ("gravity-controller Animate R6", "AngleOpera_gravity-controller/GravityController/Client/Animate/R6.luau", animate, R6_NOW),
    ("Purse", "ryanlua_purse/src/init.luau", ["scripts/CoreScripts/Modules/BackpackScript.lua"], None),
    ("Satchel", "RyanLua_Satchel/src/init.luau", ["scripts/CoreScripts/Modules/BackpackScript.lua"], None),
    ("ShiftUnlocked ForkedPopper", "Yiannis123Git_ShiftUnlocked/src/ForkedPopper.lua", [PM + "/CameraModule/ZoomController/Popper.lua"], None),
    ("input-actions CameraInput", "Velover_input-actions/src/RawInputHandler/CameraInput/init.luau", [PM + "/CameraModule/CameraInput.lua", NEW_PM + "/CameraModule/CameraInput.lua"], None),
    ("character-animate R15", "EgoMoose_character-animate/src/AnimateR15.lua", animate, R15_NOW),
    ("character-animate R6", "EgoMoose_character-animate/src/AnimateR6.lua", animate, R6_NOW),
    ("PlayerAnimator", "NotBlackrus_PlayerAnimator/src/Custom_Animate/StarterPlayerScripts/AnimateHandler/init.client.luau", animate, R15_NOW),
    ("BetterReplication Animate", "PogoDigitalism_BetterReplication/src/BetterReplication/Interface/Rig/Animate.client.luau", animate, R15_NOW),
    ("Imperium BotAnimateR15", "Skekdog_Imperium/src/ServerScriptService/Game/Imperium/Util/BotAnimateR15/init.server.luau", animate, R15_NOW),
    ("Imperium BotAnimateR6", "Skekdog_Imperium/src/ServerScriptService/Game/Imperium/Util/BotAnimateR6/init.server.luau", animate, R6_NOW),
    ("Super Nostalgia Zone Animator", "MaximumADHD_Super-Nostalgia-Zone/Client/Animator.client.lua", animate, R6_NOW),
]

sums = {}
for name, path, paths, now in forks:
    full = path if os.path.isabs(path) else os.path.join(REPOS, path)
    row = nearest(full, paths, now)
    if row is None:
        print("\t".join(["file", name, os.path.relpath(full, REPOS), "not in Roblox's history: the fork's own"]))
        continue
    print("\t".join(["file", name, os.path.relpath(full, REPOS)] + [str(x) for x in row]))
    s = sums.setdefault(name, {"files": 0, "lines": 0, "own": 0, "theirs": 0, "now": 0, "gone": 0, "added": 0, "versions": set()})
    s["files"] += 1
    s["lines"] += row[0]
    s["own"] += row[4]
    s["theirs"] += row[5]
    s["now"] += row[6]
    s["gone"] += row[7]
    s["added"] += row[8]
    s["versions"].add((row[3], row[2]))
for name, s in sums.items():
    days = sorted(s["versions"])
    span = days[0][1] + " " + days[0][0] if len(days) == 1 else f"{days[0][1]} {days[0][0]} to {days[-1][1]} {days[-1][0]}"
    print("\t".join(["fork", name, str(s["files"]), str(s["lines"]), span, str(s["own"]), str(s["theirs"]), str(s["now"]), str(s["gone"]), str(s["added"])]))
