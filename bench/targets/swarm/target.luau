-- The target: main.rivet's swarm written by hand for speed, with the same output. Mobs are kept in
-- four groups by what they are (frozen or not, burning or not), one list per field in each, as
-- jecs keeps an archetype: moving walks only the groups that aren't frozen, burning only the groups
-- that burn, with no test per mob. A mob that stops burning moves to its group without the fire; one
-- that dies is swapped out. Walking a burning group from its end lets both happen in the walk.
type Group = { position: { vector }, velocity: { vector }, health: { number }, ends: { number }, n: number }
local function group(): Group
	return { position = table.create(COUNT), velocity = table.create(COUNT), health = table.create(COUNT), ends = table.create(COUNT), n = 0 }
end
local plain, burning, frozen, frozen_burning = group(), group(), group(), group()
local spawned = 0

local function spawn(now: number)
	spawned += 1
	local k = spawned
	local g = if k % 8 == 3 then (if k % 4 == 0 then frozen_burning else frozen) elseif k % 4 == 0 then burning else plain
	local n = g.n + 1
	g.n = n
	g.position[n] = Vector3.new(k * 37 % 1000 - 500, 0, k * 91 % 1000 - 500)
	g.velocity[n] = Vector3.new(k % 7 - 3, 0, k % 5 - 2)
	g.health[n] = 20 + k % 80
	if g == burning or g == frozen_burning then
		g.ends[n] = now + k % 10 / 10 + 0.5
	end
end

local function move(g: Group, dt: number)
	local position, velocity = g.position, g.velocity
	for i = 1, g.n do
		local p = position[i] + velocity[i] * dt
		position[i] = p
		if math.abs(p.X) > EDGE then
			local v = velocity[i]
			velocity[i] = Vector3.new(-v.X, 0, v.Z)
		end
	end
end

local function burn(g: Group, out: Group, now: number): number
	local position, velocity, health, ends = g.position, g.velocity, g.health, g.ends
	local n, dead = g.n, 0
	for i = n, 1, -1 do
		local h = health[i] - 1
		if h <= 0 or now >= ends[i] then
			if h > 0 then
				local m = out.n + 1
				out.n = m
				out.position[m], out.velocity[m], out.health[m] = position[i], velocity[i], h
			else
				dead += 1
			end
			position[i], velocity[i], health[i], ends[i] = position[n], velocity[n], health[n], ends[n]
			position[n], velocity[n], health[n], ends[n] = nil, nil, nil, nil
			n -= 1
		else
			health[i] = h
		end
	end
	g.n = n
	return dead
end

local function step(now: number, dt: number)
	move(plain, dt)
	move(burning, dt)
	local dead = burn(burning, plain, now) + burn(frozen_burning, frozen, now)
	for _ = 1, dead do
		spawn(now)
	end
end

local times = {}
for _ = 1, RUNS do
	for _, g in { plain, burning, frozen, frozen_burning } do
		table.clear(g.position)
		table.clear(g.velocity)
		table.clear(g.health)
		table.clear(g.ends)
		g.n = 0
	end
	spawned = 0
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

local count, total, spot = 0, 0, 0
for _, g in { plain, burning, frozen, frozen_burning } do
	for i = 1, g.n do
		local p = g.position[i]
		count += 1
		total += g.health[i]
		spot += math.floor(p.X * 16) + math.floor(p.Z * 16)
	end
end
report("target", times, count, spawned, total, burning.n + frozen_burning.n, spot)
