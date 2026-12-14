--!optimize 2
-- The bar: main.rivet's step and shots written by hand, as a careful writer would write them for speed,
-- with the same meaning and the same output. An enemy's fields are kept one list per field (enemy i is
-- G[i], its goal, with P[i] its position and so on), as carried/bench/wave-step found fastest; a goal is
-- a small int, and its data sits in two more lists. Every list stays a list: a field with no value is
-- `false`. `key_of` is written in place, and the path's length is read once.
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

local G, P, NX, H, TB, TT = {}, {}, {}, {}, {}, {}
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
	local G, P, NX, H, TB, TT, grid, PATH = G, P, NX, H, TB, TT, grid, PATH
	for i = 1, #G do
		local goal = G[i]
		if goal == WALKING then
			local next = NX[i]
			if next > last then
				base_health -= 1
				H[i] = 0
				continue
			end
			local position: vector = P[i]
			local building = grid[math.floor(position.X / CELL + 0.5) * 1000 + math.floor(position.Z / CELL + 0.5)]
			if building ~= nil then
				G[i], TB[i], TT[i] = HITTING, building, now + SWING
				continue
			end
			local to: vector = PATH[next]
			local offset = to - position
			if vector.magnitude(offset) <= reach then
				P[i] = to
				NX[i] = next + 1
			else
				P[i] = position + vector.normalize(offset) * reach
			end
		elseif goal == HITTING then
			local building = TB[i]
			if building.health <= 0 then
				G[i] = WALKING
			elseif now >= TT[i] then
				building.health -= HIT
				TT[i] = now + SWING
			end
		elseif now >= TT[i] then
			G[i] = WALKING
		end
	end
end

local function fire(now: number)
	local P, H, G, TT = P, H, G, TT
	local n = #G
	for _, turret in buildings do
		if not turret.turret or now < turret.next_shot then
			continue
		end
		local center: vector = turret.center
		for i = 1, n do
			if H[i] <= 0 or vector.magnitude(P[i] - center) > RANGE then
				continue
			end
			turret.next_shot = now + RELOAD
			H[i] -= SHOT
			G[i], TT[i] = STUNNED, now + STUN
			break
		end
	end
end

local function world()
	for _, building in buildings do
		grid[building.key] = nil
	end
	table.clear(buildings)
	G, P, NX, H, TB, TT = table.create(COUNT), table.create(COUNT), table.create(COUNT), table.create(COUNT), table.create(COUNT), table.create(COUNT)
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
		G[i], P[i], NX[i], H[i], TB[i], TT[i] = WALKING, a + (b - a) * ((i * 37 % 1000) / 1000), leg + 1, 20, false, false
		local k = i % 8
		if k == 5 then
			G[i], TB[i], TT[i] = HITTING, wall, 0
		elseif k == 6 then
			G[i], TT[i] = STUNNED, 1000000000
		elseif k == 7 then
			H[i] = 0
		end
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
for i = 1, #G do
	health += H[i]
	walked += NX[i] + P[i].X + P[i].Z
end
local shot = 0.0
for _, building in buildings do
	shot += building.next_shot
end
print(`{math.floor(times[(#times + 1) // 2] * 1000000 + 0.5) / 1000} ms a step, bar:   health {health}, walked {walked}, shot {shot}, base {base_health}`)
return "finished"
