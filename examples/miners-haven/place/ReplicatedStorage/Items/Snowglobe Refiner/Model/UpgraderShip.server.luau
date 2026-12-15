script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("snowglobe") then
			if hit.snowglobe.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 1.5
				hit.Reflectance = hit.Reflectance + 0.05
				hit.snowglobe.Value = hit.snowglobe.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Toothpaste")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "snowglobe"
				hit.Cash.Value = hit.Cash.Value * 2.5
				hit.Reflectance = hit.Reflectance + 0.07
				hit.snowglobe.Value = hit.snowglobe.Value + 1
		end
	end
end)