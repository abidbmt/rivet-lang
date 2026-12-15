local count = 0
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
			local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
			if hit and hit:FindFirstChild("Cash") and owner then 
				if cash and hit.Cash.Value > -10000 then
					local Multi = 50
					if owner:FindFirstChild("Rebirths") then
						if owner.Rebirths.Value == 0 then
					  		Multi = 150
						elseif owner.Rebirths.Value <= 6 then
							Multi = 100
						end
					end
					
					cash.Value = cash.Value + math.ceil(hit.Cash.Value * Multi)
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value*Multi)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.6,0.7,1),1,298181829)			
				end
			end
		end)
		hit:Destroy()
	end
end)