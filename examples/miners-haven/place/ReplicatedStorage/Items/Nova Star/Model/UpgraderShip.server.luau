script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("NovaStar") == nil then
			local tag = Instance.new("BoolValue")
			tag.Name = "NovaStar"
			tag.Parent = hit
			script.Parent.Upgrade.BrickColor = BrickColor.new("Pastel violet")
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Alder")
			wait(5)
			if tag ~= nil and tag.Parent == hit then
				tag:Destroy()
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Alder")
		end
	end
end)