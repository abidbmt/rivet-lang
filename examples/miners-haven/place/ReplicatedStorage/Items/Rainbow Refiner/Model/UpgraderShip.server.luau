script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Cloveredd") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Cloveredd"
			hit.Cash.Value = math.floor(hit.Cash.Value * 4)
			hit.Reflectance = hit.Reflectance + 0.07
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Shamrock")
		end
	end
end)