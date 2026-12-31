#!/usr/bin/env python3
"""Asks what only a player's side of a running game can say: the real app, and our own test player's side.

    python3 tests/player/ask.py here [group ...]       our own test player's side; writes ours.txt
    python3 tests/player/ask.py build <place.rbxl>     the place that asks by itself
    python3 tests/player/ask.py go <out folder>        puts it into the private place, waits until everything is written down
                                                       there, and writes real.txt
    python3 tests/player/ask.py beside                 what differs, group by group
    python3 tests/player/ask.py held                   asks our side and stops when it answers anything otherwise than the app
                                                       that otherwise.txt doesn't name (3 seconds; the tests run it)
    python3 tests/player/ask.py told <answers> ...     joins the rounds that were asked and leaves out what is about whoever played

README.md says what is asked. `go` needs somebody who opens the app at the private place, and **that is the owner's PC and
account: it waits for their yes, each time.** The place asks once in each server, begins by itself and needs nobody but for
the group `keys`, whose steps stand in keys.txt.
"""
import collections
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import time

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path[:0] = [os.path.join(ROOT, "tools"), os.path.join(ROOT, "tests/standin")]
SOUND = "rbxassetid://9120386436"  # 0.419 seconds, one of Roblox's own
STORE = "asked in the app"
SCREEN = "screen = { 2560, 1440 }"  # where the real app was asked
SERVICES = ["LocalPlayer", "Humanoid", "Camera", "Workspace", "Players", "Lighting", "GuiService", "UserInputService", "StarterGui",
            "StarterPlayer", "SoundService", "RunService", "TextChatService", "ReplicatedStorage", "VRService", "Teams"]
# What says something else each time, or is about whoever plays: it isn't written down.
NOT_THESE = {"UserId", "Name", "DisplayName", "AccountAge", "FollowUserId", "CharacterAppearanceId", "JobId", "UniqueId", "HistoryId", "LocaleId",
             "HasVerifiedBadge", "MembershipType", "SystemLocaleId", "PartyId", "User", "AgeChecked", "HasRobloxSubscription", "DeviceTrustLevel", "Parent", "Character", "Archivable", "ClassName"}


def read(name):
    with open(os.path.join(HERE, name), encoding="utf-8") as f:
        return f.read()


def luau(v):
    if isinstance(v, dict):
        return "{ " + ", ".join(f"[{json.dumps(k)}] = {luau(x)}" for k, x in v.items()) + " }"
    if isinstance(v, list):
        return "{ " + ", ".join(map(luau, v)) + " }"
    return json.dumps(v)


def names():
    """The classes a script can make, and some services, each with all that can be read of it."""
    own, above, made, name = {}, {}, [], None
    with open(os.path.join(ROOT, "compiler/roblox/api.txt"), encoding="utf-8") as f:
        for line in f:
            if head := re.match(r"class (\w+) ?(\w*) ?(.*)", line):
                name, above[head[1]], own[head[1]] = head[1], head[2], []
                if "creatable" in head[3]:
                    made.append(name)
            elif name and (prop := re.match(r"  prop (\w+)", line)):
                own[name].append(prop[1])

    def all_of(name):
        out = []
        while name in own and name not in ("Instance", "Object"):
            out += [p for p in own[name] if p not in NOT_THESE and p not in out]
            name = above[name]
        return sorted(out)

    services = [{"name": s, "props": all_of("Player" if s == "LocalPlayer" else s)} for s in SERVICES]
    return {"classes": {c: p for c in sorted(made) if (p := all_of(c))}, "services": services, "sound": SOUND}


