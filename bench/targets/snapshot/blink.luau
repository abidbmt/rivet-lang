-- Blink 0.18.9 (1axen/blink, MIT): the code Blink writes from blink/snapshot.blink, its server's
-- and its client's, replicated by hand after each send (ManualReplication). Blink checks a cast's
-- spell, and stops at a buffer too short; it lets a position that is not finite through, so that
-- check is added here by hand.
--!mount BlinkServer=./blink/server.luau
--!mount BlinkClient=./blink/client.luau
local Server = require(Packages.BlinkServer)
_G._BLINK.BLINK = nil -- the client's Blink runs in a Luau of its own on Roblox; here it is the same one
local Client = require(Packages.BlinkClient)
local cast = game:GetService("ReplicatedStorage"):WaitForChild("BLINK_RELIABLE_REMOTE")

local function send(player)
	Server.Show.Fire(player, world)
	Server.StepReplication()
end

Client.Show.On(function(snaps)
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
		Client.Cast.Fire(c % 3, Vector3.new(c % 200 * 0.5 - 50, 2, c % 300 * 0.25))
		Client.StepReplication()
	end
end

Server.Cast.On(function(_player, spell: number, at: Vector3)
	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

-- A cheating client's buffers, as Blink's client writes a cast: its event's id, then the values.
local function packed(spell: number, x: number, y: number, z: number): buffer
	local b = buffer.create(14)
	buffer.writeu8(b, 0, 1)
	buffer.writeu8(b, 1, spell)
	buffer.writef32(b, 2, x)
	buffer.writef32(b, 6, y)
	buffer.writef32(b, 10, z)
	return b
end
run("blink", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(3) },
	{ packed(3, 1, 2, 3) },
	{ packed(0, NAN, 0, 0) },
	{ packed(1, INF, 0, 0) },
}, send, send_casts)
