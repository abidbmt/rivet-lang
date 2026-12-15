script.Parent.Upgrade.Touched:connect(function(hit)
	if true then
		if hit:FindFirstChild("Condense") then
			if hit.Condense.Value <= 3 and hit:FindFirstChild("Fire") then
				hit.Cash.Value = hit.Cash.Value * 2
				hit.Reflectance = hit.Reflectance + 0.1
				hit.Condense.Value = hit.Condense.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Bright blue")
			end
		elseif hit:FindFirstChild("Fire") then
			local tag = Instance.new("IntValue",hit)
			tag.Name = "Condense"
			hit.Cash.Value = (hit.Cash.Value * 3) + 10000
			hit.Reflectance = hit.Reflectance + 0.1
			hit.Condense.Value = hit.Condense.Value + 1
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright blue")			
		end
	end
end)