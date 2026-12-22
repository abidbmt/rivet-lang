-- By hand, with buffers. A snapshot is 16 bytes an entity: the id as a u16, the position as three
-- f32s (a Vector3's own), health and state a byte each; the client reads it as it adds up. A cast is
-- 13 bytes: the spell and three f32s. The server takes a cast only as a buffer of 13 bytes, with a
-- spell it knows and a position that is finite, as Anvil's checks do.
local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local n = #world
	local b = buffer.create(n * 16)
	for k = 1, n do
		local at, e = (k - 1) * 16, world[k]
		local p = e.position
		buffer.writeu16(b, at, e.id)
		buffer.writef32(b, at + 2, p.X)
		buffer.writef32(b, at + 6, p.Y)
		buffer.writef32(b, at + 10, p.Z)
		buffer.writeu8(b, at + 14, e.health)
		buffer.writeu8(b, at + 15, e.state)
	end
	show:FireClient(player, b)
end

show.OnClientEvent:Connect(function(b: buffer)
	for at = 0, buffer.len(b) - 16, 16 do
		seen += buffer.readu16(b, at) + buffer.readu8(b, at + 14)
		spot += math.floor(buffer.readf32(b, at + 2) * 4) + math.floor(buffer.readf32(b, at + 6) * 4)
			+ math.floor(buffer.readf32(b, at + 10) * 4)
		if buffer.readu8(b, at + 15) == ATTACKING then
			attacking += 1
		end
	end
end)

local function cast_buffer(spell: number, x: number, y: number, z: number): buffer
	local b = buffer.create(13)
	buffer.writeu8(b, 0, spell)
	buffer.writef32(b, 1, x)
	buffer.writef32(b, 5, y)
	buffer.writef32(b, 9, z)
	return b
end

local function send_casts()
	for c = 1, CASTS do
		local at = Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)
		cast:FireServer(cast_buffer(c % 3, at.X, at.Y, at.Z))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if type(b) ~= "buffer" or buffer.len(b) ~= 13 then
		return
	end
	local spell = buffer.readu8(b, 0)
	local x, y, z = buffer.readf32(b, 1), buffer.readf32(b, 5), buffer.readf32(b, 9)
	if spell > 2 or (x + y + z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(x * 4) + math.floor(z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("target", cast, {
	{},
	{ "Fire", Vector3.new(1, 2, 3) },
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ cast_buffer(3, 1, 2, 3) },
	{ cast_buffer(0, NAN, 0, 0) },
	{ cast_buffer(1, INF, 0, 0) },
	{ cast_buffer(2, 0, 0, -INF) },
}, send, send_casts)
