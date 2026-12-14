local COUNT, TOWERS, RANGE, STEPS, RUNS, EDGE = 50000, 200, 30, 20, 5, 500
local RANGE2 = RANGE * RANGE

-- Mob k (1..COUNT) and tower t (1..TOWERS), as Rivet's version places them.
local position: { any } = table.create(COUNT)
local velocity: { any } = table.create(COUNT)
local towers: { any } = table.create(TOWERS)
for t = 1, TOWERS do
	towers[t] = Vector3.new(t * 53 % 1000 - 500, 0, t * 79 % 1000 - 500)
end
local function spawn_all()
	for k = 1, COUNT do
		position[k] = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500)
		velocity[k] = Vector3.new((k % 7 - 3) * 4, 0, (k % 5 - 2) * 4)
	end
end

-- Each mob moves, turning back past an edge, as Rivet's version moves them.
local function move(dt: number)
	for k = 1, COUNT do
		local v = velocity[k]
		local p = position[k] + v * dt
		position[k] = p
		if math.abs(p.X) > EDGE then
			v = Vector3.new(-v.X, 0, v.Z)
			velocity[k] = v
		end
		if math.abs(p.Z) > EDGE then
			velocity[k] = Vector3.new(v.X, 0, -v.Z)
		end
	end
end

-- The nearest of the mobs a library found, the lowest id among equals: what Rivet's version picks.
local function nearest_of(tower, ids: { number }): number
	local best, nearest = 0, RANGE2
	for _, k in ids do
		local p = position[k]
		local dx, dz = p.X - tower.X, p.Z - tower.Z
		local d = dx * dx + dz * dz
		if d < nearest or d == nearest and (best == 0 or k < best) then
			best, nearest = k, d
		end
	end
	return best
end

-- Times a form: `step(dt, best)` moves every mob and puts each tower's nearest mob in range in
-- best[t], or 0 when none is.
local function run(form: string, step: (number, { number }) -> ())
	local times = {}
	local best = table.create(TOWERS, 0)
	local hits, chosen = 0, 0
	for _ = 1, RUNS do
		spawn_all()
		hits, chosen = 0, 0
		local started = os.clock()
		for _ = 1, STEPS do
			step(1 / 60, best)
			for t = 1, TOWERS do
				local k = best[t]
				if k > 0 then
					hits += 1
					chosen += k
				end
			end
		end
		table.insert(times, (os.clock() - started) / STEPS)
	end
	local spot = 0
	for k = 1, COUNT do
		local p = position[k]
		spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
	end
	table.sort(times)
	local t = math.floor(times[(#times + 1) // 2] * 1000000 + 0.5) / 1000
	print(`{t} ms a step, {form}: hits {hits}, chosen {chosen}, spot {spot}`)
end
