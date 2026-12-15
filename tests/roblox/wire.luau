-- Every kind of value a remote carries, packed into a buffer by the program's
-- own Luau and read back, and what a cheat's client may send instead, which
-- the server drops without an error. tests/roblox/run.py builds
-- tests/cases/wire.rivet and runs it.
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

-- Each player's client, with the handlers it connects, by remote.
local clients = {}
local function client_part(name)
	local heard = {}
	clients[name] = heard
	local remote = function(remote_name)
		return {
			OnClientEvent = { Connect = function(_, f) heard[remote_name] = f end },
			FireServer = function() end,
		}
	end
	local folder = { WaitForChild = function(_, n) return remote(n) end }
	local me = { Name = name }
	local game = {
		GetService = function(_, service)
			if service == "Players" then
				return { LocalPlayer = me }
			elseif service == "ReplicatedStorage" then
				return { WaitForChild = function() return folder end }
			end
			return real:GetService(service)
		end,
	}
	local Instance = { new = function(class) return wrap(RealInstance.new(class)) end }
	local function expose_client() end
{{CLIENT}}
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

local plain = Instance.new("Part")
local spot = Instance.new("Part")
spot:AddTag("Spot")
local model = Instance.new("Model")
local turned = CFrame.new(1, -2, 3.5) * CFrame.Angles(0.3, 1.2, -2)
-- every(i, n, s, b, k, v, v2, c, f, m, part, spot, u, maybe, none)
local function values(changes)
	local v = {
		1, 0.5, "a", true, 1, Vector3.new(1, 2, 3), Vector2.new(1, 2), Color3.new(1, 0, 0),
		turned, Enum.Material.Neon, plain, spot, UDim2.new(0, 1, 0, 2), nil, 0, n = 15,
	}
	for k, x in changes or {} do
		v[k] = x
	end
	return v
end
-- What the server's checked reading makes of values a client packed.
local function trip(v)
	local b, x = wire_pack.every(table.unpack(v, 1, v.n))
	local got = table.pack(wire_checked.every(b, x))
	if got[1] ~= true then
		return false
	end
	for k = 1, v.n do
		if not same(v[k], got[k + 1]) then
			return false
		end
	end
	return true
end
local function trips(key, list)
	for _, x in list do
		if not trip(values({ [key] = x })) then
			print(`  {key}: {x} does not come back`)
			return false
		end
	end
	return true
end

-- Values come back as they were sent.
check("every kind of value comes back", trip(values()))
check("ints, small and big, either sign, come back", trips(1, {
	0, 1, -1, 63, -64, 64, -65, 127, 128, -128, 300, 2 ^ 31, -2 ^ 31, 2 ^ 32 + 1,
	2 ^ 52 - 1, -(2 ^ 52 - 1), 2 ^ 52, -2 ^ 52, 2 ^ 53, -2 ^ 53, 2 ^ 62, -2 ^ 63, 1e300, -1e300,
}))
check("numbers come back", trips(2, { 0.1, -0.0, 1e-300, 1e300, -2.5, math.pi, 2 ^ 53 + 2 }))
check("strings come back", trips(3, { "", "a\0b", string.rep("é", 200), string.rep("x", 200) }))
check("so do bools and enums", trips(4, { false }) and trips(5, { 0 }) and trips(15, { 1 }))
check("vectors and colors come back as Roblox keeps them", trips(6, {
	Vector3.new(0.1, -1e30, 123456.789), Vector3.zero,
}) and trips(7, { Vector2.new(-0.3, 7e7) }) and trips(8, { Color3.fromRGB(12, 200, 255), Color3.new(2, -1, 0.5) }))
check("a CFrame comes back", trips(9, { CFrame.identity, CFrame.lookAt(Vector3.new(5, 1, -3), Vector3.new(0, 9, 2)) }))
check("Roblox's own values go beside it", trips(10, { Enum.Material.Grass }) and trips(13, { UDim2.fromScale(0.5, 1) }))
check("an optional is nil or its value", trips(14, { 0, -5, 2 ^ 53 }) and (function()
	local v = values()
	v[15] = nil
	return trip(v)
end)())
local b, x = wire_pack.every(table.unpack(values(), 1, 15))
print(`every packs into {buffer.len(b)} bytes and {#x} values beside them`)
check("a remote of only a string goes as it is, not packed", wire_pack.long == nil and wire_checked.long == nil)

-- A client remote: the client reads what the server packed.
local function row(name, score, note)
	return { name = name, kind = 1, score = score, at = Vector3.new(1, 2, score), note = note }
