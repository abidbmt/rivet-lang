script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Twitch") == nil then
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Twitch"
			hit.Cash.Value = hit.Cash.Value * 1.6
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Royal purple")
		end
	end
end)