local count = 0

local parts = {}
for i,Child in pairs(script.Parent:GetChildren()) do
	if Child:IsA("BasePart") and Child.BrickColor == BrickColor.new("Crimson") then
		table.insert(parts,Child)
	end
end

function Dab()
	spawn(function()
		script.Parent.Dab.Sound:Play()
		script.Parent.Dab.Transparency = 0
		script.Parent.Arm.Transparency = 1
		for i,Child in pairs(parts) do
			Child.BrickColor = BrickColor.new("White")
		end
		wait(0.7)
		script.Parent.Arm.Transparency = 0
		script.Parent.Dab.Transparency = 1
		for i,Child in pairs(parts) do
			Child.BrickColor = BrickColor.new("Crimson")
		end
	end)
end

script.Parent.Lava.Touched:connect(function(hit)

		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 101 then
				count = 0
				local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
				if owner then
					game.PointsService:AwardPoints(owner.userId,2)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+2RP",Color3.new(0.4,0.7,1),2,245520987)
				end
			end
			script.Parent.Display.SurfaceGui.TextLabel.Text = count
			script.Parent.Display.SurfaceGui.TextLabel.TextTransparency = 1 - count/100
			script.Parent.Display.SurfaceGui.TextLabel.TextStrokeTransparency = 1 - count/400 
			local Dabbed = false
			if count == 100 then
				Dabbed = true

				for i=1,math.random(5,8) do
					local part = hit:Clone()
					part.Parent = hit.Parent
					part.CFrame = script.Parent.Staff.CFrame
					part.Velocity = Vector3.new(script.Parent.Staff.Rotation.X * math.random(1,10),math.random(0,30),script.Parent.Staff.Rotation.Z * math.random(1,10))
					part.Cash.Value = part.Cash.Value * 300
					part.Reflectance = part.Reflectance + 0.2
				end

				Dab()
	
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Tag"
			
			if Dabbed == false then
				hit.Material = "Slate"
				hit.BrickColor=BrickColor.new("Dark stone grey")
				wait(0.08)
				hit.BrickColor=BrickColor.new("Black")
				wait(0.08)
				hit.BrickColor=BrickColor.new("Really black")
				wait(0.08)
			else
				hit.Material = "Neon"
				hit.BrickColor=BrickColor.new("Dark stone grey")
				wait(0.08)
				hit.BrickColor=BrickColor.new("Medium stone grey")
				wait(0.08)
				hit.BrickColor=BrickColor.new("White")
				wait(0.08)				
			end
			local owner = game.Players:FindFirstChild(script.Parent.Parent.Parent.Owner.Value)
			
			if hit and hit:FindFirstChild("Cash") and owner then 
				local cash = game.ServerStorage.MoneyStorage:FindFirstChild(owner.Name)
			
				if cash and hit.Cash.Value > -10000 then
		
					local multi = 20
					local Color = Color3.new(0.9,0.2,0.1)
					local Duration = 1
					if Dabbed then
						multi = 300
						Color = Color3.new(1,1,1)
						Duration = 3
					end
					local moneymoneymoney = hit.Cash.Value*multi
					cash.Value = cash.Value + math.floor(moneymoneymoney)

					
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					local Money = MoneyLib.HandleMoney(moneymoneymoney)
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color,Duration,298181829)
					
				end
			end
		end)
		hit:Destroy()
	end
end)