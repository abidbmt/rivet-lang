script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Vesterian") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Vesterian"
			
			local multi = 2
			for i,player in pairs(game.Players:GetPlayers()) do
				if player:FindFirstChild("Vesterian") then
					multi = multi + 1
				end
			end
			
			hit.Cash.Value = math.floor(hit.Cash.Value * multi)
			hit.Reflectance = hit.Reflectance + 0.1
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.Color = Color3.fromRGB(253, 234, 141)
		end
	end
end)