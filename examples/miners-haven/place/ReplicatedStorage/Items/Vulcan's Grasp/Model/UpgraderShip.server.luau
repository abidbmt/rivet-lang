local Tycoon = script.Parent.Parent.Parent

local basemulti = 0

local function value(Item)
	local multi = 1
	if Item:FindFirstChild("Model") and Item:FindFirstChild("Tier") then
		if Item.Model:FindFirstChild("Upgrade") then
			multi = 6
		elseif Item.Model:FindFirstChild("Drop") or Item.Model:FindFirstChild("Conv") then
			multi = 2
		end
		if Item.Tier.Value == 30 then -- reborn
			return 0.04 * multi
		elseif Item.Tier.Value == 31 then -- reborn fusion
			return 0.06 * multi
		elseif Item.Tier.Value == 32 then -- reborn evo
			return 0.1 * multi
		elseif Item.Tier.Value == 33 then -- adv reborn
			return 0.07 * multi
		elseif Item.Tier.Value > 5 then
			return 0.03 * multi
		else
			return 0.005 * multi
		end		
	end
	return 0
end

for i,Item in pairs(Tycoon:GetChildren()) do
	basemulti = basemulti + value(Item)
end

Tycoon.ChildAdded:Connect(function(Item)
	basemulti = basemulti + value(Item)
end)

Tycoon.ChildRemoved:Connect(function(Item)
	basemulti = basemulti - value(Item)
end)

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
	--  if hit:FindFirstChild("OverClocked") == nil then		
		if not game.CollectionService:HasTag(hit, "Vulcan") then
		--	local tag=Instance.new("BoolValue",hit)
		--	tag.Name="OverClocked"
		
			game.CollectionService:AddTag(hit, "Vulcan")
			
			local tagmulti = #hit:GetChildren()/30
			if tagmulti >= 7 then
				tagmulti = 7
			end
			local Multi = basemulti
			if Multi >= 50 then
				Multi = 50
			end
			Multi = 1 + (Multi * tagmulti)
			
			hit.Cash.Value = math.ceil(hit.Cash.Value * Multi)
			hit.Reflectance = hit.Reflectance + 0.1
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Neon orange")
		end
	end
end)