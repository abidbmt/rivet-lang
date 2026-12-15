-- Pain 66: every library in the collection that keeps a duration, a length, an angle or an id
-- apart from a bare number, beside the same by hand and in Rivet. Each version is a file in ids/
-- (ids/ts/src/ for the roblox-ts ones), written as its README or docs write it, and hands this
-- file whichever of these it has:
--   time     make(seconds), add(a, b), less(a, b), ms(d), seconds(d): a round's clock
--   length   studs(n), metres(d), mph(studsPerSecond), add(a, b)
--   angle    radians(degrees)
--   id       user(n), same(a, b): a user id
--   extra    { { what, f } }: a call of its own the version names
-- The checks: what each gives for the same values, and what it does with the slips a checker
-- would stop, made here as they run: a bare number of milliseconds added to a duration, a
-- duration added to a length, a place id made a user id. The costs: one call of each, 10,000 at
-- a time, the middle of 5 rounds. Built and run by research/bench/ids.sh.
local ONLY = __only
local clock = os.clock
local CALLS, ROUNDS = 10000, 5
local PLACE_ID = 1818 -- a place id, where a user id goes

local names = {
	"by hand",
	"Rivet",
	"timespan",
	"Lute's Duration, rodeo",
	"Lute's Duration, Phoenix",
	"cldr's TimeSpan",
	"Nevermore's time",
	"MetricUnit",
	"atlas",
	"mathcat",
	"brand",
	"valibot",
	"rotype",
	"Roblox's User",
}
local files = {
	["by hand"] = "by-hand",
	["Rivet"] = "rivet",
	["timespan"] = "timespan",
	["Lute's Duration, rodeo"] = "rodeo",
	["Lute's Duration, Phoenix"] = "phoenix",
	["cldr's TimeSpan"] = "cldr",
	["Nevermore's time"] = "nevermore-time",
	["MetricUnit"] = "metricunit",
	["atlas"] = "atlas",
	["mathcat"] = "mathcat",
	["brand"] = "brand",
	["valibot"] = "valibot",
	["rotype"] = "rotype",
	["Roblox's User"] = "roblox-user",
}

-- Compiled roblox-ts asks ReplicatedStorage for rbxts_include, where roblox-ts puts it; the
-- versions' asks go to Packages, where it is (ids.sh builds with --game=Game), and every other
-- service is Roblox's own.
__bench_game = {
	GetService = function(_, name)
		return if name == "ReplicatedStorage" then Packages else game:GetService(name)
	end,
}

local function cut(text: string, n: number)
	text = string.gsub(text, "\n", " / ")
	text = string.gsub(text, "^[%w%._%-%[%]\"@/ ]+:%d+: ", "")
	text = string.gsub(text, "table: 0x%x+", "table: 0x...")
	return if #text > n then string.sub(text, 1, n) .. "..." else text
end
local function probe(name: string, what: string, answer: any)
	print(`probe | {name} | {what} | {answer}`)
end
local function timed(name: string, what: string, us: number)
	print(string.format("time | %s | %s | %.3f us", name, what, us))
