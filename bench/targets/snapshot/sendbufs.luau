-- sendbufs 1.1.3 (wobotomite/sendbufs, MIT): its schemas, written as one message (the remote's id,
-- then the payload) into a channel's buffer and cut to length, as its server sends them. Its schemas
-- check a buffer's shape as they read, not the values, so the checks Anvil makes are added by hand.
--!mount sendbufs=wobotomite_sendbufs/src
local s = require(Packages.sendbufs.features.schema)
local writer = require(Packages.sendbufs.util.writer)
local snapshot = s.array(s.struct({ id = s.u16, position = s.vector(s.f32), health = s.u8, state = s.u8 }))
local spell_at = s.struct({ spell = s.u8, at = s.vector(s.f32) })

local function packed(schema, value): buffer
	local channel = { cursor = 0, references = {}, inner = buffer.create(256) }
	writer.message(channel, 1, schema.write, value)
	local b = buffer.create(channel.cursor)
	buffer.copy(b, 0, channel.inner, 0, channel.cursor)
	return b
end
local function unpacked(schema, b: buffer)
	return (schema.read(b, 1))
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

run("sendbufs", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
