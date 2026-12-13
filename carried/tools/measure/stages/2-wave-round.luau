-- How tools/measure.py drives stage 2's game (sketch/stages/2-wave-round/round.rivet), after its stand-in
-- (tests/stage2/roblox.luau), its Luau and frames.luau. Only the game's own functions and the stand-in
-- are called, so the game's Luau may keep its entities however it likes; `count` alone reads how.
local _stage = {}
do
	local remotes = services.ReplicatedStorage.Remotes
	local to_all, to_one = remotes.Message.FireAllClients, remotes.Message.FireClient
	remotes.Message.FireAllClients = function(self, ...)
		_measure.sent(...)
		return to_all(self, ...)
	end
	remotes.Message.FireClient = function(self, player, ...)
		_measure.sent(...)
		return to_one(self, player, ...)
	end
	local command = remotes.Command.OnServerEvent
	local fire_command = command.Fire
	command.Fire = function(self, player, ...)
		_measure.received(...)
		return fire_command(self, player, ...)
	end

	-- The round (tests/stage2/play.luau): a frame starts at each heartbeat fired.
	function _stage.round()
		local heartbeat = services.RunService.Heartbeat
		local fire = heartbeat.Fire
		heartbeat.Fire = function(self, ...)
			_measure.tick()
			return fire(self, ...)
		end
	end

	-- How many enemies the game keeps: its list of ids, as play.luau reads it (stage 1's pick for many
	-- entities, D, whose store keeps the round's enemies since 2026-12-10).
	function _stage.count() return #ids_1 end

	local function frame(dt)
		clock += dt
		resume_waiting()
		resume_deferred()
		services.RunService.Heartbeat:Fire(dt)
		resume_deferred()
	end

	-- The crowd: four players join through Players and load their coins from the store, as in the round;
	-- each places 5 turrets beside the path, and the first 6 walls on its last leg, as the step's bench
	-- placed them (sketch/stages/2-wave-round/luau/bench.luau); the wave starts and the base does not
	-- fall, so the round goes on; then `n` enemies spawned by the game's own `spawnWave`.
	function _stage.crowd(n)
		local players = {}
		for id = 1, 4 do
			saved[id] = 1_000_000
			get_fails[id] = 0
			players[id] = newPlayer(`P{id}`, id)
			arrive(players[id])
		end
		resume_deferred()
		frame(0)
		for i = 1, 20 do place(sessions[1 + i % 4], "turret", (i * 5) % 22, if i % 2 == 0 then 14 else 1) end
		for i = 1, 6 do place(sessions[1], "wall", 9 + 2 * i, 3) end
		baseHealth = 2 ^ 40
		clock = 10
		frame(0)
		spawnWave(n)
	end

	-- A frame of the crowd: the wave topped back up to `n` by `spawnWave`, then the frame as play.luau
	-- runs it: the threads waiting on the store, the handlers fired, the heartbeat.
	function _stage.frame(n, dt)
		local missing = n - _stage.count()
		if missing > 0 then spawnWave(missing) end
		frame(dt)
	end
end