def faces():
    """The weights and slants whose letters the test server doesn't know: a "?" in `FACES`."""
    with open(os.path.join(ROOT, "compiler/src/standin/screen.luau"), encoding="utf-8") as f:
        table = re.search(r"local FACES = \{\n(.*?)\n\t\}", f.read(), re.S)[1]
    weights, out = ["Thin", "ExtraLight", "Light", "Regular", "Medium", "SemiBold", "Bold", "ExtraBold", "Heavy"], []
    for family, value in re.findall(r'(\w+) = "([^"]*)"', table):
        for style, row in zip(("Normal", "Italic"), value.split("|")):
            row = row.split()
            row = row * 9 if len(row) == 1 else row
            out += [{"name": f"{family} {w} {style}", "family": f"rbxasset://fonts/families/{family}.json", "weight": w, "style": style}
                    for w, which in zip(weights, row) if which == "?"]
    return out


def begins(more=""):
    return (f"{read('kit.luau')}\n{more}local falling = (function()\n{read('falling.luau')}\nend)()\nlocal ask_all = (function(...)\n{read('client.luau')}\nend)")


def client(tail, more=""):
    return f"{begins(more)}\nlocal names, faces = {luau(names())}, {luau(faces())}\n{tail}"


# Our test server has no `RemoteFunction` that a player calls: here two events take its place.
ASKS = """
S.go = (function()
	local home, n, waits = game:GetService("ReplicatedStorage"):WaitForChild("Asked"), 0, {}
	local there, back = home:WaitForChild("There"), home:WaitForChild("Back")
	back.OnClientEvent:Connect(function(id, ...)
		local thread = waits[id]
		waits[id] = nil
		task.spawn(thread, ...)
	end)
	local function given(ok, ...)
		if not ok then
			error((...), 0)
		end
		return ...
	end
	return { InvokeServer = function(_, ...)
		n += 1
		waits[n] = coroutine.running()
		there:FireServer(n, ...)
		return given(coroutine.yield())
	end }
end)()
"""
ANSWERS = """
made("RemoteEvent", "There", home).OnServerEvent:Connect(function(player, id, what, ...)
	if what == "said" then
		return home.Back:FireClient(player, id, true, true)
	end
	home.Back:FireClient(player, id, pcall(halves[what], player, ...))
end)
made("RemoteEvent", "Back", home)
"""


def here(only):
    """Through the way that others' questions take: this side's program is put in place of a test's own."""
    os.environ.setdefault("R_ENGINE", "/nowhere")
    text = open(os.path.join(ROOT, "tests/standin/outside-player.py"), encoding="utf-8").read()
    way = {"__file__": os.path.join(ROOT, "tests/standin/outside-player.py"), "__name__": "outside_player"}
    exec(compile(text[:text.index("\ndef source(")], "outside-player.py", "exec"), way)
    with tempfile.TemporaryDirectory(prefix="rivet-asked-") as folder:
        put = way["template"](folder)
        task = os.path.join(folder, "side/task.luau")
        with open(task) as f:
            code = f.read()
        join = '\trivet_play.join("Player1"'
        assert code.count(join) == 1 and code.count("screen = { 1920, 1080 }") == 1
        code = code.replace("screen = { 1920, 1080 }", SCREEN)
        code = code.replace(join, f"\ttask.spawn(function()\n{read('kit.luau')}\n{read('server.luau').replace("home.Parent = Replicated", ANSWERS + "home.Parent = Replicated")}\nend)\n{join}").replace("waited > 125", "waited > 900")
        with open(task, "w") as f:
            f.write(code)
        tail = ("ask_all(names, faces, nil, falling)(function(name, lines)\n\tfor _, line in lines do\n\t\tprint(`{name} :: {line}`)\n\tend\nend, "
                f"{luau(only) if only else 'nil'})\n")
        at = os.path.join(folder, "asked.luau")
        with open(at, "w") as f:
            f.write("--!gaps aloud\n" + client(tail, ASKS) + f"-- {way['USES']}\n--[==[ what the server's half uses\n{read('server.luau')}\n]==]\n")
        ran = subprocess.run([way["RIVET"], "standin", at], capture_output=True, text=True, cwd=folder, env={**os.environ, "RIVET_LUAU": put})
    return ran.stdout + ran.stderr


