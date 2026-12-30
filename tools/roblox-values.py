#!/usr/bin/env python3
"""Ask a real server what every property of Roblox's is before a game sets it.

    python3 tools/roblox-values.py
    python3 tools/roblox-values.py --scales      only scales.txt
    python3 tools/roblox-values.py --pairs
    RIVET=compiler/target/release/rivet python3 tools/roblox-values.py --begins

Writes compiler/roblox/values.txt, which Rivet's own test server answers from:
for each property of every class a script can make, the value a new one has,
how far a number can go, whether Roblox keeps it whole, and which other
properties change with it; and compiler/roblox/scales.txt, what of a class
grows when its model does. It asks a server of the test place, all in one run
of a few seconds, and saves nothing there. compiler/roblox/README.md says how
a line reads. Needs what tools/roblox-run.py needs.

A new thing doesn't show what one property does to another that a game has set:
`TextWrapped = false` turns `TextScaled` off again. `--pairs` sets every two
properties of each class one after the other, in ten seconds, and prints which
undoes which where values.txt doesn't say so. src/standin/worked.luau says
those, by hand.

What stands in a game from the start, Workspace and the other services, is as
the place's file says. `--begins` builds a game with nothing in it, saves it
as a new version of our own private place, never published, asks a server of
that version what each of its services is like, and writes
compiler/roblox/begins.txt. Then the same with Server Authority, and what is
other then. Those versions' numbers are `empty` and `authority` in
tools/roblox-test-place.json: tests/standin/check.py asks there, so that its
answers don't hang on what somebody last put into the place.
"""
import collections
import importlib.util
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROBLOX = os.path.join(HERE, "..", "compiler", "roblox")
# A class that draws Roblox's own tests.
SKIP = {"RenderingTest"}

