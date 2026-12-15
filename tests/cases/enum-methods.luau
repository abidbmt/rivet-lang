--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from enum-methods.rivet at -O1. Edit the Rivet file, not this one.
local Goal_Idle = table.freeze({"Idle"})

@native local function rivet_show_list_int(value: {any})
	local parts: {any} = {}

	for _, item: number in value do
		table.insert(parts, `{item}`)
	end

	return "[" .. table.concat(parts, ", ") .. "]"
end

local function Priced_label(self, Self_price, Self_label)
	return `{Self_price(self)} coins`
end

local function Ore_price(self: number)
	if self == 0 then
		return 1
	elseif self == 1 then
		return 10
	else
		return 25
	end
end

local function Ore_rarer(self: number)
	if self == 0 then
		return 1
	else
		return 2
	end
end

local function Ore_all()
	return {0, 1, 2}
end

local function Ore_label(self: number)
	return Priced_label(self, Ore_price, Ore_label)
end

local function Goal_says(self: {any})
	local _1 = self[1]

	if _1 == "Idle" then
		return "waiting"
	elseif _1 == "Walk" then
		local to, speed = self[2], self[3]
		return `walking to {to} at {speed}`
	else
		local target = self[2]
		return "hitting " .. target
	end
end

local function Goal_busy(self: {any})
	local _2 = self[1]

	if _2 == "Idle" then
		return false
	else
		return true
	end
end

@native local function total(items: {any}, T_price, T_label)
	local sum: number = 0

	for _, item in items do
		sum = sum + T_price(item)
	end

	return sum
end

local ore: number = 1
print(Ore_price(ore))
print(Ore_label(Ore_rarer(ore)))
local _3 = Ore_all()
local _4 = table.create(#_3)

for _5, o: number in _3 do
	_4[_5] = Ore_price(o)
end

print(rivet_show_list_int(_4))
print(total(Ore_all(), Ore_price, Ore_label))
local miner: {any} = {goal = "Walk", goal_1 = 3, goal_2 = 2, ore = 0}
print(Goal_says(if miner.goal == "Idle" then Goal_Idle else {miner.goal, miner.goal_1, miner.goal_2}))
print(Goal_busy(if miner.goal == "Idle" then Goal_Idle else {miner.goal, miner.goal_1, miner.goal_2}))
miner.goal, miner.goal_1, miner.goal_2 = "Hit", "rock", false
print(Goal_says(if miner.goal == "Idle" then Goal_Idle else {miner.goal, miner.goal_1, miner.goal_2}))
miner.goal, miner.goal_1, miner.goal_2 = "Idle", false, false
print(Goal_says(if miner.goal == "Idle" then Goal_Idle else {miner.goal, miner.goal_1, miner.goal_2}))
print(Ore_label(miner.ore))
return nil
