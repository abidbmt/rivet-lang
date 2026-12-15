script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 4000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.8)
			hit.Reflectance = hit.Reflectance + 0.07
		elseif hit.Cash.Value <= 10000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.4)
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value <= 500000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.2)
			hit.Reflectance = hit.Reflectance + 0.03
		elseif hit.Cash.Value <= 1000000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.05)
			hit.Reflectance = hit.Reflectance + 0.01						
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Institutional white")
		end
	end
end)