--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from enumerate.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function rivet_show_Fish(value: number)
	if value == 0 then
		return "Cod"
	elseif value == 1 then
		return "Eel"
	else
		return "Tuna"
	end
end

local function Fish_all()
	return {0, 1, 2}
end

local names: {any} = {"Ana", "Bo", "Cy"}

for i: number, name: string in names do
	print(`{i}. {name}`)
end

for i: number, fish: number in Fish_all() do
	print(`{rivet_show_Fish(fish)} costs {i * 10}`)
end

local scores: {any} = {{"Ana", 3}, {"Bo", 5}}

for place: number, who_points in scores do
	local who: string = who_points[1]
	local points: number = who_points[2]
	print(`{place}: {who} has {points}`)
end

local enemies = {health = {}, rank = {}}

for _, health: number in {30, 10, 20} do
	do
		local _1 = #enemies.health + 1
		enemies.health[_1] = health
		enemies.rank[_1] = 0
	end
end

do
	local enemies_health: {number}, enemies_rank: {number} = enemies.health, enemies.rank

	for enemy = 1, #enemies_health do
		local i: number = enemy
		enemies_rank[enemy] = i
		enemies_health[enemy] -= i
	end
end

do
	local enemies_health: {number}, enemies_rank: {number} = enemies.health, enemies.rank

	for enemy = 1, #enemies_health do
		print(`{enemies_rank[enemy]}: {enemies_health[enemy]}`)
	end
end

@native local function nearest(spots: {any}, at: number)
	local best: number = 0
	local away: number = math.huge

	for i: number, spot: number in spots do
		if math.abs(spot - at) < away then
			best = i
			away = math.abs(spot - at)
		end
	end

	return best
end

print(nearest({4, 9.5, 7}, 8))
local shares: number = 0

for i: number, n: number in {12, 30, 9} do
	shares += n // i
end

print(shares)
local grid: {any} = {{1, 2}, {3, 0}, {5, 6}}

for y: number, row: {any} in grid do
	local rows_done: boolean = false
	local rows_next: boolean = false

	for x: number, cell: number in row do
		if cell == 0 then
			print(`empty at {x}, {y}`)
			rows_done = true
			break
		end

		if cell > 4 then
			rows_next = true
			break
		end
	end

	if rows_done then
		break
	end

	if rows_next then
		continue
	end
end

local queue: {any} = {"a", "b"}

for i: number, item: string in queue do
	if item == "a" then
		table.insert(queue, "c")
	end

	print(`{i}{item}`)
end

local parts: {any} = {5, 6, 7}

for i = 1, #parts do
	print(parts[i])
end

for i = 1, #parts do
	print(parts[i] * i)
end

for _, part: number in parts do
	print(part)
end

for i: number, _ in parts do
	print(i)
end

for i = 1, #parts do
	if i < #parts then
		print(parts[i] + (parts[i + 1] or rivet_past_end(parts, i + 1)))
	end
end

for i = 1, #parts do
	local _2 = parts[i] * 2
	parts[i] = _2
end

local growing: {any} = {1, 2}

for i = 1, #growing do
	table.insert(growing, growing[i] or rivet_past_end(growing, i))
end

print(#growing)

for i = 1, #Fish_all() do
	local _3 = Fish_all()
	print(rivet_show_Fish(_3[i] or rivet_past_end(_3, i)))
end

return nil
