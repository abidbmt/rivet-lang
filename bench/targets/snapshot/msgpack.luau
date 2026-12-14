-- msgpack-luau (cipharius/msgpack-luau, MIT): MessagePack, in a string. It has no Vector3, so each
-- entity goes as a list of its six numbers, the position as three. The checks Rivet makes are
-- written here by hand, as msgpack leaves them to its user.
--!mount msgpack=cipharius_msgpack-luau/src/msgpack.lua
local msgpack = require(Packages.msgpack)

local show = Instance.new("RemoteEvent")
show.Name = "show"
local cast = Instance.new("RemoteEvent")
cast.Name = "cast"

local function send(player)
	local rows = table.create(#world)
	for k, e in world do
		local p = e.position
		rows[k] = { e.id, p.X, p.Y, p.Z, e.health, e.state }
	end
	show:FireClient(player, msgpack.encode(rows))
end

show.OnClientEvent:Connect(function(s: string)
	for _, e in msgpack.decode(s) do
		seen += e[1] + e[5]
		spot += math.floor(e[2] * 4) + math.floor(e[3] * 4) + math.floor(e[4] * 4)
		if e[6] == ATTACKING then
			attacking += 1
		end
	end
end)

local function send_casts()
	for c = 1, CASTS do
		local at = Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25)
		cast:FireServer(msgpack.encode({ c % 3, at.X, at.Y, at.Z }))
	end
end

cast.OnServerEvent:Connect(function(_player, s: string)
	if type(s) ~= "string" then
		return
	end
	local ok, value = pcall(msgpack.decode, s)
	if not ok or type(value) ~= "table" then
		return
	end
	local spell, x, y, z = value[1], value[2], value[3], value[4]
	if not (spell == 0 or spell == 1 or spell == 2) or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
		return
	end
	if (x + y + z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(x * 4) + math.floor(z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

run("msgpack", cast, {
	{},
	{ 5 },
	{ "" },
	{ msgpack.encode({ 3, 1, 2, 3 }) },
	{ msgpack.encode({ 0, NAN, 0, 0 }) },
	{ msgpack.encode({ 1, INF, 0, 0 }) },
	{ msgpack.encode({ 1, "x", 0, 0 }) },
	{ msgpack.encode({ 1.5, 0, 0, 0 }) },
}, send, send_casts)
