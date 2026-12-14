-- YetAnotherNet 0.10.0-alpha.5 (YetAnotherClown/YetAnotherNet, MIT): the serializer its bridge packs
-- every frame's messages with, before they go out. It writes each value with its type, so it takes
-- any table and needs no schema; every number is an f32. It checks nothing a client sends, so the
-- checks Rivet makes are added here by hand.
--!mount serdes=YetAnotherClown_YetAnotherNet/lib/serdes
--!alias serdes=YetAnotherClown_YetAnotherNet/lib/serdes
local serdes = require(Packages.serdes)
local array, dictionary = serdes.array, serdes.dictionary

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	show:FireClient(player, array.serialize(world))
end

show.OnClientEvent:Connect(function(b: buffer)
	for _, e in array.deserialize(b) do
		seen += e.id + e.health
		local p = e.position
		spot += math.floor(p.X * 4) + math.floor(p.Y * 4) + math.floor(p.Z * 4)
		if e.state == ATTACKING then
			attacking += 1
		end
	end
end)

local function packed(spell: number, at: Vector3): buffer
	return dictionary.serialize({ spell = spell, at = at }) :: buffer
end

local function send_casts()
	for c = 1, CASTS do
		cast:FireServer(packed(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)))
	end
end

cast.OnServerEvent:Connect(function(_player, b: buffer)
	if typeof(b) ~= "buffer" then
		return
	end
	local ok, value = pcall(dictionary.deserialize, b)
	if not ok or type(value) ~= "table" then
		return
	end
	local spell, at = value.spell, value.at
	if type(spell) ~= "number" or not (spell == 0 or spell == 1 or spell == 2) then
		return
	end
	if typeof(at) ~= "Vector3" or (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("yetanothernet", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(14) },
	{ dictionary.serialize({ spell = "Fire", at = Vector3.new(1, 2, 3) }) },
	{ packed(3, Vector3.new(1, 2, 3)) },
	{ packed(0, Vector3.new(NAN, 0, 0)) },
	{ packed(1, Vector3.new(INF, 0, 0)) },
}, send, send_casts)
