script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Spectral") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Spectral"
			local Multi = 4.5
			local Count = #hit:GetChildren() 
			if Count > 40 then
				Multi = 0
				script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
				script.Parent.Upgrade.Error:Play()
				wait(0.1)
				script.Parent.Upgrade.BrickColor = BrickColor.new("Medium blue")				
			else
				Multi = Multi - (Count/10)
				hit.Cash.Value = math.floor(hit.Cash.Value * Multi)
				hit.Reflectance = hit.Reflectance + 0.1				
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Medium blue")
		end
	end
end)