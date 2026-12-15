script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 1000000 then
			hit.Cash.Value = 1000 + math.ceil(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.5
		elseif hit:FindFirstChild("SatelliteBeam") == nil then
			local Tag = Instance.new("BoolValue")
			Tag.Name = "SatelliteBeam"
			Tag.Parent = hit
			hit.Cash.Value = math.floor(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.7
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		end
	end
end)