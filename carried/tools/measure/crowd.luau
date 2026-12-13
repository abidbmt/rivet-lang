-- The crowd, the demanding end of limit 3: `-a <enemies> <frames>` (default 50,000 and 600, ten seconds
-- at 60 steps a second), after the stand-in, the game's Luau, frames.luau and the stage's driver
-- (stages/<stage>.luau). The stage's driver sets the crowd up with the game's own functions; each frame
-- tops the wave back up to the count and runs the game's heartbeat.
do
	local n = tonumber((...)) or 50_000
	local count = tonumber((select(2, ...))) or 600
	local dt = 1 / 60
	_stage.crowd(n)
	local at_start = _stage.count()
	_measure.start()
	for _ = 1, count do
		_stage.frame(n, dt)
		_measure.tick()
	end
	_measure.finish("crowd", { enemies = n, enemies_at_start = at_start, enemies_at_end = _stage.count() }, true)
end
