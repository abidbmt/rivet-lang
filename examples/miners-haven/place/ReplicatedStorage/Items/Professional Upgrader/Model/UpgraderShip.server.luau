script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Professional") == nil then
			local tag = Instance.new("IntValue")
			tag.Name = "Professional"
			tag.Parent = hit
			tag.Value = 1
			hit.Cash.Value = hit.Cash.Value * 1.3
			hit.Reflectance = hit.Reflectance + 0.05
		elseif hit.Professional.Value < 4 then
			hit.Professional.Value = hit.Professional.Value + 1
			hit.Cash.Value = hit.Cash.Value * 1.3
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.Error:Play()
			script.Parent.Upgrade.BrickColor = BrickColor.new(0,0,0)
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new(1,0,0)
		end
	end
end)