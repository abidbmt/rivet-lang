local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 25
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
			hit.BrickColor=BrickColor.new("Bright yellow")
			wait(0.08)
			hit.BrickColor=BrickColor.new("New Yeller")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Reddish brown")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					if hit.Reflectance < 0.01 then
	
						cash.Value = cash.Value + math.ceil((hit.Cash.Value ^ 1.2) * 50000000)
											
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(math.ceil((hit.Cash.Value ^ 1.2) * 50000000))
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,1,0.2),1,107433821)
			
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

