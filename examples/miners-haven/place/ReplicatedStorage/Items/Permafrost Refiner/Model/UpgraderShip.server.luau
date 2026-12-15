script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("PermaFrost") == nil then
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "PermaFrost"
			hit.Cash.Value = math.floor(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.07
			hit.Material = Enum.Material.Ice
			hit.BrickColor =  BrickColor.new("Pastel blue")
			hit.Name = "Iced"
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Pastel blue")
		end
	end
end)