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
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 then
					
					local multi = 3
					
					if hit:FindFirstChild("OreInfo") and hit.OreInfo:FindFirstChild("Created") then
						local dif = os.time() - hit.OreInfo.Created.Value
						if dif > 3600 then
							dif = 3600
						end	
						-- 4/2 BUFF: changed max multi from x363 to x517
						multi = (dif / 7) + 3					
					end					

					
					cash.Value = cash.Value + math.floor(hit.Cash.Value * multi)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value * multi))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.fromRGB(248, 217, 109),1,298181829)
					
				end
			end
		end)
		hit:Destroy()
	end
end)