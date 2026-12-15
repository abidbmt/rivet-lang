script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 300000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 4)
			hit.Reflectance = hit.Reflectance + 0.08
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
		end
	end
end)