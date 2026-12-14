-- Structs, lists, maps and enums with values that a client sends a server
-- remote: packed by the program's client, read back whole by its server, and
-- what a cheat may send instead, dropped without an error. tests/roblox/run.py
-- builds tests/cases/sends.rivet and runs it.
local real = game
local printed, errors = {}, {}
local listening = real:GetService("LogService").MessageOut:Connect(function(message, kind)
	if kind == Enum.MessageType.MessageOutput then
		table.insert(printed, message)
	elseif kind == Enum.MessageType.MessageError or kind == Enum.MessageType.MessageWarning then
		table.insert(errors, message)
	end
end)

{{SERVERS}}

local function program(game, Instance, expose)
{{PROGRAM}}
end

local A = server()
program(A.game, A.Instance, function() end)

local failed = 0
local function check(what, ok)
	if not ok then
		failed += 1
	end
	print((if ok then "ok    " else "FAIL  ") .. what)
end

local function same(a, b)
	if typeof(a) ~= typeof(b) then
		return false
	elseif typeof(a) == "CFrame" then
		return same({ a:GetComponents() }, { b:GetComponents() })
	elseif type(a) == "table" then
		for k, v in a do
			if not same(v, b[k]) then
				return false
			end
		end
		for k in b do
			if a[k] == nil then
				return false
			end
		end
		return true
	end
	return a == b
end

-- The server's one table for the case, which its reading names: the program
-- declares it beside the reading, and this check as a global the same way.
Fitting_Lantern = table.freeze({ "Lantern" })
local plain = Instance.new("Part")
local function flag(r, g, b, label)
	return { "Flag", Color3.new(r, g, b), label }
end
local function design(name, hull, fittings)
	return { name = name, hull = hull, fittings = fittings }
end
local gull = design("Gull", "Sloop", { { "Sail", 2 }, flag(1, 0, 0, nil), { "Lantern" } })
local function back(d)
	local b, x = wire_pack.launch(d)
	local ok, got = wire_checked.launch(b, x)
	return ok and same(d, got), got, b
end

-- What a client packs comes back whole.
check("a design comes back: a struct, a list, an optional and cases with values", (back(gull)))
check("so does one with no name, no fittings, a label and big numbers", (back(design(nil, "Raft", {})))
	and (back(design("é", "Raft", { flag(0.5, 0.25, 1, "first"), { "Sail", -2 ^ 40 }, { "Sail", 2 ^ 53 } }))))
local _, got = back(gull)
check("a case with no values is the server's one table for it", got.fittings[3] == Fitting_Lantern)
local b = wire_pack.launch(gull)
print(`the design packs into {buffer.len(b)} bytes`)
local function list(n, make)
	local l = {}
	for i = 1, n do
		l[i] = make(i)
	end
	return l
end
check("200 fittings are heard, the most a list holds", (back(design("Big", "Raft", list(200, function(i)
	return { "Sail", i }
end)))))
check("201 are dropped", not (back(design("Big", "Raft", list(201, function(i)
	return { "Sail", i }
end)))))
local function marks(n, keys)
	local tags = {}
	for i = 1, keys do
		tags[`k{i}`] = i
	end
	local b, x = wire_pack.mark(list(n, function(i)
		return { at = Vector3.new(i, 0, 0), part = if i == 1 then plain else nil }
	end), tags, nil)
	return (wire_checked.mark(b, x))
end
check("@limit(marks: 500) lets 500 marks in and drops 501", marks(500, 1) and not marks(501, 1))
check("a map of 200 keys is heard and 201 dropped", marks(1, 200) and not marks(1, 201))

-- What a cheat may send: dropped, never an error.
local good = wire_pack.launch(gull)
local function changed(at, how, value)
	local c = buffer.create(buffer.len(good))
	buffer.copy(c, 0, good)
	buffer[how](c, at, value)
	return c
end
-- Gull's layout: 1 name tag, 1 length, 4 "Gull", 1 hull at 6, 1 count at 7,
-- then the fittings: a case at 8 and an int, a case at 10, a color at 11 and
-- a label's tag at 23, and a case at 24.
check("the good buffer is laid out as this check expects", buffer.len(good) == 25
	and buffer.readu8(good, 7) == 3 and buffer.readu8(good, 8) == 0 and buffer.readu8(good, 24) == 2)
local function refused(c)
	local ok, result = pcall(wire_checked.launch, c, nil)
	return ok and result == false
end
check("a case past the last is dropped", refused(changed(8, "writeu8", 3)) and refused(changed(24, "writeu8", 200)))
check("a hull past the last is dropped", refused(changed(6, "writeu8", 2)))
check("a color with a NaN is dropped", refused(changed(11, "writef32", 0 / 0)))
check("a label's tag other than 0 or 1 is dropped", refused(changed(23, "writeu8", 7)))
check("a count past the bytes left is dropped", refused(changed(7, "writeu8", 30)))
check("a case changed to one with more values runs out of bytes and is dropped", refused(changed(24, "writeu8", 1)))
check("every cut-off buffer is dropped", (function()
	for n = 0, buffer.len(good) - 1 do
		local c = buffer.create(n)
		buffer.copy(c, 0, good, 0, n)
		if not refused(c) then
			return false
		end
	end
	return true
end)())
check("so is one with a byte past its end", (function()
	local c = buffer.create(buffer.len(good) + 1)
	buffer.copy(c, 0, good)
	return refused(c)
end)())
check("random bytes never make an error", (function()
	local rng = Random.new(15)
	for _ = 1, 20000 do
		local c = buffer.create(rng:NextInteger(0, 60))
		for i = 0, buffer.len(c) - 1 do
			buffer.writeu8(c, i, rng:NextInteger(0, 255))
		end
		if not pcall(wire_checked.launch, c, nil) then
			return false
		end
	end
	for _ = 1, 20000 do
		local c = buffer.create(buffer.len(good))
		buffer.copy(c, 0, good)
		for _ = 1, rng:NextInteger(1, 3) do
			buffer.writeu8(c, rng:NextInteger(0, buffer.len(c) - 1), rng:NextInteger(0, 255))
		end
		if not pcall(wire_checked.launch, c, nil) then
			return false
		end
	end
	return true
end)())

-- Through the program: a good call runs the remote, a cheat's doesn't. The
-- log has this check's own lines first.
task.wait(0.5)
local ava = A.player(9951, "Ava")
A.join(ava)
local function heard(name, ...)
	local before = #printed
	A.fire_raw(name, ava, ...)
	task.wait(0.1)
	local got = {}
	for i = before + 1, #printed do
		-- The program's lines, not this check's, which the log may hand over
		-- late.
		local line = printed[i]
		if not (string.find(line, "ok    ", 1, true) == 1 or string.find(line, "FAIL  ", 1, true) == 1) then
			table.insert(got, line)
		end
	end
	return table.concat(got, "|")
end
local errors_before = #errors
local said = heard("launch", good)
check("a good call runs the remote, its match on every case", said == "launch 3|sail 2|flag 1 none|lantern")
print(`  heard: {said}`)
check("a case with no values matches `==` on the server", string.find(heard("mark", wire_pack.mark({}, {}, { "Lantern" })), "lantern first", 1, true) ~= nil)
check("a cheat's call does not run", heard("launch", changed(8, "writeu8", 3)) == ""
	and heard("launch", gull) == "" and heard("launch", "Gull", "Sloop") == "" and heard("launch") == "")
check("and nothing errors", #errors == errors_before)
listening:Disconnect()

print(if failed == 0 then "all passed" else `{failed} failed`)
