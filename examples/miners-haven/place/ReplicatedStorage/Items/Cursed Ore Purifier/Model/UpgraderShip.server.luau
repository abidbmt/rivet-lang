script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		hit.Cash.Value = hit.Cash.Value + 40000
		hit.Reflectance = hit.Reflectance + 0.09
	end
end)