TASK = """
local function f(n) return string.format("%.17g", n) end
local function g(n)
	-- the shortest text that gives this 32-bit number again
	for p = 1, 9 do
		local s = string.format(`%.{p}g`, n)
		if vector.create(tonumber(s) :: number, 0, 0).x == n then return tostring(tonumber(s)) end
	end
	for p = 10, 17 do
		local s = string.format(`%.{p}g`, n)
		if tonumber(s) == n then return tostring(n) end
	end
	return f(n)
end
local function list(...)
	local t = {}
	for i, n in { ... } do t[i] = g(n) end
	return table.concat(t, " ")
end
local function say(v: any): string
	local t = typeof(v)
	if t == "number" then return g(v)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return string.format("%q", v)
	elseif t == "nil" then return "nil"
	elseif t == "Vector3" then return list(v.X, v.Y, v.Z)
	elseif t == "Vector2" then return list(v.X, v.Y)
	elseif t == "UDim2" then return list(v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset)
	elseif t == "UDim" then return list(v.Scale, v.Offset)
	elseif t == "Color3" then return list(v.R, v.G, v.B)
	elseif t == "CFrame" then return list(v:GetComponents())
	elseif t == "BrickColor" then return v.Name
	elseif t == "EnumItem" then return v.Name
	elseif t == "Rect" then return list(v.Min.X, v.Min.Y, v.Max.X, v.Max.Y)
	elseif t == "NumberRange" then return list(v.Min, v.Max)
	elseif t == "NumberSequence" then
		local o = {}
		for i, k in v.Keypoints do o[i] = list(k.Time, k.Value, k.Envelope) end
		return table.concat(o, ", ")
	elseif t == "ColorSequence" then
		local o = {}
		for i, k in v.Keypoints do o[i] = list(k.Time, k.Value.R, k.Value.G, k.Value.B) end
		return table.concat(o, ", ")
	elseif t == "Font" then return `{v.Weight.Name} {v.Style.Name} {v.Family}`
	elseif t == "Content" then return if v.Uri then string.format("%q", v.Uri) else v.SourceType.Name
	elseif t == "PhysicalProperties" then return list(v.Density, v.Friction, v.Elasticity, v.FrictionWeight, v.ElasticityWeight)
	elseif t == "Instance" then return `?{v.ClassName} {v.Name}`
	end
	return `?{t} {v}`
end
local function other(t, v)
	if t == "bool" then return not v end
	if t == "int" then return if v == 3 then 2 else 3 end
	if t == "number" then return if v == 0.5 then 0.25 else 0.5 end
	if t == "string" or t == "any" and type(v) == "string" then return if v == "a" then "b" else "a" end
	if t == "Vector3" then return if v == Vector3.new(1, 2, 3) then Vector3.new(2, 2, 2) else Vector3.new(1, 2, 3) end
	if t == "Vector2" then return if v == Vector2.new(0.5, 0.25) then Vector2.new(0.2, 0.2) else Vector2.new(0.5, 0.25) end
	if t == "UDim2" then return UDim2.new(0.5, 3, 0.25, 7) end
	if t == "UDim" then return UDim.new(0.5, 3) end
	if t == "Color3" then return Color3.new(0.5, 0.25, 0.125) end
	if t == "CFrame" then return CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) end
	if t == "Rect" then return Rect.new(1, 2, 3, 4) end
	if t == "NumberRange" then return NumberRange.new(0.25, 0.75) end
	if t == "BrickColor" then return BrickColor.new("Bright red") end
	if t == "Font" then return Font.new("rbxasset://fonts/families/Arial.json", Enum.FontWeight.Bold) end
	if t == "Content" then return Content.fromUri("rbxassetid://1") end
	if t == "NumberSequence" then return NumberSequence.new(0.25) end
	if t == "ColorSequence" then return ColorSequence.new(Color3.new(0.5, 0.25, 0.125)) end
	if t == "PhysicalProperties" then return PhysicalProperties.new(2, 0.5, 0.5) end
	if t == "Faces" then return Faces.new(Enum.NormalId.Top) end
	if t == "Axes" then return Axes.new(Enum.Axis.X) end
	if t == "BasePart" or t == "PVInstance" or t == "Instance" then return Instance.new("Part") end
	if string.sub(t, 1, 5) == "Enum." then
		for _, item in (Enum :: any)[string.sub(t, 6)]:GetEnumItems() do
			if item ~= v then return item end
		end
	end
	local ok, made = pcall(Instance.new, t)
	return if ok then made else nil
end
local function same(a, b) return a == b or (a ~= a and b ~= b) end
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local TRIES = { 1e9, -1e9, 1e12, 2.6, 2.4, -2.6, 0, 0.3, 1 }
local BIG = {
	Vector3 = { Vector3.one * 1e6, Vector3.one * -1e6, Vector3.new(1, 2, 3) }, Vector2 = { Vector2.one * 1e6, Vector2.one * -1e6, Vector2.new(1, 0.5) },
	Color3 = { Color3.new(2, 2, 2), Color3.new(-1, -1, -1), Color3.new(0.3, 0.3, 0.3) }, NumberRange = { NumberRange.new(-1e6, 1e6), NumberRange.new(0.3, 0.4) },
}
local function set(one, name, v)
	return pcall(function() one[name] = v end)
end
local out = {}
-- Whom a new thing tells when a property is set, in Roblox's order: `Changed` for each name, and `-` for one whose own
-- signal says nothing. Events come once the thread waits, so all are asked first and heard after.
local told = {}
local function listen(class, name, t)
	local heard, names = {}, {}
	for round = 1, 2 do
		local one = Instance.new(class) :: any
		if one:IsA("ValueBase") and name ~= "Name" then return end
		local ok, v = pcall(function() return other(t, one[name]) end)
		if not ok or v == nil then return end
		one.Changed:Connect(function(what)
			if round == 1 then table.insert(names, what) else heard[what] = heard[what] or false end
		end)
		if round == 2 then
			for _, what in told[`{class}.{name}`] or {} do
				pcall(function() one:GetPropertyChangedSignal(what):Connect(function() heard[what] = true end) end)
			end
		end
		if not set(one, name, v) then return end
		if round == 1 then
			coroutine.yield()
			told[`{class}.{name}`] = names
		end
	end
	coroutine.yield()
	for i, what in names do
		if not heard[what] then names[i] = what .. "-" end
	end
end
do
	local asked = {}
	for n, row in ROWS do
		if row[2] == "new" then
			for name, t in string.gmatch(row[3], "(%S+):(%S+):w") do
				local thread = coroutine.create(listen)
				coroutine.resume(thread, row[1], name, t)
				table.insert(asked, thread)
			end
		end
		if n % 30 == 0 or n == #ROWS then
			for _ = 1, 2 do
				task.wait()
				task.wait()
				for _, thread in asked do
					if coroutine.status(thread) == "suspended" then coroutine.resume(thread) end
				end
			end
			asked = {}
		end
	end
end
for n, row in ROWS do
	local class, how, props = row[1], row[2], row[3]
	local function made(inside: boolean): any
		local ok, one = pcall(function(): any
			return if how == "new" then Instance.new(class) elseif how == "found" then (workspace :: any)[class] else game:GetService(class)
		end)
		if not ok then return nil end
		if inside then
			if one:IsA("BasePart") then one.Anchored = true end
			pcall(function() one.Parent = if one:IsA("GuiObject") then gui else workspace end)
		end
		return one
	end
	local one = made(false)
	if one == nil then continue end
	local names, numbers, start = {}, {}, {}
	for name, t, w in string.gmatch(props, "(%S+):(%S+):(%a)") do
		local ok, v = pcall(function() return one[name] end)
		if ok then
			table.insert(names, { name, t, w })
			start[name] = v
			if type(v) == "number" and w == "w" then table.insert(numbers, name) end
		end
	end
	local moves = {}
	for _, inside in if how == "new" then { false, true } else {} do
		for _, p in names do
			if p[3] == "w" then
				local two = made(inside)
				local before = {}
				for _, q in names do before[q[1]] = two[q[1]] end
				local ok, v = pcall(other, p[2], before[p[1]])
				if ok and v ~= nil and set(two, p[1], v) then
					local also = moves[p[1]] or {}
					moves[p[1]] = also
					for _, q in names do
						if q[1] ~= p[1] and not same(two[q[1]], before[q[1]]) then also[q[1]] = true end
					end
				end
				two:Destroy()
			end
		end
	end
	for _, p in names do
		local name, t, w = p[1], p[2], p[3]
		local v = start[name]
		local now = {}
		if how == "new" then
			-- A new one for each: what was tried on one stays in others of its properties.
			one:Destroy()
			one = made(false)
		end
		if w == "w" and (type(v) == "number" or how == "new" and BIG[t]) then
			for i, x in if type(v) == "number" then TRIES else BIG[t] do
				local took = set(one, name, x)
				now[i] = if not took then "stops" elseif x == one[name] then "same" elseif type(x) == "number" then f(one[name]) else say(one[name])
				set(one, name, v)
			end
			-- A limit that is another number of the same thing, such as `Health` by `MaxHealth`.
			for _, q in if type(v) == "number" and how == "new" then numbers else {} do
				local old = one[q]
				if q ~= name and set(one, q, 7) and one[q] ~= old then
					for i = 1, 2 do
						if set(one, name, TRIES[i]) then
							local got = if one[name] == TRIES[i] then "same" else f(one[name])
							if got ~= now[i] and now[i] ~= "stops" then table.insert(now, `by {q}`) end
						end
						set(one, name, v)
					end
				end
				set(one, q, old)
				set(one, name, v)
			end
		end
		local also = {}
		for q in moves[name] or {} do table.insert(also, q) end
		table.sort(also)
		table.insert(out, table.concat({ class, how, name, t, w, typeof(v), say(v), table.concat(now, ";"), table.concat(also, " "), if told[`{class}.{name}`] then table.concat(told[`{class}.{name}`], " ") else "?" }, "\\t"))
	end
	if how == "new" then pcall(function() one:Destroy() end) end
	if n % 20 == 0 then task.wait() end
end
print(`Roblox {version()}`)
return table.concat(out, "\\n")
"""


