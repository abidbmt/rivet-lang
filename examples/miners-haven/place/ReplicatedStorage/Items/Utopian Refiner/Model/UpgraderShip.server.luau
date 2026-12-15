script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Utopian") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Utopian"
			hit.Cash.Value = math.ceil(hit.Cash.Value * 20)
			hit.Reflectance = hit.Reflectance + 0.07
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Lily white")
		end
	end
end)