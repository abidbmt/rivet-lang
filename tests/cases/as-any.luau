--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from as-any.rivet at -O1. Edit the Rivet file, not this one.
local function describe(v)
	local n: number? = v

	if not (type(n) == "number" and n % 1 == 0) then
		n = nil
	end

	if n ~= nil then
		return `int {n}`
	end

	local x: number? = v

	if type(x) ~= "number" then
		x = nil
	end

	if x ~= nil then
		return `number {x}`
	end

	local t: {any}? = v

	if type(t) ~= "table" then
		t = nil
	end

	if t ~= nil then
		local coins: number = t["coins"]

		if not (type(coins) == "number" and coins % 1 == 0) then
			coins = nil
		end

		if coins == nil then
			coins = 0
		end

		return `table, coins {coins}`
	end

	if type(v) == "string" then
		return "a string"
	end

	return "something else"
end

print(describe(workspace:GetAttribute("Coins")))
local color: BrickColor = BrickColor.new("Really red")
local near: BrickColor = BrickColor.new(1)
print(color.Name .. near.Name)
local key = workspace:GetAttribute("Key")

if not (typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode) then
	key = nil
end

if key == nil then
	key = Enum.KeyCode.E
end

local _1 = workspace:GetAttribute("Material")
if not (typeof(_1) == "EnumItem" and _1.EnumType == Enum.Material) then _1 = nil end

if _1 ~= nil then
	print(key == Enum.KeyCode.Q)
end

return nil
