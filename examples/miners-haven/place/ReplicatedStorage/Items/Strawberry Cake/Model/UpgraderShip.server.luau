script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Birthday2") == nil then
			
 			hit.Cash.Value = math.floor(hit.Cash.Value * 10)
			hit.Reflectance = hit.Reflectance + 0.3
			
			hit.BrickColor = BrickColor.new("Pink")
			local BirthdayCake = Instance.new("ObjectValue")
			BirthdayCake.Parent = hit
			BirthdayCake.Name = "Birthday2"			
			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Pink")
		end
	end
end)

