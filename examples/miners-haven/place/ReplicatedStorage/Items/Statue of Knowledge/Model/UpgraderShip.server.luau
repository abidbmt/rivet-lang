script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Knowledgee") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="Knowledgee"
			hit.Cash.Value = math.ceil(hit.Cash.Value * 2.5)
			hit.Reflectance = hit.Reflectance + 0.07
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Bright yellow")
		end
	end
end)