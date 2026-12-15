--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from aliases.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local scores: {any} = {}
scores[7] = 30
scores[9] = 12

@native local function best(scores: {any})
	local top: number, most: number = 0, 0

	for id: number, points: number in scores do
		if points > most then
			top = id
			most = points
		end
	end

	return top, most
end

local who: number, points: number = best(scores)
print(`{who}: {points}`)
local board: {any} = {{who = 7, points = 30}}
table.insert(board, {who = 9, points = 12})
print(#board)

local function even(n: number)
	return n % 2 == 0
end

print(even(4))
local at: {any} = {who = 3, points = 1}
print(at.points)
local plain: {any} = {scores[7] or 0}
local same: {any} = plain
print(same[1] or rivet_past_end(same, 1))
return nil