def build(out, key, only=None):
    import places
    folder = os.path.join(places.CACHE, "asked")
    shutil.rmtree(folder, ignore_errors=True)
    os.makedirs(folder)
    open(os.path.join(folder, "rivet.toml"), "w").close()
    with open(os.path.join(folder, "main.rivet"), "w") as f:
        f.write('workspace.SetAttribute("Version", "asked")\n')
    keep = f"""
local store = game:GetService("DataStoreService"):GetDataStore({json.dumps(STORE)})
local KEY = {json.dumps(key)}
function S.keep(name, lines)
	local all = `{{name}}\\n{{table.concat(lines, "\\n")}}\\n`
	-- A data store refuses bytes that are no text, and the whole group with them.
	if not utf8.len(all) then
		all = string.gsub(all, "[\\128-\\255]", function(c)
			return string.format("\\\\x%02x", string.byte(c))
		end)
	end
	for i = 1, 5 do
		if pcall(store.SetAsync, store, `{{KEY}} {{name}}`, all) then
			print(`ASKED KEPT {{name}} {{#lines}}`)
			return true
		end
		task.wait(2 * i)
	end
	warn(`ASKED LOST {{name}}`)
	return false
end
"""
    tail = """
if not game:IsLoaded() then
	game.Loaded:Wait()
end
local shows = Instance.new("ScreenGui")
shows.ResetOnSpawn, shows.IgnoreGuiInset, shows.Parent = false, true, game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
local line = Instance.new("TextLabel")
line.Size, line.Position, line.TextScaled, line.Active, line.Parent = UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 1, -40), true, false, shows
print("ASKED BEGINS")
local call = game:GetService("ReplicatedStorage"):WaitForChild("Asked"):WaitForChild("Go")
all(function(name, lines)
	call:InvokeServer("said", name, lines)
end, ONLY)
line.Text = "All asked. Close the app."
print("ASKED OVER")
"""
    tail = tail.replace("ONLY", luau(only) if only else "nil")
    # The first lines of a program say what is there when it begins, so nothing waits before them.
    tail = ("local shown_line\nlocal all = ask_all(names, faces, function(what)\n\tprint(`ASKED NOW {what}`)\n\tif shown_line then\n\t\tshown_line.Text = what\n\tend\nend, falling)\n"
            + tail.replace('print("ASKED BEGINS")', 'shown_line = line\nprint("ASKED BEGINS")'))
    # The template is what lies in the private place, so the two scripts that measured the last game are still in it. They
    # ran beside the questions once, and their table lay over the screen (2026-12-31).
    for where, text in (("ServerScriptService/Asked.server.luau", f"{read('kit.luau')}{keep}{read('server.luau')}"),
                        ("StarterPlayer/StarterPlayerScripts/Asked.client.luau", client(tail)),
                        ("ReplicatedFirst/Measured.client.luau", "-- nothing\n"),
                        ("ServerScriptService/Measured.server.luau", "-- nothing\n")):
        path = os.path.join(folder, "place", where)
        os.makedirs(os.path.dirname(path), exist_ok=True)
        with open(path, "w") as f:
            f.write("--!nocheck\n" + text)
    places.place(os.environ.get("RIVET") or os.path.join(ROOT, "compiler/target/release/rivet"), folder, places.fresh_template(), True)
    readied(os.path.join(folder, "build/place.rbxl"), out)


