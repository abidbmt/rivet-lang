-- luau-struct (AsynchronousAI/luau-struct, no license: run from the clone, nothing copied): Lua's
-- struct.pack formats over buffers. A snapshot is one format, "HfffBB" for each entity, with every
-- value in a row; a cast is "Bfff". It checks nothing a client sends, so the checks Anvil makes are
-- added here by hand. Its unpack starts at byte 1 unless told otherwise, though pack writes from
-- byte 0, so every unpack here passes 0. It cannot pack NaN or infinity, and it reads those bit
-- patterns back as finite numbers, so those two cheats are left out, as for satset. It reads every
-- byte as signed, so ids with a byte over 127 come back wrong, and the forms differ.
--!mount struct=AsynchronousAI_luau-struct/struct.luau
local struct = require(Packages.struct)

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local formats = {}
local function format(n: number): string
	formats[n] = formats[n] or "<" .. string.rep("HfffBB", n)
	return formats[n]
end

local function send(player)
	local n = #world
	local values = table.create(n * 6)
	for k, e in world do
		local p = e.position
		values[k * 6 - 5], values[k * 6 - 4], values[k * 6 - 3] = e.id, p.X, p.Y
		values[k * 6 - 2], values[k * 6 - 1], values[k * 6] = p.Z, e.health, e.state
	end
	show:FireClient(player, n, struct.pack(format(n), n * 16, table.unpack(values)))
end

show.OnClientEvent:Connect(function(n: number, b: buffer)
	local values = { struct.unpack(format(n), b, 0) }
	for k = 0, n - 1 do
		local at = k * 6
		seen += values[at + 1] + values[at + 5]
		spot += math.floor(values[at + 2] * 4) + math.floor(values[at + 3] * 4) + math.floor(values[at + 4] * 4)
		if values[at + 6] == ATTACKING then
			attacking += 1
		end
	end
end)

local function packed(spell: number, at: Vector3): buffer
	return struct.pack("<Bfff", 13, spell, at.X, at.Y, at.Z)
end

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 13 then
		return
	end
	local spell, x, y, z = struct.unpack("<Bfff", b, 0)
	if spell > 2 or (x + y + z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(x * 4) + math.floor(z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("luau-struct", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ packed(3, Vector3.new(1, 2, 3)) },
}, send, send_casts)
