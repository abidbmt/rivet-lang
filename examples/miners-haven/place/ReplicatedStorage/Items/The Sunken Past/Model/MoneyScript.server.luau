local count = 0
script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					local Amount = math.random(5,35)
					game.PointsService:AwardPoints(owner.userId,Amount)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Amount.."RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			hit.Material = "Slate"
			hit.BrickColor=BrickColor.new("Medium blue")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Storm blue")
			wait(0.08)
			hit.BrickColor=BrickColor.new("Lapis")
			wait(0.08)
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				if cash and hit.Cash.Value > 10000000000 then
					
					cash.Value = cash.Value + math.floor((hit.Cash.Value-10000000000)* math.random(25,30))					
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor((hit.Cash.Value-10000000000)*math.random(25,30)))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0,0.3,0.7),1,244994347)
				else
					cash.Value = cash.Value + math.floor((hit.Cash.Value)* math.random(3,8))
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.floor((hit.Cash.Value)*math.random(3,8)))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,0.5,0.5),1,244994347)
				end
			end
		end)
		hit:Destroy()
	end
end)