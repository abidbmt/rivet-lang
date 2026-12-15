script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		hit.Cash.Value = hit.Cash.Value + 10
		hit.Reflectance = hit.Reflectance + 0.05
	end
end)