-- What a step of stage 1's game costs on 50,000 enemies, the size limit 3 names: the enemies' step
-- and every turret's shot, as `heartbeat` runs them, after the stand-in (tests/stage1/roblox.luau)
-- and one form of the game's Luau, as bench.sh puts them. Given the form's name: `-a step` (the
-- compiler's Luau), `-a tables` (the compiler's with ANVIL_KIND_TABLES=on) or `-a bar` (bar.luau);
-- `-a bar-ints` is a form of bar-search/ (bar-search/README.md).
-- The world is the control flow frame's (sketch/04-flow/frame/slice/luau/bench.luau): enemies walk
-- the path's three legs, break a wall, are stunned or dead, an eighth of each; 20 turrets stand by
-- the path and 6 walls whose health doesn't run out stand on it. Only how an enemy's goal is kept
-- differs between the forms: `enemy` below writes it each form's way. Each run steps 60 times; the
-- time printed is the middle of 7 runs, per step.
local which = (...) or "step"
-- `-a <form> clear` also times `clear`, which the round's heartbeat runs after the turrets fire.
local with_clear = select(2, ...) == "clear"
local N = 50_000
local STEPS = 60
local DT = 1 / 60

local function enemy(position, next, goal, wall)
	local e = { position = position, next = next, health = 12 }
	if which == "bar" then
		e.goal = goal
		if goal == "Breaking" then e.target = wall; e.since = 0 elseif goal == "Stunned" then e.ends = 1e9 end
	elseif which == "bar-ints" then
		e.goal = if goal == "Walking" then 1 elseif goal == "Breaking" then 2 elseif goal == "Stunned" then 3 else 4
		if goal == "Breaking" then e.target = wall; e.since = 0 elseif goal == "Stunned" then e.ends = 1e9 end
	elseif which == "step" then
		e.goal = goal
		if goal == "Breaking" then e.goal_target = wall; e.goal_since = 0 elseif goal == "Stunned" then e.goal_ends = 1e9 end
	else
		if goal == "Breaking" then e.goal = { "Breaking", target = wall, since = 0 }
		elseif goal == "Stunned" then e.goal = { "Stunned", ends = 1e9 }
		else e.goal = table.freeze({ goal }) end
	end
	if goal == "Dead" then e.health = 0 end
	return e
end

local function world()
	table.clear(grid)
	table.clear(buildings)
	for i = 1, 20 do place("turret", (i * 5) % 22, if i % 2 == 0 then 14 else 1) end
	for i = 1, 6 do
		place("wall", 9 + 2 * i, 3) -- across the path's last leg
		buildings[#buildings].health = 1e12
	end
	assert(#buildings == 26, "every turret and wall placed")
	local wall = buildings[#buildings]
	local list = table.create(N)
	for i = 1, N do
		local leg = 1 + i % 3 -- which of the path's three legs it walks
		local a, b = PATH[leg], PATH[leg + 1]
		local k = i % 8
		local goal = if k == 5 then "Breaking" elseif k == 6 then "Stunned" elseif k == 7 then "Dead" else "Walking"
		list[i] = enemy(a + (b - a) * ((i * 37 % 1000) / 1000), leg + 1, goal, wall)
	end
	enemies = list
	-- A form that keeps one list per field (bar.luau since 2026-12-02) names `_soa_load`; in the others the
	-- name is an unset global.
	if _soa_load then _soa_load(list) end
end

local times = {}
for _ = 1, 7 do
	world()
	local now = 0
	local t = os.clock()
	for _ = 1, STEPS do
		now += DT
		step(now, DT)
		for _, b in buildings do
			fire(b, now)
		end
		if with_clear then clear() end
	end
	table.insert(times, (os.clock() - t) / STEPS)
end
table.sort(times)
-- What the last run left, the same in every form: the enemies' health and how far they walked. The bar names
-- the base's health `base_health`; the step, since the naming base (2026-12-08), `baseHealth`.
if _soa_load then enemies = _soa_tables() end
local health, walked, fired = 0, 0, 0
for _, e in enemies do
	health += e.health
	walked += e.next + e.position.X + e.position.Z
end
for _, b in buildings do fired += b.fired + b.kills end
print(string.format("%8.3f ms a step  %-6s  left: health %d, walked %.3f, fired %.3f, base %d",
	times[4] * 1000, which, health, walked, fired, base_health or baseHealth))
