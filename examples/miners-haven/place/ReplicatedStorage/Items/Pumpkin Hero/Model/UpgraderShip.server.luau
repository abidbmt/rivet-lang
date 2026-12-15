script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("PumpkinHero") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="PumpkinHero"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2) + 1000
			hit.Reflectance = hit.Reflectance + 0.04
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Reddish brown")
		end
	end
end)