-- Sera (MadStudioRoblox/Sera, Apache 2.0): a schema for one entity, pushed one after another into
-- a buffer of the snapshot's length, and read back until the buffer ends, as its README says
-- entries combine. Sera has no lists, and checks nothing a client sends, so the list's length and
-- the checks Anvil makes are added here by hand.
--!mount Sera=MadStudioRoblox_Sera/Sera.luau
local Sera = require(Packages.Sera)
local entity = Sera.Schema({ id = Sera.Uint16, position = Sera.Vector3, health = Sera.Uint8, state = Sera.Uint8 })
local spell_at = Sera.Schema({ spell = Sera.Uint8, at = Sera.Vector3 })

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local b, offset = buffer.create(#world * 16), 0
	for _, e in world do
		offset = Sera.Push(entity, e, b, offset)
	end
	show:FireClient(player, b)
end

show.OnClientEvent:Connect(function(b: buffer)
	local offset, length = 0, buffer.len(b)
	while offset < length do
		local e
		e, offset = Sera.Deserialize(entity, b, offset)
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
		cast:FireServer((Sera.Serialize(spell_at, { spell = c % 3, at = Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25) })))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 13 then
		return
	end
	local value = Sera.Deserialize(spell_at, b)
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

run("sera", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ (Sera.Serialize(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) })) },
	{ (Sera.Serialize(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) })) },
	{ (Sera.Serialize(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) })) },
}, send, send_casts)
