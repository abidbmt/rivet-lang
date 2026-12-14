-- Warp 1.1.0-pre8 (imezx/Warp, MIT): its buffer module's schemas, packed and read strictly by the
-- functions it compiles from them, into a writer cut to length, as its events send them. Warp
-- checks nothing a client sends against the schema, so the checks Rivet makes are added here by hand.
--!mount Warp=imezx_Warp/src
local Buffer = require(Packages.Warp.Util.Buffer)
local S = Buffer.Schema
local snapshot = S.array(S.struct({ id = S.u16, position = S.vector3f32, health = S.u8, state = S.u8 }))
local spell_at = S.struct({ spell = S.u8, at = S.vector3f32 })

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local writer = Buffer.createWriter()
local function packed(schema, value): buffer
	Buffer.reset(writer)
	Buffer.packStrict(writer, schema, value)
	return Buffer.build(writer)
end

local function send(player)
	show:FireClient(player, packed(snapshot, world))
end

show.OnClientEvent:Connect(function(b: buffer)
	for _, e in (Buffer.readStrict(b, 0, snapshot)) do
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
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 13 then
		return
	end
	local value = Buffer.readStrict(b, 0, spell_at)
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

run("warp", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ packed(spell_at, { spell = 3, at = Vector3.new(1, 2, 3) }) },
	{ packed(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) }) },
	{ packed(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) }) },
}, send, send_casts)
