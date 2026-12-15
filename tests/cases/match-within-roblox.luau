--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from match-within-roblox.rivet at -O1. Edit the Rivet file, not this one.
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

local function material(m)
	if m == Enum.Material.Grass then
		return {rivet_err, "grass"}
	end

	return m
end

local function shine(m)
	local _1 = material(m)

	if type(_1) ~= "table" and (_1 == Enum.Material.Neon or _1 == Enum.Material.Glass) then
		return "shines"
	elseif type(_1) ~= "table" then
		return "dull"
	else
		local message = _1[2]
		return message
	end
end

local part = Instance.new("Part")
part.Material = Enum.Material.Neon
part.Parent = workspace
part.Name = shine(part.Material)
return nil
