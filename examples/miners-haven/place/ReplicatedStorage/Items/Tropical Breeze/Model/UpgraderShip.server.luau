script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("TropicBreeze") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="TropicBreeze"
			hit.Cash.Value = math.floor(hit.Cash.Value * 6)
			hit.Reflectance = hit.Reflectance + 0.3
		else
			script.Parent.FakeUpgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.FakeUpgrade.BrickColor = BrickColor.new("Moss")
		end
	end
end)