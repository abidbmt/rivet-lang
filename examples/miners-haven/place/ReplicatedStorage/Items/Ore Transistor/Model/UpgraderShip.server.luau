script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 10^30 and hit.Cash.Value >= 10^24 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.45)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.BrickColor = BrickColor.new("White")
		end
	end
end)