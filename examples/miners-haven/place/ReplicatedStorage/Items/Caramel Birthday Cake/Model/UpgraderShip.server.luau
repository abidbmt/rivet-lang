script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Birthday3") == nil then
			
 			hit.Cash.Value = math.floor(hit.Cash.Value * 15)
			hit.Reflectance = hit.Reflectance + 0.3
			
		
			local BirthdayCake = Instance.new("ObjectValue")
			BirthdayCake.Parent = hit
			BirthdayCake.Name = "Birthday3"			
			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.15)
			script.Parent.Upgrade.Color = Color3.new(170, 85, 0)
		end
	end
end)

