--!optimize 2
-- The bar: main.rivet's step written by hand for speed, one list per field, a mote taken out by
-- moving the last one into its place.
local LOW, GRAVITY, LIFE, COUNT, STEPS, RUNS = 0.95, 70, 5, 50000, 300, 5

local at, speed, age, resting = {}, {}, {}, {}
local n, made, gone = 0, 0, 0

local function throw()
	made += 1
	local k = made
	n += 1
	at[n] = Vector3.new(k * 37 % 200 - 100, 20 + k * 13 % 40, k * 91 % 200 - 100)
	speed[n] = Vector3.new(k * 7 % 11 - 5, k * 5 % 9, k * 3 % 11 - 5)
	age[n] = k % 300 / 60
	resting[n] = false
end

local function drift(i, dt)
	if resting[i] then
		return
	end
	local s = speed[i] - Vector3.new(0, GRAVITY * dt, 0)
	local a = at[i] + s * dt
	if a.Y <= LOW then
		a = Vector3.new(a.X, LOW, a.Z)
		s = Vector3.new(s.X * 0.6, -s.Y * 0.35, s.Z * 0.6)
		if vector.magnitude(s) < 2 then
			resting[i] = true
			s = Vector3.new(0, 0, 0)
		end
	end
	at[i] = a
	speed[i] = s
end

local function step(dt)
	local out = 0
	local i = 1
	while i <= n do
		local a = age[i] + dt
		if a > LIFE then
			at[i], speed[i], age[i], resting[i] = at[n], speed[n], age[n], resting[n]
			at[n], speed[n], age[n], resting[n] = nil, nil, nil, nil
			n -= 1
			out += 1
		else
			age[i] = a
			drift(i, dt)
			i += 1
		end
	end
	gone += out
	for _ = 1, out do
		throw()
	end
end

local function middle(times)
	table.sort(times)
	return times[(#times + 1) // 2]
end

local middles, worst = {}, 0
for _ = 1, RUNS do
	table.clear(at)
	table.clear(speed)
	table.clear(age)
	table.clear(resting)
	n, made, gone = 0, 0, 0
	task.wait()
	for _ = 1, COUNT do
		throw()
	end
	task.wait()
	local times = {}
	for _ = 1, STEPS do
		local started = os.clock()
		step(1 / 60)
		table.insert(times, os.clock() - started)
		task.wait()
	end
	table.insert(middles, middle(times))
	worst = math.max(worst, times[#times])
end

local ages, heights, still = 0, 0, 0
for i = 1, n do
	ages += age[i]
	heights += at[i].Y
	if resting[i] then
		still += 1
	end
end
print(`{math.floor(middle(middles) * 1000000 + 0.5) / 1000} ms a step, worst {math.floor(worst * 1000000 + 0.5) / 1000}, bar: {n} motes, {gone} gone, {still} resting, ages {math.floor(ages + 0.5)}, heights {math.floor(heights + 0.5)}`)
