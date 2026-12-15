script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value < 100 then
			hit.Cash.Value = hit.Cash.Value + 250
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value < 1000 then
			hit.Cash.Value = hit.Cash.Value + 1000
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value < 10000 then
			hit.Cash.Value = hit.Cash.Value + 7500
			hit.Reflectance = hit.Reflectance + 0.08
		elseif hit.Cash.Value < 15000 then
			hit.Cash.Value = hit.Cash.Value + 10000
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value < 25000 then
			hit.Cash.Value = hit.Cash.Value + 15000
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value < 50000 then
			hit.Cash.Value = hit.Cash.Value + 25000
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value < 100000 then
			hit.Cash.Value = hit.Cash.Value + 40000
			hit.Reflectance = hit.Reflectance + 0.05
		else
			hit.Cash.Value = hit.Cash.Value + 50000
			hit.Reflectance = hit.Reflectance + 0.05
		end
	end
end)