-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local Goal_Walking = table.freeze({"Walking"})
local Goal_Waiting = table.freeze({"Waiting"})

local function describe(goal: {any})
	local _1 = goal[1]

	if _1 == "Walking" then
		return "walking"
	elseif _1 == "Waiting" then
		return "waiting"
	elseif _1 == "Hitting" then
		local target, next_swing = goal[2], goal[3]
		return `hitting {target} at {next_swing}`
	else
		local ends = goal[2]
		return `stunned until {ends}`
	end
end

local function pick(n: number)
	return if n > 2 then {"Hitting", "the gate", n} else {"Stunned", n}
end

local grub: {any} = {"Grub", 20, "Walking", false, false}
local slug: {any} = {"Slug", 20, "Hitting", "the wall", 3}
grub[3], grub[4], grub[5] = slug[3], slug[4], slug[5]
print(describe(if grub[3] == "Walking" then Goal_Walking else if grub[3] == "Waiting" then Goal_Waiting else {grub[3], grub[4], grub[5]}))
local mite: {any} = {"Mite", 20, grub[3], grub[4], grub[5]}
slug[3], slug[4], slug[5] = "Waiting", false, false
print(describe(if mite[3] == "Walking" then Goal_Walking else if mite[3] == "Waiting" then Goal_Waiting else {mite[3], mite[4], mite[5]}) .. ", " .. describe(if slug[3] == "Walking" then Goal_Walking else if slug[3] == "Waiting" then Goal_Waiting else {slug[3], slug[4], slug[5]}))
local later: {any} = {"Stunned", 7}
mite[3], mite[4], mite[5] = later[1], later[2], later[3]
print(describe(if mite[3] == "Walking" then Goal_Walking else if mite[3] == "Waiting" then Goal_Waiting else {mite[3], mite[4], mite[5]}))
local _2 = pick(5)
mite[3], mite[4], mite[5] = _2[1], _2[2], _2[3]
print(describe(if mite[3] == "Walking" then Goal_Walking else if mite[3] == "Waiting" then Goal_Waiting else {mite[3], mite[4], mite[5]}))
slug[3], slug[4], slug[5] = "Stunned", 1, false
slug[3], slug[4], slug[5] = "Walking", false, false
print(slug[3] == "Walking")
print(slug[3] ~= "Waiting")
local goals: {any} = {if grub[3] == "Walking" then Goal_Walking else if grub[3] == "Waiting" then Goal_Waiting else {grub[3], grub[4], grub[5]}, if slug[3] == "Walking" then Goal_Walking else if slug[3] == "Waiting" then Goal_Waiting else {slug[3], slug[4], slug[5]}}
table.insert(goals, if mite[3] == "Walking" then Goal_Walking else if mite[3] == "Waiting" then Goal_Waiting else {mite[3], mite[4], mite[5]})
local named: {any} = {["slug"] = if slug[3] == "Walking" then Goal_Walking else if slug[3] == "Waiting" then Goal_Waiting else {slug[3], slug[4], slug[5]}}
mite[3], mite[4], mite[5] = "Waiting", false, false

for _, g: {any} in goals do
	print(describe(g))
end

print(describe(named["slug"] or Goal_Waiting))
print((goals[2] or rivet_past_end(goals, 2)) == Goal_Walking)

local function calm(e: {any})
	e[3], e[4], e[5] = "Waiting", false, false
	return false
end

grub[3], grub[4], grub[5] = "Hitting", "the moat", 2
local said: string
local _3 = if grub[3] == "Walking" then Goal_Walking else if grub[3] == "Waiting" then Goal_Waiting else {grub[3], grub[4], grub[5]}
local _4 = _3[1]

if _4 == "Hitting" and _3[3] > 5 then
	local target = _3[2]
	said = "late at " .. target
elseif _4 == "Hitting" and calm(grub) then
	said = "never"
elseif _4 == "Hitting" then
	local target = _3[2]
	said = "hitting " .. target .. ", now " .. describe(if grub[3] == "Walking" then Goal_Walking else if grub[3] == "Waiting" then Goal_Waiting else {grub[3], grub[4], grub[5]})
else
	said = "other"
end

print(said)
local enemies = {name = {}, health = {}, goal = {}, goal_1 = {}, goal_2 = {}}
local made: number = 0

local function next_name()
	made += 1
	print(`naming {made}`)
	return `e{made}`
end

for i = 1, 6 do
	do
		local _5 = next_name()
		local _6 = #enemies.name + i * 3
		local _7 = #enemies.name + 1
		enemies.name[_7] = _5
		enemies.health[_7] = _6
		enemies.goal[_7] = "Walking"
		enemies.goal_1[_7] = false
		enemies.goal_2[_7] = false
	end
end

local boss: {any} = {"Boss", 50, "Walking", false, false}
boss[3], boss[4], boss[5] = "Hitting", "the base", 0

