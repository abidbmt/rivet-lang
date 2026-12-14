--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from meeting-classes.rivet at -O1. Edit the Rivet file, not this one.
local function holder_of(part)
	local _2 = part.Parent
	if _2 ~= nil and not _2:IsA("Model") then _2 = nil end
	local _1 = _2

	if _1 == nil then
		_1 = part
	end

	return _1
end

local function either(model, part)
	local found = if model ~= nil then model else part
	return found
end

local part = Instance.new("Part")
part.Name = "Hitbox"
part.Parent = workspace
local lamp = Instance.new("Model")
lamp.Name = "Lamp"
lamp.Parent = workspace
local things: {any} = {part, lamp}
print(holder_of(part).Name)
print(either(nil, part):GetPivot().Position.Y)
print(#things)
local near = if #things > 1 then workspace else lamp
print(near.Name)
return nil
