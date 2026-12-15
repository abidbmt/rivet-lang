script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 2500000 then
			if hit.Reflectance >= 2 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 3.2)
				hit.Reflectance = hit.Reflectance + 0.15
			elseif hit.Reflectance >= 1 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 2.4)
				hit.Reflectance = hit.Reflectance + 0.1
			elseif hit.Reflectance >= 0.35 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.75)
				hit.Reflectance = hit.Reflectance + 0.07
			else
				hit.Cash.Value = math.floor(hit.Cash.Value * 1.6)
				hit.Reflectance = hit.Reflectance + 0.04
			end
		elseif hit:FindFirstChild("Endpoint") == nil and hit.Reflectance >= 1.5 then
			local tag = Instance.new("BoolValue")
			tag.Name = "Endpoint"
			tag.Parent = hit
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.8)
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Medium blue")
		end
	end
end)