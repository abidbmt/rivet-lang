-- lux (coconut-crew/lux at aca4248, MIT, a work in progress): its types alone, each written at the
-- size it reports into a buffer of that size and read back, as its messages do. It checks nothing a
-- client sends beyond a buffer's length, so the checks Anvil makes are added here by hand.
--!mount lux=coconut-crew_lux/src
local t = require(Packages.lux).datatypes
local snapshot = t.arr(t.struct({ id = t.u16(), position = t.vector3_of(t.f32()), health = t.u8(), state = t.u8() }))
local spell_at = t.struct({ spell = t.u8(), at = t.vector3_of(t.f32()) })

local function packed(ty, value): buffer
	local b = buffer.create(ty.bytes_static or ty.bytes_sizeof(value))
	ty.ser(b, 0, value)
	return b
end
local function unpacked(ty, b: buffer)
	local _, value = ty.des(b, 0)
	return value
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

run("lux", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
