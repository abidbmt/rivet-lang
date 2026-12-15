script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Recliner") then
			if hit.Recliner.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 1.5
				hit.Reflectance = hit.Reflectance + 0.06
				hit.Recliner.Value = hit.Recliner.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Bright blueish green")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "Recliner"
				hit.Cash.Value = hit.Cash.Value * 1.5
				hit.Reflectance = hit.Reflectance + 0.06
				hit.Recliner.Value = hit.Recliner.Value + 1
		end
	end
end)