local COUNT, STEPS, RUNS, EDGE = 50000, 60, 7, 500
local function report(form: string, times: { number }, count: number, spawned: number, health: number, burning: number, spot: number)
	table.sort(times)
	local t = math.floor(times[(#times + 1) // 2] * 1000000 + 0.5) / 1000
	print(`{t} ms a step, {form}: {count} mobs, spawned {spawned}, health {health}, burning {burning}, spot {spot}`)
end
