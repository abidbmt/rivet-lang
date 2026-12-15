script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("MoltenForge") == nil then
			
			local tag=Instance.new("BoolValue",hit)
			tag.Name="MoltenForge"
			hit.Cash.Value = math.floor(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.05
			
			local col = hit.BrickColor			
			

			--local ini = hit.Density
			--[[
			hit.Density = 0.1 -- Exposed to explosions while cooling
			local fric = hit.Friction
			hit.Friction = 0
			]]
			local Prop = hit.CustomPhysicalProperties
			if Prop == nil then
				Prop = PhysicalProperties.new(hit.Material)
			end
			local New = PhysicalProperties.new(0.1,0,Prop.Elasticity)
			hit.CustomPhysicalProperties = New
			
			
			
			hit.Material = Enum.Material.Neon
			hit.BrickColor = BrickColor.new("Neon orange")			
			
			wait(math.random(50,100)/75) -- Random wait
			
			if hit and hit.Parent ~= nil then
				-- check that part still exists
				
				hit.Material = Enum.Material.DiamondPlate
				hit.BrickColor = BrickColor.new("Smoky grey")
				hit.Cash.Value = math.floor(hit.Cash.Value * 2)
				hit.Reflectance = hit.Reflectance + 0.05
				--[[
				hit.Density = ini * 2.5 -- Double density to prevent explosions 	
				hit.Friction = fric	]]
				local Final = PhysicalProperties.new(Prop.Density * 2.5,Prop.Friction,Prop.Elasticity)
				hit.CustomPhysicalProperties = Final
					
				hit.BrickColor = col	
			end
			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
		end
	end
end)