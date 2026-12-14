-- VoidSentry2 0.1.6 (Elentium/VoidSentry2, Apache 2.0): its static serializer, a struct in an
-- array, with no compression. It reads Roblox's Enum and walks the game's instances as it loads, so
-- it runs on Roblox only. It checks nothing a client sends, so the checks Rivet makes are added here
-- by hand.
--!roblox-only
--!mount VoidSentry2=Elentium_VoidSentry2/src
local VoidSentry2 = require(Packages.VoidSentry2)
local T = VoidSentry2.types
local snapshot = T.array(T.struct({ id = T.uint16, position = T.vector3, health = T.uint8, state = T.uint8 }))
local spell_at = T.struct({ spell = T.uint8, at = T.vector3 })

local function packed(node, value): buffer
	return VoidSentry2.static.serialize(node, value)
end
local function unpacked(node, b: buffer)
	return VoidSentry2.static.deserialize(node, b)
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

run("voidsentry2", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
