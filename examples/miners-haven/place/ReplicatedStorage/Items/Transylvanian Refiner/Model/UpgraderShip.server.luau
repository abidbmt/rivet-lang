script.Parent.UpgradeRed.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("RedTrans") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="RedTrans"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.5)
			hit.CustomPhysicalProperties = PhysicalProperties.new(0,1)
			hit.Transparency = hit.Transparency - 0.15
		else
			script.Parent.UpgradeRed.BrickColor = BrickColor.new("Black")
			script.Parent.UpgradeRed.Error:Play()
			wait(0.1)
			script.Parent.UpgradeRed.BrickColor = BrickColor.new("Really red")
		end
	end
end)
script.Parent.UpgradeYellow.Touched:connect(function(hit)
	if hit:FindFirstChild("Cash") then
		if hit:FindFirstChild("YellowTrans") == nil then
			local tag=Instance.new("BoolValue",hit)
			tag.Name="YellowTrans"
			hit.Cash.Value = math.floor(hit.Cash.Value * 2.5)
			
			local Fire = Instance.new("Fire")
			Fire.Parent = hit
			wait(3)
			if hit and Fire and Fire.Parent and Fire.Parent == hit then
				hit:Destroy()
			end
		else
			script.Parent.UpgradeYellow.BrickColor = BrickColor.new("Black")
			script.Parent.UpgradeYellow.Error:Play()
			wait(0.1)
			script.Parent.UpgradeYellow.BrickColor = BrickColor.new("Deep orange")
		end
	end
end)
