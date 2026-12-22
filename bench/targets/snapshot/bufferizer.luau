-- Bufferizer (bajsucks/bufferizer, MIT): a schema of columns for a list of rows, each entity's
-- columns given by an encode function and turned back by a decode one, as its README shows; a cast
-- is a list of one row. It checks nothing a client sends, so the checks Anvil makes are added here
-- by hand.
--!mount Bufferizer=bajsucks_bufferizer/src
local Bufferizer = require(Packages.Bufferizer)
local p = Bufferizer.primitives.types
local snapshot = Bufferizer.Schema({ p.u16, p.f32, p.f32, p.f32, p.u8, p.u8 }, function(e)
	local position = e.position
	return e.id, position.X, position.Y, position.Z, e.health, e.state
end, function(id: number, x: number, y: number, z: number, health: number, state: number)
	return { id = id, position = Vector3.new(x, y, z), health = health, state = state }
end)
local spell_at = Bufferizer.Schema({ p.u8, p.f32, p.f32, p.f32 }, function(c)
	return c.spell, c.at.X, c.at.Y, c.at.Z
end, function(spell: number, x: number, y: number, z: number)
	return { spell = spell, at = Vector3.new(x, y, z) }
end)

local function packed(schema, value): buffer
	return Bufferizer.Encode(if schema == snapshot then value else { value }, schema)
end
local function unpacked(schema, b: buffer)
	local rows = Bufferizer.Decode(b, schema)
	return if schema == snapshot then rows else rows[1]
end

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	show:FireClient(player, packed(snapshot, world))
end

show.OnClientEvent:Connect(function(b: buffer)
	for _, e in unpacked(snapshot, b) do
		seen += e.id + e.health
		local p = e.position
		spot += math.floor(p.X * 4) + math.floor(p.Y * 4) + math.floor(p.Z * 4)
		if e.state == ATTACKING then
			attacking += 1
		end
	end
end)

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(spell_at, { spell = c % 3, at = Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25) }))
	end
end

local CAST_LENGTH = buffer.len(packed(spell_at, { spell = 0, at = Vector3.new(0, 0, 0) }))
cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= CAST_LENGTH then
		return
	end
	local value = unpacked(spell_at, b)
	local spell, at = value.spell, value.at
	if spell > 2 or (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("bufferizer", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
