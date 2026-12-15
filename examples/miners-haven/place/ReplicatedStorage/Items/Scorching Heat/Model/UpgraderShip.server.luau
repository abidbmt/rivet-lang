script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Scorched") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Scorched"

					
			if hit:FindFirstChild("Fire") then
				hit.Cash.Value = math.floor(hit.Cash.Value * 2)
				hit.Reflectance = hit.Reflectance + 0.05
			elseif hit.Material == Enum.Material.Ice then
				hit.Cash.Value = math.ceil(hit.Cash.Value * 6)
				hit.Reflectance = hit.Reflectance + 0.15
				script.Parent.Upgrade.Color = Color3.new(0.7,0.7,1)
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Light orange")
			elseif hit.Material == Enum.Material.DiamondPlate then
				hit.Cash.Value = math.ceil(hit.Cash.Value * 5)
				hit.Relfectance = hit.Reflectance + 0.12
			else
				hit.Cash.Value = math.ceil(hit.Cash.Value * 4)
				hit.Reflectance = hit.Reflectance + 0.1
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Light orange")
		end
	end
end)