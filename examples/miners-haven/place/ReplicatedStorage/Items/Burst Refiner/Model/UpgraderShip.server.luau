local charge = 0
script.Parent.Charge.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("BurstRef") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="BurstRef"
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.1)
			charge = charge + 1
			if charge >= 11 then
				charge = 0
				script.Parent.Charge.Material = Enum.Material.Neon
				script.Parent.Charge.Transparency = 0.4
				hit.Cash.Value = math.floor(hit.Cash.Value * 500)
				hit.Reflectance = 0.2 + hit.Reflectance * 2
				hit.BrickColor = BrickColor.new("Bright red")
				hit.Material = Enum.Material.Neon
				hit.Transparency = 0
				wait(0.1)
				script.Parent.Charge.Material = Enum.Material.SmoothPlastic
				script.Parent.Charge.Transparency = 0.7
			end
			script.Parent.Upgrade.Transparency = 1 - charge/10
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright red")
		end
	end
end)