--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from enums.rivet at -O1. Edit the Rivet file, not this one.
local Goal_Walking = table.freeze({"Walking"})

local function price(kind: string)
	if kind == "Turret" then
		return 20
	else
		return 5
	end
end

local function describe(goal: {any})
	local _1 = goal[1]

	if _1 == "Walking" then
		return "walking"
	elseif _1 == "Hitting" and goal[3] > 10 then
		local target = goal[2]
		return `waiting to hit {target}`
	elseif _1 == "Hitting" then
		local target = goal[2]
		return `hitting {target}`
	else
		local ends = goal[2]
		return `stunned until {ends}`
	end
end

print(price("Turret") + price("Wall"))
local kind: string = "Wall"
print(kind == "Wall")
print(kind ~= "Wall")
local enemy: {any} = {name = "Grub", health = 20, goal = "Walking", goal_1 = false, goal_2 = false}
print(describe(if enemy.goal == "Walking" then Goal_Walking else {enemy.goal, enemy.goal_1, enemy.goal_2}))
print(enemy.goal == "Walking")
enemy.goal, enemy.goal_1, enemy.goal_2 = "Hitting", "the wall", 3
print(describe(if enemy.goal == "Walking" then Goal_Walking else {enemy.goal, enemy.goal_1, enemy.goal_2}))
enemy.goal, enemy.goal_1, enemy.goal_2 = "Hitting", "the gate", 12
print(describe(if enemy.goal == "Walking" then Goal_Walking else {enemy.goal, enemy.goal_1, enemy.goal_2}))
enemy.goal, enemy.goal_1, enemy.goal_2 = "Stunned", 2.5, false
print(describe(if enemy.goal == "Walking" then Goal_Walking else {enemy.goal, enemy.goal_1, enemy.goal_2}))
print(enemy.goal == "Walking")
enemy.health -= 6
enemy.name = enemy.name .. " the Second"
print(`{enemy.name} has {enemy.health} health`)

local function size(score: number)
	if score == 0 then
		return "none"
	elseif score == 1 or score == 2 or score == 3 then
		return "few"
	else
		return "many"
	end
end

print(size(0) .. " " .. size(2) .. " " .. size(30))
local count: number = 0

for _, goal: {any} in {Goal_Walking, {"Stunned", 1}, Goal_Walking} do
	local _2 = goal[1]

	if _2 == "Walking" then
		count += 1
	else
	end
end

print(count)
return nil
