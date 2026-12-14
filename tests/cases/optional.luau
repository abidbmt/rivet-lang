--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from optional.rivet at -O1. Edit the Rivet file, not this one.
local ages: {any} = {}
ages["Ana"] = 9
ages["Bo"] = 12
print(ages["Ana"] or 0)
print(ages["Cy"] or 0)

local function age_next_year(name: string)
	local age: number = ages["" .. name]

	if age == nil then
		return -1
	end

	return age + 1
end

print(age_next_year("Bo"))
print(age_next_year("Dee"))
ages["Bo"] = nil
print(age_next_year("Bo"))
local flags: {any} = {}
flags["off"] = false
local _1 = flags["off"]

if _1 == nil then
	_1 = true
end

print(_1)
local _2 = flags["missing"]

if _2 == nil then
	_2 = true
end

print(_2)
local last: number? = nil
print(last or 7)
last = 3
print(last or 7)
return nil