PAIRS = """
local function same(a, b) return a == b or (a ~= a and b ~= b) end
local function set(one, name, v)
	return pcall(function() one[name] = v end)
end
local out = {}
for _, row in ROWS do
	local class = row[1]
	local can, one: any = pcall(Instance.new, class)
	if row[2] ~= "new" or not can then continue end
	local names = {}
	for name, t in string.gmatch(row[3], "(%S+):(%S+):w") do
		local ok, v = pcall(function() return one[name] end)
		local made, o = pcall(other, t, v)
		if ok and made and o ~= nil then table.insert(names, { name, v, o }) end
	end
	for _, a in names do
		local two = Instance.new(class) :: any
		if not set(two, a[1], a[3]) then continue end
		local kept = two[a[1]]
		if same(kept, a[2]) then continue end
		for _, b in names do
			for i, to in if a == b then {} else { b[3], b[2] } do
				if set(two, b[1], to) and not same(two[a[1]], kept) then
					table.insert(out, table.concat({ class, b[1], if i == 1 then say(to) else "back to " .. say(to), a[1], say(kept), say(two[a[1]]) }, "\\t"))
					two = Instance.new(class)
					set(two, a[1], a[3])
				end
			end
		end
	end
	task.wait()
end
return table.concat(out, "\\n")
"""


