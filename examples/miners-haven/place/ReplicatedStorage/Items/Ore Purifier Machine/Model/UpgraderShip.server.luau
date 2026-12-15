script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		hit.Cash.Value = hit.Cash.Value + 9
		if hit.Cash.Value < 1000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.10)
		end
		hit.Reflectance = hit.Reflectance + 0.05
	end
end)