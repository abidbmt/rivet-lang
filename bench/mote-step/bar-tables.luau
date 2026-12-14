--!optimize 2
-- The bar with one table per mote, in one list, a mote taken out by moving the last one into its
-- place: as a careful hand would write it without thinking of the collector.
local LOW, GRAVITY, LIFE, COUNT, STEPS, RUNS = 0.95, 70, 5, 50000, 300, 5

local motes = {}
local n, made, gone = 0, 0, 0

local function throw()
	made += 1
	local k = made
	n += 1
	motes[n] = {
		at = Vector3.new(k * 37 % 200 - 100, 20 + k * 13 % 40, k * 91 % 200 - 100),
		speed = Vector3.new(k * 7 % 11 - 5, k * 5 % 9, k * 3 % 11 - 5),
		age = k % 300 / 60,
		resting = false,
	}
end

local function drift(m, dt)
	if m.resting then
		return
	end
	local s = m.speed - Vector3.new(0, GRAVITY * dt, 0)
	local a = m.at + s * dt
	if a.Y <= LOW then
		a = Vector3.new(a.X, LOW, a.Z)
		s = Vector3.new(s.X * 0.6, -s.Y * 0.35, s.Z * 0.6)
		if vector.magnitude(s) < 2 then
			m.resting = true
			s = Vector3.new(0, 0, 0)
		end
	end
	m.at = a
	m.speed = s
end

local function step(dt)
	local out = 0
	local i = 1
	while i <= n do
		local m = motes[i]
		m.age += dt
		if m.age > LIFE then
			motes[i] = motes[n]
			motes[n] = nil
			n -= 1
			out += 1
		else
			drift(m, dt)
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
	table.clear(motes)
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
	local m = motes[i]
	ages += m.age
	heights += m.at.Y
	if m.resting then
		still += 1
	end
end
print(`{math.floor(middle(middles) * 1000000 + 0.5) / 1000} ms a step, worst {math.floor(worst * 1000000 + 0.5) / 1000}, tables: {n} motes, {gone} gone, {still} resting, ages {math.floor(ages + 0.5)}, heights {math.floor(heights + 0.5)}`)
