--!optimize 2
-- bar.luau with one table per enemy, as main.rivet keeps them, and the goal in the enemy's own fields:
-- it shows how much of the gap is where the enemies' fields live, and how much is the code.
local CELL = 4
local PATH = {
	Vector3.new(-48, 1, -40),
	Vector3.new(-48, 1, 24),
	Vector3.new(0, 1, 24),
	Vector3.new(0, 1, -24),
	Vector3.new(48, 1, -24),
	Vector3.new(48, 1, 40),
}
local SPEED, SWING, HIT, RANGE, SHOT, RELOAD, STUN = 6, 1, 10, 20, 5, 0.6, 0.3
local COUNT, STEPS, RUNS = 50000, 60, 7
local WALKING, HITTING, STUNNED = 1, 2, 3

local enemies = {}
local buildings = {}
local grid = {}
local base_health = 10

local function build(turret: boolean, at: vector)
	local x, z = math.floor(at.X / CELL + 0.5), math.floor(at.Z / CELL + 0.5)
	local key = x * 1000 + z
	local building = { turret = turret, key = key, center = Vector3.new(x * CELL, 0, z * CELL), health = 40, next_shot = 0 }
	table.insert(buildings, building)
	grid[key] = building
	return building
end

local function step(now: number, dt: number)
	local reach = SPEED * dt
	local last = #PATH
	local grid, PATH = grid, PATH
	for _, e in enemies do
		local goal = e.goal
		if goal == WALKING then
			local next = e.next
			if next > last then
				base_health -= 1
				e.health = 0
				continue
			end
			local position: vector = e.position
			local building = grid[math.floor(position.X / CELL + 0.5) * 1000 + math.floor(position.Z / CELL + 0.5)]
			if building ~= nil then
				e.goal, e.target, e.time = HITTING, building, now + SWING
				continue
			end
			local to: vector = PATH[next]
			local offset = to - position
			if vector.magnitude(offset) <= reach then
				e.position = to
				e.next = next + 1
			else
				e.position = position + vector.normalize(offset) * reach
			end
		elseif goal == HITTING then
			local building = e.target
			if building.health <= 0 then
				e.goal = WALKING
			elseif now >= e.time then
				building.health -= HIT
				e.time = now + SWING
			end
		elseif now >= e.time then
			e.goal = WALKING
		end
	end
end

local function fire(now: number)
	for _, turret in buildings do
		if not turret.turret or now < turret.next_shot then
			continue
		end
		local center: vector = turret.center
		for _, e in enemies do
			if e.health <= 0 or vector.magnitude(e.position - center) > RANGE then
				continue
			end
			turret.next_shot = now + RELOAD
			e.health -= SHOT
			e.goal, e.time = STUNNED, now + STUN
			break
		end
	end
end

local function world()
	for _, building in buildings do
		grid[building.key] = nil
	end
	table.clear(buildings)
	enemies = table.create(COUNT)
	base_health = 10
	for i = 1, 20 do
		local leg = 1 + i % 5
		local side = if i % 2 == 0 then Vector3.new(12, 0, 12) else Vector3.new(-12, 0, -12)
		build(true, (PATH[leg] + PATH[leg + 1]) / 2 + side)
	end
	local wall = build(false, PATH[2])
	for i = 1, 6 do
		wall = build(false, PATH[2] + vector.normalize(PATH[3] - PATH[2]) * (i * CELL))
		wall.health = 1000000000000
	end
	for i = 1, COUNT do
		local leg = 1 + i % 5
		local a, b = PATH[leg], PATH[leg + 1]
		local e = { goal = WALKING, position = a + (b - a) * ((i * 37 % 1000) / 1000), next = leg + 1, health = 20, target = false, time = 0 }
		local k = i % 8
		if k == 5 then
			e.goal, e.target, e.time = HITTING, wall, 0
		elseif k == 6 then
			e.goal, e.time = STUNNED, 1000000000
		elseif k == 7 then
			e.health = 0
		end
		enemies[i] = e
	end
end

local times = {}
for _ = 1, RUNS do
	world()
	local now = 0.0
	local started = os.clock()
	for _ = 1, STEPS do
		now += 1 / 60
		step(now, 1 / 60)
		fire(now)
	end
	table.insert(times, (os.clock() - started) / STEPS)
end
table.sort(times)

local health, walked = 0.0, 0.0
for _, e in enemies do
	health += e.health
	walked += e.next + e.position.X + e.position.Z
end
local shot = 0.0
for _, building in buildings do
	shot += building.next_shot
end
print(`{math.floor(times[(#times + 1) // 2] * 1000000 + 0.5) / 1000} ms a step, tables: health {health}, walked {walked}, shot {shot}, base {base_health}`)
return "finished"
