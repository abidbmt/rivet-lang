--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sort.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function rivet_sort(list: { any }, before: (any, any) -> boolean)
	local n = #list

	for lo = 1, n, 16 do
		local hi = math.min(lo + 15, n)

		for i = lo + 1, hi do
			local x = list[i]
			local j = i - 1

			while j >= lo and before(x, list[j]) do
				list[j + 1] = list[j]
				j -= 1
			end

			list[j + 1] = x
		end
	end

	if n <= 16 then
		return
	end

	local from, to = list, table.create(n)
	local width = 16

	while width < n do
		for lo = 1, n, 2 * width do
			local mid = math.min(lo + width, n + 1)
			local hi = math.min(lo + 2 * width, n + 1)
			local i, j = lo, mid

			for k = lo, hi - 1 do
				if j < hi and (i >= mid or before(from[j], from[i])) then
					to[k] = from[j]
					j += 1
				else
					to[k] = from[i]
					i += 1
				end
			end
		end

		from, to = to, from
		width *= 2
	end

	if from ~= list then
		table.move(from, 1, n, 1, list)
	end
end

local rows: {any} = {{name = "Ana", kills = 3}, {name = "Bo", kills = 5}, {name = "Cy", kills = 3}, {name = "Di", kills = 9}, {name = "Ed", kills = 5}}

local function _1(a: {any}, b: {any})
	return a.kills > b.kills
end

rivet_sort(rows, _1)

for _, row: {any} in rows do
	print(`{row.name} {row.kills}`)
end

local many: {any} = {}

for i = 1, 100 do
	table.insert(many, i * 37 % 101)
end

local function _2(a: number, b: number)
	return a % 10 < b % 10
end

rivet_sort(many, _2)
local steady: boolean = true

for i = 2, #many do
	local a: number = many[i - 1]
	local b: number = many[i]

	if a % 10 > b % 10 then
		steady = false
	end
end

print(`by last digit: {steady}, last {many[100] or rivet_past_end(many, 100)}`)
local first: {any} = {}

for i = 1, 12 do
	table.insert(first, `{many[i] or rivet_past_end(many, i)}`)
end

print(table.concat(first, " "))

local function by_name(a: {any}, b: {any})
	return a.name < b.name
end

rivet_sort(rows, by_name)
local names: {any} = {}

for _, row: {any} in rows do
	table.insert(names, row.name)
end

print(table.concat(names, " "))
local none: {any} = {}

local function _3(a: number, b: number)
	return a < b
end

rivet_sort(none, _3)
print(`{#none}`)
return nil
