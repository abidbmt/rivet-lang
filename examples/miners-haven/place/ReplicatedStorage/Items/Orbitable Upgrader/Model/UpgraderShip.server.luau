script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Orby") then
			if hit.Orby.Value <= 3 then
				hit.Cash.Value = hit.Cash.Value * 1.4
				hit.Reflectance = hit.Reflectance + 0.05
				hit.Orby.Value = hit.Orby.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "Orby"
				hit.Cash.Value = hit.Cash.Value * 1.4
				hit.Reflectance = hit.Reflectance + 0.05
				hit.Orby.Value = hit.Orby.Value + 1
		end
	end
end)