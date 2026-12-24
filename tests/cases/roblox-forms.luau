-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local base = Instance.new("Part")
base.Name = "Base"
base.Anchored = true
base.Parent = workspace
local up: vector = Vector3.new(0, 1, 0)
base.Position += up * 2
base.Material = Enum.Material.Slate
print(base.Position.Y + vector.dot(up, Vector3.zero))

local function paint(part, color: Color3)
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

local named: string = (found or base).Name
print(named)

task.delay(1.5, rivet_thread("`after` at roblox-forms.rivet:19", function()
	base:Destroy()
end, true))

local function first_part()
	print("once")
	return base
end

first_part().Transparency += 0.5
