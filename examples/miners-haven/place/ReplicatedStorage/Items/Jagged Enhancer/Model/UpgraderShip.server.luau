script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Reflectance <= 0.14 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 3.5)
			hit.Reflectance = hit.Reflectance + 0.07
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Dark blue")
		end
	end
end)