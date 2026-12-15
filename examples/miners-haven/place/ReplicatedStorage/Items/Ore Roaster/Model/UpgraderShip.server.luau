script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Fire") then
			if hit:FindFirstChild("Roaster") then
				if hit.Roaster.Value <= 5 then
					hit.Cash.Value = hit.Cash.Value * (2 - (hit.Roaster.Value / 5))
					hit.Reflectance = hit.Reflectance + 0.05
					hit.Roaster.Value = hit.Roaster.Value + 1
				else
					script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
					script.Parent.Upgrade.Error:Play()
					wait(0.1)
					script.Parent.Upgrade.BrickColor = BrickColor.new("Deep orange")
				end
			else
				local tag = Instance.new("IntValue")
				tag.Name = "Roaster"
				hit.Cash.Value = hit.Cash.Value * 2
				hit.Reflectance = hit.Reflectance + 0.05
				tag.Parent = hit
				hit.Roaster.Value = hit.Roaster.Value + 1
				
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Deep orange")			
		end
	end
end)