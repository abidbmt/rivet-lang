-- How tools/measure.py drives stage 1's game (sketch/stages/1-wave-step/step.rivet), after its stand-in
-- (tests/stage1/roblox.luau), its Luau and frames.luau. Only the game's own functions and the stand-in
-- are called, so the game's Luau may keep its entities however it likes; `count` alone reads how.
local _stage = {}
do
	local remote = services.ReplicatedStorage.Remotes.Message
	local to_all = remote.FireAllClients
	remote.FireAllClients = function(self, ...)
		_measure.sent(...)
		return to_all(self, ...)
	end

	-- The round (tests/stage1/play.luau): a frame starts at each heartbeat fired.
	function _stage.round()
		local heartbeat = services.RunService.Heartbeat
		local fire = heartbeat.Fire
		heartbeat.Fire = function(self, ...)
			_measure.tick()
			return fire(self, ...)
		end
	end

	-- How many enemies the game keeps: its list of ids, as play.luau reads it (branch D's store).
	function _stage.count() return #ids_1 end

	-- The crowd: 20 turrets beside the path and 6 walls on its last leg, as the step's bench placed them
	-- (sketch/stages/1-wave-step/luau/bench.luau), the wave already started, and a base that does not fall,
	-- so the round goes on; then `n` enemies spawned by the game's own `spawnWave`.
	function _stage.crowd(n)
		for i = 1, 20 do place("turret", (i * 5) % 22, if i % 2 == 0 then 14 else 1) end
		for i = 1, 6 do place("wall", 9 + 2 * i, 3) end
		baseHealth = 2 ^ 40
		clock = 10
		spawnWave(n)
	end

	-- A frame of the crowd: the wave topped back up to `n` by `spawnWave`, then the heartbeat.
	function _stage.frame(n, dt)
		local missing = n - _stage.count()
		if missing > 0 then spawnWave(missing) end
		clock += dt
		services.RunService.Heartbeat:Fire(dt)
	end
end
