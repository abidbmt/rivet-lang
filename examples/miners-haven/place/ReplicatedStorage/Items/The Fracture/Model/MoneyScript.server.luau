local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 80 then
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
			hit.BrickColor=BrickColor.new("White")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Ghost grey")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Black")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name) 
				if cash and hit.Cash.Value > -10000 then
					if hit.Reflectance <= 0 then
		
						local Mon = math.floor((hit.Cash.Value ^ 1.12)*300000000)
						if Mon > 10^100 then
							Mon = 10^100
						end
						cash.Value = cash.Value + Mon
											
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(Mon)
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.65,0.5,0.8),2,248435147)
					
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

