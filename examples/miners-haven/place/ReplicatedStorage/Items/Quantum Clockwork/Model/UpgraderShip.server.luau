script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("OverClocked") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="OverClocked"
			hit.Cash.Value = math.ceil(hit.Cash.Value * 4.5)
			hit.Reflectance = hit.Reflectance + 0.06
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
		end
	end
end)

script.Parent.Upgrade2.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Clockwork") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Clockwork"
			hit.Cash.Value = math.floor(hit.Cash.Value * 5.5)
			hit.Reflectance = hit.Reflectance + 0.06
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
		end
	end
end)