local function Eat()
	local Parts = workspace.DroppedParts[script.Parent.Parent.Parent.Name]:GetChildren()
	if #Parts > 20 then
		script.Parent.Lava.Chomp:Play()
		local Count = math.random(12,19)
		script.Parent.Power.Value = script.Parent.Power.Value + (Count * 2)
		for i,Ore in pairs(Parts) do
			Count = Count - 1
			if Ore and Ore.Parent then
				Ore:Destroy()
			end
			if Count == 0 then
				break
			end
		end
	else
		script.Parent.Lava.Weaken:Play()
		script.Parent.Power.Value = script.Parent.Power.Value - 50
	end
end

script.Parent.Power.Changed:connect(function()
	script.Parent.Lava.Smoke.Opacity = 0.1 + (script.Parent.Power.Value / 25000)
	if script.Parent.Power.Value > 25000 then
		script.Parent.Lava.Smoke.RiseVelocity = 5 + ((script.Parent.Power.Value - 25000) / 1500)
	end
	script.Parent.Lava.Smoke.RiseVelocity = 5
end)


local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 50 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,8)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+8RP",Color3.new(0.4,0.7,1),2,245520987)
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
					if hit.Reflectance < 0.01 then
						local Chance = math.random(1,6)
						if Chance == 4 then
							Eat()
						end
						script.Parent.Power.Value = script.Parent.Power.Value + 1
						cash.Value = cash.Value + math.floor(hit.Cash.Value * 700000000000 * script.Parent.Power.Value/100)
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(hit.Cash.Value * 700000000000 * script.Parent.Power.Value/100)
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,1,0.2),1,298181829)
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