end
local function middle(list)
	table.sort(list)
	return list[(#list + 1) // 2]
end

local function show(value: any): string
	if type(value) == "number" then
		return string.format("%.10g", value)
	elseif type(value) == "string" then
		return `"{value}"`
	end
	return `({typeof(value)}) {cut(tostring(value), 80)}`
end

-- One call, asked: what it gave, or how it stopped.
local function ask(f: () -> any): string
	local ok, got = pcall(f)
	if not ok then
		return `stops: {cut(tostring(got), 200)}`
	end
	return show(got)
end

local function cost(f: (number) -> any): number
	local samples = {}
	for round = 1, ROUNDS do
		local t0 = clock()
		for i = 1, CALLS do
			f(i)
		end
		samples[round] = (clock() - t0) / CALLS * 1e6
	end
	return middle(samples)
end

local function measure(name: string, what: string, f: (number) -> any)
	if pcall(f, 1) then
		timed(name, what, cost(f))
	else
		print(`time | {name} | {what} | stops`)
	end
end

local function run(name: string)
	local v = require(Packages.Game[files[name]])(Packages)
	if v == nil then
		print(`ids | {name} | runs on Roblox only`)
		return
	end

	local t = v.time
	if t then
		probe(name, "a minute and a half, in ms", ask(function()
			return t.ms(t.add(t.make(60), t.make(30)))
		end))
		probe(name, "a quarter second, in ms", ask(function()
			return t.ms(t.make(0.25))
		end))
		probe(name, "sixty frames of 1/60 s, in seconds", ask(function()
			local total = t.make(0)
			for _ = 1, 60 do
				total = t.add(total, t.make(1 / 60))
			end
			return t.seconds(total)
		end))
		probe(name, "a second is less than two", ask(function()
			return t.less(t.make(1), t.make(2))
		end))
		probe(name, "a slip: a second plus a bare 250, meant as ms", ask(function()
			return t.seconds(t.add(t.make(1), 250 :: any))
		end))
		if not __standin then
			probe(name, "a slip: the duration itself handed to task.delay", ask(function()
				local thread = task.delay(t.make(30) :: any, function() end)
				task.cancel(thread)
				return "waits"
			end))
		end
	end
	local l = v.length
	if l then
		probe(name, "100 studs, in metres", ask(function()
			return l.metres(l.studs(100))
		end))
		probe(name, "10 studs a second, in miles an hour", ask(function()
			return l.mph(10)
		end))
		if t then
			probe(name, "a slip: 10 studs plus 5 seconds", ask(function()
				local sum = l.add(l.studs(10), t.make(5) :: any)
				return if type(sum) == "number" then sum else tostring(sum)
			end))
		end
	end
	local a = v.angle
	if a then
		probe(name, "90 degrees, in radians", ask(function()
			return a.radians(90)
		end))
	end
	local id = v.id
	if id then
		probe(name, "user 1 is user 1", ask(function()
			return id.same(id.user(1), id.user(1))
		end))
		probe(name, "a map keyed by user 1, read with user 1 made again", ask(function()
			local seen = {}
			seen[id.user(1)] = true
			return seen[id.user(1)] == true
		end))
		probe(name, "a slip: a place id made a user id", ask(function()
			return typeof(id.user(PLACE_ID))
		end))
	end
	for _, extra in v.extra or {} do
		probe(name, extra[1], ask(extra[2]))
	end

	-- The costs.
	if t then
		local a1, b1 = t.make(1.5), t.make(0.25)
		measure(name, "time, make", function(i)
			return t.make(i)
		end)
		measure(name, "time, add", function()
			return t.add(a1, b1)
		end)
		measure(name, "time, less", function()
			return t.less(a1, b1)
		end)
		measure(name, "time, in ms", function()
			return t.ms(a1)
		end)
	end
	if l then
		measure(name, "length, studs in metres", function(i)
			return l.metres(l.studs(i))
		end)
		local a1, b1 = l.studs(10), l.studs(4)
		measure(name, "length, add", function()
			return l.add(a1, b1)
		end)
	end
	if a then
		measure(name, "angle, degrees in radians", function(i)
			return a.radians(i)
		end)
	end
	if id then
		local a1, b1 = id.user(1), id.user(2)
		measure(name, "id, make", function(i)
			return id.user(i)
		end)
		measure(name, "id, same", function()
			return id.same(a1, b1)
		end)
	end
end

local finished = false
task.spawn(function()
	for _, name in names do
		if ONLY == nil or table.find(string.split(ONLY, ","), name) then
			local ok, err = xpcall(run, debug.traceback, name)
			if not ok then
				print(`ids | {name} | failed: {cut(tostring(err), 400)}`)
			end
		end
	end
	finished = true
end)
local waited = 0
while not finished and waited < 100 do
	if __standin then
		__frame()
		waited += 1 / 60
	else
		waited += task.wait(1)
	end
end
if not finished then
	print("ids | all | stopped at 100 s")
end
