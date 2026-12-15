--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from match-within.rivet at -O1. Edit the Rivet file, not this one.
local rivet_err = table.freeze({})

local function rivet_result_eq(a: any, b: any): boolean
	local err = type(a) == "table" and a[1] == rivet_err

	if err ~= (type(b) == "table" and b[1] == rivet_err) then
		return false
	end

	if err then
		return a[2] == b[2]
	end

	return a == b
end

local Goal_Walking = table.freeze({"Walking"})
local StoreError_Busy = table.freeze({"Busy"})

local function buy(coins: number)
	if coins > 20 then
		return {rivet_err, 2}
	end

	if coins < 5 then
		return {rivet_err, 1}
	end

	if coins == 7 then
		return {rivet_err, 0}
	end

	return coins
end

local function said(coins: number)
	local _1 = buy(coins)

	if type(_1) ~= "table" then
		local left = _1
		return `left {left}`
	elseif type(_1) == "table" and _1[2] == 1 then
		return "too poor"
	elseif type(_1) == "table" and _1[2] == 2 then
		return "sold out"
	else
		return "locked"
	end
end

local function short(coins: number)
	local _2 = buy(coins)

	if type(_2) ~= "table" then
		return "bought"
	elseif type(_2) == "table" and (_2[2] == 1 or _2[2] == 0) then
		return "can't"
	else
		return "gone"
	end
end

local function guarded(coins: number)
	local _3 = buy(coins)

	if type(_3) == "table" and (_3[2] == 1 and coins < 4) then
		return "very poor"
	elseif type(_3) == "table" and _3[2] == 1 then
		return "poor"
	elseif type(_3) == "table" then
		local e = _3[2]
		return `other {e == 0}`
	else
		return "ok"
	end
end

local function store(n: number)
	if n == 0 then
		return {rivet_err, StoreError_Busy}
	end

	if n == 1 then
		return {rivet_err, {"Roblox", "no key"}}
	end

	return n
end

local function stored(n: number)
	local _4 = store(n)
	local _5 = false

	if type(_4) == "table" then
		local value_______ = _4[2]
		local _6
		local _7 = value_______[1]

		if _7 == "Roblox" then
			_6 = true
		else
			_6 = false
		end

		_5 = _6
	end

	if _5 then
		return "roblox"
	elseif type(_4) ~= "table" then
		local v = _4
		return `ok {v}`
	else
		return "busy"
	end
end

local function goal_text(goal: {any})
	local _8 = goal[1]

	if _8 == "Walking" then
		return "walking"
	elseif _8 == "Hitting" and goal[2] == 0 then
		local swing = goal[3]
		return `sword {swing}`
	elseif _8 == "Hitting" and goal[2] == 1 then
		return "bow"
	elseif _8 == "Aiming" and goal[2] == 1 then
		return "aiming a bow"
	else
		return "aiming"
	end
end

for _, coins: number in {3, 4, 7, 10, 25} do
	print(said(coins) .. ", " .. short(coins) .. ", " .. guarded(coins))
end

for _, n: number in {0, 1, 2} do
	print(stored(n))
end

print(goal_text(Goal_Walking))
print(goal_text({"Hitting", 0, 1}))
print(goal_text({"Hitting", 1, 1}))
print(goal_text({"Aiming", 1}))
print(goal_text({"Aiming", nil}))
local enemies = {goal = {}, goal_1 = {}, goal_2 = {}}

do
	local _9 = #enemies.goal + 1
	enemies.goal[_9] = "Walking"
	enemies.goal_1[_9] = false
	enemies.goal_2[_9] = false
end

do
	local _10 = #enemies.goal + 1
	enemies.goal[_10] = "Hitting"
	enemies.goal_1[_10] = 1
	enemies.goal_2[_10] = 2
end

do
	local _11 = #enemies.goal + 1
	enemies.goal[_11] = "Hitting"
	enemies.goal_1[_11] = 0
	enemies.goal_2[_11] = 3
end

do
	local _12 = #enemies.goal + 1
	enemies.goal[_12] = "Aiming"
	enemies.goal_1[_12] = 0
	enemies.goal_2[_12] = false
end

do
	local enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.goal, enemies.goal_1, enemies.goal_2

	for enemy = 1, #enemies_goal do
		local text: string
		local _13 = enemies_goal[enemy]

		if _13 == "Hitting" and enemies_goal_1[enemy] == 0 then
			local s = enemies_goal_2[enemy]
			text = `field: sword {s}`
		elseif _13 == "Hitting" and enemies_goal_1[enemy] == 1 then
			local s = enemies_goal_2[enemy]
			text = `field: bow {s}`
		elseif _13 == "Aiming" and enemies_goal_1[enemy] == 0 then
			text = "field: aiming a sword"
		else
			text = "field: other"
		end

		print(text)
	end
end

return nil
