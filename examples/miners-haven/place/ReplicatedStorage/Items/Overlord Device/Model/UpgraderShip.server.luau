script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Overlord") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Overlord"
			hit.Cash.Value = math.floor(hit.Cash.Value * 10)
			hit.Reflectance = hit.Reflectance + 1
		else
			script.Parent.FakeUpgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.FakeUpgrade.BrickColor = BrickColor.new("Deep orange")
		end
	end
end)