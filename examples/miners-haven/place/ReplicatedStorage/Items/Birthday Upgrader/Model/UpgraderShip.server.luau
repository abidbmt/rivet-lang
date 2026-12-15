script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Bday") == nil and hit.Cash.Value <= 1000000000000 then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Bday"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.5)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
		end
	end
end)