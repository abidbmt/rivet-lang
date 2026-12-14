-- Squash 5.0.0 (Data-Oriented-House/Squash, MIT): a record in an array, written into a cursor and
-- cut to a buffer, read back from the end as Squash reads. Squash checks nothing a client sends, so
-- the checks Rivet makes are added here by hand.
--!mount Squash=Data-Oriented-House_Squash/src
local Squash = require(Packages.Squash)
local snapshot = Squash.array(Squash.record({
	id = Squash.u16(),
	position = Squash.Vector3(Squash.f32()),
	health = Squash.u8(),
	state = Squash.u8(),
}))
local spell_at = Squash.tuple(Squash.u8(), Squash.Vector3(Squash.f32()))

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local cursor = Squash.cursor(1700)
	snapshot.ser(cursor, world)
	show:FireClient(player, Squash.tobuffer(cursor))
end

show.OnClientEvent:Connect(function(b: buffer)
	local snaps = snapshot.des(Squash.frombuffer(b))
	for _, e in snaps do
		seen += e.id + e.health
		local p = e.position
		spot += math.floor(p.X * 4) + math.floor(p.Y * 4) + math.floor(p.Z * 4)
		if e.state == ATTACKING then
			attacking += 1
		end
	end
end)

local function packed(spell: number, at: Vector3): buffer
	local cursor = Squash.cursor(13)
	spell_at.ser(cursor, spell, at)
	return Squash.tobuffer(cursor)
end

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 13 then
		return
	end
	local spell, at = spell_at.des(Squash.frombuffer(b))
	if spell > 2 or (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("squash", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ packed(3, Vector3.new(1, 2, 3)) },
	{ packed(0, Vector3.new(NAN, 0, 0)) },
	{ packed(1, Vector3.new(INF, 0, 0)) },
}, send, send_casts)
