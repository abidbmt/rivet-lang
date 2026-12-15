script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Reset") == nil then
			local Count = 0
			for i,v in pairs(hit:GetChildren()) do
				if v.Name ~= "Cash" and v.Name ~= "Negated" and v.Name ~= "UltimateSacrifice" and v.Name ~= "OreInfo" then
					v:Destroy()
					Count = Count + 1
				end
			end
			
			if Count > 150 then
				Count = 150
			end
			hit.Cash.Value = hit.Cash.Value * math.ceil(Count/15)
			hit.Reflectance = hit.Reflectance + 0.1
			
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Reset"
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Really red")
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright yellow")
		end
	end
end)