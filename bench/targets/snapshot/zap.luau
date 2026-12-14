-- Zap 0.6.29 (red-blox/zap, MIT): the code Zap writes from zap/snapshot.zap, its server's and its
-- client's, sent by hand after each send (manual_event_loop). Zap checks a cast's spell, and stops at
-- a buffer too short; it lets a position that is not finite through, so that check is added here
-- by hand.
--!mount ZapServer=./zap/server.luau
--!mount ZapClient=./zap/client.luau
-- One Luau plays both sides here: each of Zap's modules is told it runs on its own side.
rivet_bench_run_service.IsClient = function() return false end
local Server = require(Packages.ZapServer)
rivet_bench_run_service.IsClient = function() return true end
rivet_bench_run_service.IsServer = function() return false end
_G.__ZAP = nil
local Client = require(Packages.ZapClient)
rivet_bench_run_service.IsServer = function() return true end
local cast = game:GetService("ReplicatedStorage"):WaitForChild("ZAP"):WaitForChild("ZAP_RELIABLE")

local function send(player)
	Server.Show.Fire(player, world)
	Server.SendEvents()
end

Client.Show.SetCallback(function(snaps)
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
		Client.SendEvents()
	end
end

Server.Cast.SetCallback(function(_player, spell: number, at: Vector3)
	if (at.X + at.Y + at.Z) * 0 ~= 0 then
		return
	end
	casts += 1
	aim += math.floor(at.X * 4) + math.floor(at.Z * 4)
	if spell == HEAL then
		heals += 1
	end
end)

-- A cheating client's buffers, as Zap's client writes a cast: its event's id, then the values.
local function packed(spell: number, x: number, y: number, z: number): buffer
	local b = buffer.create(14)
	buffer.writeu8(b, 0, 0)
	buffer.writeu8(b, 1, spell)
	buffer.writef32(b, 2, x)
	buffer.writef32(b, 6, y)
	buffer.writef32(b, 10, z)
	return b
end
run("zap", cast, {
	{},
	{ 5 },
	{ buffer.create(0) },
	{ buffer.create(3) },
	{ packed(3, 1, 2, 3) },
	{ packed(0, NAN, 0, 0) },
	{ packed(1, INF, 0, 0) },
}, send, send_casts)
