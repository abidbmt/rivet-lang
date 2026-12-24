-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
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
local _2 = math.round(ry * 100) + 0
if _2 * 0 ~= 0 then rivet_whole("math.round") end
print(_2 + rx + rz)
local box = {model:GetBoundingBox()}
local where: CFrame, _ = box[1], box[2]
print(where.Position.Y)
