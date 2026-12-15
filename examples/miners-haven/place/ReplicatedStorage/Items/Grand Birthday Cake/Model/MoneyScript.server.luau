local count = 0

local Index = 0
script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil then
		pcall(function()
			count = count + 1
			if count >= 100 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,1)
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
					if Index > 1 then
						Index = 0
					end
					
					local Multi = 35
					if Index == 1 then
						Multi = 350
					end
					
					local CashValue = hit.Cash.Value * Multi
					cash.Value = cash.Value + CashValue
					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(CashValue)
					
					local Color = Color3.new(0.7,0.7,0.7)
					if Index == 1 then
						Color = Color3.new(1,0,1)
					end					
					
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color,1,261846763)
					
					
					Index = Index + 1
				end
			end
		end)
		hit:Destroy()
	end
end)