def readied(place, out):
    """Turns `Workspace.StreamingEnabled` on in a place file, which `rivet place` leaves as the template has it, and stops
    where the template brought a program along that would run beside the questions."""
    sys.path.insert(0, os.path.join(ROOT, "tools/watch"))
    from shapes import unpacked
    with open(place, "rb") as f:
        data = f.read()
    at, of, new, others = 32, {}, None, set()
    while at < len(data):
        kind, packed, size = data[at:at + 4], *struct.unpack_from("<II", data, at + 4)
        end = at + 16 + (packed or size)
        if kind in (b"INST", b"PROP"):
            body = unpacked(data[at + 16:end]) if packed else data[at + 16:end]
            which, long = struct.unpack_from("<II", body)
            name, rest = body[8:8 + long], body[8 + long:]
            if kind == b"INST":
                of[which] = name
            elif of.get(which) == b"Workspace" and name == b"StreamingEnabled":
                body = body[:-1] + b"\1"
                new = data[:at] + kind + struct.pack("<III", 0, len(body), 0) + body + data[end:]
            elif of.get(which) in (b"Script", b"LocalScript") and name == b"Name":
                i = 1
                while i < len(rest):
                    n, = struct.unpack_from("<I", rest, i)
                    others.add(rest[i + 4:i + 4 + n].decode())
                    i += 4 + n
        at = end
    if others - {"Asked", "Measured", "start"}:
        sys.exit(f"the template brings programs along: {', '.join(sorted(others - {'Asked', 'Measured', 'start'}))}. Leave them out in `build`")
    if new is None:
        sys.exit("the template says nothing of StreamingEnabled")
    with open(out, "wb") as f:
        f.write(new)


GROUPS = re.findall(r'^ask\("([^"]+)"', read("client.luau"), re.M) + ["leaving"]


def go(out):
    import app
    if not app.private():
        sys.exit("The place isn't private. Nothing was put there.")
    os.makedirs(out, exist_ok=True)
    key = f"asked {int(time.time())}"
    file = os.path.join(out, "asked.rbxl")
    build(file, key)
    print(f"{key} lies in the place, version {app.lay(file)}. Open it now", flush=True)
    since, said = time.time(), []
    while len(said) < len(GROUPS):
        if time.time() - since > 2400:
            print(f"after 40 minutes {len(GROUPS) - len(said)} groups are missing, from {GROUPS[len(said)]!r} on", flush=True)
            break
        time.sleep(20)
        said += app.stored(STORE, [f"{key} {name}" for name in GROUPS[len(said):]])
        with open(os.path.join(out, "real.txt"), "w") as f:
            f.write("\n".join(said))
        print(f"{len(said)} of {len(GROUPS)}", flush=True)


def groups(text):
    """Each answer by its group and question."""
    out, name = {}, None
    for line in text.split("\n"):
        line = line.removeprefix("Player1: ")
        if line.startswith("--gap--") or re.match(r"\./\w+\.luau:\d+", line):
            continue  # what our own side lacks, and where it stopped, said between two answers
        if line in GROUPS:
            name = line
        elif " :: " in line and line.split(" :: ")[0] in GROUPS:
            name, line = line.split(" :: ", 1)
            out.setdefault(name, []).append(line)
        elif name and line:
            out.setdefault(name, []).append(line)
    return out


# What is too long for here and compared elsewhere: letters go into `letters.luau`, and where parts fall waits until a game
# needs falling. Whoever asks keeps the whole answers.
LONG = {"letters", "falls", "free fall"}


def told(files):
    """Of each group the round that says most, without what is about whoever played: this repository is public."""
    best, whose = {}, set()
    for file in files:
        with open(file, encoding="utf-8") as f:
            text = f.read()
        whose |= set(re.findall(r"Players\.(\w+)\.PlayerScripts", text))
        for name, lines in groups(text).items():
            lost = sum("nobody" in line for line in lines)
            if name not in LONG and (name not in best or (-lost, len(lines)) > best[name][0]):
                best[name] = (-lost, len(lines)), lines
    out = []
    for name in GROUPS:
        lines = best.get(name, (0, []))[1]
        lines = [line for line in lines if not line.startswith("the keys' names") and not re.match(rf"[\w.]+\.({'|'.join(NOT_THESE)}): ", line)]
        out += [name, *lines] if lines else []
    said = "\n".join(out) + "\n"
    for who in whose:
        said = said.replace(who, "Player1")
    return said


