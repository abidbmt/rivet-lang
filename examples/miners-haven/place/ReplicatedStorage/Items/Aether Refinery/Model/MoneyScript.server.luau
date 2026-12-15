local count = 0

script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 30 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					local Amount = 10
					game.PointsService:AwardPoints(owner.userId,Amount)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Amount.."RP",Color3.new(0.2,0.5,1),2,245520987)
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
				if cash then
					
					
					local multi = 300
					
					if hit:FindFirstChild("Aether") then
						multi = 500
					end
					
					cash.Value = cash.Value + math.floor(hit.Cash.Value * multi)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney( math.floor(hit.Cash.Value * multi) )
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.5,0.5,0.8),2.5,298181829)	
					
					spawn(function()
						script.Parent.MiniLava.BrickColor = BrickColor.new("Really black")
						script.Parent.Gate.CanCollide = true
						script.Parent.Gate.BrickColor = BrickColor.new("Bright red")					
						
						wait(5)
						
						script.Parent.MiniLava.BrickColor = BrickColor.new("Toothpaste")
						script.Parent.Gate.CanCollide = false
						script.Parent.Gate.BrickColor = BrickColor.new("Bright blue")	
					end)								
				end
			end
			
		end)
		hit:Destroy()
	end
end)