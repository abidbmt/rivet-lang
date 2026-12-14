--!optimize 2
-- Written by Rivet from roblox-forms.rivet at -O1. Edit the Rivet file, not this one.
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace
local up = Vector3.new(0, 1, 0)
base.Position = base.Position + up * 2
base.Material = Enum.Material.Slate
print(base.Position.Y + up:Dot(Vector3.zero))
local function paint(part, color)
	part.Color = color
end
paint(base, Color3.new(1, 0, 0))
local same = base
if not same:IsA("BasePart") then
	same = nil
end
local found = workspace:FindFirstChild("Base")
local model = found
if model ~= nil and not model:IsA("Model") then
	model = nil
end
local named = (found or base).Name
print(named)
task.delay(1.5, function()
	base:Destroy()
end)
local function first_part()
	print("once")
	return base
end
first_part().Transparency += 0.5
return nil