NUMBER = re.compile(r"-?\d+\.?\d*(?:e-?\d+)?")


def same(a, b):
    """Whether two answers are one but for the last digits of a number: a place on a screen of 2,560 has seven."""
    return a == b or (a is not None and b is not None and NUMBER.sub("#", a) == NUMBER.sub("#", b)
                      and all(abs(float(x) - float(y)) <= max(1e-3, abs(float(x)) * 1e-6) for x, y in zip(NUMBER.findall(a), NUMBER.findall(b))))


def otherwise(ours):
    """Each group with what the app said, what our side says, and the questions that both answer otherwise."""
    real, ours = groups(read("real.txt")), groups(ours)
    for name in GROUPS:
        a, b = (dict(line.partition(": ")[::2] for line in all_.get(name, [])) for all_ in (real, ours))
        yield name, a, b, [k for k in {**a, **b} if not same(a.get(k), b.get(k))]


def twice(ours):
    """What our side answers another number of times than the app: one that comes doubled is a fault as well."""
    counts = [{name: collections.Counter(line.partition(": ")[0] for line in lines) for name, lines in groups(text).items()}
              for text in (read("real.txt"), ours)]
    return [f"{name}: {k}, answered {counts[1][name][k]} times" for name, real in counts[0].items() if name in counts[1]
            for k, n in real.items() if counts[1][name][k] > n]


def held():
    ours = here([])
    # A fault is planted first: a check that doesn't find it would let every other one through too.
    planted = ours.replace("handlers 1 to 4 (3 is a Once) of Heartbeat: 4 3 2 1", "handlers 1 to 4 (3 is a Once) of Heartbeat: 1 2 3 4")
    assert planted != ours and sum(len(other) for *_, other in otherwise(planted)) == sum(len(other) for *_, other in otherwise(ours)) + 1
    assert len(twice(ours + "\nhandlers :: handlers 1 to 4 (3 is a Once) of Heartbeat: 4 3 2 1")) == len(twice(ours)) + 1
    known, fits, wrong, asked = [], set(), twice(ours), 0
    for line in read("otherwise.txt").split("\n"):
        if line.startswith("\t"):
            known.append(line.strip().split(": ", 1))
    for name, a, _, other in otherwise(ours):
        if name in LONG or not a:
            continue
        asked += len(a)
        for k in other:
            if k not in a:
                continue  # the app was never asked that
            of = [i for i, (group, what) in enumerate(known) if re.fullmatch(group, name) and re.fullmatch(what, k)]
            fits |= set(of)
            if not of:
                wrong.append(f"{name}: {k}")
    wrong += [f"no longer otherwise, take it out of otherwise.txt: {': '.join(line)}" for i, line in enumerate(known) if i not in fits]
    print("\n".join(wrong) or f"{asked} answers of the app: ours are the same but for what otherwise.txt names")
    return bool(wrong)


def beside():
    for name, a, b, other in otherwise(read("ours.txt")):
        print(f"\n## {name}: {len(a)} answers, {len(other)} otherwise")
        for k in other:
            print(f"{k}\n    Roblox: {a.get(k, '(nothing)')[:600]}\n    ours:   {b.get(k, '(nothing)')[:600]}")


if __name__ == "__main__":
    what, *more = sys.argv[1:] or [""]
    if what == "here":
        said = here(more)
        if more:
            print(said)
        else:
            with open(os.path.join(HERE, "ours.txt"), "w", encoding="utf-8") as to:
                to.write(said)
            print({name: len(all_) for name, all_ in groups(said).items()})
    elif what == "build":
        build(more[0], "asked by hand")
    elif what == "go":
        go(more[0])
    elif what == "told":
        with open(os.path.join(HERE, "real.txt"), "w", encoding="utf-8") as to:
            to.write(told(more))
    elif what == "beside":
        beside()
    elif what == "held":
        sys.exit(held())
    else:
        sys.exit(__doc__)
