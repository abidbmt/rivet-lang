--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-tuples.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local model = Instance.new("Model")
model.Name = "m"

do
	do
		local _1 = Instance.new("Part")
		_1.Size = Vector3.new(2, 4, 6)
		_1.Parent = model
	end
end

local _, size: vector = model:GetBoundingBox()
print(size.Y)
local rx: number, ry: number, rz: number = CFrame.Angles(0, 0.5, 0):ToOrientation()
local _2 = math.round(ry * 100)
if _2 * 0 ~= 0 then rivet_whole("math.round") end
print(_2 + rx + rz)
local box = {model:GetBoundingBox()}
local where: CFrame, _ = box[1], box[2]
print(where.Position.Y)
return nil
