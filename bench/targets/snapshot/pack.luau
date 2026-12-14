-- Pack 0.13.0 (isoopod/Pack, MIT): a schema of an array of dictionaries, which Pack writes into a
-- buffer of the length it needs and reads back, checking it read every byte. Pack checks nothing
-- else a client sends, so the checks Rivet makes are added here by hand.
--!mount Pack=isoopod_Pack/src
local Pack = require(Packages.Pack)
local snapshot = Pack:Define(Pack.Array(Pack.Dictionary({
	id = Pack.UInt16,
	position = Pack.Vector3(),
	health = Pack.UInt8,
	state = Pack.UInt8,
})))
local spell_at = Pack:Define(Pack.UInt8, Pack.Vector3())

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	show:FireClient(player, (snapshot:Write(world)))
end

show.OnClientEvent:Connect(function(b: buffer)
	local snaps = snapshot:Read(b)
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
		cast:FireServer((spell_at:Write(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25))))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" or buffer.len(b) ~= 13 then
		return
	end
	local spell, at = spell_at:Read(b)
	if spell > 2 or (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("pack", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ (spell_at:Write(3, Vector3.new(1, 2, 3))) },
	{ (spell_at:Write(0, Vector3.new(NAN, 0, 0))) },
	{ (spell_at:Write(1, Vector3.new(INF, 0, 0))) },
}, send, send_casts)
