local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			if hit.Reflectance >= 0.5 then
				count = count + 3
			elseif hit.Reflectance >= 0.25 then
				count = count + 2
			else
				count = count + 1
			end
			if count >= 30 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,7)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+7RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Plastic"
			hit.BrickColor=BrickColor.new("Medium stone grey")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Mid gray")
			wait(0.08)
			hit.BrickColor=BrickColor.new("White")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					cash.Value = cash.Value + math.ceil(hit.Cash.Value*7)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value*7))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,1,0.5),1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)