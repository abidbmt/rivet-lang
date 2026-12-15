script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Steamed") == nil then
			if hit.Reflectance <= 0 then
				hit.Cash.Value = hit.Cash.Value * 3
			end
			hit.Cash.Value = hit.Cash.Value * 2
			local tag = Instance.new("IntValue")
			tag.Name = "Steamed"
			tag.Value = 1
			tag.Parent = hit
		elseif hit.Steamed.Value < 4 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.6)
			hit.Steamed.Value = hit.Steamed.Value + 1
		else
			script.Parent.Upgrade.Error:Play()
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgradetop.BrickColor = BrickColor.new("Black")
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright bluish green")
			script.Parent.Upgradetop.BrickColor = BrickColor.new("Bright bluish green")
		end
		--[[
		hit.Cash.Value = hit.Cash.Value + 9
		hit.Reflectance = hit.Reflectance + 0.05
		]]
	end
end)