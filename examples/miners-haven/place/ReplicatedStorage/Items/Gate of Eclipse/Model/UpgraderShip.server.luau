script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		hit.Reflectance = hit.Reflectance + 0.5
		local Value = math.random(1,20)
		if Value == 1 then
			hit.Cash.Value = hit.Cash.Value * 6.4
		elseif Value == 2 then
			hit.Cash.Value = hit.Cash.Value + 1000000000000000
		elseif Value == 3 then
			local Explode = Instance.new("Explosion")
			Explode.Position = hit.Position
			Explode.Parent = workspace
			Explode.BlastRadius = Explode.BlastRadius * 1.5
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
			hit.Cash.Value = -1000
		elseif Value == 5 then
			hit.Velocity = Vector3.new(math.random(-300,300),math.random(-300,300),math.random(-300,300))
			hit.Cash.Value = hit.Cash.Value * 3.2
		elseif Value == 6 then
			hit.Cash.Value = hit.Cash.Value * 11
			local Sparkles = Instance.new("Sparkles",hit)
			Sparkles.SparkleColor = Color3.new(1,1,1)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Hot pink")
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
			hit.Cash.Value = hit.Cash.Value * 2.8
		end
	end
end)