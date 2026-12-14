-- By hand, kept in order: main.rivet's swarm written for speed the plain way, with the same output.
-- One list per field, kept in order as `retain` keeps it; `burning` is false, not nil, so no list
-- has holes. Health falls only where a mob burns, so the list is compacted only after a step
-- where one died, from the first that did.
local position, velocity, health, burning, frozen = table.create(COUNT), table.create(COUNT), table.create(COUNT), table.create(COUNT), table.create(COUNT)
local n, spawned = 0, 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	n += 1
	position[n] = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500)
	velocity[n] = Vector3.new(k % 7 - 3, 0, k % 5 - 2)
	health[n] = 20 + k % 80
	burning[n] = if k % 4 == 0 then now + k % 10 / 10 + 0.5 else false
	frozen[n] = k % 8 == 3
end

local function step(now: number, dt: number)
	local first = 0
	for i = 1, n do
		if not frozen[i] then
			local p = position[i] + velocity[i] * dt
			position[i] = p
			if math.abs(p.X) > EDGE then
				local v = velocity[i]
				velocity[i] = Vector3.new(-v.X, 0, v.Z)
			end
		end
		local ends = burning[i]
		if ends then
			local h = health[i] - 1
			health[i] = h
			if h <= 0 and first == 0 then
				first = i
			end
			if now >= ends then
				burning[i] = false
			end
		end
	end
	if first > 0 then
		local kept = first - 1
		for i = first, n do
			if health[i] > 0 then
				kept += 1
				position[kept], velocity[kept], health[kept], burning[kept], frozen[kept] = position[i], velocity[i], health[i], burning[i], frozen[i]
			end
		end
		for i = n, kept + 1, -1 do
			position[i], velocity[i], health[i], burning[i], frozen[i] = nil, nil, nil, nil, nil
		end
		local dead = n - kept
		n = kept
		for _ = 1, dead do
			spawn(now)
		end
	end
end

local times = {}
for _ = 1, RUNS do
	table.clear(position)
	table.clear(velocity)
	table.clear(health)
	table.clear(burning)
	table.clear(frozen)
	n, spawned = 0, 0
	for _ = 1, COUNT do
		spawn(0)
	end
	local now = 0
	local started = os.clock()
	for _ = 1, STEPS do
		now += 1 / 60
		step(now, 1 / 60)
	end
	table.insert(times, (os.clock() - started) / STEPS)
end

local total, burnt, spot = 0, 0, 0
for i = 1, n do
	total += health[i]
	if burning[i] then
		burnt += 1
	end
	local p = position[i]
	spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
end
report("by-hand-in-order", times, n, spawned, total, burnt, spot)
