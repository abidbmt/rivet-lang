script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then

		local Loopd = hit:FindFirstChild("Loopd")
		if Loopd then
			
			if hit.Loopd.Value > 0 and hit.Cash.Value < 10^35 then
				
				hit.Cash.Value = math.ceil(hit.Cash.Value * 2)
				hit.Reflectance = hit.Reflectance + 0.2
				Loopd.Value = Loopd.Value + 1
				wait(2)
				if hit and Loopd then
					Loopd.Value = Loopd.Value - 1
				end
				
			else
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Persimmon")
			end
			
		else
			
			Loopd = Instance.new("IntValue")
			Loopd.Name = "Loopd"
			Loopd.Parent = hit
			
			hit.Cash.Value = math.ceil(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.23
			Loopd.Value = Loopd.Value + 1
			wait(3)
			if hit and Loopd then
				Loopd.Value = Loopd.Value - 1
			end
						
		end
	end
end)