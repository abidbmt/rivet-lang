script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("ChristmasPast") == nil then
			local Tag = Instance.new("BoolValue")
			Tag.Name = "ChristmasPast"
			Tag.Parent = hit
			if hit.Cash.Value > 500 then
				hit.Cash.Value = math.ceil(hit.Cash.Value * 2.45)
				hit.Reflectance = hit.Reflectance + 0.1
			elseif hit.Cash.Value > 10 then
				hit.Cash.Value = math.ceil(hit.Cash.Value * 1000)
				hit.Reflectance = hit.Reflectance + 0.5
			else
				hit.Cash.Value = math.ceil(hit.Cash.Value * 10000)
				hit.Reflectance = hit.Reflectance + 1								
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright violet")
		end
	end
end)