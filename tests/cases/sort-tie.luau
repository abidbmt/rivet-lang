--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from sort-tie.rivet at -O1. Edit the Rivet file, not this one.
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

local function names(board: {any})
	local _1 = table.create(#board)

	for _2, player: {any} in board do
		_1[_2] = player.name
	end

	return table.concat(_1, " ")
end

local function lowest_first(a: {any}, b: {any})
	return a.score <= b.score
end

local board: {any} = {{name = "Ana", score = 3}, {name = "Di", score = 5}, {name = "Cy", score = 3}, {name = "Bo", score = 5}, {name = "Ed", score = 5}}
local kept: {any} = table.clone(board)

local function _3(a: {any}, b: {any})
	return a.score > b.score
end

rivet_sort(kept, _3)
print(names(kept))
local turned: {any} = table.clone(board)

local function _4(a: {any}, b: {any})
	return a.score >= b.score
end

rivet_sort(turned, _4)
print(names(turned))
local low: {any} = table.clone(board)
rivet_sort(low, lowest_first)
print(names(low))
local low_kept: {any} = table.clone(board)

local function _5(a: {any}, b: {any})
	return a.score < b.score
end

rivet_sort(low_kept, _5)
print(names(low_kept))
local by_name: {any} = table.clone(board)

local function _6(a: {any}, b: {any})
	local a_score: number = a.score
	local b_score: number = b.score
	return a_score > b_score or a_score == b_score and a.name < b.name
end

rivet_sort(by_name, _6)
print(names(by_name))
return nil