# What `Model:ScaleTo` does to each number of every class: twice the model, and by which power of 2 a property grew. In the
# order in which `Changed` tells of them, and with a power of 0 behind it what it tells of once more.
SCALES = """
local GIVE: { [string]: { any } } = {
	number = { 3, 0.3, 0.7 }, int = { 3, 1 }, Vector3 = { Vector3.new(1, 2, 3) }, Vector2 = { Vector2.new(1, 2) },
	UDim2 = { UDim2.new(1, 2, 3, 4) }, NumberRange = { NumberRange.new(1, 2), NumberRange.new(0.1, 0.2) },
	NumberSequence = { NumberSequence.new({ NumberSequenceKeypoint.new(0, 1, 0.5), NumberSequenceKeypoint.new(1, 2) }) },
	CFrame = { CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) },
}
-- The number of it that grows, first.
local function first(x: any): number
	local t = typeof(x)
	return if t == "Vector3" or t == "Vector2" or t == "CFrame" then x.X elseif t == "UDim2" then x.X.Scale
		elseif t == "NumberRange" then x.Min elseif t == "NumberSequence" then x.Keypoints[1].Value else x
end
print("Roblox " .. version())
local out, asked = {}, {}
for _, row in ROWS do
	local class, how, props = table.unpack(row)
	if how ~= "new" then
		continue
	end
	local m, p = Instance.new("Model"), Instance.new("Part")
	p.Size, p.Position, p.Parent, m.PrimaryPart = Vector3.new(2, 2, 2), Vector3.new(10, 0, 0), m, p
	local made, i = pcall(Instance.new, class :: any)
	if not made or not pcall(function() i.Parent = p end) then
		continue
	end
	local was = {}
	for name, kind, way in string.gmatch(props, "(%w+):(%w+):(%w)") do
		if way == "w" and GIVE[kind] then
			for _, v in GIVE[kind] do
				pcall(function() i[name] = v end)
				local read, now = pcall(function() return i[name] end)
				if read and now == v then break end
			end
		end
	end
	for name, kind, way in string.gmatch(props, "(%w+):(%w+):(%w)") do
		if way == "w" and GIVE[kind] then
			pcall(function() was[name] = first(i[name]) end)
		end
	end
	table.insert(asked, { class = class, i = i, was = was, m = m, told = {} })
end
task.wait()
task.wait()
for _, one in asked do
	one.i.Changed:Connect(function(name)
		table.insert(one.told, name)
	end)
	one.m:ScaleTo(2)
end
task.wait()
task.wait()
for _, one in asked do
	local all, names = {}, {}
	for name, before in one.was do
		local now = first(one.i[name])
		if before ~= 0 and now ~= before and now / before > 0 then
			all[name] = string.format("%s %g", name, math.round(math.log(now / before, 2) * 2) / 2)
			table.insert(names, name)
		end
	end
	table.sort(names, function(a, b)
		local x, y = table.find(one.told, a) or math.huge, table.find(one.told, b) or math.huge
		return if x == y then a < b else x < y
	end)
	local said = {}
	for _, name in names do
		table.insert(said, all[name])
		local at = table.find(one.told, name)
		if at ~= nil and table.find(one.told, name, at + 1) ~= nil then
			table.insert(said, name .. " 0")
		end
	end
	if #said > 0 then
		table.insert(out, `{one.class}: {table.concat(said, " ")}`)
	end
end
return table.concat(out, "\\n")
"""


def f32(x):
    return struct.unpack("f", struct.pack("f", x))[0]


def classes():
    """Each class of api.txt: what it is, and the properties a game may use."""
    out, name = collections.OrderedDict(), None
    for line in open(os.path.join(ROBLOX, "api.txt")):
        if m := re.match(r"class (\w+) (\S+)(.*)", line):
            name = m[1]
            out[name] = (m[2], m[3].split(), [])
        elif not line.startswith("  "):
            name = None
        elif name and (m := re.match(r"  prop (\w+): (\S+)(.*)", line)):
            if not re.search(r" plugin\b(?!-set)", m[3]):
                out[name][2].append((m[1], m[2].rstrip("?"), "readonly" in m[3]))
    return out


