-- Pact 0.1.4-rc.1 (encodedlux/pact, MIT): its types, each written at the size it reports into a
-- buffer of that size and read back, as its events do. It checks nothing a client sends beyond a
-- buffer's length, so the checks Rivet makes are added here by hand.
--!mount pact=encodedlux_pact/src
local t = require(Packages.pact).t
local snapshot = t.array(t.struct({ id = t.u16, position = t.vec3, health = t.u8, state = t.u8 }))
local spell_at = t.struct({ spell = t.u8, at = t.vec3 })

local refs = {}
local function packed(ty, value): buffer
	local b = buffer.create(if type(ty.size) == "number" then ty.size else ty.size(value))
	ty.write(b, 0, value, refs)
	return b
end
local function unpacked(ty, b: buffer)
	local _, value = ty.read(b, 0, refs)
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

run("pact", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
