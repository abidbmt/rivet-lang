local count = 0
script.Parent.Lava.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then
		if hit.Reflectance > 1 then
			pcall(function()
				count = count + 1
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
						local Multi = 25
						
						if owner.Rebirths.Value > 5 and owner.Rebirths.Value < 10 then
							Multi = 30
						elseif owner.Rebirths.Value < 25 then
							Multi = 32
						elseif owner.Rebirths.Value < 100 then
							Multi = 35
						elseif owner.Rebirths.Value < 250 then
							Multi = 40
						elseif owner.Rebirths.Value < 400 then
							Multi = 50
						elseif owner.Rebirths.Value < 1000 then
							Multi = 60
						else
							Multi = 70
						end					
						
						
						cash.Value = cash.Value + math.ceil(hit.Cash.Value * Multi)
						
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value * Multi))
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0,1,0.4),1,298181829)
						hit:Destroy()
					end
				end
			end)
		else
			Instance.new("Fire",hit)
			hit.Velocity = Vector3.new(math.random(-10,10), 100, math.random(-10,10))
		end
		
	end
end)
while wait(60*30) do
	if count > 1000 then
		local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
		if owner then
			game.PointsService:AwardPoints(owner.userId,400)
			game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+400RP",Color3.new(0.4,0.7,1),2,245520987)
		end	
		local chance = math.random(1,7)
		if chance > 5 then
			owner.Clovers.Value = owner.Clovers.Value + 1
			game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+1 Lucky Clover",Color3.new(0.3, 1, 0.4),3,245520987)
		else
			owner.Crates.Regular.Value = owner.Crates.Regular.Value + 1
			game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+1 Regular Box",Color3.new(1, 17/25, 8/25),3,131144461)	
		end
	end
	count = 0
end