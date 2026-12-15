local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			if hit.Cash.Value >= 300 then
				count = count + 1
			else
				spawn(function()
					for i,v in pairs(script.Parent:GetChildren()) do
						if v.Name == "Button" then
							v.BrickColor = BrickColor.new("Bright red")
						end
					end
					script.Parent.MiniLava.BrickColor = BrickColor.new("Black")
					wait(0.2)
					for i,v in pairs(script.Parent:GetChildren()) do
						if v.Name == "Button" then
							v.BrickColor = BrickColor.new("Hot pink")
						end
					end
					script.Parent.MiniLava.BrickColor = BrickColor.new("Light reddish violet")
				end)
			end
			if count >= 40 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,8)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+8RP",Color3.new(0.4,0.7,1),2,245520987)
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
					cash.Value = cash.Value + math.floor(hit.Cash.Value*2)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor(hit.Cash.Value*2))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.4,1,0.6),1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)