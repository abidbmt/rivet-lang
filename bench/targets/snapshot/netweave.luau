-- netweave 0.2.0 (Hawakiki/netweave-ts, packages/netweave, MIT): its schemas and the codec its
-- batches write each payload with. Its reader refuses what the schema does not allow, numbers out
-- of range and vectors that are not finite, and its batch refuses a payload with bytes left over,
-- so only that last check is written here, as its batch makes it. A cheating client builds its
-- buffer by hand, since netweave's writer refuses NaN and infinity before they leave.
--!mount netweave=Hawakiki_netweave-ts/packages/netweave/src
local Buffer = require(Packages.netweave.codec.Buffer)
local Serdes = require(Packages.netweave.codec.Serdes)
local t = require(Packages.netweave.types)
local snapshot = Serdes.fromSchema(t.array(t.struct({
	id = t.u16,
	position = t.vector3,
	health = t.u8(0, 100),
	state = t.u8(0, 3),
})))
local spell_at = Serdes.fromSchema(t.struct({ spell = t.u8(0, 2), at = t.vector3 }))

local function packed(codec, value): buffer
	codec.write(value)
	return (Buffer.take())
end
local function unpacked(codec, b: buffer)
	Buffer.beginRead(b)
	local value, failure = codec.read()
	if failure or Buffer.cursor() ~= buffer.len(b) then
		return nil
	end
	return value
end

Buffer.load()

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

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" then
		return
	end
	local value = unpacked(spell_at, b)
	if value == nil then
		return
	end
	local at = value.at
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if value.spell == HEAL then
		heals += 1
	end
end)

local function by_hand(spell: number, x: number): buffer
	local b = packed(spell_at, { spell = 0, at = Vector3.new(1, 2, 3) })
	local one = packed(spell_at, { spell = 1, at = Vector3.new(1, 2, 3) })
	for at = 0, buffer.len(b) - 1 do
		if buffer.readu8(b, at) ~= buffer.readu8(one, at) then
			buffer.writeu8(b, at, spell)
		end
	end
	for at = 0, buffer.len(b) - 4 do
		if buffer.readf32(b, at) == 1 then
			buffer.writef32(b, at, x)
		end
	end
	return b
end
local CAST_LENGTH = buffer.len(packed(spell_at, { spell = 0, at = Vector3.new(0, 0, 0) }))

run("netweave", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ by_hand(3, 1) },
	{ by_hand(0, NAN) },
	{ by_hand(1, INF) },
}, send, send_casts)
