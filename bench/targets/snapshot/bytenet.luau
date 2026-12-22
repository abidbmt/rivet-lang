-- ByteNet 0.4.6 (ffrostfall/ByteNet, MIT), at its last release: the census's newer commit is a rewrite
-- left half done, which does not load. Its own types, driven as its packets drive them: a value is
-- written into one growing buffer after the packet's id byte, and the buffer is cut to length and
-- sent. ByteNet's server checks only that a cast is a buffer, so the checks Anvil makes are added
-- here by hand.
--!mount ByteNet=ffrostfall_ByteNet/src@92addc1
local writer = require(Packages.ByteNet.process.bufferWriter)
local t = Packages.ByteNet.dataTypes
local snapshot = require(t.array)(require(t.struct)({
	id = require(t.uint16)(),
	position = require(t.vec3)(),
	health = require(t.uint8)(),
	state = require(t.uint8)(),
}))
local spell_at = require(t.struct)({ spell = require(t.uint8)(), at = require(t.vec3)() })

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

-- ByteNet's server: one channel a player, written into and sent whole, cut to its length.
local function packed(id: number, write: (any) -> (), value: any): buffer
	local channel = writer.writePacket({ cursor = 0, size = 256, references = {}, buff = buffer.create(256) }, id, write, value)
	local out = buffer.create(channel.cursor)
	buffer.copy(out, 0, channel.buff, 0, channel.cursor)
	return out
end

local function send(player)
	show:FireClient(player, packed(0, snapshot.write, world))
end

show.OnClientEvent:Connect(function(b: buffer)
	local snaps = snapshot.read(b, 1)
	for _, e in snaps do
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
		cast:FireServer(packed(1, spell_at.write, { spell = c % 3, at = Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25) }))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 14 or buffer.readu8(b, 0) ~= 1 then
		return
	end
	local value = spell_at.read(b, 1)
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

local function bad(spell: number, at: Vector3): buffer
	return packed(1, spell_at.write, { spell = spell, at = at })
end
run("bytenet", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(15) },
	{ bad(3, Vector3.new(1, 2, 3)) },
	{ bad(0, Vector3.new(NAN, 0, 0)) },
	{ bad(1, Vector3.new(INF, 0, 0)) },
}, send, send_casts)
