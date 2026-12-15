script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("OverClockedPizza") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="OverClockedPizza"
			if hit.Reflectance <= -0.07 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 50000)	
				hit.Reflectance = hit.Reflectance + 1				
			elseif hit.Reflectance <= -0.02 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 500)			
			elseif hit.Reflectance <= 0.04 then
				hit.Cash.Value = math.floor(hit.Cash.Value * 25)
			else
				hit.Cash.Value = math.floor(hit.Cash.Value * 5)	
			end
			
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright red")
		end
	end
end)