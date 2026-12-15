script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("SantaS2") == nil then
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "SantaS2"
			local Multi = 3
			if hit:FindFirstChild("SantaS") ~= nil then
				Multi = 4
			end
			hit.Cash.Value = math.floor(hit.Cash.Value * Multi)
			hit.Reflectance = hit.Reflectance + 0.07
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Daisy orange")
		end
	end
end)