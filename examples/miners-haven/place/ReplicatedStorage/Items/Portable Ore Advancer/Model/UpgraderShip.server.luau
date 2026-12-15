script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Porty") then
			if hit.Porty.Value <= 30 then
				hit.Cash.Value = hit.Cash.Value * 1.05
				hit.Reflectance = hit.Reflectance + 0.03
				hit.Porty.Value = hit.Porty.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Royal purple")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "Porty"
			hit.Cash.Value = hit.Cash.Value * 1.05
			hit.Reflectance = hit.Reflectance + 0.03
			hit.Porty.Value = hit.Porty.Value + 1			
		end
	end
end)