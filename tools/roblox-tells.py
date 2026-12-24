#!/usr/bin/env python3
"""Ask a real server which properties tell when they change.

    python3 tools/roblox-tells.py

compiler/roblox/tells.txt lists the properties whose changed signal stays
quiet, which a screen reads again every frame. This sets every property of
every class a script can make, on a server of the test place, and compares
what changed with the signals that came. It prints each quiet one the list
lacks, and exits 1 when there is one: add it, with the version it printed.

What only a client, physics or Roblox itself changes is not seen here: those
in the list come from Roblox's documentation and from trying them by hand.
Nothing is saved. Needs what tools/roblox-run.py needs.
"""
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
ROBLOX = os.path.join(HERE, "..", "compiler", "roblox")
SIMPLE = {
    "bool", "number", "int", "string", "Vector3", "Vector2", "UDim2", "UDim",
    "Color3", "CFrame", "Rect", "NumberRange",
}
# Classes no game's screen reads, and one whose text Roblox's own chat holds.
SKIP = {"RenderingTest", "TextChatMessageProperties"}

TASK = """
local function other(t, v)
	if t == "bool" then return not v end
	if t == "int" then return if v == 1 then 2 else 1 end
	if t == "number" then return if v == 0.5 then 0.25 else 0.5 end
	if t == "string" then return if v == "a" then "b" else "a" end
	if t == "Vector3" then return if v == Vector3.new(1, 2, 3) then Vector3.new(2, 2, 2) else Vector3.new(1, 2, 3) end
	if t == "Vector2" then return if v == Vector2.new(0.5, 0.25) then Vector2.new(0.2, 0.2) else Vector2.new(0.5, 0.25) end
	if t == "UDim2" then return UDim2.new(0.5, 3, 0.25, 7) end
	if t == "UDim" then return UDim.new(0.5, 3) end
	if t == "Color3" then return Color3.new(0.5, 0.25, 0.125) end
	if t == "CFrame" then return CFrame.new(1, 2, 3) * CFrame.Angles(0, 1, 0) end
	if t == "Rect" then return Rect.new(1, 2, 3, 4) end
	if t == "NumberRange" then return NumberRange.new(1, 2) end
	for _, item in (Enum :: any)[string.sub(t, 6)]:GetEnumItems() do
		if item ~= v then return item end
	end
	return nil
end
local function same(a, b)
	return a == b or (a ~= a and b ~= b)
end
local told, left, quiet = 0, 0, {}
local gui = Instance.new("ScreenGui")
gui.Parent = game:GetService("StarterGui")
local function try(made, sets, reads)
	local one = Instance.new(made) :: any
	if one:IsA("BasePart") then one.Anchored = true end
	pcall(function() one.Parent = if one:IsA("GuiObject") then gui else workspace end)
	local heard, can = {}, {}
	for _, p in reads do
		if pcall(function()
			local _ = one[p]
			one:GetPropertyChangedSignal(p):Connect(function() heard[p] = true end)
		end) then
			table.insert(can, p)
		end
	end
	task.wait()
	for _, s in sets do
		table.clear(heard)
		local before, now = {}, {}
		for _, p in can do before[p] = one[p] end
		local ok, v = pcall(other, s[2], before[s[1]])
		if ok and v ~= nil and pcall(function() one[s[1]] = v end) then
			for _, p in can do now[p] = one[p] end
			task.wait()
			for _, p in can do
				if not same(now[p], before[p]) then
					if heard[p] then told += 1 else quiet[`{made}.{p}`] = s[1] end
				end
			end
		end
	end
end
for _, row in ROWS do
	left += 1
	task.spawn(function()
		pcall(try, row[1], row[2], row[3])
		left -= 1
	end)
end
local start = os.clock()
while left > 0 and os.clock() - start < 60 do task.wait() end
print(`Roblox {version()}: {told} changes told, {left} classes not done`)
for name, by in quiet do print(`quiet {name} by {by}`) end
"""


def classes():
    """Each class of api.txt: what it is, and the properties a game may use."""
    out, name = {}, None
    for line in open(os.path.join(ROBLOX, "api.txt")):
        if m := re.match(r"class (\w+) (\S+)(.*)", line):
            name = m[1]
            out[name] = (m[2], m[3].split(), [])
        elif not line.startswith("  "):
            name = None
        elif name and (m := re.match(r"  prop (\w+): (\S+)(.*)", line)):
            if " plugin" not in m[3]:
                out[name][2].append((m[1], m[2], "readonly" in m[3]))
    return out


def main():
    api = classes()

    def chain(c):
        while c in api:
            yield c
            c = api[c][0]

    quiet = set()
    for line in open(os.path.join(ROBLOX, "tells.txt")):
        kind, *rest = line.split() or [""]
        if kind in ("silent", "fixed"):
            quiet |= {(rest[0], p) for p in rest[1:]}
    # Each class's own properties are tried on one class that has them.
    makes = {}
    creatable = [c for c, (_, flags, _) in api.items() if "creatable" in flags and "plugin" not in flags]
    for c in ["Part", "Frame", "TextLabel"] + creatable:
        for a in chain(c):
            makes.setdefault(a, c)
    rows = []
    for c, (_, _, props) in api.items():
        sets = [
            (p, t) for p, t, readonly in props
            if not readonly and (t in SIMPLE or t.startswith("Enum."))
        ]
        if c not in makes or c in SKIP or not sets:
            continue
        reads = [p for a in chain(makes[c]) for p, _, _ in api[a][2] if p != "Parent"]
        said = ", ".join(f'{{"{p}", "{t}"}}' for p, t in sets)
        named = ", ".join(f'"{p}"' for p in reads)
        rows.append(f'\t{{"{makes[c]}", {{{said}}}, {{{named}}}}},')
    with tempfile.NamedTemporaryFile("w", suffix=".luau", delete=False) as f:
        f.write("local ROWS: { any } = {\n" + "\n".join(rows) + "\n}\n" + TASK)
    run = subprocess.run(
        [sys.executable, os.path.join(HERE, "roblox-run.py"), f.name],
        capture_output=True, text=True,
    )
    os.unlink(f.name)
    told = [l for l in run.stdout.splitlines() if " changes told, " in l]
    if not told:
        sys.exit(run.stdout + run.stderr)
    print(told[0])
    new = 0
    for name, prop, by in sorted(set(re.findall(r"^quiet (\w+)\.(\w+) by (\w+)", run.stdout, re.M))):
        if not any((a, prop) in quiet for a in chain(name)):
            new += 1
            print(f"{name}.{prop} changed with {by} and didn't tell: tells.txt lacks it")
    print("tells.txt has every quiet one" if not new else f"{new} to add")
    sys.exit(new > 0)


if __name__ == "__main__":
    main()
