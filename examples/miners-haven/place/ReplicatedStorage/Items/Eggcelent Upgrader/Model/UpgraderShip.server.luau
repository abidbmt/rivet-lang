script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit.Cash.Value < 1000000 then
			hit.Cash.Value = math.ceil(hit.Cash.Value * 3)
			hit.Reflectance = hit.Reflectance + 0.08
		elseif hit:FindFirstChild("Eggcellent") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Eggcellent"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2)
			hit.Reflectance = hit.Reflectance + 0.05
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Pastel violet")
		end
	end
end)