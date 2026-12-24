-- Without Rivet's runtime, whose text is compiler/src/runtime.rs.
local rivet_kids_Lamp = {"Model", "Bulb", "Part"}
local part = Instance.new("Part")
part.Name = "Rock"
part.Parent = workspace
local found = workspace:FindFirstChild("Rock")
print(found ~= nil and found:IsA("BasePart"))
print(found ~= nil and found:IsA("Model"))
print(rivet_as_tag(part, "Glow", "BasePart") ~= nil)
rivet_tag(part, "Glow")
print(rivet_as_tag(part, "Glow", "BasePart") ~= nil)
local lamp = Instance.new("Model")
lamp.Name = "Lamp"

do
	do
		local _1 = Instance.new("Part")
		_1.Name = "Bulb"
		_1.Parent = lamp
	end
end

lamp.Parent = workspace
local thing = lamp
print(rivet_as_kids(thing, rivet_kids_Lamp) ~= nil)
print(rivet_as_kids(found, rivet_kids_Lamp) ~= nil)
local gone = workspace:FindFirstChild("Nothing")
print(gone ~= nil and gone:IsA("Part"))

if found ~= nil and found:IsA("Part") and not (rivet_as_tag(found, "Glow", "BasePart") ~= nil) then
	print("plain")
end
