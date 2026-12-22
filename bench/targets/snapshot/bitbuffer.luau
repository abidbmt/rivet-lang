-- bitbuffer (ArvidSilverlock/bitbuffer, MIT): bit-level reads and writes, packed by hand as its
-- README shows: a count, then each entity in 121 bits (the id in 16, the position in three f32s,
-- health in 7, state in 2), with 4 bytes at the end for its wide reads. A cast is 98 bits. The
-- checks Anvil makes are written here by hand, as bitbuffer leaves them to its user.
--!mount bitbuffer=ArvidSilverlock_bitbuffer/src
local bb = require(Packages.bitbuffer)
local writeu16, writef32, writeu7, writeu2 = bb.writeu16, bb.writef32, bb.writeu7, bb.writeu2
local readu16, readf32, readu7, readu2 = bb.readu16, bb.readf32, bb.readu7, bb.readu2

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local n = #world
	local b = buffer.create(2 + math.ceil(n * 121 / 8) + 4)
	buffer.writeu16(b, 0, n)
	local at = 16
	for k = 1, n do
		local e = world[k]
		local p = e.position
		writeu16(b, at // 8, at % 8, e.id)
		writef32(b, (at + 16) // 8, (at + 16) % 8, p.X)
		writef32(b, (at + 48) // 8, (at + 48) % 8, p.Y)
		writef32(b, (at + 80) // 8, (at + 80) % 8, p.Z)
		writeu7(b, (at + 112) // 8, (at + 112) % 8, e.health)
		writeu2(b, (at + 119) // 8, (at + 119) % 8, e.state)
		at += 121
	end
	show:FireClient(player, b)
end

show.OnClientEvent:Connect(function(b: buffer)
	local at = 16
	for _ = 1, buffer.readu16(b, 0) do
		seen += readu16(b, at // 8, at % 8) + readu7(b, (at + 112) // 8, (at + 112) % 8)
		spot += math.floor(readf32(b, (at + 16) // 8, (at + 16) % 8) * 4)
			+ math.floor(readf32(b, (at + 48) // 8, (at + 48) % 8) * 4)
			+ math.floor(readf32(b, (at + 80) // 8, (at + 80) % 8) * 4)
		if readu2(b, (at + 119) // 8, (at + 119) % 8) == ATTACKING then
			attacking += 1
		end
		at += 121
	end
end)

local function packed(spell: number, at: Vector3): buffer
	local b = buffer.create(13 + 4)
	writeu2(b, 0, 0, spell)
	writef32(b, 0, 2, at.X)
	writef32(b, 4, 2, at.Y)
	writef32(b, 8, 2, at.Z)
	return b
end

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 17 then
		return
	end
	local spell = readu2(b, 0, 0)
	local x, y, z = readf32(b, 0, 2), readf32(b, 4, 2), readf32(b, 8, 2)
	if spell > 2 or (x + y + z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(x * 4) + math.floor(z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("bitbuffer", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ packed(3, Vector3.new(1, 2, 3)) },
	{ packed(0, Vector3.new(NAN, 0, 0)) },
	{ packed(1, Vector3.new(0, 0, NAN)) },
	-- bitbuffer writes an infinity off a byte's edge as the largest f32, which the server may take.
}, send, send_casts)
