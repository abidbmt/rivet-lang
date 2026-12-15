script.Parent.Upgrade.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("GoldClover") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="GoldClover"
			hit.Cash.Value = math.floor(hit.Cash.Value * 4)
			hit.Reflectance = hit.Reflectance + 0.08
			if hit:FindFirstChild("Fire") == nil then
				local flame = script.Parent.FlameBase.Fire:Clone()
				flame.Parent = hit
				wait(6)
				if hit ~= nil and flame ~= nil and flame.Parent == hit then
					hit:Destroy()
				end
			end
		else
			script.Parent.Upgrade.BrickColor = BrickColor.new("Black")
			script.Parent.Upgrade.Error:Play()
			wait(0.1)
			script.Parent.Upgrade.BrickColor = BrickColor.new("Hot pink")
		end
	end
end)