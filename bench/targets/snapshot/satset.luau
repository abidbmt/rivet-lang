-- Satset (bookek/satset, MIT): its schema serializer, as its packets use it. Satset has lists of
-- one type but no struct inside a list, so a snapshot goes as four lists, one for each field. Its
-- reader checks a buffer's bounds and reads a position that is not finite as 0, where Rivet refuses
-- the cast; every cast timed here is finite, so the work is the same. The spell is checked by hand.
--!mount Satset=bookek_satset/src
local Types = require(Packages.Satset.Types)
local SchemaCompiler = require(Packages.Satset.Serialization.SchemaCompiler)
local Serializer = require(Packages.Satset.Serialization.Serializer)
local snapshot = SchemaCompiler.compile({
	ids = Types.array(Types.u16),
	positions = Types.array(Types.Vector3),
	healths = Types.array(Types.u8),
	states = Types.array(Types.u8),
})
local spell_at = SchemaCompiler.compile({ spell = Types.u8, at = Types.Vector3 })

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local n = #world
	local ids, positions, healths, states = table.create(n), table.create(n), table.create(n), table.create(n)
	for k, e in world do
		ids[k], positions[k], healths[k], states[k] = e.id, e.position, e.health, e.state
	end
	show:FireClient(player, Serializer.encode(snapshot, { ids = ids, positions = positions, healths = healths, states = states }))
end

show.OnClientEvent:Connect(function(b: buffer)
	local snap = Serializer.decode(snapshot, b) :: any
	local ids, positions, healths, states = snap.ids, snap.positions, snap.healths, snap.states
	for k = 1, #ids do
		seen += ids[k] + healths[k]
		local p = positions[k]
		spot += math.floor(p.X * 4) + math.floor(p.Y * 4) + math.floor(p.Z * 4)
		if states[k] == ATTACKING then
			attacking += 1
		end
	end
end)

local function packed(spell: number, at: Vector3): buffer
	return Serializer.encode(spell_at, { spell = spell, at = at })
end

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" then
		return
	end
	local value = Serializer.decode(spell_at, b)
	if value == nil then
		return
	end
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

run("satset", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(12) },
	{ packed(3, Vector3.new(1, 2, 3)) },
}, send, send_casts)
