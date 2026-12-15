script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("PortyMac") then
			if hit.PortyMac.Value <= 6 and hit.Cash.Value < 10^18 then
				hit.Cash.Value = hit.Cash.Value * 1.80
				hit.Reflectance = hit.Reflectance + 0.05
				hit.PortyMac.Value = hit.PortyMac.Value + 1
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Sea green")
			end
		else
			local tag = Instance.new("IntValue",hit)
			tag.Name = "PortyMac"
			hit.Cash.Value = hit.Cash.Value * 1.80
			hit.Reflectance = hit.Reflectance + 0.05
			hit.PortyMac.Value = hit.PortyMac.Value + 1	
		end
	end
end)