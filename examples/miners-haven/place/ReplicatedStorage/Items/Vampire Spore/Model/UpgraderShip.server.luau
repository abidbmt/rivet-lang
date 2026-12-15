local charge = 0

script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		
		if charge >= 100 then		
		
			if hit:FindFirstChild("Vampire") == nil then
				charge = 0
				local tag=Instance.new("BoolValue",hit)
				tag.Name="Vampire"
				hit.Cash.Value = math.floor(hit.Cash.Value * 5000)
				hit.Reflectance = hit.Reflectance + 2
				hit.BrickColor = BrickColor.new("Dark red")
				hit.Transparency = 0
				hit.Material = Enum.Material.Neon
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Dark red")
			end
		else
			if hit.Cash.Value > 2 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 0.5)
				charge = charge + 1
			end
		end
	end
end)