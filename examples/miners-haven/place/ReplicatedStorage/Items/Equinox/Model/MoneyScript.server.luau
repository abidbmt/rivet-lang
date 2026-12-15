local count = 0
local soup = {}

local function ClearSoup()
	for i,Soup in pairs(soup) do
		if Soup and Soup:IsA("BasePart") then
			Soup:Destroy()
		end
	end
end

script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil then
		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,1)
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
			
			local soupcount = 0
			local cashsum = 0
			if hit and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
				table.insert(soup,hit)
				for i,ore in pairs(soup) do
					if ore and ore.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
						soupcount = soupcount + 1
						cashsum = cashsum + ore.Cash.Value
					else
						table.remove(soup,i)
					end
				end
			end
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
			if soupcount > 4 and owner then 
				if cash and hit.Cash.Value > -10000 then
					cash.Value = cash.Value + math.ceil(cashsum * 70)
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					
					local Money = MoneyLib.HandleMoney(math.ceil(cashsum * 70))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0,0.8,0.4),1,261846763)
					
					if soupcount > 6 and owner then
						ClearSoup()
					end
				end
			end
		end)
		
	end
end)