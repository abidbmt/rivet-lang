--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from if-let-tuples.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_tuple(n: number, ...): { any }?
	if select("#", ...) < n then
		return nil
	end

	return { ... }
end

local turn: number = 0

local function next_score()
	turn += 1

	if turn > 2 then
		return nil
	end

	return "Ana", turn
end

while true do
	local who: string?, points: number? = next_score()

	if who ~= nil then
		print(`{who}: {points}`)
	else
		break
	end
end

local m: {any} = {}
m["a"] = {1, 2}
local x_y = m["a"]

if x_y ~= nil then
	local x: number = x_y[1]
	local y: number = x_y[2]
	print(`{x} {y}`)
end

local x_x = m["b"]

if x_x ~= nil then
	local x: number = x_x[1]
	print(`{x}`)
else
	print("no b")
end

return nil
