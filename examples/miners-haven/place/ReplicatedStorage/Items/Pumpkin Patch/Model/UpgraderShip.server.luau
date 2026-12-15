script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("PumpkinPatch") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="PumpkinPatch"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.04
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright orange")
		end
	end
end)