end
local function shown(...)
	local sent = table.pack(...)
	local b, x = wire_pack.show(...)
	local got = table.pack(wire_unpack.show(b, x))
	for k = 1, 7 do
		if not same(sent[k], got[k]) then
			print(`  show's value {k} does not come back`)
			return false, b
		end
	end
	return true, b
end
check("empty lists and maps come back", (shown({}, {}, {}, row("a", 0), nil, {}, {})))
check("lists, maps, structs and lists of lists come back", (shown(
	{ row("Ava", 3, "first"), row("Bo", -40), row("é", 2 ^ 40) },
	{ a = 1, ["é"] = -5, [""] = 0 },
	{ [0] = 0.5, [1] = -1 },
	row("Cy", 7, "x"),
	row("Di", 8),
	{ {}, { 1, 2, 3 }, { -2 ^ 53 } },
	{ plain, spot }
)))
local many = {}
for i = 1, 1000 do
	many[i] = row(`player{i}`, i)
end
local ok, packed = shown(many, {}, {}, row("a", 0), nil, {}, {})
check("a thousand rows come back", ok)
print(`a thousand rows pack into {buffer.len(packed)} bytes`)

-- Int fields whose values the program bounds go in as few bytes as hold
-- them: a 0..255, b -128..127, c 0..65535, d -32768..32767, e 0..2^32-1 and
-- f -2^31..2^31-1, so a cell is 27 bytes with its vector and case. A remote
-- of one list of cells sends no count: the buffer's length says it.
local function cell(a, b, c, d, e, f)
	return { a = a, b = b, c = c, d = d, e = e, f = f, at = Vector3.new(a, 1, -2.5), kind = 1 }
