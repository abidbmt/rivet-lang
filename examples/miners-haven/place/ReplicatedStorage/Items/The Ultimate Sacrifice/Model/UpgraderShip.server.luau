script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Reflectance <= 0 and hit.Cash.Value < 1000000000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 25)
			hit.Reflectance = 0.5
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		elseif hit.Reflectance <= 0 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 50)
			hit.Reflectance = 1
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright yellow")			
		elseif hit:FindFirstChild("UltimateSacrifice") == nil then
			for i,v in pairs(hit:GetChildren()) do
				if v.Name ~= "Cash" and v.Name ~= "Negated" and v.Name ~= "Reset" and v.Name ~= "OreInfo" then
					v:Destroy()
				end
			end
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "UltimateSacrifice"
			hit.Cash.Value = 5000 + math.floor(hit.Cash.Value * 2.5)
			hit.Reflectance = hit.Reflectance + 0.15
		elseif hit.Cash.Value < 10^15 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 1.05)
			hit.Reflectance = hit.Reflectance + 0.01
		else
			script.Parent.Upgrade.Error:Play()
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		end
	end
end)