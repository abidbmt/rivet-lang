local count = 0
script.Parent.MiniLava.BrickColor = BrickColor.new("White")
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 10 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					local Amount = 10
					game.PointsService:AwardPoints(owner.userId,Amount)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Amount.."RP",Color3.new(0.4,0.7,1),2,245520987)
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
			
			
			if hit and hit:FindFirstChild("Cash") and owner and script.Parent.MiniLava.BrickColor == BrickColor.new("White") then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > -10000 and hit.Reflectance <= 0 then
					
					script.Parent.MiniLava.BrickColor = BrickColor.new("Really black")	
					
					local cashmoney = hit.Cash.Value				
					
					wait(math.random(1,8))
					
					
					
					script.Parent.MiniLava.BrickColor = BrickColor.new("White")
					
					cash.Value = cash.Value + math.floor((cashmoney ^ 1.14)*2000000000)

					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney( math.floor((cashmoney ^ 1.14)*2000000000) )
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.8,0.8,0.8),3,298181829)					
				end
			end
			
		end)
		if hit then
			hit:Destroy()
		end
	end
end)