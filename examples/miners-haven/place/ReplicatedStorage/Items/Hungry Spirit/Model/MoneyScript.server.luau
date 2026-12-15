local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 170 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,100)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+100RP",Color3.new(0.4,0.7,1),2,245520987)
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
			
			local Multi = 50
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
				
				if cash and hit.Cash.Value > -10000 then
					
					if hit.Reflectance <= -0.5 then
						Multi = Multi * 1000000000000
					elseif hit.Reflectance <= -0.25 then
						Multi = Multi * 50000000000
					elseif hit.Reflectance <= -0.1 then
						Multi = Multi * 10000000000
					elseif hit.Reflectance <= 0 then
						Multi = Multi * 1000000000
					elseif hit.Reflectance >= 1 then
						Multi = Multi * 2
					elseif hit.Reflectance >= 2 then
						Multi = Multi * 3
					end
					
					if hit:FindFirstChild("Fire") then
						Multi = Multi * 2
					end	
					
					if hit.Transparency >= 1 then
						Multi = Multi * 5
					elseif hit.Transparency >= 0.8 then
						Multi = Multi * 3
					elseif hit.Transparency >= 0.5 then
						Multi = Multi * 2
					elseif hit.Transparency >= 0.3 then
						Multi = Multi * 1.5
					elseif hit.Transparency > 0 then
						Multi = Multi * 1.1
					end
		
					cash.Value = cash.Value + math.ceil(hit.Cash.Value * Multi)
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value * Multi))
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(0.4,1,0.6),1,298181829)
					
				end
			end
		end)
		hit:Destroy()
	end
end)
wait()
script.Parent.PlaySound.Sound:Play()
