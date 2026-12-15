script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("OverClocked") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="OverClocked"
			hit.Cash.Value = math.floor(hit.Cash.Value * 7)
			hit.Reflectance = hit.Reflectance + 0.09
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
		end
	end
end)