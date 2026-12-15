local count = 0
local Debounce = true
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
		
		pcall(function()
			count = count + 1
			if count >= 200 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,10)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+10RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Lime green")
			hit.BrickColor=BrickColor.new("Bright red")
			hit.BrickColor=BrickColor.new("Cyan")
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					
					local Money = 0
					if hit.Reflectance < 0.3 then
						if not Debounce then
							hit:Destroy()
						elseif hit.Cash.Value < 10000 or hit.Reflectance > 0.05 then
							Debounce = false
							Money = math.floor(hit.Cash.Value * 50000)
							hit:Destroy()
							wait(10)
							Debounce = true
						else
							Money = math.floor(hit.Cash.Value * 5000000000)
							Debounce = false
							hit:Destroy()
							wait(5) 
							Debounce = true
						end
						if Money > 0 then
							cash.Value = cash.Value + Money
							local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
							local Moneyy = MoneyLib.HandleMoney(Money)
							game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Moneyy,Color3.new(0.4,1,0.6),1,298181829)
						end
					end
				end
			end
		end)
	end
end)

