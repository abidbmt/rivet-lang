local count = 0
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,2)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+2RP",Color3.new(0.4,0.7,1),2,245520987)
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
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					
					local multi = 45
					
					if owner.Rebirths.Value > 1000 then
						multi = multi * 25
					elseif owner.Rebirths.Value > 500 then
						multi = multi * 20
					elseif owner.Rebirths.Value > 250 then
						multi = multi * 15
					elseif owner.Rebirths.Value > 100 then
						multi = multi * 15
					else
						multi = multi * 15
					end
					
					cash.Value = cash.Value + math.floor(hit.Cash.Value*multi)

					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value*multi)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,0.8,0.8),1,515938718)
					
				end
			end
		end)
		hit:Destroy()
	end
end)