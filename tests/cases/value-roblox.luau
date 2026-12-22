--!nocheck
--!nolint
--!optimize 2
-- Written by Anvil from value-roblox.av at -O1. Edit the Anvil file, not this one.
local anvil_value_none = {}
local anvil_value_weak = {__mode = "v"}

local anvil_value_up = setmetatable({}, {__mode = "k"})

local function anvil_value_key(v: any): any
	if v == nil then
		return anvil_value_none
	end

	local kind = type(v)

	if kind == "number" and v ~= v then
		return string.pack("<d", v)
	elseif kind == "vector" and v ~= v then
		return string.pack("<ddd", v.X, v.Y, v.Z)
	end

	return v
end

local function anvil_value_find(pool: any, made: any, ...: any): any
	local n = select("#", ...)

	local row = pool

	for i = 1, n do
		local key = anvil_value_key((select(i, ...)))

		local found = row[key]

		if found == nil then
			found = if i == n then made else setmetatable({}, anvil_value_weak)

			row[key] = found

			if row ~= pool then
				anvil_value_up[found] = row
			end
		end

		row = found
	end

	return row
end

local anvil_pool_Mark = setmetatable({}, anvil_value_weak)

local function anvil_make_Mark(v1: any, v2: any, v3: any): any
	local row = anvil_pool_Mark[v1]
	row = row and row[v2]
	local made = row and row[v3]

	if made == nil then
		made = anvil_value_find(anvil_pool_Mark, {part = v1, at = v2, look = v3}, v1, v2, v3)
	end

	return made
end

local marks: {any} = {}

local function mark(part, at: vector)
	local here: {any} = anvil_make_Mark(part, at, Enum.Material.Plastic)
	marks[here] = (marks[here] or 0) + 1
end

return nil
