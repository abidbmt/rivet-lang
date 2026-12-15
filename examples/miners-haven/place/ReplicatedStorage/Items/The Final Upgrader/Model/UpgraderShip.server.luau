script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		
		if hit:FindFirstChild("UltimateSacrifice") == nil then
			
			for i,v in pairs(hit:GetChildren()) do
				if v.Name ~= "Cash" and v.Name ~= "Negated" and v.Name ~= "Reset" and v.Name ~= "OreInfo" then
					v:Destroy()
				end
			end
			local tag = Instance.new("NumberValue",hit)
			tag.Name = "UltimateSacrifice"
			tag.Value = os.time()
			hit.Cash.Value = math.ceil(hit.Cash.Value * 50)
			hit.Reflectance = hit.Reflectance + 0.15
			
		elseif hit.UltimateSacrifice.Value > 0 and hit:FindFirstChild("ULTSAFTEY") == nil then
			
			local Diff = os.time() - hit.UltimateSacrifice.Value
			hit.UltimateSacrifice.Value = -999
			
			local Multi = 5
			if Diff >= 3600 then
				Multi = 1000
			elseif Diff >= 1800 then
				Multi = 500
			elseif Diff >= 600 then
				Multi = 250
			elseif Diff >= 300 then
				Multi = 150
			elseif Diff >= 180 then
				Multi = 50
			elseif Diff >= 60 then
				Multi = 25
			end

			hit.Reflectance = hit.Reflectance + 0.25
			hit.Cash.Value = math.ceil(hit.Cash.Value * Multi)
			
			local Tag = Instance.new("BoolValue")
			Tag.Name = "ULTSAFTEY"
			Tag.Parent = hit
						
		elseif hit.Cash.Value < 10^20 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.35)
			hit.Reflectance = hit.Reflectance + 0.03
		else
			script.Parent.Upgrade.Error:Play()
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		end
	end
end)