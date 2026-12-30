-- Tags asked wrongly: each method of `CollectionService`, and an Instance's own, with something else for the Instance and
-- for the tag, left out or nil. And which text Roblox makes of each kind of value where it takes one.
local CS = game:GetService("CollectionService")
local p = Instance.new("Part") p.Parent = workspace
local WRONG: { { any } } = { { "nothing" }, { "nil", nil }, { "true", true }, { "5", 5 }, { "empty text", "" }, { "text", "x" }, { "table", {} }, { "Workspace", workspace }, { "vector", Vector3.one }, { "function", print }, { "item", Enum.Material.Grass } }
for _, m in { "HasTag", "AddTag", "RemoveTag", "GetTags", "GetTagged", "GetInstanceAddedSignal", "GetInstanceRemovedSignal" } do
	for _, a in WRONG do
		for _, b in WRONG do
			for _, how in { "service", "itself" } do
				if how == "itself" and (a[1] ~= "nothing" or not table.find({ "HasTag", "AddTag", "RemoveTag", "GetTags" }, m)) then continue end
				if a[1] == "nothing" and how == "service" and b[1] ~= "nothing" then continue end
				local r = table.pack(pcall(function()
					if how == "itself" then
						if b[1] == "nothing" then return (p :: any)[m](p) end
						return (p :: any)[m](p, b[2])
					elseif a[1] == "nothing" then return (CS :: any)[m](CS)
					elseif b[1] == "nothing" then return (CS :: any)[m](CS, a[2]) end
					return (CS :: any)[m](CS, a[2], b[2])
				end))
				for n = 2, r.n do r[n] = typeof(r[n]) == "table" and `[{table.concat(r[n], ",")}]` or `{typeof(r[n])} {string.gsub(tostring(r[n]), "0x%x+", "")}` end
				print(`{how} {m}({a[1]}, {b[1]}) = {if r[1] then r.n - 1 else "stops"} {table.concat(r, " ", 2, r.n)} | p:{table.concat(p:GetTags(), ",")} w:{table.concat(workspace:GetTags(), ",")}`)
			end
		end
	end
	for _, b in WRONG do
		local r = table.pack(pcall(function() if b[1] == "nothing" then return (CS :: any)[m](CS, p) end return (CS :: any)[m](CS, p, b[2]) end))
		for n = 2, r.n do r[n] = typeof(r[n]) == "table" and `[{table.concat(r[n], ",")}]` or `{typeof(r[n])} {string.gsub(tostring(r[n]), "0x%x+", "")}` end
		print(`{m}(p, {b[1]}) = {if r[1] then r.n - 1 else "stops"} {table.concat(r, " ", 2, r.n)} | p:{table.concat(p:GetTags(), ",")} w:{table.concat(workspace:GetTags(), ",")}`)
		for _, t in p:GetTags() do p:RemoveTag(t) end
	end
end
local all = CS:GetAllTags()
print(`GetAllTags in its order = {table.concat(all, ",")}`)
table.sort(all)
print(`GetAllTags = {table.concat(all, ",")}`)
-- Which text each kind of value becomes.
local t, d = 1 / 3, 0.1
for name, make in {
	["Vector3"] = function() return Vector3.new(t, d, 1e10) end,
	["Vector2"] = function() return Vector2.new(t, d) end,
	["CFrame"] = function() return CFrame.new(t, d, 1e10) * CFrame.Angles(d, t, 1) end,
	["Color3"] = function() return Color3.new(t, d, 1e10) end,
	["NumberRange"] = function() return NumberRange.new(d, t) end,
	["Ray"] = function() return Ray.new(Vector3.new(t, d, 2), Vector3.new(d, t, 1e10)) end,
	["UDim"] = function() return UDim.new(t, 5) end,
	["UDim2"] = function() return UDim2.new(t, 5, d, -4) end,
	["Rect"] = function() return Rect.new(t, d, 2, 3) end,
	["Region3"] = function() return Region3.new(Vector3.new(t, d, 0), Vector3.one) end,
	["PhysicalProperties"] = function() return PhysicalProperties.new(t, d, d, t, 1) end,
	["TweenInfo"] = function() return TweenInfo.new(t) end,
	["DateTime"] = function() return DateTime.fromUnixTimestampMillis(1500) end,
	["NumberSequence"] = function() return NumberSequence.new(t, d) end,
	["ColorSequence"] = function() return ColorSequence.new(Color3.new(t, d, 1)) end,
	["NumberSequenceKeypoint"] = function() return NumberSequenceKeypoint.new(t, d) end,
	["ColorSequenceKeypoint"] = function() return ColorSequenceKeypoint.new(t, Color3.new(t, d, 1)) end,
	["RaycastParams"] = function() return RaycastParams.new() end,
	["OverlapParams"] = function() return OverlapParams.new() end,
	["Random"] = function() return Random.new(1) end,
	["Font"] = function() return Font.new("rbxasset://fonts/families/Arial.json") end,
	["BrickColor"] = function() return BrickColor.Red() end,
	["PathWaypoint"] = function() return PathWaypoint.new(Vector3.one, Enum.PathWaypointAction.Jump) end,
	["Faces"] = function() return Faces.new(Enum.NormalId.Top) end,
	["Axes"] = function() return Axes.new(Enum.Axis.X) end,
	["Vector3int16"] = function() return Vector3int16.new(1, 2, 3) end,
	["Content"] = function() return Content.fromUri("rbxassetid://5") end,
	["Enums"] = function() return Enum end,
	["Enum"] = function() return Enum.Material end,
	["connection"] = function() return workspace.Changed:Connect(print) end,
	["nan"] = function() return 0 / 0 end,
	["-inf"] = function() return -math.huge end,
	["third"] = function() return t end,
	["tenth"] = function() return d end,
	["1e15"] = function() return 1e15 end,
	["1e21"] = function() return 1e21 end,
	["-0"] = function() return -0 end,
	["buffer"] = function() return buffer.create(0) end,
	["raycast result"] = function() return workspace:Raycast(Vector3.new(0, 10, 0), Vector3.new(0, -30, 0)) end,
} :: { [string]: any } do
	local ok, e = pcall(function()
		p:AddTag(make())
		return p:GetTags()[1]
	end)
	print(`{name} as a text = {if ok then e else `stops: {e}`}`)
	for _, x in p:GetTags() do
		p:RemoveTag(x)
	end
end
