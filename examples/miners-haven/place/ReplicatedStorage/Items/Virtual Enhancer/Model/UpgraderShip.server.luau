script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Digital") == nil then
			
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Digital"
			
			
			
			local Rate = 1
			
			
			local Config = hit:FindFirstChild("OreInfo")
			if Config then
				local Origin = Config.Origin.Value
				if Origin and Origin:FindFirstChild("Hitbox") then
					local Displacement = (hit.Position - Origin.Hitbox.Position).magnitude 
					Rate = (Displacement / 10)
				end
			end	
			
			
			if Rate > 30 then
				Rate = 30
			elseif Rate < 1 then
				Rate = 1
			end			
			
			hit.Cash.Value = math.floor(hit.Cash.Value * Rate)
			hit.Reflectance = hit.Reflectance + (Rate / 5) * 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Pastel blue-green")
		end
	end
end)