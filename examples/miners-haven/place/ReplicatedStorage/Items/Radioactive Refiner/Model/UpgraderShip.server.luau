script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value <= 50000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 3.5)
			hit.Reflectance = hit.Reflectance + 0.08
		elseif hit.Cash.Value <= 1000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.07		
		elseif hit.Cash.Value <= 2000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.75)
			hit.Reflectance = hit.Reflectance + 0.06	
		elseif hit.Cash.Value <= 4000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.5)
			hit.Reflectance = hit.Reflectance + 0.05		
		elseif hit.Cash.Value <= 10000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.25)
			hit.Reflectance = hit.Reflectance + 0.05			
		elseif hit.Cash.Value <= 5000000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.05	
		elseif hit.Cash.Value <= 500000000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 1.5)
			hit.Reflectance = hit.Reflectance + 0.05															
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.5)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lavender")
		end
		if hit:FindFirstChild("Radio") == nil then
			local Tag = Instance.new("BoolValue",hit)
			Tag.Name = "Radio"
			spawn(function()
				wait(6) -- Allow tesla's to clear radioactivity
				if hit ~= nil and hit:IsDescendantOf(workspace.DroppedParts) and Tag ~= nil and Tag.Parent == hit then
					local Explosion = Instance.new("Explosion",workspace)
					Explosion.DestroyJointRadiusPercent = 0
					Explosion.Position = hit.Position
					wait(0.1)
					hit:Destroy()
				end
			end)			
		end
	end
end)