script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Gingerbread") == nil and hit:IsA("BasePart") then
			hit.Shape = "Ball"
			hit.Cash.Value = math.floor(hit.Cash.Value * 5)
			hit.Reflectance = hit.Reflectance + 0.13
			local Tag = Instance.new("BoolValue")
			Tag.Name = "Gingerbread"
			Tag.Parent = hit
			
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Forest green")
		end
	end
end)