-- zucchini 0.1.1 (Mark-Marks/zucchini, MIT), built on Squash 4: a record in an array, written into
-- a cursor and cut to a buffer. zucchini checks nothing a client sends, so the checks Anvil makes
-- are added here by hand.
--!mount zucchini=Mark-Marks_zucchini/lib
local zucchini = require(Packages.zucchini)
local snapshot = zucchini.array({ zucchini.record({
	id = zucchini.uint16,
	position = zucchini.Vector3,
	health = zucchini.uint8,
	state = zucchini.uint8,
}) })
local spell_at = zucchini.record({ spell = zucchini.uint8, at = zucchini.Vector3 })

local function packed(serdes, value): buffer
	local cursor = zucchini.cursor(1700)
	serdes.ser(cursor, value)
	local b = buffer.create(cursor.Pos)
	buffer.copy(b, 0, cursor.Buf, 0, cursor.Pos)
	return b
end
local function unpacked(serdes, b: buffer)
	return serdes.des(zucchini.cursor_from_buffer(b))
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

run("zucchini", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(CAST_LENGTH + 1) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