end
local edges = {
	cell(0, -128, 0, -32768, 0, -2 ^ 31),
	cell(255, 127, 65535, 32767, 2 ^ 32 - 1, 2 ^ 31 - 1),
	cell(7, -121, 7, -32761, 7, -2147483641),
}
local cells = wire_pack.cells(edges)
check("ints the program bounds take 1, 2 or 4 bytes", buffer.len(cells) == 27 * #edges)
check("and come back at both ends of each width", (function()
	local ok, list = wire_checked.cells(cells)
	return ok == true and same(list, edges)
end)())
check("a client reads them back the same", (function()
	local round, list = wire_unpack.shown_cells(wire_pack.shown_cells(-4, edges))
	return round == -4 and same(list, edges)
end)())
check("a list of no cells comes back", (function()
	local b = wire_pack.cells({})
	local ok, list = wire_checked.cells(b)
	return buffer.len(b) == 0 and ok == true and #list == 0
end)())
check("cells cut part way, with a byte past their end or more than 200 are dropped", (function()
	for n = 0, buffer.len(cells) - 1 do
		local b = buffer.create(n)
		buffer.copy(b, 0, cells, 0, n)
		if (wire_checked.cells(b) ~= false) ~= (n % 27 == 0) then
			print(`  cut at {n}`)
			return false
		end
	end
	local long = buffer.create(buffer.len(cells) + 1)
	buffer.copy(long, 0, cells)
	local many = {}
	for i = 1, 201 do
		many[i] = edges[1]
	end
	return wire_checked.cells(long) == false and wire_checked.cells(wire_pack.cells(many)) == false
end)())
check("so is a cell with a bad case or a NaN", (function()
	for _, cheat in { { 26, 2, "writeu8" }, { 14, 0 / 0, "writef32" } } do
		local b = buffer.create(buffer.len(cells))
		buffer.copy(b, 0, cells)
		buffer[cheat[3]](b, cheat[1], cheat[2])
		if wire_checked.cells(b) ~= false then
			return false
		end
	end
	return true
end)())
check("random bytes as cells never make an error", (function()
	local rng = Random.new(29)
	for _ = 1, 20000 do
		local b = buffer.create(rng:NextInteger(0, 90))
		for i = 0, buffer.len(b) - 1 do
			buffer.writeu8(b, i, rng:NextInteger(0, 255))
		end
		if not pcall(wire_checked.cells, b) then
			return false
		end
	end
	return true
end)())

-- Fields next to each other whose bounds multiply to fit fewer bytes share
-- them, each a digit of one number: x and z, 0..2047 each, take 3 bytes, not
-- 4; face 0..15, ready, kind, hp -50..50 and act 0..7 take 2, not 5; far
-- and near, 0..999,999 each, and shade 0..279 take 6, not 10. With the
-- vector, a name of one letter, no note and level 1..20 alone, a step is 27
-- bytes, where it was 35.
local function step(x, z, face, ready, kind, hp, act, far, near, shade, level)
	return {
		x = x, z = z, at = Vector3.new(x, 0, 1), face = face, ready = ready, kind = kind, hp = hp,
		act = act, name = "s", far = far, near = near, shade = shade, level = level,
	}
end
local step_edges = {
	step(0, 0, 0, false, 0, -50, 0, 0, 0, 0, 1),
	step(2047, 2047, 15, true, 1, 50, 7, 999999, 999999, 279, 20),
	step(5, 2046, 9, true, 0, 0, 3, 123456, 654321, 140, 7),
}
local stepped = wire_pack.steps(step_edges)
check("fields beside each other share bytes: a step is 27", buffer.len(stepped) == 1 + 27 * #step_edges)
check("and comes back at both ends of every field", (function()
	local ok, list = wire_checked.steps(stepped)
	return ok == true and same(list, step_edges)
end)())
check("a client reads steps back the same", (function()
	local round, list = wire_unpack.shown_steps(wire_pack.shown_steps(-4, step_edges))
	return round == -4 and same(list, step_edges)
end)())
-- The second step, changed where a cheat would: a number its digits can't
-- make, or a level out of its bounds. Each step starts 27 bytes on.
local function poked(write)
	local b = buffer.create(buffer.len(stepped))
	buffer.copy(b, 0, stepped)
	write(b, 1 + 27)
	return wire_checked.steps(b) ~= false
end
local function six(b, at, n)
	buffer.writeu32(b, at, n % 2 ^ 32)
	buffer.writeu16(b, at + 4, n // 2 ^ 32)
end
check("the largest number of each pack's digits is heard", poked(function(b, at)
	buffer.writeu16(b, at, 65535)
	buffer.writeu8(b, at + 2, 63)
	buffer.writeu16(b, at + 15, 51711)
	six(b, at + 19, 2.8e14 - 1)
	buffer.writeu8(b, at + 26, 20)
end))
check("one past it, which a field out of its bounds would be, is dropped", not poked(function(b, at)
	buffer.writeu8(b, at + 2, 64)
end) and not poked(function(b, at)
	buffer.writeu16(b, at + 15, 51712)
end) and not poked(function(b, at)
	six(b, at + 19, 2.8e14)
end) and not poked(function(b, at)
	buffer.writeu16(b, at + 15, 65535)
end) and not poked(function(b, at)
	six(b, at + 19, 2 ^ 48 - 1)
end))
check("so is a field alone out of its bounds, at either end", poked(function(b, at)
	buffer.writeu8(b, at + 26, 1)
end) and not poked(function(b, at)
	buffer.writeu8(b, at + 26, 0)
end) and not poked(function(b, at)
	buffer.writeu8(b, at + 26, 21)
end))
check("random bytes as steps never make an error", (function()
	local rng = Random.new(31)
	for _ = 1, 20000 do
		local b = buffer.create(rng:NextInteger(0, 90))
		for i = 0, buffer.len(b) - 1 do
			buffer.writeu8(b, i, rng:NextInteger(0, 255))
		end
		if not pcall(wire_checked.steps, b) then
			return false
		end
	end
	return true
end)())

-- What a cheat may send: dropped, never an error.
local good = wire_pack.every(table.unpack(values(), 1, 15))
local beside = { Enum.Material.Neon, plain, spot, UDim2.new(0, 1, 0, 2) }
local function refused(b, x)
	local fine, result = pcall(wire_checked.every, b, x)
	if not fine then
		print(`  an error: {result}`)
	end
	return fine and result == false
end
local function changed(at, write, value)
	local b = buffer.create(buffer.len(good))
	buffer.copy(b, 0, good)
	buffer[write](b, at, value)
	return b
end
local function packed_with(changes)
	return wire_pack.every(table.unpack(values(changes), 1, 15))
end
check("the good buffer is heard", (wire_checked.every(good, beside)))
check("anything but a buffer is dropped", refused(nil, beside) and refused("abc", beside) and refused({ 1, 0.5 }, beside) and refused(5, beside))
check("so is a missing table beside it", refused(good, nil) and refused(good, "x") and refused(good, {}))
check("every cut-off buffer is dropped", (function()
	for n = 0, buffer.len(good) - 1 do
		local b = buffer.create(n)
		buffer.copy(b, 0, good, 0, n)
		if not refused(b, beside) then
			print(`  cut at {n}`)
			return false
		end
	end
	return true
end)())
check("so is one with a byte past its end", (function()
	local b = buffer.create(buffer.len(good) + 1)
	buffer.copy(b, 0, good)
	return refused(b, beside)
end)())
-- Where every's values start in the good buffer: i 0, n 1, s 9, b 11, k 12,
-- v 13, v2 25, c 33, f 45, maybe 93, none 94 and its case 95.
check("the good buffer is laid out as this check expects", buffer.len(good) == 96 and buffer.readu8(good, 94) == 1)
check("a bool other than 0 or 1 is dropped", refused(changed(11, "writeu8", 2), beside))
check("an enum case past the last is dropped", refused(changed(12, "writeu8", 2), beside) and refused(changed(95, "writeu8", 255), beside))
check("an optional's tag other than 0 or 1 is dropped", refused(changed(93, "writeu8", 2), beside))
check("a number that is NaN or infinite is dropped", refused(changed(1, "writef64", 0 / 0), beside) and refused(changed(1, "writef64", math.huge), beside) and refused(changed(1, "writef64", -math.huge), beside))
check("so is a vector, color or CFrame with one", refused(changed(13, "writef32", 0 / 0), beside)
	and refused(changed(21, "writef32", math.huge), beside)
	and refused(changed(29, "writef32", 0 / 0), beside)
	and refused(changed(41, "writef32", 0 / 0), beside)
	and refused(changed(45, "writef32", math.huge), beside)
	and refused(changed(89, "writef32", 0 / 0), beside))
check("a string of 201 characters is dropped", refused(packed_with({ [3] = string.rep("x", 201) }), beside))
check("so is one that is not UTF-8", refused(packed_with({ [3] = "a\xff" }), beside) and refused(packed_with({ [3] = "\xed\xa0\x80" }), beside))
check("a string's length past the buffer is dropped", refused(changed(9, "writeu8", 120), beside))
check("an int of ten bytes that all go on is dropped", (function()
	local b = buffer.create(105)
	buffer.fill(b, 0, 0xff, 10)
	buffer.copy(b, 10, good, 1)
	return refused(b, beside)
end)())
check("an int that is not whole, NaN or infinite is dropped", (function()
	for _, n in { 0.5, 0 / 0, math.huge, -math.huge } do
		local b = buffer.create(111)
		buffer.writeu32(b, 0, 0x80808080)
		buffer.writeu32(b, 4, 0x80808080)
		buffer.writef64(b, 8, n)
		buffer.copy(b, 16, good, 1)
		if not refused(b, beside) then
			return false
		end
	end
	local b = buffer.create(111)
	buffer.writeu32(b, 0, 0x80808080)
	buffer.writeu32(b, 4, 0x80808080)
	buffer.writef64(b, 8, 2 ^ 60)
	buffer.copy(b, 16, good, 1)
	return (wire_checked.every(b, beside))
end)())
check("a Roblox value of the wrong kind is dropped", refused(good, { Enum.PartType.Ball, plain, spot, beside[4] })
	and refused(good, { Enum.Material.Neon, model, spot, beside[4] })
	and refused(good, { Enum.Material.Neon, nil, spot, beside[4] })
	and refused(good, { Enum.Material.Neon, plain, plain, beside[4] })
	and refused(good, { Enum.Material.Neon, plain, spot, "UDim2" }))
check("random bytes never make an error", (function()
	local rng = Random.new(13)
	for _ = 1, 20000 do
		local b = buffer.create(rng:NextInteger(0, 120))
		for i = 0, buffer.len(b) - 1 do
			buffer.writeu8(b, i, rng:NextInteger(0, 255))
		end
		if not pcall(wire_checked.every, b, beside) then
			return false
		end
	end
	for _ = 1, 20000 do
		local b = buffer.create(buffer.len(good))
		buffer.copy(b, 0, good)
		for _ = 1, rng:NextInteger(1, 3) do
			buffer.writeu8(b, rng:NextInteger(0, buffer.len(b) - 1), rng:NextInteger(0, 255))
		end
		if not pcall(wire_checked.every, b, beside) then
			return false
		end
	end
	return true
end)())

-- Values whose size never varies: a buffer of that size, checked once.
local aimed = wire_pack.aim(1, Vector3.new(4, 5, 6), false)
check("values of a fixed size come back", buffer.len(aimed) == 14 and (function()
	local ok, k, at, held = wire_checked.aim(aimed)
	return ok and k == 1 and at == Vector3.new(4, 5, 6) and held == false
end)())
check("a buffer one byte short or long is dropped", (function()
	for _, n in { 0, 13, 15 } do
		local b = buffer.create(n)
		buffer.copy(b, 0, aimed, 0, math.min(n, 14))
		if pcall(wire_checked.aim, b) ~= true or wire_checked.aim(b) ~= false then
			return false
		end
	end
	return true
end)())
check("and so is a bad case, a NaN or a bool of 2", (function()
	for _, cheat in { { 0, 9, "writeu8" }, { 1, 0 / 0, "writef32" }, { 13, 2, "writeu8" } } do
		local b = buffer.create(14)
		buffer.copy(b, 0, aimed)
		buffer[cheat[3]](b, cheat[1], cheat[2])
		if wire_checked.aim(b) ~= false then
			return false
		end
	end
	return true
end)())

-- Through the program: a good call runs the remote, a cheat's doesn't.
local ava = A.player(9951, "Ava")
client_part("Ava")
A.on_fire = function(r, p, b, x)
	if p == ava or p == false then
		clients.Ava[r.Name](b, x)
	end
end
A.join(ava)
task.wait(0.1)
local function cell_lines(round)
	local lines = {}
	for _, line in printed do
		if string.find(line, `cell {round} `, 1, true) == 1 then
			table.insert(lines, line)
		end
	end
	return lines
end
check("the client's remote reads its cells straight from the buffer", same(cell_lines(1), {
	"cell 1 7 -121 7 -32761 7 -2147483641 7 2 true",
	"cell 1 247 119 65527 32759 4294967287 2147483639 -9 2 true",
}))
check("all of a long list, and none of an empty one", (function()
	local hear = clients.Ava.shown_cells
	hear(wire_pack.shown_cells(2, {}))
	local many = {}
	for i = 1, 200 do
		many[i] = cell(i % 256, -128, i * 300, 0, i * 20000000, -i)
	end
	hear(wire_pack.shown_cells(3, many))
	task.wait(0.1)
	local lines = cell_lines(3)
	return #cell_lines(2) == 0 and #lines == 200 and lines[200] == "cell 3 200 -128 60000 0 4000000000 -200 200 -2.5 true"
end)())
check("the client's remote reads the digits it uses straight from the buffer", (function()
	local lines = {}
	for _, line in printed do
		if string.find(line, "step 1 ", 1, true) == 1 then
			table.insert(lines, line)
		end
	end
	return same(lines, {
		"step 1 7 false false 7 7 7 7 7",
		"step 1 2039 false true -9 7 999991 271 1",
		"step 1 1301 false true 50 5 456789 29 20",
	})
end)())
local function ran(...)
	local before = #printed
	A.fire_raw("every", ava, ...)
	task.wait(0.1)
	for i = before + 1, #printed do
		if string.find(printed[i], "every ", 1, true) == 1 then
			return true
		end
	end
	return false
end
local errors_before = #errors
check("a good call runs the remote", ran(good, beside))
check("a cheat's call does not", not ran(changed(11, "writeu8", 2), beside) and not ran(1, 0.5, "a") and not ran())
local function stepped_by(b)
	local before = #printed
	A.fire_raw("steps", ava, b)
	task.wait(0.1)
	local heard = {}
	for i = before + 1, #printed do
		if string.find(printed[i], "steps ", 1, true) == 1 then
			table.insert(heard, printed[i])
		end
	end
	return heard
end
check("a good list of steps runs its remote, each field in place", same(stepped_by(stepped), {
	"steps s 0 0 0 0 -",
	"steps s 2047 2047 15 999999 -",
	"steps s 2046 5 9 654321 -",
}))
check("one with a field out of its bounds does not", (function()
	local b = buffer.create(buffer.len(stepped))
	buffer.copy(b, 0, stepped)
	buffer.writeu16(b, 1 + 27 + 15, 51712)
	return #stepped_by(b) == 0
end)())
local function said(...)
	local before = #printed
	A.fire("long", ava, ...)
	task.wait(0.1)
	for i = before + 1, #printed do
		if string.find(printed[i], "long ", 1, true) == 1 then
			return printed[i]
		end
	end
	return nil
end
check("one as it is keeps its checks: 1,000 characters are heard", said(string.rep("m", 1000)) == "long 1000")
check("and 1,001, a number or a buffer are not", said(string.rep("m", 1001)) == nil and said(5) == nil and said(buffer.create(4)) == nil)
check("and nothing errors", #errors == errors_before)
listening:Disconnect()

print(if failed == 0 then "all passed" else `{failed} failed`)
