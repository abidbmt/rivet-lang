--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from match-within-lints.rivet at -O1. Edit the Rivet file, not this one.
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

local function buy(coins: number)
	if coins > 20 then
		return {rivet_err, 1}
	end

	return coins
end

local function twice(coins: number)
	local _1 = buy(coins)

	if type(_1) ~= "table" then
		return "ok"
	elseif type(_1) == "table" and _1[2] == 1 then
		return "poor"
	elseif type(_1) == "table" and _1[2] == 1 then
		return "poor again"
	else
		return "other"
	end
end

local function every(coins: number)
	local _2 = buy(coins)

	if type(_2) ~= "table" then
		return "ok"
	elseif type(_2) == "table" and _2[2] == 1 then
		return "poor"
	elseif type(_2) == "table" and _2[2] == 0 then
		return "locked"
	else
		return "other"
	end
end

local function whole(coins: number)
	local _3 = buy(coins)

	if type(_3) == "table" then
		return "error"
	elseif type(_3) == "table" and _3[2] == 0 then
		return "locked"
	else
		return "ok"
	end
end

local function split(coins: number)
	local _4 = buy(coins)

	if type(_4) ~= "table" then
		return "ok"
	elseif type(_4) == "table" and _4[2] == 1 then
		return "poor"
	elseif type(_4) == "table" and _4[2] == 0 then
		return "locked"
	else
		return "never"
	end
end

local function after_all(coins: number)
	local _5 = buy(coins)

	if type(_5) ~= "table" then
		return "ok"
	elseif type(_5) == "table" and _5[2] == 1 then
		return "poor"
	elseif type(_5) == "table" and _5[2] == 0 then
		return "locked"
	else
		return "never"
	end
end

print(twice(1))
print(every(1))
print(whole(1))
print(split(1))
print(after_all(1))
return nil
