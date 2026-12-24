--!optimize 2
-- A list made afresh each step, three ways: a new table each time (`made`), one table kept and
-- cleared (`kept`), and one kept and cleared unless the step before left more than 256 items in it,
-- when a new one takes its place (`capped`). Each step puts n of the world's things in the list,
-- then reads them all, as `let hits = []`, a `push` in a loop and a `for` over it do.
--
-- Off Roblox, one way and one case a run:  luau -O2 lists.luau -a kept 100
-- On Roblox, a task runs every way and case seven times, in turns, and prints each one's middle.
local args = { ... }

-- 50,000 things alive, as a game's step has, so the collector's work is a real game's.
local world = table.create(50000)
for i = 1, 50000 do
	world[i] = { health = i, at = vector.create(i, 0, 0) }
end

local sink = 0
local scratch: { { any } } = { {} }

@native local function made(n: number)
	local hits: { any } = {}
	for i = 1, n do
		table.insert(hits, world[i])
	end
	local s = 0
	for _, it: { any } in hits do
		s += it.health
	end
	sink += s
end

@native local function kept(n: number)
	local hits: { any } = scratch[1]
	table.clear(hits)
	for i = 1, n do
		table.insert(hits, world[i])
	end
	local s = 0
	for _, it: { any } in hits do
		s += it.health
	end
	sink += s
end

@native local function capped(n: number)
	local hits: { any } = scratch[1]
	if #hits > 256 then
		hits = {}
		scratch[1] = hits
	else
		table.clear(hits)
	end
	for i = 1, n do
		table.insert(hits, world[i])
	end
	local s = 0
	for _, it: { any } in hits do
		s += it.health
	end
	sink += s
end

local ways = { made = made, kept = kept, capped = capped }
local cases = { "10", "100", "1000", "10 after 1000" }

-- One step's time, in µs: batches doubled until the clock can time one (2 ms), then timed until a
-- quarter second is spent and five are done, the middle of them.
local function time(way: string, case: string): number
	local f = ways[way]
	local n = tonumber(string.match(case, "^%d+")) :: number
	-- A step that once held 1,000 things leaves the kept list that long.
	scratch[1] = {}
	if string.find(case, "after") then
		f(1000)
	end
	local batch = 1
	while true do
		local t = os.clock()
		for _ = 1, batch do
			f(n)
		end
		if os.clock() - t >= 0.002 then
			break
		end
		batch *= 2
	end
	local times = {}
	local spent = 0
	while spent < 0.25 or #times < 5 do
		local t = os.clock()
		for _ = 1, batch do
			f(n)
		end
		local took = os.clock() - t
		spent += took
		table.insert(times, took / batch)
	end
	table.sort(times)
	return times[(#times + 1) // 2] * 1e6
end

if args[1] then
	print(string.format("%.4f us a step, %s %s", time(args[1], args[2]), args[1], args[2]))
else
	local runs = {}
	for _ = 1, 7 do
		for _, case in cases do
			for _, way in { "made", "kept", "capped" } do
				local key = way .. " " .. case
				runs[key] = runs[key] or {}
				table.insert(runs[key], time(way, case))
				-- A task that runs ten seconds without a wait is stopped.
				task.wait()
			end
		end
	end
	for _, case in cases do
		for _, way in { "made", "kept", "capped" } do
			local t = runs[way .. " " .. case]
			table.sort(t)
			print(string.format("%.4f us a step, %s %s", t[4], way, case))
		end
	end
end
