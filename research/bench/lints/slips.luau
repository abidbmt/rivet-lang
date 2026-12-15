-- The slips of tests/cases/lints and lints-roblox.rivet, as Luau: one function each, named for
-- Rivet's lint. A linter catches a slip when it says something on that function's lines.
local Players = game:GetService("Players")
local rules = require("./rules")
local look = require("./rules") -- unused_use: brought in, never used

local function unused(level: number)
	local spare = level * 2
	return level
end

local function unused_param(level: number, bonus: number)
	return level + 1
end

local function unused_set(level: number)
	local steps = 0
	steps = 4
	return level
end

local function unused_handler()
	Players.PlayerAdded:Connect(function(player)
		print("joined")
	end)
end

local function uncalled()
	print("nobody calls this")
end

local function unused_use()
	return rules.double(2)
end

local function unreachable(n: number)
	if n < 0 then
		error("below zero")
		return 0
	end
	return n
end

local function same_test(n: number)
	if n > 3 then
		return "big"
	elseif n > 1 then
		return "middle"
	elseif n > 3 then
		return "huge"
	end
	return "small"
end

local function dead_arm(gem: string)
	if gem == "Ruby" then
		return 1
	elseif gem == "Opal" then
		return 2
	elseif gem == "Ruby" then
		return 3
	end
	return 4
end

local function same_branches(n: number)
	if n > 2 then
		print("one")
	else
		print("one")
	end
end

local function fixed_test()
	if true then
		print("always")
	end
	while false do
		print("never")
	end
end

local function empty(n: number)
	if n > 5 then
	end
	if n > 6 then
		print("six")
	else
	end
end

local function self_set(a: number)
	local x = a
	x = x
	return x
end

local function half_swap(a: number, b: number)
	local x, y = a, b
	x = y
	y = x
	return x + y
end

local function backward()
	for i = 10, 1 do
		print(i)
	end
end

local function dropped()
	string.upper("b")
	math.max(1, 2)
end

local function color_range()
	return Color3.new(255, 0, 0)
end

local function key_twice()
	return { sword = 10, shield = 8, sword = 12 }
end

return {
	unused = unused,
	unused_param = unused_param,
	unused_set = unused_set,
	unused_handler = unused_handler,
	unused_use = unused_use,
	unreachable = unreachable,
	same_test = same_test,
	dead_arm = dead_arm,
	same_branches = same_branches,
	fixed_test = fixed_test,
	empty = empty,
	self_set = self_set,
	half_swap = half_swap,
	backward = backward,
	dropped = dropped,
	color_range = color_range,
	key_twice = key_twice,
}
