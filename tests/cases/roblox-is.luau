--!nocheck
--!nolint
--!optimize 2
-- Written by Rivet from roblox-is.rivet at -O1. Edit the Rivet file, not this one.
local rivet_tags = game:GetService("CollectionService")

local function rivet_tag(i: Instance, tag: string, ...: any): any
	for k = 1, select("#", ...), 2 do
		local name, value = select(k, ...)
		i:SetAttribute(name, value)
	end

	i:AddTag(tag)
	return i
end

local function rivet_as_tag(i: Instance?, tag: string, class: string): any
	if i ~= nil and i:HasTag(tag) and i:IsA(class) then
		return i
	end

	return nil
end

local function rivet_tagged(tag: string, class: string): { any }
	local out = {}

	for _, i in rivet_tags:GetTagged(tag) do
		if i:IsA(class) then
			table.insert(out, i)
		end
	end

	return out
end

local function rivet_tag_signal(tag: string, class: string, added: boolean)
	return {
		Connect = function(_, f)
			if not added then
				return rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
					if i:IsA(class) then
						f(i)
					end
				end)
			end

			local seen = setmetatable({}, { __mode = "k" })

			local function run(i)
				if i:IsA(class) and not seen[i] then
					seen[i] = true
					f(i)
				end
			end

			local gone = rivet_tags:GetInstanceRemovedSignal(tag):Connect(function(i)
				seen[i] = nil
			end)

			local came = rivet_tags:GetInstanceAddedSignal(tag):Connect(run)

			for _, i in rivet_tags:GetTagged(tag) do
				task.spawn(run, i)
			end

			return {
				Disconnect = function()
					came:Disconnect()
					gone:Disconnect()
				end,
			}
		end,
	}
end

local function rivet_as_kids(x: Instance?, kids: { any }, class: boolean?): Instance?
	if x == nil or class ~= false and not x:IsA(kids[1]) then
		return nil
	end

	for i = 2, #kids, 2 do
		local c = x:FindFirstChild(kids[i])
		local kind = kids[i + 1]

		if type(kind) == "string" then
			if c == nil or not c:IsA(kind) then
				return nil
			end
		elseif rivet_as_kids(c, kind) == nil then
			return nil
		end
	end

	return x
end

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

return nil