do
	local _8 = #enemies.name + 1
	enemies.name[_8] = boss[1]
	enemies.health[_8] = boss[2]
	enemies.goal[_8] = boss[3]
	enemies.goal_1[_8] = boss[4]
	enemies.goal_2[_8] = boss[5]
end

print(#enemies.name)

do
	local enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2

	for e = 1, #enemies.name do
		local e_health: number = enemies_health[e]

		if e_health % 2 == 0 then
			continue
		end

		local e_health_: number = e_health + 1
		enemies_health[e] = e_health_
		local _9 = pick(e_health_ % 4)
		enemies_goal[e], enemies_goal_1[e], enemies_goal_2[e] = _9[1], _9[2], _9[3]
	end
end

local pairs: number = 0

do
	local enemies_health: {number} = enemies.health

	for a = 1, #enemies.name do
		local a_health: number = enemies_health[a]

		do
			local enemies_health: {number} = enemies.health

			for b = 1, #enemies.name do
				if enemies_health[b] > a_health then
					pairs += 1
				end

				if pairs > 12 then
					break
				end
			end
		end
	end
end

print(pairs)

do
	local enemies_name: {string}, enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.name, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2

	for e = 1, #enemies_name do
		local _10 = enemies_goal[e]

		if _10 == "Walking" then
			enemies_name[e] ..= "!"
		elseif _10 == "Waiting" then
		elseif _10 == "Hitting" and enemies_goal_2[e] < 1 then
			local target = enemies_goal_1[e]
			print(enemies_name[e] .. " hits " .. target .. " first")
		elseif _10 == "Hitting" then
			local target = enemies_goal_1[e]
			print(enemies_name[e] .. " hits " .. target)
		else
			local ends = enemies_goal_1[e]

			if ends > 1 then
				enemies_health[e] -= 2
			end
		end
	end
end

do
	local enemies_name: {string}, enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.name, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2
	local _11 = 0
	local _12 = #enemies_name

	for e = 1, _12 do
		if enemies_health[e] > 8 then
			_11 += 1

			if _11 ~= e then
				enemies_name[_11] = enemies_name[e]
				enemies_health[_11] = enemies_health[e]
				enemies_goal[_11] = enemies_goal[e]
				enemies_goal_1[_11] = enemies_goal_1[e]
				enemies_goal_2[_11] = enemies_goal_2[e]
			end
		end
	end

	for _13 = _12, _11 + 1, -1 do
		enemies_name[_13] = nil
		enemies_health[_13] = nil
		enemies_goal[_13] = nil
		enemies_goal_1[_13] = nil
		enemies_goal_2[_13] = nil
	end
end

local line: string = ""

do
	local enemies_name: {string}, enemies_health: {number}, enemies_goal: {any}, enemies_goal_1: {any}, enemies_goal_2: {any} = enemies.name, enemies.health, enemies.goal, enemies.goal_1, enemies.goal_2

	for e = 1, #enemies_name do
		line = line .. `{enemies_name[e]}:{enemies_health[e]}:{describe(if enemies_goal[e] == "Walking" then Goal_Walking else if enemies_goal[e] == "Waiting" then Goal_Waiting else {enemies_goal[e], enemies_goal_1[e], enemies_goal_2[e]})} `
	end
end

print(line)
table.clear(enemies.name)
table.clear(enemies.health)
table.clear(enemies.goal)
table.clear(enemies.goal_1)
table.clear(enemies.goal_2)
print(#enemies.name)
local crowd: {any} = {}
local kept: {any} = {}

local function add(e: {any})
	table.insert(crowd, e)
end

add({"Ant", 20, "Walking", false, false})
add({"Bee", 3, "Walking", false, false})

for _, e: {any} in crowd do
	if e[2] < 10 then
		table.insert(kept, e)
	end
end

for _, e: {any} in crowd do
	if e[2] > 10 then
		add({"Cub", 20, "Walking", false, false})
	end

	if #crowd > 4 then
		break
	end
end

;(kept[1] or rivet_past_end(kept, 1))[2] = 99
print(`{#crowd} {(crowd[2] or rivet_past_end(crowd, 2))[2]} {#kept}`)
local box: {any} = {2, 0}

@native local function grow(b: {any})
	b[1] *= 2
end

print(box[1] * box[1])
box[1] += 1
print(box[1] * box[1])
grow(box)
print(box[1] + box[1])
local sizes: {any} = {1, 2, 3}

@native local function total(b: {any})
	local t: number = 0
	local b_size: number = b[1]
	local sizes_len: number = #sizes

	for _, s: number in sizes do
		t += s * b_size + sizes_len
		b[2] += 1
	end

	return t
end

print(total(box))

@native local function shrink_all(b: {any})
	local t: number = 0

	for _, s: number in sizes do
		t = t + b[1]
		grow(b)
	end

	return t
end

print(shrink_all(box))
