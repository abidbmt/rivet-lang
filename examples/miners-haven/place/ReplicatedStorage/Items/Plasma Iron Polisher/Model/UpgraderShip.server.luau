local value = 9
script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		value = value + 1
		if value >= 10 then
			if hit:FindFirstChild("Plasma") == nil then
				hit.Cash.Value = hit.Cash.Value * 4
				hit.Reflectance = hit.Reflectance + 0.05
				value = 0
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				local tag = Instance.new("BoolValue",hit)
				tag.Name = "Plasma"
			else
				script.Parent.Upgrade.Error:Play()
			end
		elseif value == 9 then
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
		end
	end
end)