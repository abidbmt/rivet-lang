script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		hit.Cash.Value = hit.Cash.Value + 5000
		hit.Reflectance = hit.Reflectance + 0.09
		if hit:FindFirstChild("Fire") == nil then
			local fire = Instance.new("Fire",hit)
			wait(5)
			if fire ~= nil and fire.Parent == hit then
				hit:Destroy()
			end
		end

	end
end)