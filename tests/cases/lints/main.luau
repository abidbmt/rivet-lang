--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from main.rivet at -O1. Edit the Rivet file, not this one.
local function double(n: number)
	return n * 2
end

local function worth(gem: number)
	if gem == 0 then
		return 1
	elseif gem == 1 then
		return 2
	elseif gem == 0 then
		return 3
	else
		return 4
	end
end

local function price(gem: number)
	if gem == 0 then
		return 10
	else
		return 20
	end
end

local function weight(gem: number)
	if gem == 0 then
		return 1
	elseif gem == 1 then
		return 1
	elseif gem == 2 then
		return 2
	else
		return 0
	end
end

local function reach(level: number, bonus: number)
	local rolled: number = math.random(1, 6)
	local steps: number = 0
	steps = 4
	local base: number = 12
	return base + level
end

@native local function first_big(items: {any})
	for _, n: number in items do
		if n > 10 then
			do return n end
			print("found")
		end
	end

	for i = 1, 3 do
		print("turn")
	end

	return 0
end

@native local function stop(n: number)
	if n < 0 then
		error("below zero")
		return 0
	end

	while n > 100 do
		do break end
		print("never")
	end

	for k = 1, 2 do
		do continue end
		print(k)
	end

	return n
end

local function sort(n: number)
	return if n > 3 then "big" else if n > 1 then "middle" else if n > 3 then "huge" else "small"
end

@native local function same(n: number)
	if n > 2 then
		print("one")
	else
		print("one")
	end

	if true then
		print("always")
	end

	while false do
		print("never")
	end

	local tries: number = 0

	while true do
		tries += 1

		if tries > 2 then
			break
		end
	end

	if n > 5 then
	end

	if n > 6 then
		print("six")
	else
	end

	for i = 10, 1 do
		print(i)
	end

	return n + tries
end

local function swap(a: number, b: number)
	local x: number = a
	local y: number = b
	x = y
	y = x
	x = x
	return x + y
end

local function spare()
	print("nobody calls this")
end

local function found(names: {any})
	local n: number? = names["a"]

	if n ~= nil then
		print("there")
	end
end

local function counts()
	string.upper("b")
	math.max(1, 2)
end

@native local function kept(_spare: number, _: number)
	local items: {any} = {}
	table.insert(items, 1)
	local total: number = 0

	for _ = 1, 3 do
		total += 1
	end

	while true do
		break
	end

	return total + #items
end

local left: number, right: number = 1, 2
print(worth(1) + price(0) + weight(2))
print(reach(1, 2) + first_big({1, 20}) + stop(5))
print(sort(4))
print(same(1) + swap(1, 2) + kept(1, 2) + double(left + right))
found({["a"] = 1})
counts()

return {
	["rules"] = {
		double = double,
	},
}
