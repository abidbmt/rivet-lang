--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from generics.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_past_end(list: { any }, i: number, ...): never
	error(`no place {i} in a list of {#list}`, 2)
end

local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

@native local function pick(items: {any}, chance, roll: number)
	local total_: number = 0

	for _, item in items do
		total_ = total_ + chance(item)
	end

	local left: number = roll * total_

	for _, item in items do
		left = left - chance(item)

		if left < 0 then
			return item
		end
	end

	return nil
end

@native local function best(items: {any}, score)
	local top = nil
	local high: number = 0

	for _, item in items do
		local s: number = score(item)

		if top == nil or s > high then
			top = item
			high = s
		end
	end

	return top
end

@native local function total(items: {any}, value)
	local sum: number = 0

	for _, item in items do
		sum = sum + value(item)
	end

	return sum
end

local function pair(a, b)
	return {a, b}
end

local function none()
	return {}
end

local function weight_of(c: {any})
	return c.weight
end

local bucket: {any} = {{kind = "cod", weight = 2.5}, {kind = "eel", weight = 4}, {kind = "pike", weight = 3}}
local _2
local it: {any}? = best(bucket, weight_of)

if it ~= nil then
	_2 = it.kind
else
	_2 = nil
end

local _1 = _2

if _1 == nil then
	_1 = "empty"
end

print(_1)
local _4
local it_: {any}? = best(none(), weight_of)

if it_ ~= nil then
	_4 = it_.kind
else
	_4 = nil
end

local _3 = _4

if _3 == nil then
	_3 = "empty"
end

print(_3)

local function _5(c: {any})
	local _6 = math.round(c.weight * 10)
	if _6 * 0 ~= 0 then rivet_whole("math.round") end
	return _6
end

print(total(bucket, _5))

local function _7(k: string)
	return if k == "rare" then 1 else 9
end

print(pick({"common", "rare"}, _7, 0.95) or "none")

local function _8(n: number)
	return n
end

print(pick({1, 2, 3}, _8, 0.5) or 0)
local mixed: {any} = pair(1, 2.5)
print(mixed[2] or rivet_past_end(mixed, 2))
local names: {any} = none()
print(#names)

local function _9(c: {any})
	return -c.weight
end

local heavy: {any}? = best(bucket, _9)
print((if heavy ~= nil then heavy.kind else nil) or "empty")
return nil
