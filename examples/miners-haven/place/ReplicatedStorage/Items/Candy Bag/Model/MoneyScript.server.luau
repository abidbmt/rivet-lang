wait(1)
local count = 0
local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
if owner and owner ~= nil then
	owner.Pumpkins.Changed:connect(function()
		script.Parent.Screen.SurfaceGui.TextLabel.Text = owner.Pumpkins.Value
	end)
	script.Parent.Screen.SurfaceGui.TextLabel.Text = owner.Pumpkins.Value
end
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 3
			if count >= 170 then
				count = 0
				
				if owner and owner ~= nil then
					game.PointsService:AwardPoints(owner.userId,50)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+50RP",Color3.new(0.4,0.7,1),2,245520987)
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
					if hit.Reflectance < 0.05 then

						local Multi = 50000 * (owner.Pumpkins.Value + 1) * (owner.Rebirths.Value + 1)
						
						cash.Value = cash.Value + math.floor(hit.Cash.Value * Multi)
						
						local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
						local Money = MoneyLib.HandleMoney(hit.Cash.Value*Multi)
						game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color3.new(1,0.7,0.3),1,298181829)
					end
				end
			end
		end)
		hit:Destroy()
	end
end)

