function Update()
	local Enabled = script.Parent.Activated.Value
	for i, Child in pairs(script.Parent:GetChildren()) do
		if Child.Name == "Fire" and Child:FindFirstChild("Fire") then
			Child.Fire.Enabled = Enabled
		elseif Child.Name == "ChangeColor" then
			if Enabled then
				Child.BrickColor = BrickColor.new("Bright violet")
			else
				Child.BrickColor = BrickColor.new("Black")
			end
		end
		script.Parent.FirePart.Flames.Enabled = Enabled
	end
end

local Charge = 0

Update()
script.Parent.Activated.Changed:connect(Update)

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") and script.Parent.Activated.Value then
		hit.Cash.Value = hit.Cash.Value * 8
		hit.Reflectance = hit.Reflectance + 0.15
		local chance = math.random(1,10)
		if chance >=9 then -- One in five chance
			script.Parent.FirePart.Error:Play()
			script.Parent.FirePart.Explode:Play() -- Too much???
			script.Parent.FirePart.Roar:Play()
			
			local Explode = Instance.new("Explosion",workspace)
			Explode.Position = hit.Position
			Explode.BlastPressure = Explode.BlastPressure * 5
			Explode.BlastRadius = Explode.BlastRadius * 1.2
			wait()
			if chance == 10 then
				hit:Destroy()
			end
		else
			if hit:FindFirstChild("Fire") == nil then
				local fire = script.Parent.FirePart.Flames:Clone()
				fire.Enabled = true
				fire.Name = "Fire"
				fire.Parent = hit
				wait(2)
				if fire ~= nil and fire.Parent == hit then
					hit:Destroy()
				end
			end
		end
	end
end)

local DB = true
game.ReplicatedStorage.RemoteDrop.OnServerEvent:connect(function(player)
	if player.ActiveTycoon.Value == script.Parent.Parent.Parent and DB then
		DB = false
		Charge = Charge + 1
		script.Parent.Activated.Value = true
		wait(0.1)
		DB = true
	end
end)

while script.Parent ~= nil and script.Parent.Parent ~= nil do
	wait(2)
	if Charge > 0 then
		Charge = Charge - 1
	else
		script.Parent.Activated.Value = false
	end
end