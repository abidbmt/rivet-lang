-- Pancakes 1.1 (DarkGamerRoblox/Pancakes, MIT): an explicit schema, written as a schema array (a
-- count, then the records) and read back. Pancakes checks a buffer's shape as it reads, not the
-- values a client sends, so the checks Rivet makes are added here by hand.
--!mount Pancakes=DarkGamerRoblox_Pancakes/src
local Pancakes = require(Packages.Pancakes)
local F = Pancakes.Field
local snapshot = { F.U16("id"), F.Vector3("position"), F.U8("health"), F.U8("state") }
local spell_at = { F.U8("spell"), F.Vector3("at") }
Pancakes.CompileSchema(snapshot)
Pancakes.CompileSchema(spell_at)

local function packed(schema, value): buffer
	return if schema == snapshot then Pancakes.SerializeSchemaArray(value, schema) else Pancakes.SerializeSchema(value, schema)
end
local function unpacked(schema, b: buffer)
	return if schema == snapshot then Pancakes.DeserializeSchemaArray(b, schema) else Pancakes.DeserializeSchema(b, schema)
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

run("pancakes", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
