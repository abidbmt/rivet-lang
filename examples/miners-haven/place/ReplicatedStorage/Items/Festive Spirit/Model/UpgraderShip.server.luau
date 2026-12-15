script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("Festive") == nil then
			local tag = Instance.new("BoolValue",hit)
			tag.Name = "Festive"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2)
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.2)
			script.Parent.Upgrade.BrickColor = BrickColor.new("White")
		end
	end
end)