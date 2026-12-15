local function colorscan(color)
	for i,Part in pairs(script.Parent:GetChildren()) do
		if Part:IsA("BasePart") and Part.Name == "Lava" or Part.Name == "MiniLava" or Part.Name == "Switch" then
			Part.BrickColor = color
		end
	end
end


game.ReplicatedStorage.Click.OnServerEvent:connect(function(Player,Target)
	if Target.Parent == script.Parent then
		if Target.BrickColor == BrickColor.new("Lime green") then

			Target.BrickColor = BrickColor.new("Black")
			script.Parent.Count.Value = script.Parent.Count.Value + 1
			wait(0.2)

			Target.BrickColor = BrickColor.new("Lime green")
		end
	end
end)


local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			local Activated = script.Parent.Count.Value > 0
			if Activated then
				count = count + 1 -- double for active
			end
			if count >= 80 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,5)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+5RP",Color3.new(0.4,0.7,1),2,245520987)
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
					
					local Multi = 20
					local Color = Color3.new(0.5,0.6,1)
					if not Activated then
						Multi = 1
						Color = Color3.new(0.6,0.6,0.6)
					end
					

					
					cash.Value = cash.Value + math.ceil(hit.Cash.Value*Multi)
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(hit.Cash.Value*Multi)					
					
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color,1,298181829)
				end
			end
		end)
		hit:Destroy()
	end
end)


while true do
	if script.Parent.Count.Value > 0 then
		if script.Parent.Lava.BrickColor == BrickColor.new("Black") then
			colorscan(BrickColor.new("Pastel Blue"))
		end
		wait(1)
		script.Parent.Count.Value = script.Parent.Count.Value - 1
	else
		if script.Parent.Lava.BrickColor ~= BrickColor.new("Black") then
			colorscan(BrickColor.new("Black"))
		end
		wait(1)
	end
end