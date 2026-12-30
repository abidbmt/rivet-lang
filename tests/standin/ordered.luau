-- Which of several wrong arguments a method names: a server takes them from the first to the last (r-engine's recordings of
-- Studio on Windows name the last one).
local T = game:GetService("TweenService")
local f, h = Instance.new("Folder"), Instance.new("Humanoid")
local air = Enum.Material.Air
local asked: { [string]: (any) -> ...any } = {
	["AddTag"] = function(x) return game:GetService("CollectionService"):AddTag(x, x) end,
	["HasTag"] = function(x) return game:GetService("CollectionService"):HasTag(x, x) end,
	["FillBall"] = function(x) return workspace.Terrain:FillBall(x, x, x) end,
	["FillBlock"] = function(x) return workspace.Terrain:FillBlock(x, x, x) end,
	["SetStateEnabled"] = function(x) return h:SetStateEnabled(x, x) end,
	["Raycast"] = function(x) return workspace:Raycast(x, x) end,
	["GetPartBoundsInRadius"] = function(x) return workspace:GetPartBoundsInRadius(x, x) end,
	["Create"] = function(x) return T:Create(x, x, x) end,
	["GetValue"] = function(x) return T:GetValue(x, x, x) end,
	["CollisionGroupSetCollidable"] = function(x) return workspace:CollisionGroupSetCollidable(x, x, x) end,
	["Lerp"] = function(x) return CFrame.identity:Lerp(x, x) end,
	["FindFirstChild"] = function(x) return f:FindFirstChild(x, x) end,
	["WaitForChild"] = function(x) return f:WaitForChild(x, x) end,
	["ApplyImpulseAtPosition"] = function(x) return Instance.new("Part"):ApplyImpulseAtPosition(x, x) end,
}
local names = {}
for name in asked do table.insert(names, name) end
table.sort(names)
for _, name in names do
	ask(`{name} with tables`, function() return asked[name]({}) end)
	ask(`{name} with an item of an Enum`, function() return asked[name](air) end)
	if name ~= "WaitForChild" then
		ask(`{name} with nothing`, function() return asked[name](nil) end)
	end
end
-- With something else than an Instance first, or alone, it is the service's own `Instance:AddTag` and its like that is called.
local C = game:GetService("CollectionService") :: any
local function held() return table.concat(C:GetTags(C), ","), table.concat(f:GetTags(), ",") end
for _, x in { 5, "a", true, Vector3.one, air } :: { any } do
	ask(`tag the service by {typeof(x)}`, function()
		C:AddTag(x, "b")
		local all, folders = held()
		return all, folders, C:HasTag(x, "b"), C:HasTag(x), C:HasTag(nil, "b"), C:GetTags(x), C:GetTags(nil), C:RemoveTag(x), held()
	end)
end
ask("tag the service by a folder", function() C:AddTag(f); return held(), #C:GetTagged("Instance"), C:RemoveTag("Instance") end)
ask("tag nothing", function() C:AddTag(nil, "b"); return held(), #C:GetAllTags() end)
ask("tag by nothing at all", function() return C:AddTag() end)
ask("a tag that is nil", function() return C:AddTag(f, nil) end)
