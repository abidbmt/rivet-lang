script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		
		if hit.Size.x > 1.3 then
			local fire = Instance.new("Fire",hit)
			fire.Size = 1
			wait(3)
			if hit ~= nil and hit.Parent ~= nil and hit:FindFirstChild("Fire") ~= nil then
				hit:Destroy()
			end
		end		
		
		if hit.Cash.Value <= 500000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.4)
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Cash.Value <= 5000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.15)
			hit.Reflectance = hit.Reflectance + 0.02
		elseif hit.Cash.Value <= 100000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.05)
			hit.Reflectance = hit.Reflectance + 0.01			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Deep orange")
		end
	end
end)