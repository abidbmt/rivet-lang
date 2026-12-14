--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-tuples.rivet at -O1. Edit the Rivet file, not this one.
local function rivet_whole(f: string, ...): never
	error(`{f} of an infinity or NaN, which no int can hold`, 2)
end

local part = Instance.new("Part")
part.Size = Vector3.new(2, 4, 6)
local model = Instance.new("Model")
model.Name = "m"
part.Parent = model
local _, size: vector = model:GetBoundingBox()
print(size.Y)
local rx: number, ry: number, rz: number = CFrame.Angles(0, 0.5, 0):ToOrientation()
local _1 = math.round(ry * 100)
if _1 * 0 ~= 0 then rivet_whole("math.round") end
print(_1 + rx + rz)
local box = {model:GetBoundingBox()}
local where: CFrame, _ = box[1], box[2]
print(where.Position.Y)
return nil
