script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Beehive") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Beehive"
			hit.Cash.Value = math.ceil((hit.Cash.Value + 10000) * 3.5)
			hit.Reflectance = hit.Reflectance + 0.2
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Neon orange")
		end
	end
end)