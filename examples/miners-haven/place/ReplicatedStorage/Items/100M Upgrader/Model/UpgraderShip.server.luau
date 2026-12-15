script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("100M") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="100M"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Gold")
		end
	end
end)