def number(was, now):
    """How Roblox keeps a number: `float`, `double`, a whole one cut (`int`) or
    rounded (`int64`), `whole`, a float cut, or `keeps`, a float that stays as it
    was when it's given 0 or less; then how far it goes."""
    by = sorted({n[3:] for n in now if n.startswith("by ")})
    now = now[:9]
    tries = [1e9, -1e9, 1e12, 2.6, 2.4, -2.6, 0.0, 0.3, 1.0]
    got = [None if n == "stops" else t if n == "same" else float(n) for t, n in zip(tries, now)]
    if None in got or any(g != g for g in got):
        return "?", ""
    high = None if got[0] == 1e9 else got[0]
    low = None if got[1] == -1e9 else got[1]
    lim = f"{'' if low is None else show(low)}..{'' if high is None else show(high)}"
    if lim == "..":
        lim = ""

    def held(x):
        return max(low if low is not None else x, min(high if high is not None else x, x))

    ways = {
        "float": f32, "double": float, "int": int,
        "int64": lambda x: float(int(x + 0.5)) if x >= 0 else -float(int(-x + 0.5)),
    }
    fits = [k for k, f in ways.items()
            if all(abs(g - held(f(t))) < 1e-15 for t, g in zip(tries[3:], got[3:]))]
    if by:
        return "?", lim + " by " + " ".join(by)
    if not fits:
        # What isn't above 0 is left out, and the number before stays.
        kept = all(g == (f32(t) if t > 0 else was) for t, g in zip(tries, got))
        return ("keeps", "") if kept else ("?", lim)
    if fits[0] == "int" and got[2] in (1e12, high):
        return "whole", lim
    return fits[0], lim


def show(x):
    return repr(int(x)) if x == int(x) else repr(x)


def ask(rows, task):
    """What a server of the test place answers to `task` about these classes, and all it printed."""
    with tempfile.NamedTemporaryFile("w", suffix=".luau", delete=False) as f:
        f.write("local ROWS: { any } = {\n" + "\n".join(rows) + "\n}\n" + task.replace("\\\\", "\\"))
    run = subprocess.run([sys.executable, os.path.join(HERE, "roblox-run.py"), f.name], capture_output=True, text=True)
    os.unlink(f.name)
    if run.returncode != 0 or "\nreturned: [" not in run.stdout:
        sys.exit(run.stdout[-3000:] + run.stderr)
    return json.loads(run.stdout.split("\nreturned: ", 1)[1].split("\n")[0])[0], run.stdout


# What differs from one server to the next, or is only as a place's page on Roblox says.
VARIES = {"Stats", "AssetDeliveryProxy", "IncrementalPatchBuilder", "Selection", "TestService", "RunService"}
VARIES_ONE = {
    "ContentProvider.RequestQueueSize", "Players.BanningEnabled", "Players.MaxPlayers", "Players.PreferredPlayers",
    "Workspace.DistributedGameTime",
}
BEGINS = """-- Roblox VERSION: what each service of a new game is like in the place that `rivet place` makes for one without a place
-- of its own (`project.rs`, `baseplate`), and after `authority` what is other where `rivet.toml` asks for Server Authority.
-- Asked of a server by `tools/roblox-values.py --begins`; do not edit.
"""


