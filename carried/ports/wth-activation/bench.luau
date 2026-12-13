-- The timed play (bench.py): 100,000 rounds of a quarter second each on the stand-in's clock. Each round a brick
-- touches TouchPad and the player's foot touches TouchPlain, neither of which switches anything on; every tenth,
-- the foot touches TouchPad, which presses it when it is not pressed already; every fourth, Off is switched on or
-- off, which connects or cleans its click detector. Nothing is printed but the time the loop took, in seconds,
-- read with os.clock.
local instances, tower = world.instances, world.tower
local touchPad, touchPlain = instances[tower.TouchPad].Touched, instances[tower.TouchPlain].Touched
local brick, leg = world.brick, world.leg
local started = os.clock()
for i = 1, 100000 do
	touchPad:Fire(brick)
	touchPlain:Fire(leg)
	if i % 10 == 0 then touchPad:Fire(leg) end
	if i % 4 == 0 then tower.Off:SetAttribute("Activatable", i % 8 == 0) end
	world.advance_to(i * 0.25)
end
print(os.clock() - started)
