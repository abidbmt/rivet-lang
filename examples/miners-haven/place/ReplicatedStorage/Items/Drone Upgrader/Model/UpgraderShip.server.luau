script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Drone") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Drone"
			hit.Cash.Value = 10000 + math.floor(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.04
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Neon orange")
		end
	end
end)