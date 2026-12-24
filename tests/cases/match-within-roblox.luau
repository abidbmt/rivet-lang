-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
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
