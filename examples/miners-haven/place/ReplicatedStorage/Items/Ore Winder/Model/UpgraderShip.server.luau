script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Winder") then
			if hit.Winder.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 3
				hit.Reflectance = hit.Reflectance + 0.1
				hit.Winder.Value = hit.Winder.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Bright green")
			end
		else
			local tag = Instance.new("IntValue")
			tag.Name = "Winder"
			
			hit.Cash.Value = hit.Cash.Value * 3
			hit.Reflectance = hit.Reflectance + 0.1
			
			
			tag.Parent = hit
			tag.Value = 1
		end
		
	end
end)