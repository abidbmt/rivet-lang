script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("CloverShrine") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="CloverShrine"
			hit.Cash.Value = math.floor(hit.Cash.Value * 3)
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Artichoke")
		end
	end
end)