def begins(rows):
    """What each service is like in a place that Rivet makes, and what is other in one with Server Authority."""
    spec = importlib.util.spec_from_file_location("archive", os.path.join(HERE, "roblox-archive-run.py"))
    archive = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(archive)
    where = os.path.join(HERE, "roblox-test-place.json")
    with open(where) as f:
        ids = json.load(f)
    rows = [r for r in rows if '", "service", "' in r and r.split('"')[1] not in VARIES]
    task = TASK[:TASK.index("local function other(t, v)")] + """
for _, row in ROWS do
	local ok, one = pcall(game.GetService, game, row[1] :: any)
	if ok and one ~= nil then
		for name in string.gmatch(row[3], "([%w_]+):%S+") do
			local read, v = pcall(function() return (one :: any)[name] end)
			if read then table.insert(out, `{row[1]}.{name} = {say(v)}`) end
		end
	end
end
print("Roblox " .. version())
return table.concat(out, "\\n")
"""
    task = task.replace("\nfor _, row in ROWS do", "\nlocal out: { string } = {}\nfor _, row in ROWS do", 1)
    os.environ.update(RIVET_UNIVERSE_ID=str(ids["universe"]), RIVET_PLACE_ID=str(ids["scratch"]))
    found = {}
    for kind, settings in {"empty": "", "authority": '[place]\nauthority = "server"\n'}.items():
        game = tempfile.mkdtemp()
        with open(os.path.join(game, "main.rivet"), "w") as f:
            f.write('print("empty")\n')
        with open(os.path.join(game, "rivet.toml"), "w") as f:
            f.write(settings)
        subprocess.run([os.environ["RIVET"], "place", game], check=True, capture_output=True)
        with open(os.path.join(game, "build", "place.rbxl"), "rb") as f:
            ids[kind] = archive.save(ids["universe"], ids["scratch"], f.read())
        shutil.rmtree(game)
        os.environ["RIVET_PLACE_VERSION"] = str(ids[kind])
        said, printed = ask(rows, task)
        found[kind] = dict(
            line.split(" = ", 1) for line in said.split("\n")
            if line.split(" = ")[0] not in VARIES_ONE and " = ?" not in line and not line.endswith(" = nil")
        )
    with open(where, "w") as f:
        f.write(json.dumps(ids) + "\n")
    lines = [f"{name} = {value}" for name, value in sorted(found["empty"].items())]
    other = [f"authority {name} = {value}" for name, value in sorted(found["authority"].items()) if found["empty"].get(name) != value]
    with open(os.path.join(ROBLOX, "begins.txt"), "w") as f:
        f.write(BEGINS.replace("VERSION", re.search(r"^Roblox (\S+)$", printed, re.M)[1]) + "\n".join(lines + other) + "\n")
    print(f"begins.txt: {len(lines)} properties, {len(other)} other ones with Server Authority, of versions {ids['empty']} and {ids['authority']}")


def pairs(rows):
    """Which property undoes another that a game has set, where values.txt doesn't say so."""
    known = set()
    for line in open(os.path.join(ROBLOX, "values.txt")):
        if m := re.match(r"\w+\.(\w+)[^>]*> ([\w ]+)", line):
            known |= {(m[1], to) for to in m[2].split()}
    found = collections.defaultdict(list)
    start = TASK[:TASK.index("local function same(")]
    for part in range(3):
        for line in ask(rows[part::3], start + PAIRS)[0].split("\n"):
            c, by, to, of, was, now = line.split("\t")
            if (by, of) not in known:
                found[by, of].append((c, to, was, now))
    for (by, of), all in sorted(found.items()):
        c, to, was, now = all[0]
        print(f"{by} ({to}) changes {of} from {was} to {now}: {', '.join(sorted({a[0] for a in all}))}")
    print(f"{len(found)} pairs that values.txt doesn't name")


def main():
    api = classes()

    def chain(c):
        while c in api:
            yield c
            c = api[c][0]

    rows = []
    for c, (_, flags, _) in api.items():
        how = "new" if "creatable" in flags else "service" if "service" in flags else "found" if c == "Terrain" else None
        if how is None or "plugin" in flags or c in SKIP:
            continue
        props = [f"{p}:{t}:{'r' if ro else 'w'}" for a in chain(c) if a not in ("Instance", "Object")
                 for p, t, ro in api[a][2]]
        if props:
            rows.append(f'\t{{ "{c}", "{how}", "{" ".join(props)}" }},')
    if "--pairs" in sys.argv:
        return pairs(rows)
    if "--begins" in sys.argv:
        return begins(rows)
    if "--scales" not in sys.argv:
        said, printed = ask(rows, TASK)
        write(api, chain, re.search(r"^Roblox (\S+)$", printed, re.M)[1], said)
    lines = []
    said, printed = ask(rows, SCALES)
    version = re.search(r"^Roblox (\S+)$", printed, re.M)[1]
    for line in said.split("\n"):
        c, words = line.split(": ")
        words = words.split()
        grown, again = {}, set()
        for name, power in zip(words[::2], words[1::2]):
            if name in grown:
                again.add(name)
            grown.setdefault(name, power)
        # A part and an attachment keep the first of these, and work out the others.
        if "CFrame" in grown or "Attachment" in chain(c) or "BasePart" in chain(c):
            for one in ("CFrame", "Position", "WorldPosition", "WorldCFrame", "WorldPivot"):
                if one != "CFrame" or "BasePart" in chain(c):
                    grown.pop(one, None)
        for one in ("AttachmentPos", "GripPos"):
            grown.pop(one, None)
        if grown:
            lines.append(f"{c}: {' '.join(f'{k} {v}' + f' {k} 0' * (k in again) for k, v in grown.items())}")
    with open(os.path.join(ROBLOX, "scales.txt"), "w") as f:
        f.write(f"-- Roblox {version}: what grows with its model (`Model:ScaleTo`), and by which power, asked of a server by\n"
                "-- tools/roblox-values.py; do not edit. Of a CFrame it is the place, and of a UDim2 the share. They stand in the order\n"
                "-- in which `Changed` tells of them, and what it tells of twice has a 0 behind it.\n" + "\n".join(sorted(lines)) + "\n")
    print(f"scales.txt: {len(lines)} classes")


