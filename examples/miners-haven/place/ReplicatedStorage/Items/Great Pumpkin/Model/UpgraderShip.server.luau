script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("GreatPumpkin") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="GreatPumpkin"
			
			local multi = 3
			
			if hit:FindFirstChild("PumpkinHero") then
				multi = multi * 2
			end
			
			if hit:FindFirstChild("PumpkinPatch") then
				multi = multi * 2
			end
			
			if hit.Name == "SpookDemon-66,666" or hit.Name == "SpookLord-95,000" or hit.Name == "Spookmaster-5000" or hit.Name == "Hades' Fang" or hit.Name == "Nightmare" then
				multi = multi * 10
			end
			
			hit.Cash.Value = math.floor(hit.Cash.Value * multi)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
		end
	end
end)