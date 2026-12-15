
-- You can place any amount of these
Items = {

}
-- Only one of these
UniqueItems = {
	["Pizza Blaster"] = 2500;
	["Pizza Parlor"] = 2000;
	["Pizzapreneur Wall"] = 1500;
	["Pizza Slice Wall"] = 1000;
	["Pizza Research Center"] = 1000;
	["Pizza Flood Light"] = 1000;
	["PIZZA DOGE"] = 1000;
}

PlacedUniques = {}

local Tycoon = script.Parent.Parent.Parent

local multi = 1

local function bind(Item)
	--[[
	if Item:FindFirstChild("Hitbox") then
		
		local Attach0 = Instance.new("Attachment")
		Attach0.Parent = Item.Hitbox
		
		local Beam = script.Beam:Clone()
		
		Beam.Attachment0 = Attach0
		Beam.Attachment1 = script.Parent.CrystalMesh.Attachment
		
		Beam.Parent = Item
	end
	]]
end

local function add(Item)
	local Value = Items[Item.Name]
	if Value then
		multi = multi + Value
		bind(Item)
	else
		local Value = UniqueItems[Item.Name]
		if Value then
			if PlacedUniques[Item.Name] == nil or PlacedUniques[Item.Name] == false then
				PlacedUniques[Item.Name] = true
				multi = multi + Value
				bind(Item)				
			end
		end
	end
end

local function remove(Item)
	local Value = Items[Item.Name]
	if Value then
		multi = multi - Value
	else
		local Value = UniqueItems[Item.Name]
		if Value and PlacedUniques[Item.Name] then
			local Replacement = Tycoon:FindFirstChild(Item.Name)
			if Replacement == nil then
				PlacedUniques[Item.Name] = false
				multi = multi - Value
			else
				bind(Replacement)
			end
		end
	end
end

-- Cycles through already placed items
for i,Item in pairs(Tycoon:GetChildren()) do
	add(Item)
end
-- Considers newly-added items
Tycoon.ChildAdded:Connect(function(Item)
	add(Item)
end)

Tycoon.ChildRemoved:Connect(function(Item)
	remove(Item)
end)

local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,1)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+1RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Dark stone grey")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Black")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Really black")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if multi > 50000 then
				multi = 50000
			elseif multi < 1 then
				multi = 1
			end
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					cash.Value = cash.Value + math.floor(hit.Cash.Value * (multi + 1000))
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value * (multi + 1000))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,0.4,0.3),1,298181829)
					
				end
			end
		end)
		hit:Destroy()
	end
end)