script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		
		local Tag = Instance.new("BoolValue")
		Tag.Name = "Aether"
		Tag.Parent = hit
		
		script.Parent.Block.BrickColor = BrickColor.new("Black")
		script.Parent.Block.Transparency = 0
		script.Parent.Block.CanCollide = true
		
		hit.Reflectance = hit.Reflectance + 1
		local Value = math.random(1,20)
		if Value == 1 then
			hit.Cash.Value = hit.Cash.Value * 9
		elseif Value == 2 then
			hit.Cash.Value = hit.Cash.Value + 100000000000000
		elseif Value == 3 then
			local Explode = Instance.new("Explosion")
			Explode.Position = hit.Position
			Explode.Parent = workspace
			Explode.BlastRadius = Explode.BlastRadius * 1.4
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Really red")
				end
			end
			wait(0.2)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Teal")
				end
			end
		elseif Value == 4 then
			hit.Cash.Value = -1000
		elseif Value == 5 then
			hit.Velocity = Vector3.new(math.random(-300,300),math.random(-300,300),math.random(-300,300))
			hit.Cash.Value = hit.Cash.Value * 7
		elseif Value == 6 then
			hit.Cash.Value = hit.Cash.Value * 20
			local Sparkles = Instance.new("Sparkles",hit)
			Sparkles.SparkleColor = Color3.new(1,0,0)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Hot pink")
				end
			end
			wait(0.2)
			for i,v in pairs(script.Parent:GetChildren()) do
				if v.Name == "Special" and v:IsA("BasePart") then
					v.BrickColor = BrickColor.new("Teal")
				end
			end
		elseif Value < 12 then
			hit:Destroy()
		else
			hit.Cash.Value = hit.Cash.Value * 4.2
		end
		
		wait(1)
		script.Parent.Block.BrickColor = BrickColor.new("Bright bluish green")
		script.Parent.Block.Transparency = 0.75
		script.Parent.Block.CanCollide = false
		
	end
end)