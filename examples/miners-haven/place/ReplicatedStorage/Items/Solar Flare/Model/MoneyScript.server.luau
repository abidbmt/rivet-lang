local Night = true
function check()
	if not game.ServerStorage.NightTime.Value == true then
		if Night then
			spawn(function()
				for i=1,10 do
					script.Parent.Upgrade.Transparency = script.Parent.Upgrade.Transparency + 0.05
					wait()
				end
			end)
		end

		Night = false
	else
		if not Night then
			spawn(function()
				for i=1,10 do
					script.Parent.Upgrade.Transparency = script.Parent.Upgrade.Transparency - 0.05
					wait()
				end
				script.Parent.Upgrade.Particle.Enabled = true
				script.Parent.Upgrade.PointLight.Enabled = true
			end)
		end
		Night = true

	end
	
	for i,v in pairs(script.Parent:GetChildren()) do
		if v:FindFirstChild("ParticleEmitter") then
			v.ParticleEmitter.Enabled = not Night
		end
		if v:FindFirstChild("PointLight") then
			v.PointLight.Enabled = not Night
		end
		if v:FindFirstChild("NightLight") then
			v.NightLight.Enabled = Night
		end
		if v.Name == "Sun" then
			v.Transparency = (Night and 1) or 0
		end
		if v.Name == "Center" then
			v.BrickColor = (Night and BrickColor.new("White")) or BrickColor.new("Bright yellow")
		end
		if v.Name == "Crystal" then
			v.BrickColor = (Night and BrickColor.new("Bright violet")) or BrickColor.new("New Yeller")
		end
		if v.Name == "Lava" or v.Name == "MiniLava" then
			v.BrickColor = (Night and BrickColor.new("Bright violet")) or BrickColor.new("New Yeller")
		end
	end		
end

check()
game.ServerStorage.NightTime.Changed:connect(check)

local count = 0
script.Parent.Lava.Touched:connect(function(hit)
		if hit:FindFirstChild("Cash") and hit:FindFirstChild("Tag") == nil and hit.Parent == workspace.DroppedParts:FindFirstChild(script.Parent.Parent.Parent.Name) then

		pcall(function()
			count = count + 1
			if count >= 90 then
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
				if cash and hit.Cash.Value > 0 then
				
					local Coeff = 25
					local Expo = 1
					
					if Night then
						Coeff = math.random(0,50)
						Expo = 1.05
					end

					cash.Value = cash.Value + math.ceil(hit.Cash.Value*Coeff)^Expo
											
					local MoneyLib = require(game.ReplicatedStorage.MoneyLib)
					
					local Money = MoneyLib.HandleMoney(math.ceil(hit.Cash.Value*Coeff))
					
					local Color = (Night and Color3.new(1,0.95,1)) or Color3.new(1,1,0)
					
					game.ServerStorage.Currency:Fire(owner,script.Parent.Lava,"+"..Money,Color,1,298181829)
					
				end
			end
		end)
		hit:Destroy()
	end
end)

