script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("CataStar") == nil then
			local tag = Instance.new("BoolValue")
			tag.Name = "CataStar"
			tag.Parent = hit
			
			local multi = 5
			if hit:FindFirstChild("NovaStar") then
				multi = multi * 4
			end			
			
			hit.Cash.Value = math.floor(hit.Cash.Value * multi)			
			
			--hit.Cash.Value = math.ceil(hit.Cash.Value * 5)
			
			hit.Reflectance = hit.Reflectance + 0.1
		elseif hit.Cash.Value <= 10^60 then
			
			local multi = 1.6
			if hit:FindFirstChild("NovaStar") then
				multi = multi * 3
			end		
			
				if hit.Cash.Value >= 10^55 then
					multi = 1 + (multi - 1) * 0.1
				elseif hit.Cash.Value >= 10^50 then
					multi = 1 + (multi - 1) * 0.25
				elseif hit.Cash.Value >= 10^40 then
					multi = 1 + (multi - 1) * 0.5
				end		
			
			hit.Cash.Value = math.floor(hit.Cash.Value * multi)			
			
			hit.Reflectance = hit.Reflectance + 0.045
			if hit:FindFirstChild("Fire") == nil then
				local fire = Instance.new("Fire",hit)
				fire.Heat = 17
				fire.Color = Color3.new(236/255,56/255,32/255)
				fire.SecondaryColor = Color3.new(139/255,35/255,28/255)
				wait(3)
				if fire ~= nil and fire.Parent == hit then
					hit:Destroy()
				end
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright red")
		end
	end
end)