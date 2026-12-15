script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Angelic") == nil then
			
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Angelic"
			tag.Parent = hit
			
			local Children = #hit:GetChildren()
			if Children <= 4 then
				Children = 0
			end			
			
			local Upgrade = 30 - Children
			if Upgrade < 3 then
				Upgrade = 3
			end
			
			hit.Cash.Value = math.ceil(hit.Cash.Value * Upgrade)
			
			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.Color = Color3.fromRGB(255, 219, 252)
		end
	end
end)