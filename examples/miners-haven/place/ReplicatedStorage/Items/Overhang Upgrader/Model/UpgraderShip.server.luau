script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Overhang") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Overhang"
			hit.Cash.Value = 10000 + math.floor(hit.Cash.Value * 4)
			hit.Reflectance = hit.Reflectance + 0.1
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright orange")
		end
	end
end)