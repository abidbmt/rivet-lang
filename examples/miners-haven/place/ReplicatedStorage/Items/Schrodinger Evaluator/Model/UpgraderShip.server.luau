script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		hit.Reflectance = hit.Reflectance + 0.3
		local Value = math.random(1,20)
		if Value == 1 then
			hit.Cash.Value = hit.Cash.Value * 3.2
		elseif Value == 2 then
			hit.Cash.Value = hit.Cash.Value + 1000000000
		elseif Value == 3 then
			local Explode = Instance.new("Explosion")
			Explode.Position = hit.Position
			Explode.Parent = workspace
			Explode.BlastRadius = Explode.BlastRadius * 0.6
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Really red")
				end
			end
			wait(0.2)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Really blue")
				end
			end
		elseif Value == 4 then
			hit.Cash.Value = 1
		elseif Value == 5 then
			hit.Velocity = Vector3.new(math.random(-300,300),math.random(-300,300),math.random(-300,300))
			hit.Cash.Value = hit.Cash.Value * 2.2
		elseif Value == 6 then
			hit.Cash.Value = hit.Cash.Value * 6
			Instance.new("Sparkles",hit)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("New Yeller")
				end
			end
			wait(0.2)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Really blue")
				end
			end
		elseif Value < 12 then
			hit:Destroy()
		else
			hit.Cash.Value = hit.Cash.Value * 2.1
		end
	end
end)