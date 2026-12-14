--!optimize 2
-- Written by Rivet from enums.rivet at -O1. Edit the Rivet file, not this one.
local Goal_Walking = table.freeze({"Walking"})
local function price(kind)
	if kind == "Turret" then
		return 20
	else
		return 5
	end
end
local function describe(goal)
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
		local until_ = goal[2]
		return `stunned until {until_}`
	end
end
print(price("Turret") + price("Wall"))
local kind = "Wall"
print(kind == "Wall")
print(kind ~= "Wall")
local enemy = {name = "Grub", health = 20, goal = Goal_Walking}
print(describe(enemy.goal))
print(enemy.goal == Goal_Walking)
enemy.goal = {"Hitting", "the wall", 3}
print(describe(enemy.goal))
enemy.goal = {"Hitting", "the gate", 12}
print(describe(enemy.goal))
enemy.goal = {"Stunned", 2.5}
print(describe(enemy.goal))
print(enemy.goal == Goal_Walking)
enemy.health -= 6
enemy.name = enemy.name .. " the Second"
print(`{enemy.name} has {enemy.health} health`)
local function size(score)
	if score == 0 then
		return "none"
	elseif score == 1 or score == 2 or score == 3 then
		return "few"
	else
		return "many"
	end
end
print(size(0) .. " " .. size(2) .. " " .. size(30))
local count = 0
for _, goal in {Goal_Walking, {"Stunned", 1}, Goal_Walking} do
	local _2 = goal[1]
	if _2 == "Walking" then
		count += 1
	else
	end
end
print(count)
return nil
