-- Lync 4.0.3 (Axp3cter/Lync, MIT): its codecs, which pack every value to the bit, through its
-- own encode and decode (an exact-size buffer; decode refuses bytes left over). A spell is an int
-- from 0 to 2, so a cheating 3 is refused; Lync lets a position that is not finite through, so
-- that check is added here by hand.
--!mount Lync=Axp3cter_Lync/src
local Lync = require(Packages.Lync)
local snapshot = Lync.array(Lync.struct({
	id = Lync.int(0, 65535),
	position = Lync.vec3(),
	health = Lync.int(0, 100),
	state = Lync.int(0, 3),
}), 0, 65535)
local spell_at = Lync.struct({ spell = Lync.int(0, 2), at = Lync.vec3() })

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	show:FireClient(player, (Lync.encode(snapshot, world)))
end

show.OnClientEvent:Connect(function(b: buffer)
	for _, e in Lync.decode(snapshot, b) do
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
		cast:FireServer((Lync.encode(spell_at, { spell = c % 3, at = Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25) })))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" then
		return
	end
	local value = Lync.decode(spell_at, b)
	local spell, at = value.spell, value.at
	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

-- A cast with spell 3, written as Lync would write it were 3 allowed.
local cheat = (Lync.encode(Lync.struct({ spell = Lync.int(0, 3), at = Lync.vec3() }), { spell = 3, at = Vector3.new(1, 2, 3) }))
run("lync", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ cheat },
	{ (Lync.encode(spell_at, { spell = 0, at = Vector3.new(NAN, 0, 0) })) },
	{ (Lync.encode(spell_at, { spell = 1, at = Vector3.new(INF, 0, 0) })) },
}, send, send_casts)
