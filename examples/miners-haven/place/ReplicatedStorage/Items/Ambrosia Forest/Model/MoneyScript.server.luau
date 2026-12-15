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
					
					local multi = 10
					
					if hit:FindFirstChild("OreInfo") and hit.OreInfo:FindFirstChild("Created") then
						local dif = os.time() - hit.OreInfo.Created.Value
						if dif > 7200 then
							dif = 7200
						end	
						-- 4/2 BUFF: change max multi from x1510 to x2410
						-- 6/14 BUFF: change max multi to x3000
						multi = (dif / 2.5) + 10					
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