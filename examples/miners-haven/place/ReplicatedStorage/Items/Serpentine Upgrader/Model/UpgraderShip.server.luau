script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
			
		if hit.Cash.Value <= 10000000000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.40)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()

			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Olivine")

		end
	end
end)