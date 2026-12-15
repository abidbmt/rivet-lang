script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 5000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.5)
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value < 10000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.2)
			hit.Reflectance = hit.Reflectance + 0.02	
		elseif hit.Cash.Value < 15000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.05)
			hit.Reflectance = hit.Reflectance + 0.005
		elseif hit.Cash.Value < 50000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.01)
			hit.Reflectance = hit.Reflectance + 0.001								
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.BrickColor = BrickColor.new("New Yeller")
		end
	end
end)