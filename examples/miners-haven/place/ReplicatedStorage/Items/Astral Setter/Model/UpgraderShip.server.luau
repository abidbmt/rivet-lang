script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Astral") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Astral"
			spawn(function()
				wait(math.random(5,200))
				if hit and hit.Parent ~= nil then
					hit.Cash.Value = math.ceil(hit.Cash.Value * (math.random(5,100)/10))
				end
			end)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("White")
		end
	end
end)