def write(api, chain, version, said):
    seen = collections.defaultdict(dict)
    owner = {(c, p): a for c in api for a in reversed(list(chain(c))) for p, _, _ in api[a][2]}
    for line in said.split("\n"):
        c, how, name, t, w, kind, value, now, also, tells = line.split("\t")
        now = now.split(";") if now else []
        kept, lim = "", ""
        if kind == "number":
            if w == "r":
                kept = "float" if t == "number" else "int"
            else:
                kept, lim = number(float(value), now)
                if name == "ZIndex" and lim == "..-1":
                    # Over 10 it stays as it was, which `standin/worked.luau` does.
                    lim = ""
        elif now:
            kind = kind
            got = [n for n in now]
            if any(n != "same" for n in got):
                kept, lim = parts(kind, got)
        if how == "service" or value.startswith("?") or (kind == "string" and len(value) > 60):
            value = None
        if tells in ("?", name) or w == "r":
            tells = None
        seen[c][name] = (value, kept, lim, also, tells)
    lines = []
    for a in sorted(api, key=lambda c: len(list(chain(c)))):
        for p in sorted({p for p, _, _ in api[a][2]} | set(seen.get(a, {}))):
            top = next((x for x in chain(a) if any(q == p for q, _, _ in api[x][2])), None)
            below = [seen[c][p] for c in seen if a in chain(c) and p in seen[c]]
            if not below or top is None:
                continue
            if a == top:
                mine = seen[a][p] if a in seen and p in seen[a] else collections.Counter(below).most_common(1)[0][0]
            elif p in seen.get(a, {}):
                mine = seen[a][p]
                if mine == next(told[x, p] for x in list(chain(a))[1:] if (x, p) in told):
                    continue
            else:
                continue
            told[a, p] = mine
            value, kept, lim, also, tells = mine
            line = f"{a}.{p}"
            if value is not None:
                line += f" = {value}"
            if kept or lim:
                line += " | " + " ".join(x for x in (kept, lim) if x)
            if also:
                line += " > " + also
            if tells is not None:
                line += (" ~ " + tells).rstrip()
            if line != f"{a}.{p}":
                lines.append(line)
    with open(os.path.join(ROBLOX, "values.txt"), "w") as f:
        f.write(HEAD.replace("VERSION", version) + "\n".join(sorted(lines)) + "\n")
    print(f"values.txt: {len(lines)} properties, as Roblox {version} has them")


def parts(kind, got):
    """A vector's, a colour's or a range's limits, for each number of it."""
    if "stops" in got or got[-1] != "same":
        return "?", ""
    high, low = got[0], got[1] if kind != "NumberRange" else None
    if kind == "NumberRange":
        a, b = got[0].split()
        return "", f"{a}..{b}"
    lows = low.split() if low != "same" else [""]
    highs = high.split() if high != "same" else [""]
    if len(set(lows)) == 1 and len(set(highs)) == 1:
        if lows[0] and highs[0] and float(lows[0]) > float(highs[0]):
            return "", ""  # an angle, which goes round
        return "", f"{lows[0]}..{highs[0]}"
    return "?", ""


told = {}
HEAD = """-- Roblox VERSION: what each property is before a game sets it, how far it goes, and what changes
-- with it, asked of a server by tools/roblox-values.py; do not edit. README.md says how a line reads.
"""

if __name__ == "__main__":
    main()
