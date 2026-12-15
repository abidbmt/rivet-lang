script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value < 0 then
			hit.Cash.Value = 1000000000
			hit.Reflectance = 1
			local tag = Instance.new("BoolValue")
			tag.Name = "Frostheart"
			tag.Parent = hit				
		elseif hit.Cash.Value <= 500 then
			hit.Cash.Value = math.ceil(hit.Cash.Value) ^ 2
			hit.Reflectance = hit.Reflectance + 0.5
		elseif hit.Cash.Value <= 10000000 then
			hit.Cash.Value = math.floor(hit.Cash.Value * 5)
			hit.Reflectance = hit.Reflectance + 0.1
		elseif hit:FindFirstChild("Frostheart") == nil then
			hit.Cash.Value = math.floor(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.05
			local tag = Instance.new("BoolValue")
			tag.Name = "Frostheart"
			tag.Parent = hit		
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Pearl")
		end
	end
end)