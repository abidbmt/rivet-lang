-- Which unit Roblox keeps the angles in that its docs give no unit for, as
-- tools/roblox-api.py's ANGLES says: run with
-- `python3 tools/roblox-run.py compiler/roblox/angles.luau`. A value of 1000
-- set and read back clamped to 180 or 360 is in degrees; 180 radians would
-- be no limit. Physics doesn't run in a task, but a hinge's CurrentAngle is
-- worked out from its attachments: turned 90 degrees apart, it reads 90.
local clamped = {
	{ "BallSocketConstraint", "TwistLowerAngle", -1000, -180 },
	{ "BallSocketConstraint", "TwistUpperAngle", 1000, 180 },
	{ "RodConstraint", "LimitAngle0", 1000, 180 },
	{ "RodConstraint", "LimitAngle1", 1000, 180 },
	{ "CylindricalConstraint", "InclinationAngle", 1000, 180 },
	{ "SpotLight", "Angle", 1000, 180 },
	{ "SurfaceLight", "Angle", 1000, 180 },
	{ "CylinderHandleAdornment", "Angle", 1000, 360 },
	{ "DragDetector", "MinDragAngle", -1000, -180 },
	{ "DragDetector", "MaxDragAngle", 1000, 180 },
}
local wrong = 0
for _, c in clamped do
	local made = Instance.new(c[1])
	made[c[2]] = c[3]
	local read = made[c[2]]
	made:Destroy()
	local ok = read == c[4]
	if not ok then
		wrong += 1
	end
	print(string.format("%s %s.%s set %g reads %g", ok and "degrees" or "NOT DEGREES", c[1], c[2], c[3], read))
end

local base = Instance.new("Part")
base.Anchored = true
base.CFrame = CFrame.new(0, 500, 0)
base.Parent = workspace
local arm = base:Clone()
arm.Parent = workspace
local a0 = Instance.new("Attachment")
a0.Parent = base
local a1 = Instance.new("Attachment")
a1.CFrame = CFrame.fromAxisAngle(Vector3.xAxis, math.pi / 2)
a1.Parent = arm
local hinge = Instance.new("HingeConstraint")
hinge.Attachment0 = a0
hinge.Attachment1 = a1
hinge.Parent = base
task.wait()
local turned = hinge.CurrentAngle
base:Destroy()
arm:Destroy()
if math.abs(turned - 90) > 0.01 then
	wrong += 1
end
print(string.format("%s HingeConstraint.CurrentAngle, attachments 90 degrees apart, reads %.3f", math.abs(turned - 90) <= 0.01 and "degrees" or "NOT DEGREES", turned))
print("version " .. version())
assert(wrong == 0, wrong .. " angles are not in degrees")
