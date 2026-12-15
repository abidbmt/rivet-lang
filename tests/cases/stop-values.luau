--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from stop-values.rivet at -O1. Edit the Rivet file, not this one.
local function half(n: number)
	if n % 2 == 0 then
		return n // 2
	end

	error(`{n} is odd`)
end

local function sign(n: number)
	if n > 0 then
		return "up"
	elseif n < 0 then
		return "down"
	else
		error("no sign for 0")
	end
end

local function name_of(names: {any}, id: number)
	return names[id] or error(`no name for {id}`)
end

local function flag(flags: {any}, key: string)
	local _1 = flags[key]

	if _1 == nil then
		error("no flag " .. key)
	end

	return _1
end

local names: {any} = {[1] = "Ana", [2] = "Bo"}
print(half(8))
print(sign(-3))
print(name_of(names, 2))
print(flag({["on"] = false}, "on"))
print(name_of(names, 3))
return nil
