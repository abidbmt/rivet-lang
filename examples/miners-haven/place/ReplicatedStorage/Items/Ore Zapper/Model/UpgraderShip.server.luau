script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Zappy") then
			if hit.Zappy.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 1.25
				hit.Reflectance = hit.Reflectance + 0.05
				hit.Zappy.Value = hit.Zappy.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "Zappy"
			hit.Cash.Value = hit.Cash.Value * 1.25
			hit.Reflectance = hit.Reflectance + 0.05
			hit.Zappy.Value = hit.Zappy.Value + 1
		end
	end
end)