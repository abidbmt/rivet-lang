local FIRES, CHURNS, RUNS = 100000, 10000, 5

local function middle(times: { number }): number
	table.sort(times)
	return times[(#times + 1) // 2]
end

-- Times a form: `make()` gives an event, `on(event, f)` connects f and gives what `off` takes,
-- `fire(event, n)` calls every handler. Three handlers listen throughout; each churn connects a
-- fourth, fires once and disconnects it, as Anvil's version does.
local function run(form: string, make: () -> any, on: (any, (number) -> ()) -> any, off: (any, any) -> (), fire: (any, number) -> ())
	local a, b, count, heard = 0, 0, 0, 0
	local event = make()
	on(event, function(n)
		a += n
	end)
	on(event, function(n)
		b += n * 2
	end)
	on(event, function()
		count += 1
	end)
	local fires = {}
	for _ = 1, RUNS do
		a, b, count = 0, 0, 0
		local started = os.clock()
		for i = 1, FIRES do
			fire(event, i % 100)
		end
		table.insert(fires, (os.clock() - started) / FIRES)
	end
	print(`{math.floor(middle(fires) * 1e9 + 0.5) / 1000} µs a fire, {form}: a {a}, b {b}, count {count}`)
	local churns = {}
	local function listen(n)
		heard += n
	end
	for _ = 1, RUNS do
		heard = 0
		local started = os.clock()
		for i = 1, CHURNS do
			local c = on(event, listen)
			fire(event, i % 100)
			off(event, c)
		end
		table.insert(churns, (os.clock() - started) / CHURNS)
	end
	fire(event, 1)
	print(`{math.floor(middle(churns) * 1e9 + 0.5) / 1000} µs a churn, {form}: heard {heard}`)
end
