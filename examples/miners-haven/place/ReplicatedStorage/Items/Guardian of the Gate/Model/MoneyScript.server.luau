local count = 0
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					local Amount = math.random(1,20)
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
			
			local col = Color3.new(0.8,0.7,0.2)
			local multi = 200
			if owner.ActiveTycoon.Value == script.Parent.Parent.Parent then
				multi = 20
				col = Color3.new(0.6,0.6,0.6)
			end
			
			if hit and hit:FindFirstChild("Cash") and owner then
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name) 
				if cash then
					cash.Value = cash.Value + math.floor(hit.Cash.Value*multi)
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor((hit.Cash.Value*multi)))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,col,1,298181829)					
				end
			end
		end)
		hit:Destroy()
	end
end)