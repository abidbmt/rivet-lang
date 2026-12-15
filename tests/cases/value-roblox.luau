--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from value-roblox.rivet at -O1. Edit the Rivet file, not this one.
local rivet_ids = setmetatable({}, {__mode = "k"})
local rivet_last_id = 0

local function rivet_id(x: any): number
	local id = rivet_ids[x]

	if id == nil then
		rivet_last_id += 1
		id = rivet_last_id
		rivet_ids[x] = id
	end

	return id
end

local rivet_pool_Mark = setmetatable({}, {__mode = "v"})

local function rivet_make_Mark(v1: any, v2: any, v3: any): any
	local key = string.pack("<ddddd", rivet_id(v1), v2.X + 0, v2.Y + 0, v2.Z + 0, rivet_id(v3))
	local made = rivet_pool_Mark[key]

	if made == nil then
		made = {part = v1, at = v2, look = v3}
		rivet_pool_Mark[key] = made
	end

	return made
end

local marks: {any} = {}

local function mark(part, at: vector)
	local here: {any} = rivet_make_Mark(part, at, Enum.Material.Plastic)
	marks[here] = (marks[here] or 0) + 1
end

return nil
