script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 5000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.75)
			hit.Reflectance = hit.Reflectance + 0.04
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright orange")
		end
	end
end)