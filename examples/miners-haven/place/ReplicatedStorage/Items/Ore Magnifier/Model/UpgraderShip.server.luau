script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Reflectance <= 0 and hit:FindFirstChild("BlueUpgrade") == nil then
			hit.Cash.Value = math.floor(hit.Cash.Value * 5)
			hit.Reflectance = hit.Reflectance + 0.08
			local tag = Instance.new("BoolValue")
			tag.Name = "BlueUpgrade"
			tag.Parent = hit
		
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really blue")
		end
	end
end)